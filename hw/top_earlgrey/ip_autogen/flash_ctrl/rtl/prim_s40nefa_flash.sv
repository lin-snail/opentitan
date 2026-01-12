// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// S40NEFA Flash Top Wrapper
// Top-level wrapper that instantiates flash banks and S40NEFA macros
// Provides the same interface as prim_generic_flash for drop-in replacement
//

module prim_s40nefa_flash
  import prim_s40nefa_flash_pkg::*;
#(
  parameter int NumBanks       = 2,    // Number of banks
  parameter int InfosPerBank   = 4,    // Info pages per bank
  parameter int InfoTypes      = 3,    // Different info types
  parameter int InfoTypesWidth = 2,    // Width to encode info types
  parameter int PagesPerBank   = 256,  // Data pages per bank
  parameter int WordsPerPage   = 256,  // Words per page
  parameter int DataWidth      = 76,   // Bits per word (FullDataWidth from flash_phy_pkg)
  parameter int TestModeWidth  = 2
) (
  input  logic clk_i,
  input  logic rst_ni,
  
  // Flash PHY interface
  input  flash_phy_pkg::flash_phy_prim_flash_req_t [NumBanks-1:0] flash_req_i,
  output flash_phy_pkg::flash_phy_prim_flash_rsp_t [NumBanks-1:0] flash_rsp_o,
  output logic [flash_phy_pkg::ProgTypes-1:0] prog_type_avail_o,
  output logic init_busy_o,
  
  // JTAG interface (directly connected to flash macro)
  input  logic tck_i,
  input  logic tdi_i,
  input  logic tms_i,
  output logic tdo_o,
  
  // BIST and scan
  input  prim_mubi_pkg::mubi4_t bist_enable_i,
  input  prim_mubi_pkg::mubi4_t scanmode_i,
  input  logic scan_en_i,
  input  logic scan_rst_ni,
  
  // Power interface
  input  logic flash_power_ready_h_i,
  input  logic flash_power_down_h_i,
  
  // Test mode pins
  inout  wire [TestModeWidth-1:0] flash_test_mode_a_io,
  inout  wire flash_test_voltage_h_io,
  
  // Status and alerts
  output logic flash_err_o,
  output logic fatal_alert_o,
  output logic recov_alert_o,
  
  // TL-UL register interface
  input  tlul_pkg::tl_h2d_t tl_i,
  output tlul_pkg::tl_d2h_t tl_o,
  
  // Observability
  input  ast_pkg::ast_obs_ctrl_t obs_ctrl_i,
  output logic [7:0] fla_obs_o
);

  // Internal signals
  logic [NumBanks-1:0] init_busy;
  assign init_busy_o = |init_busy;
  
  // Program type availability
  // S40NEFA supports normal and repair programming
  assign prog_type_avail_o[flash_ctrl_pkg::FlashProgNormal] = 1'b1;
  assign prog_type_avail_o[flash_ctrl_pkg::FlashProgRepair] = 1'b1;
  
  // Wires between bank adapters and S40NEFA macros
  logic [NumBanks-1:0][16:0]  bank_addr;
  logic [NumBanks-1:0][74:0]  bank_din;
  logic [NumBanks-1:0]        bank_dinsel;
  logic [NumBanks-1:0][149:0] bank_dout;
  logic [NumBanks-1:0]        bank_clock;
  logic [NumBanks-1:0]        bank_rden;
  logic [NumBanks-1:0]        bank_nvr;
  logic [NumBanks-1:0]        bank_nvr_cfg;
  logic [NumBanks-1:0]        bank_ceb;
  logic [NumBanks-1:0]        bank_web;
  logic [NumBanks-1:0]        bank_prog;
  logic [NumBanks-1:0]        bank_prog2;
  logic [NumBanks-1:0]        bank_prepg;
  logic [NumBanks-1:0]        bank_erase;
  logic [NumBanks-1:0]        bank_chip;
  logic [NumBanks-1:0]        bank_block;
  logic [NumBanks-1:0]        bank_confen;
  logic [NumBanks-1:0]        bank_porb;
  logic [NumBanks-1:0][3:0]   bank_arrdn;
  logic [NumBanks-1:0]        bank_recall;
  logic [NumBanks-1:0]        bank_dpd;
  logic [NumBanks-1:0]        bank_vread0;
  logic [NumBanks-1:0]        bank_vread1;
  logic [NumBanks-1:0][1:0]   bank_retry;
  logic [NumBanks-1:0]        bank_vref;
  logic [NumBanks-1:0]        bank_tmen;
  logic [NumBanks-1:0]        bank_supplyon;
  logic [NumBanks-1:0]        bank_sread0;
  logic [NumBanks-1:0]        bank_sread1;
  logic [NumBanks-1:0]        bank_lck_cfg;
  
  // S40NEFA macro outputs (directly from macro)
  logic [NumBanks-1:0][15:0]  bank_tmbus;
  logic [NumBanks-1:0][31:0]  bank_ftbus;
  logic [NumBanks-1:0]        bank_cpmpen;
  logic [NumBanks-1:0]        bank_progen;
  logic [NumBanks-1:0]        bank_erasen;
  logic [NumBanks-1:0]        bank_progdr;
  logic [NumBanks-1:0]        bank_rmpdn;
  logic [NumBanks-1:0]        bank_clnup;
  
  // Generate bank adapters and macros
  for (genvar bank = 0; bank < NumBanks; bank++) begin : gen_flash_banks
    
    // Bank adapter
    prim_s40nefa_flash_bank #(
      .InfosPerBank   (InfosPerBank),
      .InfoTypes      (InfoTypes),
      .InfoTypesWidth (InfoTypesWidth),
      .PagesPerBank   (PagesPerBank),
      .WordsPerPage   (WordsPerPage),
      .DataWidth      (DataWidth),
      .AddrWidth      (17)
    ) u_bank (
      .clk_i                 (clk_i),
      .rst_ni                (rst_ni),
      
      // Flash PHY interface
      .rd_i                  (flash_req_i[bank].rd_req),
      .prog_i                (flash_req_i[bank].prog_req),
      .prog_last_i           (flash_req_i[bank].prog_last),
      .prog_type_i           (flash_req_i[bank].prog_type),
      .pg_erase_i            (flash_req_i[bank].pg_erase_req),
      .bk_erase_i            (flash_req_i[bank].bk_erase_req),
      .erase_suspend_req_i   (flash_req_i[bank].erase_suspend_req),
      .he_i                  (flash_req_i[bank].he),
      .addr_i                (flash_req_i[bank].addr),
      .part_i                (flash_req_i[bank].part),
      .info_sel_i            (flash_req_i[bank].info_sel),
      .prog_data_i           (flash_req_i[bank].prog_full_data[DataWidth-1:0]),
      .ack_o                 (flash_rsp_o[bank].ack),
      .done_o                (flash_rsp_o[bank].done),
      .rd_data_o             (flash_rsp_o[bank].rdata[DataWidth-1:0]),
      .init_i                (1'b1),
      .init_busy_o           (init_busy[bank]),
      .flash_power_ready_h_i (flash_power_ready_h_i),
      .flash_power_down_h_i  (flash_power_down_h_i),
      
      // S40NEFA macro interface
      .flash_addr_o          (bank_addr[bank]),
      .flash_din_o           (bank_din[bank]),
      .flash_dinsel_o        (bank_dinsel[bank]),
      .flash_dout_i          (bank_dout[bank]),
      .flash_clock_o         (bank_clock[bank]),
      .flash_rden_o          (bank_rden[bank]),
      .flash_nvr_o           (bank_nvr[bank]),
      .flash_nvr_cfg_o       (bank_nvr_cfg[bank]),
      .flash_ceb_o           (bank_ceb[bank]),
      .flash_web_o           (bank_web[bank]),
      .flash_prog_o          (bank_prog[bank]),
      .flash_prog2_o         (bank_prog2[bank]),
      .flash_prepg_o         (bank_prepg[bank]),
      .flash_erase_o         (bank_erase[bank]),
      .flash_chip_o          (bank_chip[bank]),
      .flash_block_o         (bank_block[bank]),
      .flash_confen_o        (bank_confen[bank]),
      .flash_porb_o          (bank_porb[bank]),
      .flash_arrdn_o         (bank_arrdn[bank]),
      .flash_recall_o        (bank_recall[bank]),
      .flash_dpd_o           (bank_dpd[bank]),
      .flash_vread0_o        (bank_vread0[bank]),
      .flash_vread1_o        (bank_vread1[bank]),
      .flash_retry_o         (bank_retry[bank]),
      .flash_vref_o          (bank_vref[bank]),
      .flash_tmen_o          (bank_tmen[bank]),
      .flash_supplyon_o      (bank_supplyon[bank]),
      .flash_sread0_o        (bank_sread0[bank]),
      .flash_sread1_o        (bank_sread1[bank]),
      .flash_lck_cfg_o       (bank_lck_cfg[bank])
    );
    
    // Extend rdata if needed
    if (DataWidth < flash_phy_pkg::FullDataWidth) begin : gen_rdata_ext
      assign flash_rsp_o[bank].rdata[flash_phy_pkg::FullDataWidth-1:DataWidth] = '0;
    end
    
    // S40NEFA128KX150 macro instance
    S40NEFA128KX150_S1_AG1 u_flash_macro (
      .A          (bank_addr[bank]),
      .DOUT       (bank_dout[bank]),
      .DIN        (bank_din[bank]),
      .DINSEL     (bank_dinsel[bank]),
      .CLOCK      (bank_clock[bank]),
      .RDEN       (bank_rden[bank]),
      .NVR        (bank_nvr[bank]),
      .NVR_CFG    (bank_nvr_cfg[bank]),
      .LCK_CFG    (bank_lck_cfg[bank]),
      .CEb        (bank_ceb[bank]),
      .WEb        (bank_web[bank]),
      .PROG       (bank_prog[bank]),
      .PROG2      (bank_prog2[bank]),
      .PREPG      (bank_prepg[bank]),
      .ERASE      (bank_erase[bank]),
      .CHIP       (bank_chip[bank]),
      .BLOCK      (bank_block[bank]),
      .CONFEN     (bank_confen[bank]),
      .PORb       (bank_porb[bank]),
      .ARRDN      (bank_arrdn[bank]),
      .RECALL     (bank_recall[bank]),
      .DPD        (bank_dpd[bank]),
      .VREAD0     (bank_vread0[bank]),
      .VREAD1     (bank_vread1[bank]),
      .RETRY      (bank_retry[bank]),
      .VREF       (bank_vref[bank]),
      .TMEN       (bank_tmen[bank]),
      .VPP0       (),  // Floating for simulation
      .VPP1       (),
      .TM0        (),
      .SUPPLYON   (bank_supplyon[bank]),
      .SREAD0     (bank_sread0[bank]),
      .SREAD1     (bank_sread1[bank]),
      .TMBUS      (bank_tmbus[bank]),
      .FTBUS      (bank_ftbus[bank]),
      .HVBUS      (),
      .LVBUS      (),
      .CPMPEN     (bank_cpmpen[bank]),
      .PROGEN     (bank_progen[bank]),
      .ERASEN     (bank_erasen[bank]),
      .PROGDR     (bank_progdr[bank]),
      .RMPDN      (bank_rmpdn[bank]),
      .CLNUP      (bank_clnup[bank])
    );
    
  end : gen_flash_banks
  
  ////////////////////////////////////
  // TL-UL Test Interface Emulation //
  ////////////////////////////////////
  
  logic intg_err;
  flash_ctrl_reg_pkg::flash_ctrl_prim_reg2hw_t reg2hw;
  flash_ctrl_reg_pkg::flash_ctrl_prim_hw2reg_t hw2reg;
  
  flash_ctrl_prim_reg_top u_reg_top (
    .clk_i,
    .rst_ni,
    .tl_i      (tl_i),
    .tl_o      (tl_o),
    .reg2hw    (reg2hw),
    .hw2reg    (hw2reg),
    .intg_err_o(intg_err)
  );
  
  logic unused_reg_sig;
  assign unused_reg_sig = ^reg2hw;
  assign hw2reg = '0;
  
  // Alerts and errors
  assign flash_err_o    = 1'b0;  // TODO: Implement error detection
  assign fatal_alert_o  = intg_err;
  assign recov_alert_o  = 1'b0;
  
  // Unused signals
  logic unused_sigs;
  assign unused_sigs = ^{
    tck_i, tdi_i, tms_i,
    bist_enable_i, scanmode_i, scan_en_i, scan_rst_ni,
    flash_test_mode_a_io, flash_test_voltage_h_io,
    obs_ctrl_i,
    bank_tmbus, bank_ftbus, bank_cpmpen, bank_progen,
    bank_erasen, bank_progdr, bank_rmpdn, bank_clnup
  };
  
  assign tdo_o = 1'b0;
  assign fla_obs_o = '0;

endmodule : prim_s40nefa_flash
