// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB adapter for SRAM-like devices
 *
 * - Intentionally omitted BaseAddr in case of multiple memory maps are used in a SoC,
 *   it means that aliasing can happen if target device size in AHB crossbar is bigger
 *   than SRAM size
 */
module ahb_adapter_sram
  import flash_ahb_pkg::*;
  import prim_mubi_pkg::mubi4_t;
#(
  parameter int SramAw            = 12,
  parameter int SramDw            = 32, // Must be multiple of the AHB width
  parameter int Outstanding       = 1,  // Only one request is accepted
  parameter int SramBusBankAW     = 12, // SRAM bus address width of the SRAM bank. Only used
                                        // when DataXorAddr=1.
  parameter bit ByteAccess        = 1,  // 1: Enables sub-word write transactions.
  parameter bit ErrOnWrite        = 0,  // 1: Writes not allowed, automatically error
  parameter bit ErrOnRead         = 0,  // 1: Reads not allowed, automatically error
  parameter bit CmdIntgCheck      = 0,  // 1: Enable command integrity check (unused for AHB)
  parameter bit EnableRspIntgGen  = 0,  // 1: Generate response integrity (unused for AHB)
  parameter bit EnableDataIntgGen = 0,  // 1: Generate response data integrity (unused for AHB)
  parameter bit EnableDataIntgPt  = 0,  // 1: Passthrough command/response data integrity (unused for AHB)
  parameter bit SecFifoPtr        = 0,  // 1: Duplicated fifo pointers
  parameter bit EnableReadback    = 0,  // 1: Readback and check written/read data.
  parameter bit DataXorAddr       = 0,  // 1: XOR data and address for address protection
  localparam int WidthMult        = SramDw / AHB_DW,
  localparam int DataOutW         = SramDw
) (
  input   clk_i,
  input   rst_ni,

  // AHB interface
  input   ahb_h2d_t           ahb_i,
  output  ahb_d2h_t           ahb_o,

  // control interface
  input   mubi4_t en_ifetch_i,

  // SRAM interface
  output logic                 req_o,
  output mubi4_t               req_type_o,
  input                        gnt_i,
  output logic                 we_o,
  output logic [SramAw-1:0]    addr_o,
  output logic [DataOutW-1:0]  wdata_o,
  output logic [DataOutW-1:0]  wmask_o,
  output logic                 intg_error_o,
  output logic [AHB_RSVD_WIDTH-1:0] user_rsvd_o,
  input        [DataOutW-1:0]  rdata_i,
  input                        rvalid_i,
  input        [1:0]           rerror_i, // 2 bit error [1]: Uncorrectable, [0]: Correctable
  output logic                 compound_txn_in_progress_o,
  input  mubi4_t               readback_en_i,
  output logic                 readback_error_o,
  input  logic                 wr_collision_i,
  input  logic                 write_pending_i
);

  localparam int SramByte = SramDw/8;
  localparam int DataBitWidth = prim_util_pkg::vbits(SramByte);
  localparam int WoffsetWidth = (SramByte == AHB_DBW) ? 1 :
                                DataBitWidth - prim_util_pkg::vbits(AHB_DBW);

  logic error_det; // Internal protocol error checker
  logic error_internal; // Internal protocol error checker
  logic wr_attr_error;
  logic wr_vld_error;
  logic rd_vld_error;
  logic rsp_fifo_error;
  logic sramreqfifo_error;
  logic reqfifo_error;
  logic readback_error;
  logic sram_byte_readback_error;

  // Unused signals for AHB (integrity not used)
  logic unused_en_ifetch;
  assign unused_en_ifetch = ^en_ifetch_i;
  assign intg_error_o = 1'b0;
  assign req_type_o = prim_mubi_pkg::MuBi4False;
  assign user_rsvd_o = '0;

  // readback check
  logic readback_error_q;
  if (EnableReadback) begin : gen_cmd_readback_check
    assign readback_error = sram_byte_readback_error;
    // permanently latch readback error until reset
    always_ff @(posedge clk_i or negedge rst_ni) begin
      if (!rst_ni) begin
        readback_error_q <= '0;
      end else if (readback_error) begin
        readback_error_q <= 1'b1;
      end
    end
  end else begin : gen_no_readback_check
    logic unused_sram_byte_readback_error;
    assign unused_sram_byte_readback_error = sram_byte_readback_error;
    assign readback_error = '0;
    assign readback_error_q = '0;
  end

  // readback error output is permanent and should be used for alert generation
  // or other downstream effects
  assign readback_error_o = readback_error | readback_error_q;

  // Bypass - connect signals directly
  assign error_internal = error_det;
  assign sram_byte_readback_error = 1'b0;
  assign compound_txn_in_progress_o = 1'b0;

  // Mark unused inputs
  logic unused_sram_byte_inputs;
  assign unused_sram_byte_inputs = ^{readback_en_i, wr_collision_i, write_pending_i};

  // Determine if this is a valid AHB transaction
  logic ahb_valid;
  assign ahb_valid = ahb_i.hsel && (ahb_i.htrans == AHB_TRANS_NONSEQ || ahb_i.htrans == AHB_TRANS_SEQ);

  // wr_attr_error is true if this is a write with an unsupported request size or mask.
  // This is only possible if ByteAccess is not allowed.
  assign wr_attr_error = (ByteAccess == 0) && ahb_i.hwrite && (ahb_i.hsize != 3'h2);

  if (ErrOnWrite == 1) begin : gen_no_writes
    assign wr_vld_error = ahb_i.hwrite;
  end else begin : gen_writes_allowed
    assign wr_vld_error = 1'b0;
  end

  if (ErrOnRead == 1) begin: gen_no_reads
    assign rd_vld_error = ~ahb_i.hwrite;
  end else begin : gen_reads_allowed
    assign rd_vld_error = 1'b0;
  end

  // error return is transactional
  assign error_det = wr_attr_error | wr_vld_error | rd_vld_error;

  typedef struct packed {
    logic [AHB_DBW-1:0]      mask ; // Byte mask within the AHB word
    logic [WoffsetWidth-1:0] woffset ; // Offset of the AHB word within the SRAM word
  } sram_req_t ;

  typedef struct packed {
    logic [SramBusBankAW-1:0] addr; // Address of the request going to the memory.
  } sram_req_addr_t ;

  typedef struct packed {
    logic                    is_read ;
    logic                    error ;
    logic [2:0]              size ;
  } req_t ;

  typedef struct packed {
    logic [AHB_DW-1:0] data ;
    logic              error ;
  } rsp_t ;

  localparam int SramReqWidth = $bits(sram_req_t);
  localparam int SramReqFifoWidth = SramReqWidth + (DataXorAddr ? SramBusBankAW : 0);
  localparam int ReqFifoWidth = $bits(req_t) ;
  localparam int RspFifoWidth = $bits(rsp_t) ;

  // FIFO signal in case OutStand is greater than 1
  logic reqfifo_wvalid, reqfifo_wready;
  logic reqfifo_rvalid, reqfifo_rready;
  req_t reqfifo_wdata,  reqfifo_rdata;

  logic sramreqfifo_wvalid, sramreqfifo_wready;
  logic sramreqfifo_rready;

  sram_req_t                   sram_req_wdata, sram_req_rdata;
  logic [SramBusBankAW-1:0]    sram_addr_wdata, sram_addr_rdata;
  logic [SramReqFifoWidth-1:0] sramreqfifo_wdata, sramreqfifo_rdata;

  if (DataXorAddr) begin : gen_combine_with_addr
    assign sramreqfifo_wdata = {sram_addr_wdata, sram_req_wdata};
    assign {sram_addr_rdata, sram_req_rdata} = sramreqfifo_rdata;
  end else begin : gen_combine_without_addr
    assign sramreqfifo_wdata = sram_req_wdata;
    assign sram_addr_rdata = '0;
    assign sram_req_rdata = sramreqfifo_rdata;
  end

  logic rspfifo_wvalid, rspfifo_wready;
  logic rspfifo_rvalid, rspfifo_rready;
  rsp_t rspfifo_wdata,  rspfifo_rdata;

  // AHB address phase register (AHB has pipelined address/data phases)
  logic                  addr_phase_valid_q;
  logic                  addr_phase_write_q;
  logic [AHB_AW-1:0]     addr_phase_addr_q;
  logic [2:0]            addr_phase_size_q;
  logic [AHB_DBW-1:0]    addr_phase_mask_q;
  logic                  addr_phase_error_q;

  // Generate byte mask from hsize
  logic [AHB_DBW-1:0] byte_mask;
  always_comb begin
    byte_mask = '0;
    case (ahb_i.hsize)
      3'h0: byte_mask = AHB_DBW'(1'b1) << ahb_i.haddr[1:0];           // Byte
      3'h1: byte_mask = AHB_DBW'(2'b11) << {ahb_i.haddr[1], 1'b0};    // Halfword
      3'h2: byte_mask = {AHB_DBW{1'b1}};                               // Word
      default: byte_mask = {AHB_DBW{1'b1}};
    endcase
  end

  // Capture address phase information
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      addr_phase_valid_q <= 1'b0;
      addr_phase_write_q <= 1'b0;
      addr_phase_addr_q  <= '0;
      addr_phase_size_q  <= '0;
      addr_phase_mask_q  <= '0;
      addr_phase_error_q <= 1'b0;
    end else if (ahb_o.hreadyout) begin
      addr_phase_valid_q <= ahb_valid;
      addr_phase_write_q <= ahb_i.hwrite;
      addr_phase_addr_q  <= ahb_i.haddr;
      addr_phase_size_q  <= ahb_i.hsize;
      addr_phase_mask_q  <= byte_mask;
      addr_phase_error_q <= error_det;
    end
  end

  logic a_ack, d_ack, sram_ack;
  assign a_ack    = addr_phase_valid_q & ahb_o.hreadyout;
  assign d_ack    = ahb_o.hreadyout & reqfifo_rvalid;
  assign sram_ack = req_o & gnt_i;

  // Valid handling
  logic d_valid, d_error;
  always_comb begin
    d_valid = 1'b0;

    if (reqfifo_rvalid) begin
      if (reqfifo_rdata.error) begin
        // Return error response. Assume no request went out to SRAM
        d_valid = 1'b1;
      end else if (reqfifo_rdata.is_read) begin
        d_valid = rspfifo_rvalid;
      end else begin
        // Write without error
        d_valid = 1'b1;
      end
    end else begin
      d_valid = 1'b0;
    end
  end

  always_comb begin
    d_error = 1'b0;

    if (reqfifo_rvalid) begin
      if (reqfifo_rdata.is_read) begin
        d_error = rspfifo_rdata.error | reqfifo_rdata.error;
      end else begin
        d_error = reqfifo_rdata.error;
      end
    end else begin
      d_error = 1'b0;
    end
  end

  logic vld_rd_rsp;
  assign vld_rd_rsp = d_valid & rspfifo_rvalid & reqfifo_rdata.is_read;

  logic [AHB_DW-1:0] d_data;
  assign d_data = (vld_rd_rsp & ~d_error) ? rspfifo_rdata.data : '0;

  // When an error is seen on an incoming transaction it gets an immediate response without
  // performing an SRAM request.
  logic missed_err_gnt_d, missed_err_gnt_q;

  // Track whether we've seen an incoming transaction with an error that didn't get a ready
  assign missed_err_gnt_d = error_internal & addr_phase_valid_q & ~ahb_o.hreadyout;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      missed_err_gnt_q <= 1'b0;
    end else begin
      missed_err_gnt_q <= missed_err_gnt_d;
    end
  end

  // AHB output
  assign ahb_o = '{
      hrdata    : d_data,
      hreadyout : (gnt_i | missed_err_gnt_q | ~addr_phase_valid_q) & reqfifo_wready & sramreqfifo_wready,
      hresp     : (d_valid && d_error) ? AHB_RESP_ERROR : AHB_RESP_OKAY
  };

  // Output to SRAM:
  //    Generate request only when no internal error occurs.
  assign req_o  = addr_phase_valid_q & reqfifo_wready & ~addr_phase_error_q;
  assign we_o   = addr_phase_valid_q & addr_phase_write_q;
  assign addr_o = (addr_phase_valid_q) ? addr_phase_addr_q[DataBitWidth+:SramAw] : '0;

  // Support SRAMs wider than the AHB word width by mapping the parts of the
  // AHB address which are more fine-granular than the SRAM width to the
  // SRAM write mask.
  logic [WoffsetWidth-1:0] woffset;
  if (AHB_DW != SramDw) begin : gen_wordwidthadapt
    assign woffset = addr_phase_addr_q[DataBitWidth-1:prim_util_pkg::vbits(AHB_DBW)];
  end else begin : gen_no_wordwidthadapt
    assign woffset = '0;
  end

  localparam int DataWidth = AHB_DW;

  // Final combined wmask / wdata
  logic [WidthMult-1:0][DataWidth-1:0] wmask_combined;
  logic [WidthMult-1:0][DataWidth-1:0] wdata_combined;

  // Original AHB portion
  logic [WidthMult-1:0][AHB_DW-1:0] wmask_int;
  logic [WidthMult-1:0][AHB_DW-1:0] wdata_int;

  always_comb begin
    wmask_int = '0;
    wdata_int = '0;

    if (addr_phase_valid_q) begin
      for (int i = 0 ; i < AHB_DW/8 ; i++) begin
        wmask_int[woffset][8*i +: 8] = {8{addr_phase_mask_q[i]}};
        wdata_int[woffset][8*i +: 8] = (addr_phase_mask_q[i] && we_o) ? ahb_i.hwdata[8*i+:8] : '0;
      end
    end
  end

  for (genvar i = 0; i < WidthMult; i++) begin : gen_write_output
    assign wmask_combined[i] = wmask_int[i];
    assign wdata_combined[i] = wdata_int[i];
  end

  assign wmask_o = wmask_combined;
  assign wdata_o = wdata_combined;

  assign reqfifo_wvalid = a_ack ; // Push to FIFO only when granted
  assign reqfifo_wdata  = '{
    is_read: ~addr_phase_write_q,
    error:   addr_phase_error_q,
    size:    addr_phase_size_q
  }; // Store the request only. Doesn't have to store data
  assign reqfifo_rready = d_ack ;

  // push together with ReqFIFO, pop upon returning read
  assign sram_req_wdata = '{
    mask    : addr_phase_mask_q,
    woffset : woffset
  };
  assign sramreqfifo_wvalid = sram_ack & ~we_o;
  assign sramreqfifo_rready = rspfifo_wvalid;

  assign rspfifo_wvalid = rvalid_i & reqfifo_rvalid;

  assign sram_addr_wdata = addr_phase_addr_q[DataBitWidth+:SramBusBankAW];

  // Make sure only requested bytes are forwarded
  logic [WidthMult-1:0][DataWidth-1:0] rdata_reshaped;
  logic [DataWidth-1:0] rdata_tlword;

  // This just changes the array format so that the correct word can be selected by indexing.
  assign rdata_reshaped = rdata_i;

  logic [DataWidth-1:0] rmask;
  always_comb begin
    rmask = '0;
    for (int i = 0 ; i < AHB_DW/8 ; i++) begin
      rmask[8*i +: 8] = {8{sram_req_rdata.mask[i]}};
    end
  end
  // Select correct word and mask it.
  assign rdata_tlword = rdata_reshaped[sram_req_rdata.woffset] & rmask;

  assign rspfifo_wdata  = '{
    data  : rdata_tlword[AHB_DW-1:0],
    error : rerror_i[1] // Only care for Uncorrectable error
  };
  assign rspfifo_rready = reqfifo_rdata.is_read & ~reqfifo_rdata.error & reqfifo_rready;

  // This module only cares about uncorrectable errors.
  logic unused_rerror;
  assign unused_rerror = rerror_i[0];

  // FIFO instance: REQ, RSP

  prim_fifo_sync #(
    .Width       (ReqFifoWidth),
    .Pass        (1'b0),
    .Depth       (Outstanding),
    .NeverClears (1'b1),
    .Secure      (SecFifoPtr)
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
    .depth_o ()
    if (tl_i.a_valid) begin
      wmask_intg[woffset] = {DataIntgWidth{1'b1}};
      wdata_intg[woffset] = tl_i.a_user.data_intg;
    end
  end

  for (genvar i = 0; i < WidthMult; i++) begin : gen_write_output
    if (EnableDataIntgPt) begin : gen_combined_output
      assign wmask_combined[i] = {wmask_intg[i], wmask_int[i]};
      assign wdata_combined[i] = {wdata_intg[i], wdata_int[i]};
    end else begin : gen_ft_output
      logic unused_w;
      assign wmask_combined[i] = wmask_int[i];
      assign wdata_combined[i] = wdata_int[i];
      assign unused_w = |wmask_intg & |wdata_intg;
    end
  end

  assign wmask_o = wmask_combined;
  assign wdata_o = wdata_combined;

  assign reqfifo_wvalid = a_ack ; // Push to FIFO only when granted
  assign reqfifo_wdata  = '{
    is_read: tl_i.a_opcode == Get,
    error:  error_internal,
    instr_type: tl_i.a_user.instr_type,
    size:   tl_i.a_size,
    source: tl_i.a_source
  }; // Store the request only. Doesn't have to store data
  assign reqfifo_rready = d_ack ;

  // push together with ReqFIFO, pop upon returning read
  assign sram_req_wdata = '{
    mask    : tl_i.a_mask,
    woffset : woffset
  };
  assign sramreqfifo_wvalid = sram_ack & ~we_o;
  assign sramreqfifo_rready = rspfifo_wvalid;

  assign rspfifo_wvalid = rvalid_i & reqfifo_rvalid;

  assign sram_addr_wdata = tl_i.a_address[DataBitWidth+:SramBusBankAW];

  // Make sure only requested bytes are forwarded
  logic [WidthMult-1:0][DataWidth-1:0] rdata_reshaped;
  logic [DataWidth-1:0] rdata_tlword;

  // This just changes the array format so that the correct word can be selected by indexing.
  assign rdata_reshaped = rdata_i;

  if (EnableDataIntgPt) begin : gen_no_rmask
    always_comb begin
      // If the read mask is set to zero, all read data is zeroed out by the mask.
      // We have to set the ECC bits accordingly since we are using an inverted Hsiao code.
      rdata_tlword = prim_secded_pkg::SecdedInv3932ZeroWord;
      // Otherwise, if at least one mask bit is nonzero, we are passing through the integrity.
      // In that case we need to feed back the entire word since otherwise the integrity
      // will not calculate correctly.
      if (|sram_req_rdata.mask) begin
        // Select correct word.
        if (DataXorAddr) begin : gen_data_xor_addr
          // When DataXorAddr is enabled, on a read, the address is XORed with the data fetched from
          // the memory in the underlying memory controller (e.g., flash controller). At this point,
          // the address is again removed. If the address in the read transaction has been modified,
          // e.g., due to a fault, rdata now contains faulty data, which is detected by the
          // integrity mechanism.
          rdata_tlword = {
              rdata_reshaped[sram_req_rdata.woffset][DataWidth-1:top_pkg::TL_DW],
              rdata_reshaped[sram_req_rdata.woffset][top_pkg::TL_DW-1:0] ^
                  {{(top_pkg::TL_DW-SramBusBankAW){1'b0}}, sram_addr_rdata}
          };
        end else begin: gen_no_data_xor_addr
          rdata_tlword = rdata_reshaped[sram_req_rdata.woffset];
        end
      end
    end
  end else begin : gen_rmask
    logic [DataWidth-1:0] rmask;
    always_comb begin
      rmask = '0;
      for (int i = 0 ; i < top_pkg::TL_DW/8 ; i++) begin
        rmask[8*i +: 8] = {8{sram_req_rdata.mask[i]}};
      end
    end
    // Select correct word and mask it.
    assign rdata_tlword = rdata_reshaped[sram_req_rdata.woffset] & rmask;
  end

  assign rspfifo_wdata  = '{
    data      : rdata_tlword[top_pkg::TL_DW-1:0],
    data_intg : EnableDataIntgPt ? rdata_tlword[DataWidth-1 -: DataIntgWidth] : '0,
    error     : rerror_i[1] // Only care for Uncorrectable error
  };
  assign rspfifo_rready = reqfifo_rdata.is_read & ~reqfifo_rdata.error & reqfifo_rready;

  // This module only cares about uncorrectable errors.
  logic unused_rerror;
  assign unused_rerror = rerror_i[0];

  // FIFO instance: REQ, RSP

  // ReqFIFO is to store the Access type to match to the Response data.
  //    For instance, SRAM accepts the write request but doesn't return the
  //    acknowledge. In this case, it may be hard to determine when the D
  //    response for the write data should send out if reads/writes are
  //    interleaved. So, to make it in-order (even TL-UL allows out-of-order
  //    responses), storing the request is necessary. And if the read entry
  //    is write op, it is safe to return the response right away. If it is
  //    read request, then D response is waiting until read data arrives.
  prim_fifo_sync #(
    .Width       (ReqFifoWidth),
    .Pass        (1'b0),
    .Depth       (Outstanding),
    .NeverClears (1'b1),
    .Secure      (SecFifoPtr)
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
    .err_o   (reqfifo_error)
  );

  // sramreqfifo:
  //    While the ReqFIFO holds the request until it is sent back via TL-UL, the
  //    sramreqfifo only needs to hold the mask and word offset until the read
  //    data returns from memory.
  prim_fifo_sync #(
    .Width             (SramReqFifoWidth),
    .Pass              (1'b0),
    .Depth             (Outstanding),
    .NeverClears       (1'b1),
    .Secure            (SecFifoPtr),
    .OutputZeroIfEmpty (1)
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
    .err_o   (sramreqfifo_error)
  );

  if (!DataXorAddr) begin : gen_no_data_xor_addr_fifo
    // If u_sramreqfifo doesn't contain any address data, nothing will be reading sram_addr_wdata or
    // sram_addr_rdata. Tie them off with an unused signal.
    logic unused_sram_addresses;
    assign unused_sram_addresses = ^{sram_addr_wdata, sram_addr_rdata};
  end

  // Rationale having #Outstanding depth in response FIFO.
  //    In normal case, if the host or the crossbar accepts the response data,
  //    response FIFO isn't needed. But if in any case it has a chance to be
  //    back pressured, the response FIFO should store the returned data not to
  //    lose the data from the SRAM interface. Remember, SRAM interface doesn't
  //    have back-pressure signal such as read_ready.
  prim_fifo_sync #(
    .Width       (RspFifoWidth),
    .Pass        (1'b1),
    .Depth       (Outstanding),
    .NeverClears (1'b1),
    .Secure      (SecFifoPtr)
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
    .err_o   (rsp_fifo_error)
  );

  // below assertion fails when SRAM rvalid is asserted even though ReqFifo is empty
  `ASSERT(rvalidHighReqFifoEmpty, rvalid_i |-> reqfifo_rvalid)

  // below assertion fails when outstanding value is too small (SRAM rvalid is asserted
  // even though the RspFifo is full)
  `ASSERT(rvalidHighWhenRspFifoFull, rvalid_i |-> rspfifo_wready)

  // If both ErrOnWrite and ErrOnRead are set, this block is useless
  `ASSERT_INIT(adapterNoReadOrWrite, (ErrOnWrite & ErrOnRead) == 0)

  `ASSERT_INIT(SramDwHasByteGranularity_A, SramDw % 8 == 0)
  `ASSERT_INIT(SramDwIsMultipleOfTlulWidth_A, SramDw % top_pkg::TL_DW == 0)

  // These parameter options cannot both be true at the same time
  `ASSERT_INIT(DataIntgOptions_A, ~(EnableDataIntgGen & EnableDataIntgPt))

  // Make sure that outputs are defined (a special case for tl_o is explained separately below)
  `ASSERT_KNOWN(ReqOutKnown_A,   req_o  )
  `ASSERT_KNOWN(WeOutKnown_A,    we_o   )
  `ASSERT_KNOWN(AddrOutKnown_A,  addr_o )
  `ASSERT_KNOWN(WdataOutKnown_A, wdata_o)
  `ASSERT_KNOWN(WmaskOutKnown_A, wmask_o)

  // We'd like to claim that the payload of the TL output is known, but this isn't necessarily true!
  // This block is just an adapter that converts from an SRAM interface to a TL interface. To make
  // the assertion true, we need to weaken it to say that that tl_o is only X if the SRAM supplied
  // that X.
  //
  // This is a bit tricky to track because SRAM responses get stored in u_rspfifo. Assuming that the
  // FIFO doesn't manufacture X's (an assertion in prim_fifo_sync), the only stage of the path
  // needed in this file is the following:
  `ASSERT_KNOWN(TlOutValidKnown_A, tl_o.d_valid)
  `ASSERT(TlOutKnownIfFifoKnown_A, !$isunknown(rspfifo_rdata) -> !$isunknown(tl_o))

  // The definition of d_valid leads to the assertion below.
  `ASSERT(DValidNeedsReqFifoRValid_A, d_valid -> reqfifo_rvalid)
endmodule
