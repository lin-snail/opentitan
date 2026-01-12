// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// S40NEFA Flash Bank Adapter
// This module adapts the OpenTitan flash_phy interface to S40NEFA macro interface
//

module prim_s40nefa_flash_bank
  import prim_s40nefa_flash_pkg::*;
#(
  parameter int unsigned InfosPerBank   = 4,    // Info pages per bank
  parameter int unsigned InfoTypes      = 3,    // Different info types
  parameter int unsigned InfoTypesWidth = 2,    // Width to encode info types
  parameter int unsigned PagesPerBank   = 256,  // Data pages per bank
  parameter int unsigned WordsPerPage   = 256,  // Words per page
  parameter int unsigned DataWidth      = 76,   // Bits per word (with ECC)
  parameter int unsigned AddrWidth      = 17    // Address width
) (
  input  logic                        clk_i,
  input  logic                        rst_ni,
  
  // Flash PHY interface (from flash_phy_core)
  input  logic                        rd_i,
  input  logic                        prog_i,
  input  logic                        prog_last_i,
  input  flash_ctrl_pkg::flash_prog_e prog_type_i,
  input  logic                        pg_erase_i,
  input  logic                        bk_erase_i,
  input  logic                        erase_suspend_req_i,
  input  logic                        he_i,
  input  logic [AddrWidth-1:0]        addr_i,
  input  flash_ctrl_pkg::flash_part_e part_i,
  input  logic [InfoTypesWidth-1:0]   info_sel_i,
  input  logic [DataWidth-1:0]        prog_data_i,
  output logic                        ack_o,
  output logic                        done_o,
  output logic [DataWidth-1:0]        rd_data_o,
  input  logic                        init_i,
  output logic                        init_busy_o,
  input  logic                        flash_power_ready_h_i,
  input  logic                        flash_power_down_h_i,
  
  // S40NEFA macro interface (directly to S40NEFA128KX150)
  output logic [16:0]                 flash_addr_o,
  output logic [74:0]                 flash_din_o,
  output logic                        flash_dinsel_o,
  input  logic [149:0]                flash_dout_i,
  output logic                        flash_clock_o,
  output logic                        flash_rden_o,
  output logic                        flash_nvr_o,
  output logic                        flash_nvr_cfg_o,
  output logic                        flash_ceb_o,
  output logic                        flash_web_o,
  output logic                        flash_prog_o,
  output logic                        flash_prog2_o,
  output logic                        flash_prepg_o,
  output logic                        flash_erase_o,
  output logic                        flash_chip_o,
  output logic                        flash_block_o,
  output logic                        flash_confen_o,
  output logic                        flash_porb_o,
  output logic [3:0]                  flash_arrdn_o,
  output logic                        flash_recall_o,
  output logic                        flash_dpd_o,
  output logic                        flash_vread0_o,
  output logic                        flash_vread1_o,
  output logic [1:0]                  flash_retry_o,
  output logic                        flash_vref_o,
  output logic                        flash_tmen_o,
  output logic                        flash_supplyon_o,
  output logic                        flash_sread0_o,
  output logic                        flash_sread1_o,
  output logic                        flash_lck_cfg_o
);

  // FSM state
  s40nefa_state_e state_q, state_d;
  
  // Timing counters
  logic [23:0] wait_cnt_q, wait_cnt_d;
  logic        wait_done;
  
  // Program data buffer (need 2 beats to fill 150 bits)
  logic [149:0] prog_data_buf_q, prog_data_buf_d;
  logic         prog_beat_q, prog_beat_d;  // 0 = first beat, 1 = second beat
  
  // Read data latch
  logic [149:0] rd_data_latch_q, rd_data_latch_d;
  logic         rd_data_sel_q, rd_data_sel_d;  // Select which half to return
  
  // Address translation
  // S40NEFA uses 17-bit address for main array (128K words)
  // flash_phy provides bank-relative address
  logic [16:0] translated_addr;
  
  // Partition decode
  logic main_sel, nvr_sel, nvr_cfg_sel, arrdn_sel;
  
  // Default outputs
  assign flash_dinsel_o   = prog_beat_q;  // Select which 75-bit half
  assign flash_confen_o   = 1'b0;         // Normal operation, not config mode
  assign flash_dpd_o      = 1'b0;         // Not deep power down
  assign flash_vread0_o   = 1'b0;         // Normal read mode
  assign flash_vread1_o   = 1'b0;
  assign flash_retry_o    = 2'b00;
  assign flash_vref_o     = 1'b0;
  assign flash_tmen_o     = 1'b0;         // Not test mode
  assign flash_sread0_o   = 1'b0;
  assign flash_sread1_o   = 1'b0;
  assign flash_lck_cfg_o  = 1'b0;         // Config not locked
  assign flash_recall_o   = 1'b0;
  assign flash_prepg_o    = 1'b0;         // No pre-program
  
  // Power control
  assign flash_supplyon_o = flash_power_ready_h_i & ~flash_power_down_h_i;
  assign flash_porb_o     = rst_ni & flash_power_ready_h_i;
  
  // Address translation based on partition
  always_comb begin
    translated_addr = '0;
    main_sel    = 1'b0;
    nvr_sel     = 1'b0;
    nvr_cfg_sel = 1'b0;
    arrdn_sel   = 1'b0;
    
    case (part_i)
      flash_ctrl_pkg::FlashPartData: begin
        // Main data partition
        main_sel = 1'b1;
        translated_addr = addr_i[16:0];
      end
      flash_ctrl_pkg::FlashPartInfo: begin
        // Info partition - decode info type
        case (info_sel_i)
          2'b00: begin
            // Info type 0 - NVR
            nvr_sel = 1'b1;
            translated_addr = {5'b0, addr_i[11:0]};  // 12-bit NVR address
          end
          2'b01: begin
            // Info type 1 - Redundancy (ARRDN)
            arrdn_sel = 1'b1;
            translated_addr = {10'b0, addr_i[6:0]}; // 7-bit RDN address
          end
          2'b10: begin
            // Info type 2 - NVR Config
            nvr_cfg_sel = 1'b1;
            translated_addr = {10'b0, addr_i[6:0]}; // 7-bit config address
          end
          default: begin
            main_sel = 1'b1;
            translated_addr = addr_i[16:0];
          end
        endcase
      end
      default: begin
        main_sel = 1'b1;
        translated_addr = addr_i[16:0];
      end
    endcase
  end
  
  // S40NEFA partition select signals
  assign flash_nvr_o     = nvr_sel;
  assign flash_nvr_cfg_o = nvr_cfg_sel;
  assign flash_arrdn_o   = arrdn_sel ? 4'b0001 : 4'b0000;
  
  // Address output
  assign flash_addr_o = translated_addr;
  
  // Program data mapping
  // OpenTitan uses 76-bit words (64 data + 8 ECC + 4 metadata)
  // S40NEFA uses 150-bit words, written as two 75-bit halves
  // Map two 76-bit words to one 150-bit S40NEFA word (with some unused bits)
  always_comb begin
    prog_data_buf_d = prog_data_buf_q;
    prog_beat_d     = prog_beat_q;
    
    if (prog_i && state_q == StProgSetup) begin
      if (~prog_beat_q) begin
        // First beat - store lower half
        prog_data_buf_d[74:0] = prog_data_i[74:0];
        prog_beat_d = 1'b1;
      end else begin
        // Second beat - store upper half
        prog_data_buf_d[149:75] = prog_data_i[74:0];
        prog_beat_d = 1'b0;
      end
    end
    
    if (state_q == StIdle) begin
      prog_beat_d = 1'b0;
    end
  end
  
  // DIN output - select based on beat
  assign flash_din_o = prog_beat_q ? prog_data_buf_q[149:75] : prog_data_buf_q[74:0];
  
  // Read data output mapping
  // Return the appropriate half of the 150-bit read data
  always_comb begin
    rd_data_latch_d = rd_data_latch_q;
    rd_data_sel_d   = rd_data_sel_q;
    
    if (state_q == StReadDone) begin
      rd_data_latch_d = flash_dout_i;
    end
  end
  
  // Output the appropriate portion of read data
  assign rd_data_o = rd_data_sel_q ? rd_data_latch_q[149:74] : rd_data_latch_q[73:0];
  
  // Timing counter
  assign wait_done = (wait_cnt_q == '0);
  
  always_comb begin
    wait_cnt_d = wait_cnt_q;
    if (wait_cnt_q > 0) begin
      wait_cnt_d = wait_cnt_q - 1'b1;
    end
  end
  
  // Main FSM
  always_comb begin
    state_d = state_q;
    
    flash_clock_o  = 1'b0;
    flash_rden_o   = 1'b0;
    flash_ceb_o    = 1'b1;  // Active low
    flash_web_o    = 1'b1;  // Active low
    flash_prog_o   = 1'b0;
    flash_prog2_o  = 1'b0;
    flash_erase_o  = 1'b0;
    flash_chip_o   = 1'b0;
    flash_block_o  = 1'b0;
    
    ack_o       = 1'b0;
    done_o      = 1'b0;
    init_busy_o = 1'b0;
    
    case (state_q)
      StIdle: begin
        if (rd_i) begin
          state_d = StReadSetup;
        end else if (prog_i) begin
          state_d = StProgSetup;
        end else if (pg_erase_i) begin
          state_d = StEraseSetup;
        end else if (bk_erase_i) begin
          state_d = StEraseSetup;
        end
      end
      
      // Read sequence
      StReadSetup: begin
        flash_ceb_o  = 1'b0;
        flash_rden_o = 1'b1;
        ack_o        = 1'b1;
        state_d      = StReadWait;
      end
      
      StReadWait: begin
        flash_ceb_o   = 1'b0;
        flash_rden_o  = 1'b1;
        flash_clock_o = 1'b1;  // Generate clock pulse
        state_d       = StReadDone;
      end
      
      StReadDone: begin
        done_o  = 1'b1;
        state_d = StIdle;
      end
      
      // Program sequence
      StProgSetup: begin
        flash_ceb_o = 1'b0;
        flash_web_o = 1'b0;
        ack_o       = 1'b1;
        
        if (prog_last_i) begin
          state_d = StProgExec;
        end
      end
      
      StProgExec: begin
        flash_ceb_o   = 1'b0;
        flash_web_o   = 1'b0;
        flash_prog_o  = 1'b1;
        flash_prog2_o = 1'b1;
        state_d       = StProgWait;
      end
      
      StProgWait: begin
        flash_ceb_o   = 1'b0;
        flash_prog_o  = 1'b1;
        flash_prog2_o = 1'b1;
        
        // Wait for program completion (simplified - actual timing would check PROG done)
        if (wait_done) begin
          state_d = StProgDone;
        end
      end
      
      StProgDone: begin
        done_o  = 1'b1;
        state_d = StIdle;
      end
      
      // Erase sequence
      StEraseSetup: begin
        flash_ceb_o  = 1'b0;
        flash_web_o  = 1'b0;
        flash_erase_o = 1'b1;
        flash_block_o = bk_erase_i;  // Block erase flag
        ack_o         = 1'b1;
        state_d       = StEraseExec;
      end
      
      StEraseExec: begin
        flash_ceb_o   = 1'b0;
        flash_erase_o = 1'b1;
        flash_block_o = bk_erase_i;
        state_d       = StEraseWait;
      end
      
      StEraseWait: begin
        flash_ceb_o   = 1'b0;
        flash_erase_o = 1'b1;
        
        // Wait for erase completion
        if (wait_done) begin
          state_d = StEraseDone;
        end
        
        // Handle suspend
        if (erase_suspend_req_i) begin
          state_d = StIdle;
        end
      end
      
      StEraseDone: begin
        done_o  = 1'b1;
        state_d = StIdle;
      end
      
      StError: begin
        state_d = StIdle;
      end
      
      default: begin
        state_d = StIdle;
      end
    endcase
  end
  
  // Sequential logic
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q          <= StIdle;
      wait_cnt_q       <= '0;
      prog_data_buf_q  <= '0;
      prog_beat_q      <= 1'b0;
      rd_data_latch_q  <= '0;
      rd_data_sel_q    <= 1'b0;
    end else begin
      state_q          <= state_d;
      wait_cnt_q       <= wait_cnt_d;
      prog_data_buf_q  <= prog_data_buf_d;
      prog_beat_q      <= prog_beat_d;
      rd_data_latch_q  <= rd_data_latch_d;
      rd_data_sel_q    <= rd_data_sel_d;
    end
  end
  
  // Unused signals
  logic unused_sigs;
  assign unused_sigs = ^{init_i, he_i, prog_type_i};

endmodule : prim_s40nefa_flash_bank
