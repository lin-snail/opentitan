// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB Life Cycle Gate
 *
 * This module gates AHB transactions based on the life cycle enable signal.
 * When lc_en_i is Off, all transactions are blocked and an error response is returned.
 * Based on the design of tlul_lc_gate.sv
 */
module ahb_lc_gate
  import flash_ahb_pkg::*;
  import lc_ctrl_pkg::*;
(
  input  logic     clk_i,
  input  logic     rst_ni,

  // AHB upstream interface (from master)
  input  ahb_h2d_t ahb_h2d_i,
  output ahb_d2h_t ahb_d2h_o,

  // AHB downstream interface (to slave)
  output ahb_h2d_t ahb_h2d_o,
  input  ahb_d2h_t ahb_d2h_i,

  // Life cycle enable signal
  input  lc_tx_t   lc_en_i,

  // Error output (directly reflects blocked state for compatibility)
  output logic     err_o
);

  // ===========================================================================
  // State Machine
  // ===========================================================================
  typedef enum logic [2:0] {
    StActive,     // Normal operation - pass through
    StFlush,      // Flush pending transactions
    StError       // Block all transactions, return error
  } state_e;

  state_e state_q, state_d;

  // ===========================================================================
  // Transaction Tracking
  // ===========================================================================
  // Track if there's a pending data phase
  logic data_phase_q;
  logic ahb_addr_valid;

  // Valid address phase detection
  assign ahb_addr_valid = ahb_h2d_i.hsel && 
                          (ahb_h2d_i.htrans[1]) &&  // NONSEQ or SEQ
                          ahb_d2h_o.hreadyout;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      data_phase_q <= 1'b0;
    end else if (ahb_d2h_o.hreadyout) begin
      data_phase_q <= ahb_addr_valid;
    end
  end

  // ===========================================================================
  // Life Cycle Enable Check
  // ===========================================================================
  logic lc_enabled;
  assign lc_enabled = (lc_en_i == On);

  // ===========================================================================
  // State Machine Logic
  // ===========================================================================
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= StActive;
    end else begin
      state_q <= state_d;
    end
  end

  always_comb begin
    state_d = state_q;

    unique case (state_q)
      StActive: begin
        if (!lc_enabled) begin
          // LC disabled - need to flush or go to error
          if (data_phase_q) begin
            state_d = StFlush;
          end else begin
            state_d = StError;
          end
        end
      end

      StFlush: begin
        // Wait for pending transaction to complete
        if (!data_phase_q && ahb_d2h_i.hreadyout) begin
          state_d = StError;
        end
      end

      StError: begin
        // Stay in error state until LC is re-enabled
        if (lc_enabled) begin
          state_d = StActive;
        end
      end

      default: state_d = StError;
    endcase
  end

  // ===========================================================================
  // AHB Signal Routing
  // ===========================================================================
  
  // Post-reset flag to ensure known values during initialization
  // This ensures hreadyout is always 1 during the first cycle after reset
  // when downstream modules may not yet have stable outputs
  logic post_reset_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      post_reset_q <= 1'b1;
    end else begin
      post_reset_q <= 1'b0;
    end
  end
  
  // Safe downstream hreadyout - default to ready during post-reset
  logic downstream_hreadyout_safe;
  assign downstream_hreadyout_safe = post_reset_q ? 1'b1 : ahb_d2h_i.hreadyout;
  
  always_comb begin
    // Default: set known values to prevent X propagation
    ahb_h2d_o = '0;
    ahb_h2d_o.hready = 1'b1;
    
    ahb_d2h_o.hreadyout = 1'b1;
    ahb_d2h_o.hresp = 1'b0;
    ahb_d2h_o.hrdata = '0;
    
    err_o = 1'b0;

    unique case (state_q)
      StActive: begin
        // Normal operation - pass through all signals
        ahb_h2d_o = ahb_h2d_i;
        ahb_d2h_o.hrdata = ahb_d2h_i.hrdata;
        ahb_d2h_o.hresp = ahb_d2h_i.hresp;
        // Use safe hreadyout to prevent X propagation during initialization
        ahb_d2h_o.hreadyout = downstream_hreadyout_safe;
      end

      StFlush: begin
        // Block new transactions, but let pending one complete
        ahb_h2d_o = ahb_h2d_i;
        ahb_h2d_o.hsel = 1'b0;       // Don't start new transactions
        ahb_h2d_o.htrans = 2'b00;    // IDLE
        ahb_d2h_o.hrdata = ahb_d2h_i.hrdata;
        ahb_d2h_o.hresp = ahb_d2h_i.hresp;
        ahb_d2h_o.hreadyout = downstream_hreadyout_safe;
      end

      StError: begin
        // Block all downstream traffic
        ahb_h2d_o = '0;
        ahb_h2d_o.hready = 1'b1;  // Keep downstream ready

        // Return error response to upstream
        ahb_d2h_o.hreadyout = 1'b1;
        ahb_d2h_o.hresp = 1'b1;      // ERROR
        ahb_d2h_o.hrdata = '0;

        // Signal error state
        err_o = 1'b1;
      end

      default: begin
        ahb_h2d_o = '0;
        ahb_h2d_o.hready = 1'b1;
        ahb_d2h_o.hreadyout = 1'b1;
        ahb_d2h_o.hresp = 1'b1;
        ahb_d2h_o.hrdata = '0;
        err_o = 1'b1;
      end
    endcase
  end

  // ===========================================================================
  // Assertions
  // ===========================================================================
  `ASSERT_KNOWN(AhbHreadyoutKnown_A, ahb_d2h_o.hreadyout)
  `ASSERT_KNOWN(AhbHrespKnown_A, ahb_d2h_o.hresp)
  `ASSERT_KNOWN(StateKnown_A, state_q)

endmodule : ahb_lc_gate
