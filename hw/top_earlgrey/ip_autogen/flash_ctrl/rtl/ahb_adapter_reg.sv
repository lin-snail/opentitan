// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB-Lite adapter for Register interface
 *
 * NOTE: This is a stripped-down version of the original tlul_adapter_reg
 * that removes TL-UL and exposes a simple AHB-Lite host interface instead.
 */

module ahb_adapter_reg
  import prim_mubi_pkg::mubi4_t;
#(
  parameter  bit CmdIntgCheck      = 0,  // unused, kept for compat
  parameter  bit EnableRspIntgGen  = 0,  // unused, kept for compat
  parameter  bit EnableDataIntgGen = 0,  // unused, kept for compat
  parameter  int RegAw             = 8,  // Width of register address
  parameter  int RegDw             = 32, // Must match AHB data width
  parameter  int AccessLatency     = 0,  // 0: same cycle, 1: next cycle
  localparam int RegBw             = RegDw/8
) (
  input clk_i,
  input rst_ni,

  // Removed TL-UL interface
  // input  tl_h2d_t tl_i,
  // output tl_d2h_t tl_o,

  // New: AHB-Lite host interface
  input  flash_ahb_pkg::ahb_h2d_t ahb_i,
  output flash_ahb_pkg::ahb_d2h_t ahb_o,

  // control interface (kept for API compatibility, not used here)
  input  mubi4_t  en_ifetch_i,
  output logic    intg_error_o,

  // Register interface
  output logic             re_o,
  output logic             we_o,
  output logic [RegAw-1:0] addr_o,
  output logic [RegDw-1:0] wdata_o,
  output logic [RegBw-1:0] be_o,
  input                    busy_i,
  input        [RegDw-1:0] rdata_i,
  // This can be a write or read error.
  input                    error_i
);

  // Remove TL-specific assertions and signals, keep latency assertion only.
  `ASSERT_INIT(AllowedLatency_A, AccessLatency inside {0, 1})

  //==========================
  // AHB → REG 状态机
  //==========================
  typedef enum logic [1:0] {
    AHB_IDLE,
    AHB_WAIT
  } ahb_state_e;

  ahb_state_e ahb_state_q, ahb_state_d;

  logic              ahb_req_is_write_q, ahb_req_is_write_d;
  logic [RegAw-1:0]  ahb_addr_q,  ahb_addr_d;
  logic [RegDw-1:0]  ahb_wdata_q, ahb_wdata_d;
  logic [RegBw-1:0]  ahb_be_q,    ahb_be_d;

  // Simple request detect: selected, valid NONSEQ/SEQ, not stalled
  wire ahb_req = ahb_i.hsel & ahb_i.hready & ahb_i.htrans[1];

  // Address decode: word-aligned, take only lower RegAw bits (matches TL-UL adapter behavior)
  // Use [RegAw-1:2] bits and append 2'b00 for word alignment
  wire [RegAw-1:0] ahb_addr_word;
  if (RegAw <= 2) begin : gen_only_one_reg
    assign ahb_addr_word = '0;
  end else begin : gen_more_regs
    assign ahb_addr_word = {ahb_i.haddr[RegAw-1:2], 2'b00};
  end

  // Byte enables from hsize, simple example (you can refine per spec)
  function automatic [RegBw-1:0] ahb_size_to_be(input [2:0] hsize, input [RegAw-1:0] addr);
    logic [RegBw-1:0] be;
    be = '0;
    case (hsize[1:0])
      2'b00: be[addr[1:0]] = 1'b1;           // byte
      2'b01: be[{addr[1],1'b0} +: 2] = 2'h3; // half-word
      default: be = {RegBw{1'b1}};           // word or larger
    endcase
    return be;
  endfunction

  // State flop
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      ahb_state_q        <= AHB_IDLE;
      ahb_req_is_write_q <= 1'b0;
      ahb_addr_q         <= '0;
      ahb_wdata_q        <= '0;
      ahb_be_q           <= '0;
    end else begin
      ahb_state_q        <= ahb_state_d;
      ahb_req_is_write_q <= ahb_req_is_write_d;
      ahb_addr_q         <= ahb_addr_d;
      ahb_wdata_q        <= ahb_wdata_d;
      ahb_be_q           <= ahb_be_d;
    end
  end

  // Default register-side outputs
  always_comb begin
    // Default: no reg access
    we_o    = 1'b0;
    re_o    = 1'b0;
    addr_o  = '0;
    wdata_o = '0;
    be_o    = '0;

    ahb_state_d        = ahb_state_q;
    ahb_req_is_write_d = ahb_req_is_write_q;
    ahb_addr_d         = ahb_addr_q;
    ahb_wdata_d        = ahb_wdata_q;
    ahb_be_d           = ahb_be_q;

    // Default AHB response: ready low until we decide otherwise
    ahb_o.hreadyout = (ahb_state_q == AHB_IDLE);
    ahb_o.hresp     = 1'b0;
    ahb_o.hrdata    = '0;

    unique case (ahb_state_q)
      AHB_IDLE: begin
        // Idle: ready to accept a new request
        if (ahb_req) begin
          ahb_req_is_write_d = ahb_i.hwrite;
          ahb_addr_d         = ahb_addr_word;
          ahb_wdata_d        = ahb_i.hwdata;
          ahb_be_d           = ahb_size_to_be(ahb_i.hsize, ahb_addr_word);
          ahb_state_d        = AHB_WAIT;
          ahb_o.hreadyout    = 1'b0;
        end
      end

      AHB_WAIT: begin
        // Drive register interface with latched request
        addr_o  = ahb_addr_q;
        wdata_o = ahb_wdata_q;
        be_o    = ahb_be_q;

        if (ahb_req_is_write_q) begin
          we_o = ~busy_i;
        end else begin
          re_o = ~busy_i;
        end

        if (!busy_i) begin
          // Operation completed: return data on reads, ack on writes
          if (!ahb_req_is_write_q) begin
            ahb_o.hrdata = rdata_i;
          end
          ahb_o.hresp     = error_i;
          ahb_o.hreadyout = 1'b1;
          ahb_state_d     = AHB_IDLE;
        end else begin
          ahb_o.hreadyout = 1'b0;
        end
      end

      default: begin
        ahb_state_d     = AHB_IDLE;
        ahb_o.hreadyout = 1'b1;
      end
    endcase
  end

  // No integrity/error tracking in this stripped-down AHB adapter
  assign intg_error_o = 1'b0;

  // Tie off unused control input
  logic unused_en_ifetch;
  assign unused_en_ifetch = ^en_ifetch_i;

  // Keep original width assertion
  `ASSERT_INIT(MatchedWidthAssert, RegDw == top_pkg::TL_DW)
endmodule
