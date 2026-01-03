// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB-Lite adapter for Register interface
 *
 * NOTE: This is a simplified version based on crc_a_ahbslv_interface.v
 * The slave always returns hreadyout=1 (no wait states).
 * Address and control signals are registered to align with data phase.
 */

module ahb_adapter_reg
  import prim_mubi_pkg::mubi4_t;
#(
  parameter  int RegAw             = 8,  // Width of register address
  parameter  int RegDw             = 32, // Must match AHB data width
  parameter  int AccessLatency     = 0,  // 0: same cycle, 1: next cycle
  localparam int RegBw             = RegDw/8
) (
  input clk_i,
  input rst_ni,

  // AHB-Lite host interface
  input  flash_ahb_pkg::ahb_h2d_t ahb_i,
  output flash_ahb_pkg::ahb_d2h_t ahb_o,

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
  // AHB → REG Interface (based on crc_a_ahbslv_interface.v)
  //==========================
  // Transfer request: valid when selected, NONSEQ/SEQ, and previous transfer done
  wire trans_req = ahb_i.hready & ahb_i.hsel & ahb_i.htrans[1];
  
  // Read/Write request detection (address phase)
  wire ahb_read_req  = trans_req & (~ahb_i.hwrite);
  wire ahb_write_req = trans_req & ahb_i.hwrite;

  //==========================
  // Address Register
  //==========================
  // Register address to align with data phase
  logic [RegAw-1:0] addr_reg;
  
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      addr_reg <= '0;
    end else if (trans_req) begin
      // Word-aligned address
      if (RegAw <= 2) begin
        addr_reg <= '0;
      end else begin
        addr_reg <= {ahb_i.haddr[RegAw-1:2], 2'b00};
      end
    end
  end

  //==========================
  // Read Enable - Single-cycle pulse generation
  //==========================
  // Generate a pulse that is high for exactly one cycle in the data phase.
  // Delay the read request by one cycle, then use edge detection.
  logic read_req_d1;
  logic read_req_d2;
  
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      read_req_d1 <= 1'b0;
      read_req_d2 <= 1'b0;
    end else begin
      read_req_d1 <= ahb_read_req;
      read_req_d2 <= read_req_d1;
    end
  end
  
  // Single-cycle pulse: high when d1 is high and d2 is low (rising edge of d1)
  logic read_en_reg;
  assign read_en_reg = read_req_d1 & ~read_req_d2;

  //==========================
  // Write Enable - Single-cycle pulse generation
  //==========================
  logic write_req_d1;
  logic write_req_d2;
  
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      write_req_d1 <= 1'b0;
      write_req_d2 <= 1'b0;
    end else begin
      write_req_d1 <= ahb_write_req;
      write_req_d2 <= write_req_d1;
    end
  end
  
  logic write_en_reg;
  assign write_en_reg = write_req_d1 & ~write_req_d2;

  //==========================
  // Byte Strobe Generation
  //==========================
  logic [RegBw-1:0] byte_strobe_nxt;
  logic [RegBw-1:0] byte_strobe_reg;
  
  // Combinational: generate byte strobe from hsize and haddr
  always_comb begin
    byte_strobe_nxt = '0;
    case (ahb_i.hsize[1:0])
      2'b00: begin  // Byte
        case (ahb_i.haddr[1:0])
          2'b00: byte_strobe_nxt = 4'b0001;
          2'b01: byte_strobe_nxt = 4'b0010;
          2'b10: byte_strobe_nxt = 4'b0100;
          2'b11: byte_strobe_nxt = 4'b1000;
          default: byte_strobe_nxt = 4'b1111;
        endcase
      end
      2'b01: begin  // Half-word
        if (ahb_i.haddr[1]) begin
          byte_strobe_nxt = 4'b1100;
        end else begin
          byte_strobe_nxt = 4'b0011;
        end
      end
      default: begin  // Word or larger
        byte_strobe_nxt = 4'b1111;
      end
    endcase
  end
  
  // Register byte strobe
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      byte_strobe_reg <= '0;
    end else if (trans_req) begin
      byte_strobe_reg <= byte_strobe_nxt;
    end
  end

  //==========================
  // Output Assignments
  //==========================
  // Register interface outputs
  assign addr_o  = addr_reg;
  assign re_o    = read_en_reg;
  assign we_o    = write_en_reg;
  assign wdata_o = ahb_i.hwdata;  // Direct connection, data aligned with registered enables
  assign be_o    = byte_strobe_reg;

  // AHB response - slave always ready, no wait states
  assign ahb_o.hreadyout = 1'b1;
  assign ahb_o.hresp     = 1'b0;  // Always OKAY
  assign ahb_o.hrdata    = rdata_i;

  // Note: busy_i and error_i are not used in this simplified implementation
  // If wait states are needed, a state machine approach would be required
  logic unused_busy;
  logic unused_error;
  assign unused_busy = busy_i;
  assign unused_error = error_i;

  // Keep original width assertion
  `ASSERT_INIT(MatchedWidthAssert, RegDw == top_pkg::TL_DW)
endmodule
