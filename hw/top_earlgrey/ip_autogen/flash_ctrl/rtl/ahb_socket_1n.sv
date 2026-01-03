// Copyright lowRISC contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// AHB-Lite Socket 1:N Module
//
// This module routes requests from a single AHB master to one of N AHB slaves
// based on the dev_select_i signal. If dev_select_i encodes an illegal value,
// this module returns an ERROR response.
//
// AHB Pipeline Handling:
//   AHB is a pipelined protocol with address phase followed by data phase.
//   Since dev_select_i is derived from haddr (which changes every cycle),
//   this module latches the device select during address phase and maintains
//   it throughout the data phase to ensure correct routing.

`include "prim_assert.sv"

module ahb_socket_1n
  import flash_ahb_pkg::*;
#(
  parameter int unsigned N            = 3,
  parameter bit          ExplicitErrs = 1'b1,
  // Device select width - must represent 0..N-1, plus N if ExplicitErrs is set
  localparam int unsigned NWD = $clog2(ExplicitErrs ? N + 1 : N)
) (
  input  logic             clk_i,
  input  logic             rst_ni,

  // AHB Master Interface (upstream)
  input  ahb_h2d_t         ahb_h2d_i,
  output ahb_d2h_t         ahb_d2h_o,

  // AHB Slave Interfaces (downstream)
  output ahb_h2d_t         ahb_h2d_o [N],
  input  ahb_d2h_t         ahb_d2h_i [N],

  // Device select from address decoder
  input  logic [NWD-1:0]   dev_select_i
);

  // ===========================================================================
  // Parameter Validation
  // ===========================================================================
  `ASSERT_INIT(MaxDevices_A, N < 64)

  localparam bit HasErrResp = ($clog2(N + 1) <= NWD);

  // ===========================================================================
  // Signal Declarations
  // ===========================================================================
  
  // Response mux outputs (forward declared for sequential logic)
  logic [31:0] rsp_hrdata;
  logic        rsp_hready;
  logic        rsp_hresp;

  // Device select pipeline registers
  logic [NWD-1:0] dev_select_q;
  logic           data_phase_q;

  // Decoded device select
  logic [N-1:0]   dev_sel_onehot;
  logic           dev_sel_valid;

  // Error response signals
  logic [31:0]    err_hrdata;
  logic           err_hready;
  logic           err_hresp;

  // ===========================================================================
  // AHB Pipeline Control
  // ===========================================================================
  // AHB address phase detection: valid when selected, non-idle transfer, ready
  // Use rsp_hready (our hreadyout) instead of ahb_h2d_i.hready for internal logic
  // because we control when transactions complete
  wire ahb_addr_phase = ahb_h2d_i.hsel & 
                        ahb_h2d_i.htrans[1] & 
                        rsp_hready;

  // Pipeline registers for device select
  // Latch dev_select during address phase, use during data phase
  //
  // Key insight: data_phase_q tracks whether we have an active transaction
  // waiting for a response. It should:
  //   - Set to 1 when we see an address phase (new transaction starting)
  //   - Clear to 0 when slave completes (hreadyout=1) and no new transaction
  //
  // Important: We must clear data_phase_q when the slave is done, even if
  // there's no new request. Otherwise hready stays gated by slave forever.
  // Check if there's a new address phase request
  // Note: ahb_addr_phase uses rsp_hready, so it's only valid when we're ready
  wire new_addr_phase = ahb_h2d_i.hsel & ahb_h2d_i.htrans[1] & rsp_hready;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      dev_select_q <= '0;
      data_phase_q <= 1'b0;
    end else begin

      
      if (rsp_hready) begin
        // We're ready (either idle or just completing a transaction)
        if (new_addr_phase) begin
          // New transaction starting - capture device select
          dev_select_q <= dev_select_i;
          data_phase_q <= 1'b1;
        end else begin
          // No new transaction - clear data phase
          // This is critical: when slave completes and no new request,
          // we must clear data_phase_q so hready stays high
          data_phase_q <= 1'b0;
        end
      end
      // When rsp_hready=0 (slave busy), keep current state
    end
  end

  // Effective device select: use latched value during data phase
  wire [NWD-1:0] eff_dev_select = data_phase_q ? dev_select_q : dev_select_i;

  // ===========================================================================
  // Device Select Decoder (for response mux)
  // ===========================================================================
  // This uses eff_dev_select which is the latched value during data phase
  // to route the response from the correct slave back to the master
  always_comb begin
    dev_sel_onehot = '0;
    dev_sel_valid  = 1'b0;
    
    for (int i = 0; i < N; i++) begin
      if (eff_dev_select == NWD'(i)) begin
        dev_sel_onehot[i] = 1'b1;
        dev_sel_valid     = 1'b1;
      end
    end
  end

  // ===========================================================================
  // Downstream Interface (to Slaves)
  // ===========================================================================
  // Address phase device select (based on current address decode)
  logic [N-1:0] addr_phase_sel_onehot;
  always_comb begin
    addr_phase_sel_onehot = '0;
    for (int i = 0; i < N; i++) begin
      if (dev_select_i == NWD'(i)) begin
        addr_phase_sel_onehot[i] = 1'b1;
      end
    end
  end

  for (genvar i = 0; i < N; i++) begin : gen_slave_ports
    // Address phase signals use current dev_select_i (not latched)
    assign ahb_h2d_o[i].hsel      = ahb_h2d_i.hsel & addr_phase_sel_onehot[i];
    assign ahb_h2d_o[i].haddr     = ahb_h2d_i.haddr;
    assign ahb_h2d_o[i].htrans    = ahb_h2d_i.htrans;
    assign ahb_h2d_o[i].hwrite    = ahb_h2d_i.hwrite;
    assign ahb_h2d_o[i].hsize     = ahb_h2d_i.hsize;
    assign ahb_h2d_o[i].hburst    = ahb_h2d_i.hburst;
    assign ahb_h2d_o[i].hprot     = ahb_h2d_i.hprot;
    assign ahb_h2d_o[i].hwdata    = ahb_h2d_i.hwdata;
    assign ahb_h2d_o[i].hmastlock = ahb_h2d_i.hmastlock;
    assign ahb_h2d_o[i].hready    = rsp_hready;
  end

  // ===========================================================================
  // Error Responder
  // ===========================================================================
  if (HasErrResp) begin : gen_err_resp
    assign err_hready = 1'b1;
    assign err_hresp  = 1'b1;  // ERROR response
    assign err_hrdata = '0;
  end else begin : gen_no_err_resp
    assign err_hready = 1'b1;
    assign err_hresp  = 1'b0;  // OKAY response
    assign err_hrdata = '0;
  end

  // ===========================================================================
  // Response Multiplexer
  // ===========================================================================
  always_comb begin
    // Default: ready with no error
    rsp_hrdata = '0;
    rsp_hready = 1'b1;
    rsp_hresp  = 1'b0;

    // Only use slave's hreadyout when we have an active data phase
    // Otherwise, keep hready=1 so new transactions can start
    if (data_phase_q && dev_sel_valid) begin
      // Route response from selected slave during active data phase
      for (int i = 0; i < N; i++) begin
        if (dev_sel_onehot[i]) begin
          rsp_hrdata = ahb_d2h_i[i].hrdata;
          rsp_hready = ahb_d2h_i[i].hreadyout;
          rsp_hresp  = ahb_d2h_i[i].hresp;
        end
      end
    end else if (data_phase_q && !dev_sel_valid && HasErrResp) begin
      // Invalid device select during data phase - return error
      rsp_hrdata = err_hrdata;
      rsp_hready = err_hready;
      rsp_hresp  = err_hresp;
    end
    // else: no active data phase, keep defaults (hready=1)
  end

  // ===========================================================================
  // Upstream Interface (to Master)
  // ===========================================================================
  assign ahb_d2h_o.hrdata    = rsp_hrdata;
  assign ahb_d2h_o.hreadyout = rsp_hready;
  assign ahb_d2h_o.hresp     = rsp_hresp;

endmodule : ahb_socket_1n
