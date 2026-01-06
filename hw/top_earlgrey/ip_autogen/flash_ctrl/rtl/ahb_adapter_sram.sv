// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB adapter for SRAM-like devices
 *
 * This adapter converts AHB-Lite transactions to a simple SRAM interface.
 * Based on the design of tlul_adapter_sram.sv
 *
 * Key design points:
 * 1. AHB is a pipelined protocol with address and data phases
 * 2. For writes, data arrives one cycle after address
 * 3. hreadyout controls when the bus can proceed
 * 4. This adapter buffers requests when gnt_i is not available
 */
module ahb_adapter_sram
  import flash_ahb_pkg::*;
  import prim_mubi_pkg::mubi4_t;
#(
  // AHB Protocol Constants
  parameter int AHB_DW            = 32,
  parameter int AHB_DBW           = 4,
  parameter int AHB_TRANS_IDLE    = 0,
  parameter int AHB_TRANS_BUSY    = 1,
  parameter int AHB_TRANS_NONSEQ  = 2,
  parameter int AHB_TRANS_SEQ     = 3,
  parameter int AHB_AW            = 32,
  parameter int AHB_RESP_ERROR    = 1,
  parameter int AHB_RESP_OKAY     = 0,
  // SRAM Parameters
  parameter int SramAw            = 12,
  parameter int SramDw            = 32,
  parameter int Outstanding       = 1,
  parameter int SramBusBankAW     = 12,
  parameter bit ByteAccess        = 1,
  parameter bit ErrOnWrite        = 0,
  parameter bit ErrOnRead         = 0,
  parameter bit SecFifoPtr        = 0,
  parameter bit EnableReadback    = 0,
  parameter bit DataXorAddr       = 0,
  // TL-UL compatibility parameters (for interface compatibility with eflash)
  parameter bit CmdIntgCheck      = 0,  // AHB has no integrity check, ignored
  parameter bit EnableRspIntgGen  = 0,  // AHB has no integrity generation, ignored
  parameter bit EnableDataIntgGen = 0,  // AHB has no integrity generation, ignored
  parameter bit EnableDataIntgPt  = 0,  // AHB has no integrity passthrough, ignored
  localparam int WidthMult        = SramDw / AHB_DW,
  localparam int DataOutW         = SramDw
) (
  input   clk_i,
  input   rst_ni,

  // AHB interface
  input   ahb_h2d_t           ahb_i,
  output  ahb_d2h_t           ahb_o,

  // Instruction fetch enable (for eflash compatibility)
  // Note: AHB protocol doesn't distinguish instruction fetch from data access
  // This is kept for interface compatibility with the TL-UL version
  input   mubi4_t             en_ifetch_i,

  // SRAM interface
  output logic                 req_o,
  output logic [1:0]           req_type_o,  // Request type (for compatibility)
  input                        gnt_i,
  output logic                 we_o,
  output logic [SramAw-1:0]    addr_o,
  output logic [DataOutW-1:0]  wdata_o,
  output logic [DataOutW-1:0]  wmask_o,
  // Integrity error output (always 0 for AHB, no integrity check)
  output logic                 intg_error_o,
  input        [DataOutW-1:0]  rdata_i,
  input                        rvalid_i,
  input        [1:0]           rerror_i,
  output logic                 compound_txn_in_progress_o,
  input  mubi4_t               readback_en_i,
  output logic                 readback_error_o,
  input  logic                 wr_collision_i,
  input  logic                 write_pending_i
);

  // ===========================================================================
  // Local Parameters
  // ===========================================================================
  localparam int SramByte = SramDw / 8;
  localparam int DataBitWidth = prim_util_pkg::vbits(SramByte);
  localparam int WoffsetWidth = (SramByte == AHB_DBW) ? 1 :
                                prim_util_pkg::vbits(SramByte) - prim_util_pkg::vbits(AHB_DBW);

  // ===========================================================================
  // Type Definitions (same as tlul_adapter_sram)
  // ===========================================================================
  typedef struct packed {
    logic [AHB_DBW-1:0]      mask;
    logic [WoffsetWidth-1:0] woffset;
  } sram_req_t;

  typedef struct packed {
    logic       is_read;
    logic       error;
    logic [2:0] size;
  } req_t;

  typedef struct packed {
    logic [AHB_DW-1:0] data;
    logic              error;
  } rsp_t;

  localparam int SramReqWidth = $bits(sram_req_t);
  localparam int SramReqFifoWidth = SramReqWidth + (DataXorAddr ? SramBusBankAW : 0);
  localparam int ReqFifoWidth = $bits(req_t);
  localparam int RspFifoWidth = $bits(rsp_t);

  // ===========================================================================
  // Unused signal handling
  // ===========================================================================
  logic unused_signals;
  assign unused_signals = ^{readback_en_i, wr_collision_i, write_pending_i, en_ifetch_i,
                            CmdIntgCheck, EnableRspIntgGen, EnableDataIntgGen, EnableDataIntgPt};
  assign compound_txn_in_progress_o = 1'b0;
  assign readback_error_o = 1'b0;
  
  // AHB has no integrity check mechanism, always output no error
  assign intg_error_o = 1'b0;
  
  // Request type output (for compatibility with tlul_adapter_sram)
  // 2'b00 = Data read, 2'b01 = Data write, 2'b10 = Instruction fetch
  // Since AHB doesn't distinguish, we use write flag only
  assign req_type_o = we_o ? 2'b01 : 2'b00;

  // ===========================================================================
  // Error Detection
  // ===========================================================================
  logic wr_attr_error, wr_vld_error, rd_vld_error, error_det;

  assign wr_attr_error = (ByteAccess == 0) && ahb_i.hwrite && (ahb_i.hsize != 3'h2);

  if (ErrOnWrite == 1) begin : gen_no_writes
    assign wr_vld_error = ahb_i.hwrite;
  end else begin : gen_writes_allowed
    assign wr_vld_error = 1'b0;
  end

  if (ErrOnRead == 1) begin : gen_no_reads
    assign rd_vld_error = ~ahb_i.hwrite;
  end else begin : gen_reads_allowed
    assign rd_vld_error = 1'b0;
  end

  assign error_det = wr_attr_error | wr_vld_error | rd_vld_error;

  // ===========================================================================
  // AHB Address Phase Detection
  // ===========================================================================
  logic ahb_valid;
  assign ahb_valid = ahb_i.hsel && 
                     (ahb_i.htrans == AHB_TRANS_NONSEQ || ahb_i.htrans == AHB_TRANS_SEQ);

  // ===========================================================================
  // Byte Mask Generation
  // ===========================================================================
  logic [AHB_DBW-1:0] byte_mask;
  always_comb begin
    byte_mask = '0;
    case (ahb_i.hsize)
      3'h0: byte_mask = AHB_DBW'(1'b1) << ahb_i.haddr[1:0];
      3'h1: byte_mask = AHB_DBW'(2'b11) << {ahb_i.haddr[1], 1'b0};
      3'h2: byte_mask = {AHB_DBW{1'b1}};
      default: byte_mask = {AHB_DBW{1'b1}};
    endcase
  end

  // ===========================================================================
  // State Machine for handling gnt_i delays
  // ===========================================================================
  typedef enum logic [1:0] {
    ST_IDLE,
    ST_WAIT_GNT,
    ST_WAIT_RSP
  } state_e;

  state_e state_q, state_d;

  // ===========================================================================
  // Address Phase Registers
  // ===========================================================================
  logic                  addr_phase_valid_q;
  logic                  addr_phase_write_q;
  logic [AHB_AW-1:0]     addr_phase_addr_q;
  logic [2:0]            addr_phase_size_q;
  logic [AHB_DBW-1:0]    addr_phase_mask_q;
  logic                  addr_phase_error_q;

  // Pending request registers (for when gnt_i is delayed)
  logic                  pending_req_q;
  logic                  pending_write_q;
  logic [AHB_AW-1:0]     pending_addr_q;
  logic [AHB_DW-1:0]     pending_wdata_q;
  logic [AHB_DBW-1:0]    pending_mask_q;
  logic [2:0]            pending_size_q;
  logic                  pending_error_q;

  // ===========================================================================
  // FIFO Signals
  // ===========================================================================
  logic reqfifo_wvalid, reqfifo_wready;
  logic reqfifo_rvalid, reqfifo_rready;
  req_t reqfifo_wdata, reqfifo_rdata;

  logic sramreqfifo_wvalid, sramreqfifo_wready;
  logic sramreqfifo_rready;
  sram_req_t sram_req_wdata, sram_req_rdata;
  logic [SramBusBankAW-1:0] sram_addr_wdata, sram_addr_rdata;
  logic [SramReqFifoWidth-1:0] sramreqfifo_wdata, sramreqfifo_rdata;

  logic rspfifo_wvalid, rspfifo_wready;
  logic rspfifo_rvalid, rspfifo_rready;
  rsp_t rspfifo_wdata, rspfifo_rdata;

  if (DataXorAddr) begin : gen_combine_with_addr
    assign sramreqfifo_wdata = {sram_addr_wdata, sram_req_wdata};
    assign {sram_addr_rdata, sram_req_rdata} = sramreqfifo_rdata;
  end else begin : gen_combine_without_addr
    assign sramreqfifo_wdata = sram_req_wdata;
    assign sram_addr_rdata = '0;
    assign sram_req_rdata = sramreqfifo_rdata;
  end

  // ===========================================================================
  // Control Signals
  // ===========================================================================
  logic sram_ack;
  logic d_valid, d_error;
  logic [AHB_DW-1:0] d_data;
  logic hreadyout;

  assign sram_ack = req_o & gnt_i;

  // ===========================================================================
  // State Machine Logic
  // ===========================================================================
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= ST_IDLE;
    end else begin
      state_q <= state_d;
    end
  end

  // Address phase capture
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      addr_phase_valid_q <= 1'b0;
      addr_phase_write_q <= 1'b0;
      addr_phase_addr_q  <= '0;
      addr_phase_size_q  <= '0;
      addr_phase_mask_q  <= '0;
      addr_phase_error_q <= 1'b0;
    end else if (hreadyout) begin
      addr_phase_valid_q <= ahb_valid;
      addr_phase_write_q <= ahb_i.hwrite;
      addr_phase_addr_q  <= ahb_i.haddr;
      addr_phase_size_q  <= ahb_i.hsize;
      addr_phase_mask_q  <= byte_mask;
      addr_phase_error_q <= error_det;
    end
  end

  // Pending request capture (when gnt_i is not available)
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      pending_req_q   <= 1'b0;
      pending_write_q <= 1'b0;
      pending_addr_q  <= '0;
      pending_wdata_q <= '0;
      pending_mask_q  <= '0;
      pending_size_q  <= '0;
      pending_error_q <= 1'b0;
    end else begin
      // Capture pending request when entering ST_WAIT_GNT state
      // This happens when we have a valid request but can't get grant
      if (state_q == ST_IDLE && state_d == ST_WAIT_GNT) begin
        // Capture the request when we can't get grant immediately
        pending_req_q   <= 1'b1;
        pending_write_q <= addr_phase_write_q;
        pending_addr_q  <= addr_phase_addr_q;
        pending_wdata_q <= ahb_i.hwdata;
        pending_mask_q  <= addr_phase_mask_q;
        pending_size_q  <= addr_phase_size_q;
        pending_error_q <= addr_phase_error_q;
      end else if (pending_req_q && gnt_i) begin
        // Clear pending when granted
        pending_req_q <= 1'b0;
      end
    end
  end

  // State machine next state logic
  always_comb begin
    state_d = state_q;
    
    unique case (state_q)
      ST_IDLE: begin
        if (addr_phase_valid_q && !addr_phase_error_q) begin
          if (gnt_i) begin
            // Got grant immediately
            if (!addr_phase_write_q) begin
              state_d = ST_WAIT_RSP;  // Wait for read response
            end
            // For writes, stay in IDLE (write completes immediately)
          end else begin
            state_d = ST_WAIT_GNT;  // Wait for grant
          end
        end
      end

      ST_WAIT_GNT: begin
        if (gnt_i) begin
          if (!pending_write_q) begin
            state_d = ST_WAIT_RSP;  // Wait for read response
          end else begin
            state_d = ST_IDLE;  // Write done
          end
        end
      end

      ST_WAIT_RSP: begin
        if (rvalid_i) begin
          state_d = ST_IDLE;
        end
      end

      default: state_d = ST_IDLE;
    endcase
  end

  // ===========================================================================
  // HREADYOUT Generation - KEY LOGIC
  // ===========================================================================
  // Use simpler logic similar to ip_templates version:
  // hreadyout = (gnt_i | missed_err_gnt | ~addr_phase_valid_q) & reqfifo_wready & sramreqfifo_wready
  //
  // This ensures that:
  // 1. When no active request (addr_phase_valid_q=0), hreadyout=1
  // 2. When request gets grant, hreadyout depends on FIFOs
  // 3. When waiting for grant, hreadyout=0 (because gnt_i=0 and addr_phase_valid_q=1)
  
  // Track error grant miss (when error occurs but hreadyout was 0)
  logic missed_err_gnt_d, missed_err_gnt_q;
  assign missed_err_gnt_d = addr_phase_error_q & addr_phase_valid_q & ~hreadyout;
  
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      missed_err_gnt_q <= 1'b0;
    end else begin
      missed_err_gnt_q <= missed_err_gnt_d;
    end
  end
  
  // Simple hreadyout logic
  assign hreadyout = (gnt_i | missed_err_gnt_q | ~addr_phase_valid_q) & 
                     reqfifo_wready & sramreqfifo_wready;

  // ===========================================================================
  // SRAM Interface
  // ===========================================================================
  // Generate SRAM request
  always_comb begin
    req_o = 1'b0;
    we_o  = 1'b0;
    addr_o = '0;

    unique case (state_q)
      ST_IDLE: begin
        if (addr_phase_valid_q && !addr_phase_error_q && reqfifo_wready && sramreqfifo_wready) begin
          req_o  = 1'b1;
          we_o   = addr_phase_write_q;
          addr_o = addr_phase_addr_q[DataBitWidth +: SramAw];
        end
      end

      ST_WAIT_GNT: begin
        // Keep asserting request until granted
        req_o  = 1'b1;
        we_o   = pending_write_q;
        addr_o = pending_addr_q[DataBitWidth +: SramAw];
      end

      default: begin
        req_o = 1'b0;
      end
    endcase
  end

  // Word offset calculation
  logic [WoffsetWidth-1:0] woffset, woffset_pending;
  if (AHB_DW != SramDw) begin : gen_wordwidthadapt
    assign woffset = addr_phase_addr_q[DataBitWidth-1:prim_util_pkg::vbits(AHB_DBW)];
    assign woffset_pending = pending_addr_q[DataBitWidth-1:prim_util_pkg::vbits(AHB_DBW)];
  end else begin : gen_no_wordwidthadapt
    assign woffset = '0;
    assign woffset_pending = '0;
  end

  // Write data and mask generation
  logic [WidthMult-1:0][AHB_DW-1:0] wmask_int;
  logic [WidthMult-1:0][AHB_DW-1:0] wdata_int;

  always_comb begin
    wmask_int = '0;
    wdata_int = '0;

    if (state_q == ST_IDLE && addr_phase_write_q) begin
      for (int i = 0; i < AHB_DBW; i++) begin
        wmask_int[woffset][i*8 +: 8] = {8{addr_phase_mask_q[i]}};
        wdata_int[woffset][i*8 +: 8] = addr_phase_mask_q[i] ? ahb_i.hwdata[i*8 +: 8] : '0;
      end
    end else if (state_q == ST_WAIT_GNT && pending_write_q) begin
      for (int i = 0; i < AHB_DBW; i++) begin
        wmask_int[woffset_pending][i*8 +: 8] = {8{pending_mask_q[i]}};
        wdata_int[woffset_pending][i*8 +: 8] = pending_mask_q[i] ? pending_wdata_q[i*8 +: 8] : '0;
      end
    end
  end

  assign wmask_o = wmask_int;
  assign wdata_o = wdata_int;

  // ===========================================================================
  // Request FIFO
  // ===========================================================================
  // Write to reqfifo when we accept a new transaction
  logic reqfifo_write_en;
  assign reqfifo_write_en = (state_q == ST_IDLE && addr_phase_valid_q && hreadyout) ||
                            (state_q == ST_WAIT_GNT && gnt_i);

  assign reqfifo_wvalid = reqfifo_write_en;
  
  always_comb begin
    if (state_q == ST_WAIT_GNT) begin
      reqfifo_wdata = '{
        is_read: ~pending_write_q,
        error:   pending_error_q,
        size:    pending_size_q
      };
    end else begin
      reqfifo_wdata = '{
        is_read: ~addr_phase_write_q,
        error:   addr_phase_error_q,
        size:    addr_phase_size_q
      };
    end
  end

  prim_fifo_sync #(
    .Width   (ReqFifoWidth),
    .Pass    (1'b0),
    .Depth   (Outstanding),
    .Secure  (SecFifoPtr)
  ) u_reqfifo (
    .clk_i,
    .rst_ni,
    .clr_i   (1'b0),
    .wvalid_i(reqfifo_wvalid),
    .wready_o(reqfifo_wready),
    .wdata_i (reqfifo_wdata),
    .rvalid_o(reqfifo_rvalid),
    .rready_i(reqfifo_rready),
    .rdata_o (reqfifo_rdata),
    .full_o  (),
    .depth_o (),
    .err_o   ()
  );

  // ===========================================================================
  // SRAM Request FIFO (for read response processing)
  // ===========================================================================
  assign sramreqfifo_wvalid = sram_ack & ~we_o;
  
  always_comb begin
    if (state_q == ST_WAIT_GNT) begin
      sram_req_wdata = '{
        mask:    pending_mask_q,
        woffset: woffset_pending
      };
      sram_addr_wdata = pending_addr_q[DataBitWidth +: SramBusBankAW];
    end else begin
      sram_req_wdata = '{
        mask:    addr_phase_mask_q,
        woffset: woffset
      };
      sram_addr_wdata = addr_phase_addr_q[DataBitWidth +: SramBusBankAW];
    end
  end

  assign sramreqfifo_rready = rspfifo_wvalid & rspfifo_wready;

  prim_fifo_sync #(
    .Width   (SramReqFifoWidth),
    .Pass    (1'b0),
    .Depth   (Outstanding),
    .Secure  (SecFifoPtr)
  ) u_sramreqfifo (
    .clk_i,
    .rst_ni,
    .clr_i   (1'b0),
    .wvalid_i(sramreqfifo_wvalid),
    .wready_o(sramreqfifo_wready),
    .wdata_i (sramreqfifo_wdata),
    .rvalid_o(),
    .rready_i(sramreqfifo_rready),
    .rdata_o (sramreqfifo_rdata),
    .full_o  (),
    .depth_o (),
    .err_o   ()
  );

  // ===========================================================================
  // Response FIFO
  // ===========================================================================
  assign rspfifo_wvalid = rvalid_i & reqfifo_rvalid;

  logic [AHB_DW-1:0] rdata_word;
  if (WidthMult == 1) begin : gen_single_word
    assign rdata_word = rdata_i;
  end else begin : gen_multi_word
    assign rdata_word = rdata_i[sram_req_rdata.woffset * AHB_DW +: AHB_DW];
  end

  assign rspfifo_wdata = '{
    data:  rdata_word,
    error: rerror_i[1]
  };

  assign rspfifo_rready = reqfifo_rready & reqfifo_rdata.is_read;

  prim_fifo_sync #(
    .Width   (RspFifoWidth),
    .Pass    (1'b1),
    .Depth   (Outstanding),
    .Secure  (SecFifoPtr)
  ) u_rspfifo (
    .clk_i,
    .rst_ni,
    .clr_i   (1'b0),
    .wvalid_i(rspfifo_wvalid),
    .wready_o(rspfifo_wready),
    .wdata_i (rspfifo_wdata),
    .rvalid_o(rspfifo_rvalid),
    .rready_i(rspfifo_rready),
    .rdata_o (rspfifo_rdata),
    .full_o  (),
    .depth_o (),
    .err_o   ()
  );

  // ===========================================================================
  // Response Generation
  // ===========================================================================
  assign reqfifo_rready = d_valid & hreadyout;

  always_comb begin
    d_valid = 1'b0;
    d_error = 1'b0;
    d_data  = '0;

    if (reqfifo_rvalid) begin
      if (reqfifo_rdata.error) begin
        d_valid = 1'b1;
        d_error = 1'b1;
      end else if (reqfifo_rdata.is_read) begin
        d_valid = rspfifo_rvalid;
        d_error = rspfifo_rdata.error;
        d_data  = rspfifo_rdata.data;
      end else begin
        // Write completed
        d_valid = 1'b1;
        d_error = 1'b0;
      end
    end
  end

  // ===========================================================================
  // AHB Output
  // ===========================================================================
  assign ahb_o.hreadyout = hreadyout;
  assign ahb_o.hresp     = d_error;
  assign ahb_o.hrdata    = d_data;

  // ===========================================================================
  // Assertions
  // ===========================================================================
  `ASSERT(rvalidHighReqFifoEmpty, rvalid_i |-> reqfifo_rvalid)
  `ASSERT(rvalidHighWhenRspFifoFull, rvalid_i |-> rspfifo_wready)
  `ASSERT_INIT(adapterNoReadOrWrite, (ErrOnWrite & ErrOnRead) == 0)
  `ASSERT_INIT(SramDwHasByteGranularity_A, SramDw % 8 == 0)
  `ASSERT_INIT(SramDwIsMultipleOfAhbWidth_A, SramDw % AHB_DW == 0)
  `ASSERT_KNOWN(ReqOutKnown_A,   req_o)
  `ASSERT_KNOWN(WeOutKnown_A,    we_o)
  `ASSERT_KNOWN(AddrOutKnown_A,  addr_o)
  `ASSERT_KNOWN(WdataOutKnown_A, wdata_o)
  `ASSERT_KNOWN(WmaskOutKnown_A, wmask_o)
  `ASSERT_KNOWN(AhbOutHreadyoutKnown_A, ahb_o.hreadyout)
  `ASSERT_KNOWN(AhbOutHrespKnown_A, ahb_o.hresp)

endmodule