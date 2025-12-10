// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

`include "prim_assert.sv"

/**
 * AHB adapter for SRAM-like devices
 *
 * - Converted from TL-UL to AHB protocol
 * - Supports AHB burst transfers
 * - At most one of EnableDataIntgGen / EnableDataIntgPt can be enabled
 */
module ahb_adapter_sram
  import prim_mubi_pkg::mubi4_t;
  import flash_ahb_pkg::*;
#(
  parameter int SramAw            = 12,
  parameter int SramDw            = 32, // Must be multiple of the AHB width
  parameter int Outstanding       = 1,  // Only one request is accepted
  parameter int SramBusBankAW     = 12, // SRAM bus address width of the SRAM bank
  parameter bit ByteAccess        = 1,  // 1: Enables sub-word write transactions
  parameter bit ErrOnWrite        = 0,  // 1: Writes not allowed, automatically error
  parameter bit ErrOnRead         = 0,  // 1: Reads not allowed, automatically error
  parameter bit EnableRspIntgGen  = 0,  // 1: Generate response integrity
  parameter bit EnableDataIntgGen = 0,  // 1: Generate response data integrity
  parameter bit EnableDataIntgPt  = 0,  // 1: Passthrough command/response data integrity
  parameter bit SecFifoPtr        = 0,  // 1: Duplicated fifo pointers
  parameter bit EnableReadback    = 0,  // 1: Readback and check written/read data
  parameter bit DataXorAddr       = 0,  // 1: XOR data and address for address protection
  localparam int AhbDw            = 32,  // AHB data width
  localparam int WidthMult        = SramDw / AhbDw,
  localparam int IntgWidth        = 7 * WidthMult,  // Integrity width per word
  localparam int DataOutW         = EnableDataIntgPt ? SramDw + IntgWidth : SramDw
) (
  input   clk_i,
  input   rst_ni,

  // AHB Slave interface - using struct from flash_ahb_pkg
  input  ahb_h2d_t ahb_i,
  output ahb_d2h_t ahb_o,

  // control interface
  input   mubi4_t en_ifetch_i,

  // SRAM interface
  output logic                req_o,
  output mubi4_t              req_type_o,
  input                       gnt_i,
  output logic                we_o,
  output logic [SramAw-1:0]   addr_o,
  output logic [DataOutW-1:0] wdata_o,
  output logic [DataOutW-1:0] wmask_o,
  output logic                intg_error_o,
  input        [DataOutW-1:0] rdata_i,
  input                       rvalid_i,
  input        [1:0]          rerror_i,
  output logic                compound_txn_in_progress_o,
  input  mubi4_t              readback_en_i,
  output logic                readback_error_o,
  input  logic                wr_collision_i,
  input  logic                write_pending_i
);

  // AHB transfer type encoding
  localparam logic [1:0] AHB_TRANS_IDLE   = 2'b00;
  localparam logic [1:0] AHB_TRANS_BUSY   = 2'b01;
  localparam logic [1:0] AHB_TRANS_NONSEQ = 2'b10;
  localparam logic [1:0] AHB_TRANS_SEQ    = 2'b11;

  // AHB response encoding
  localparam logic AHB_RESP_OKAY  = 1'b0;
  localparam logic AHB_RESP_ERROR = 1'b1;

  localparam int SramByte = SramDw/8;
  localparam int DataBitWidth = $clog2(SramByte);
  localparam int WoffsetWidth = (SramByte == AhbDw/8) ? 1 :
                                DataBitWidth - $clog2(AhbDw/8);

  // Extract AHB signals from input struct
  logic                  ahb_hsel;
  logic [SramAw+1:0]     ahb_haddr;
  logic                  ahb_hwrite;
  logic [2:0]            ahb_hsize;
  logic [2:0]            ahb_hburst;
  logic [3:0]            ahb_hprot;
  logic [1:0]            ahb_htrans;
  logic                  ahb_hmastlock;
  logic [AhbDw-1:0]      ahb_hwdata;
  logic                  ahb_hready;

  assign ahb_hsel      = ahb_i.hsel;
  assign ahb_haddr     = ahb_i.haddr[SramAw+1:0];
  assign ahb_hwrite    = ahb_i.hwrite;
  assign ahb_hsize     = ahb_i.hsize;
  assign ahb_hburst    = ahb_i.hburst;
  assign ahb_hprot     = ahb_i.hprot;
  assign ahb_htrans    = ahb_i.htrans;
  assign ahb_hmastlock = ahb_i.hmastlock;
  assign ahb_hwdata    = ahb_i.hwdata;
  assign ahb_hready    = ahb_i.hready;

  // Internal signals
  logic error_det;
  logic error_internal;
  logic wr_attr_error;
  logic instr_error;
  logic wr_vld_error;
  logic rd_vld_error;
  logic rsp_fifo_error;
  logic sramreqfifo_error;
  logic reqfifo_error;
  logic intg_error;
  logic readback_error;
  logic sram_byte_readback_error;

  // AHB control signals
  logic ahb_trans_valid;
  logic ahb_addr_phase;
  logic ahb_data_phase;
  logic ahb_write_req;
  logic ahb_read_req;
  
  // Registered AHB signals for data phase
  logic                  hwrite_q;
  logic [2:0]            hsize_q;
  logic [SramAw+1:0]     haddr_q;
  logic                  hsel_q;
  logic [1:0]            htrans_q;
  logic [3:0]            hprot_q;
  
  // AHB transaction detection
  assign ahb_trans_valid = ahb_hsel && ahb_hready && 
                           (ahb_htrans == AHB_TRANS_NONSEQ || ahb_htrans == AHB_TRANS_SEQ);
  assign ahb_addr_phase = ahb_trans_valid;
  
  // Register address phase signals for data phase
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      hwrite_q <= 1'b0;
      hsize_q  <= 3'b0;
      haddr_q  <= '0;
      hsel_q   <= 1'b0;
      htrans_q <= AHB_TRANS_IDLE;
      hprot_q  <= 4'b0;
    end else if (ahb_hready) begin
      hwrite_q <= ahb_hwrite;
      hsize_q  <= ahb_hsize;
      haddr_q  <= ahb_haddr;
      hsel_q   <= ahb_hsel;
      htrans_q <= ahb_htrans;
      hprot_q  <= ahb_hprot;
    end
  end

  assign ahb_data_phase = hsel_q && (htrans_q == AHB_TRANS_NONSEQ || htrans_q == AHB_TRANS_SEQ);
  assign ahb_write_req = ahb_data_phase && hwrite_q;
  assign ahb_read_req = ahb_addr_phase && !ahb_hwrite;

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

  // Integrity error handling
  logic intg_error_q;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      intg_error_q <= '0;
    end else if (intg_error || rsp_fifo_error || sramreqfifo_error || reqfifo_error) begin
      intg_error_q <= 1'b1;
    end
  end

  assign intg_error_o = intg_error | rsp_fifo_error | sramreqfifo_error |
      reqfifo_error | intg_error_q;

  // Error checking
  assign wr_attr_error = 1'b0; // AHB supports all transfer sizes
  
  // Instruction fetch check using HPROT
  assign instr_error = (hprot_q[0] && !en_ifetch_i); // HPROT[0] indicates instruction fetch
  
  if (ErrOnWrite == 1) begin : gen_no_writes
    assign wr_vld_error = ahb_write_req;
  end else begin : gen_writes_allowed
    assign wr_vld_error = 1'b0;
  end

  if (ErrOnRead == 1) begin: gen_no_reads
    assign rd_vld_error = ahb_read_req;
  end else begin : gen_reads_allowed
    assign rd_vld_error = 1'b0;
  end

  assign error_det = wr_attr_error | wr_vld_error | rd_vld_error | instr_error | intg_error;
  assign error_internal = error_det;

  // from sram_byte to adapter logic
  tl_h2d_t tl_i_int;
  // from adapter logic to sram_byte
  tl_d2h_t tl_o_int;
  // from sram_byte to rsp_gen
  tl_d2h_t tl_out;

  // not all parts of tl_i_int are used
  logic unused_tl_i_int;
  assign unused_tl_i_int = ^tl_i_int;

  tlul_rsp_intg_gen #(
    .EnableRspIntgGen(EnableRspIntgGen),
    .EnableDataIntgGen(EnableDataIntgGen)
  ) u_rsp_gen (
    .tl_i(tl_out),
    .tl_o
  );

  // byte handling for integrity
  tlul_sram_byte #(
    .EnableIntg(ByteAccess & EnableDataIntgPt & !ErrOnWrite),
    .Outstanding(Outstanding),
    .EnableReadback(EnableReadback)
  ) u_sram_byte (
    .clk_i,
    .rst_ni,
    .tl_i,
    .tl_o(tl_out),
    .tl_sram_o(tl_i_int),
    .tl_sram_i(tl_o_int),
    .error_i(error_det),
    .error_o(error_internal),
    .alert_o(sram_byte_readback_error),
    .compound_txn_in_progress_o,
    .readback_en_i,
    .wr_collision_i,
    .write_pending_i
  );

  // Type definitions remain the same
  typedef struct packed {
    logic [AhbDw/8-1:0]      mask;
    logic [WoffsetWidth-1:0] woffset;
  } sram_req_t;

  typedef struct packed {
    logic [SramBusBankAW-1:0] addr;
  } sram_req_addr_t;

  typedef enum logic [1:0] {
    OpWrite,
    OpRead,
    OpUnknown
  } req_op_e;

  typedef struct packed {
    req_op_e               op;
    logic                  error;
    mubi4_t               instr_type;
    logic [2:0]           size;
    logic [7:0]           source;
  } req_t;

  typedef struct packed {
    logic [AhbDw-1:0]     data;
    logic [IntgWidth-1:0] data_intg;
    logic                 error;
  } rsp_t;

  localparam int SramReqFifoWidth = $bits(sram_req_t);
  localparam int ReqFifoWidth = $bits(req_t);
  localparam int RspFifoWidth = $bits(rsp_t);

  // FIFO signals remain similar
  logic reqfifo_wvalid, reqfifo_wready;
  logic reqfifo_rvalid, reqfifo_rready;
  req_t reqfifo_wdata, reqfifo_rdata;

  logic sramreqfifo_wvalid, sramreqfifo_wready;
  logic sramreqfifo_rready;
  sram_req_t sramreqfifo_wdata, sramreqfifo_rdata;

  logic sramreqaddrfifo_wready;
  logic [SramBusBankAW-1:0] sramreqaddrfifo_wdata, sramreqaddrfifo_rdata;

  logic rspfifo_wvalid, rspfifo_wready;
  logic rspfifo_rvalid, rspfifo_rready;
  rsp_t rspfifo_wdata, rspfifo_rdata;

  // AHB ready and response generation
  logic ahb_ready_next;
  logic ahb_resp_next;
  logic [AhbDw-1:0] ahb_rdata_next;
  
  // Generate AHB ready signal
  always_comb begin
    if (ahb_addr_phase && !ahb_hwrite) begin
      // Read transaction - ready depends on SRAM grant and FIFO availability
      ahb_ready_next = gnt_i & reqfifo_wready & sramreqfifo_wready & sramreqaddrfifo_wready;
    end else if (ahb_write_req) begin
      // Write transaction in data phase
      ahb_ready_next = gnt_i & reqfifo_wready;
    end else if (rspfifo_rvalid && reqfifo_rvalid) begin
      // Response ready
      ahb_ready_next = 1'b1;
    end else begin
      ahb_ready_next = 1'b1; // Default ready
    end
  end

  // AHB output struct assignment
  assign ahb_o.hreadyout = ahb_ready_next;
  assign ahb_o.hresp     = (reqfifo_rvalid && reqfifo_rdata.error) ? AHB_RESP_ERROR : AHB_RESP_OKAY;

  // Generate read data
  always_comb begin
    if (rspfifo_rvalid && reqfifo_rvalid && (reqfifo_rdata.op == OpRead)) begin
      ahb_o.hrdata = rspfifo_rdata.data;
    end else begin
      ahb_o.hrdata = '0;
    end
  end

  // SRAM interface
  assign req_o = (ahb_read_req || ahb_write_req) && !error_internal && reqfifo_wready;
  assign req_type_o = hprot_q[0] ? mubi4_t'(4'b0110) : mubi4_t'(4'b1001); // Instruction vs Data
  assign we_o = ahb_write_req;
  assign addr_o = ahb_write_req ? haddr_q[DataBitWidth+:SramAw] : ahb_haddr[DataBitWidth+:SramAw];

  // Generate write mask based on HSIZE
  logic [AhbDw/8-1:0] byte_mask;
  always_comb begin
    byte_mask = '0;
    case (hsize_q)
      3'b000: byte_mask = 4'b0001 << haddr_q[1:0];      // Byte
      3'b001: byte_mask = 4'b0011 << {haddr_q[1], 1'b0}; // Halfword
      3'b010: byte_mask = 4'b1111;                       // Word
      default: byte_mask = 4'b1111;
    endcase
  end

  // Woffset calculation for wide SRAM support
  logic [WoffsetWidth-1:0] woffset;
  if (AhbDw != SramDw) begin : gen_wordwidthadapt
    assign woffset = ahb_write_req ? haddr_q[DataBitWidth-1:$clog2(AhbDw/8)] : 
                                     ahb_haddr[DataBitWidth-1:$clog2(AhbDw/8)];
  end else begin : gen_no_wordwidthadapt
    assign woffset = '0;
  end

  // The size of the data/wmask depends on whether passthrough integrity is enabled.
  // If passthrough integrity is enabled, the data is concatenated with the integrity passed through
  // the user bits.  Otherwise, it is the data only.
  localparam int DataWidth = EnableDataIntgPt ? AhbDw + IntgWidth : AhbDw;

  logic [WidthMult-1:0][DataWidth-1:0] wmask_combined;
  logic [WidthMult-1:0][DataWidth-1:0] wdata_combined;
  logic [WidthMult-1:0][AhbDw-1:0] wmask_int;
  logic [WidthMult-1:0][AhbDw-1:0] wdata_int;
  logic [WidthMult-1:0][IntgWidth-1:0] wmask_intg;
  logic [WidthMult-1:0][IntgWidth-1:0] wdata_intg;

  always_comb begin
    wmask_int = '0;
    wdata_int = '0;
    
    if (ahb_write_req) begin
      for (int i = 0; i < AhbDw/8; i++) begin
        wmask_int[woffset][8*i +: 8] = {8{byte_mask[i]}};
        wdata_int[woffset][8*i +: 8] = byte_mask[i] ? ahb_hwdata[8*i+:8] : '0;
      end
    end
  end

  always_comb begin
    wmask_intg = '0;
    wdata_intg = '0';
    
    if (ahb_write_req && EnableDataIntgPt) begin
      wmask_intg[woffset] = {IntgWidth{1'b1}};
      // Generate integrity based on data
      wdata_intg[woffset] = '0; // Simplified - actual integrity generation needed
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

  // FIFO control
  logic sram_ack;
  assign sram_ack = req_o & gnt_i;
  
  assign reqfifo_wvalid = sram_ack;
  assign reqfifo_wdata = '{
    op: we_o ? OpWrite : OpRead,
    error: error_internal,
    instr_type: req_type_o,
    size: ahb_write_req ? hsize_q : ahb_hsize,
    source: 8'h00  // No source ID in AHB
  };
  assign reqfifo_rready = rspfifo_rvalid && ahb_hreadyout_o;

  assign sramreqfifo_wdata = '{
    mask: ahb_write_req ? byte_mask : '1,
    woffset: woffset
  };
  assign sramreqfifo_wvalid = sram_ack & ~we_o;
  assign sramreqfifo_rready = rspfifo_wvalid;

  assign rspfifo_wvalid = rvalid_i & reqfifo_rvalid;
  assign sramreqaddrfifo_wdata = ahb_write_req ? haddr_q[DataBitWidth+:SramBusBankAW] :
                                                  ahb_haddr[DataBitWidth+:SramBusBankAW];

  // Make sure only requested bytes are forwarded
  logic [WidthMult-1:0][DataWidth-1:0] rdata_reshaped;
  logic [DataWidth-1:0] rdata_tlword;

  // This just changes the array format so that the correct word can be selected by indexing.
  assign rdata_reshaped = rdata_i;

  if (EnableDataIntgPt) begin : gen_no_rmask
    always_comb begin
      rdata_tlword = {IntgWidth'(0), AhbDw'(0)};
      if (|sramreqfifo_rdata.mask) begin
        if (DataXorAddr) begin : gen_data_xor_addr
          rdata_tlword = {
              rdata_reshaped[sramreqfifo_rdata.woffset][DataWidth-1:AhbDw],
              rdata_reshaped[sramreqfifo_rdata.woffset][AhbDw-1:0] ^
                  {{(AhbDw-SramBusBankAW){1'b0}}, sramreqaddrfifo_rdata}
          };
        end else begin: gen_no_data_xor_addr
          rdata_tlword = rdata_reshaped[sramreqfifo_rdata.woffset];
        end
      end
    end
  end else begin : gen_rmask
    logic [DataWidth-1:0] rmask;
    always_comb begin
      rmask = '0;
      for (int i = 0; i < AhbDw/8; i++) begin
        rmask[8*i +: 8] = {8{sramreqfifo_rdata.mask[i]}};
      end
    end
    assign rdata_tlword = rdata_reshaped[sramreqfifo_rdata.woffset] & rmask;
  end

  assign rspfifo_wdata = '{
    data: rdata_tlword[AhbDw-1:0],
    data_intg: EnableDataIntgPt ? rdata_tlword[DataWidth-1 -: IntgWidth] : '0,
    error: rerror_i[1]
  };
  assign rspfifo_rready = (reqfifo_rdata.op == OpRead & ~reqfifo_rdata.error) ? 
                          reqfifo_rready : 1'b0;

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
  //    read reqeust, then D response is waiting until read data arrives.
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
    .err_o   (reqfifo_error)
  );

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
    .err_o   (sramreqfifo_error)
  );

  if (DataXorAddr) begin : gen_data_xor_addr_fifo
    prim_fifo_sync #(
      .Width              (SramBusBankAW),
      .Pass               (1'b0),
      .Depth              (Outstanding),
      .OutputZeroIfEmpty  (1)
    ) u_sramreqaddrfifo (
      .clk_i,
      .rst_ni,
      .clr_i   (1'b0),
      .wvalid_i(sramreqfifo_wvalid),
      .wready_o(sramreqaddrfifo_wready),
      .wdata_i (sramreqaddrfifo_wdata),
      .rvalid_o(),
      .rready_i(sramreqfifo_rready),
      .rdata_o (sramreqaddrfifo_rdata),
      .full_o  (),
      .depth_o (),
      .err_o   ()
    );
  end else begin : gen_no_data_xor_addr_fifo
    assign sramreqaddrfifo_wready = 1'b1;
    assign sramreqaddrfifo_rdata = '0;
    logic unused_sramreqaddrfifo;
    assign unused_sramreqaddrfifo = ^{sramreqaddrfifo_wdata, sramreqaddrfifo_rdata};
  end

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
    .err_o   (rsp_fifo_error)
  );

  // Assertions
  `ASSERT(rvalidHighReqFifoEmpty, rvalid_i |-> reqfifo_rvalid)
  `ASSERT(rvalidHighWhenRspFifoFull, rvalid_i |-> rspfifo_wready)
  `ASSERT_INIT(adapterNoReadOrWrite, (ErrOnWrite & ErrOnRead) == 0)
  `ASSERT_INIT(SramDwHasByteGranularity_A, SramDw % 8 == 0)
  `ASSERT_INIT(SramDwIsMultipleOfAhbWidth_A, SramDw % AhbDw == 0)
  `ASSERT_INIT(DataIntgOptions_A, ~(EnableDataIntgGen & EnableDataIntgPt))

  // Output assertions
  `ASSERT_KNOWN(ReqOutKnown_A,   req_o)
  `ASSERT_KNOWN(WeOutKnown_A,    we_o)
  `ASSERT_KNOWN(AddrOutKnown_A,  addr_o)
  `ASSERT_KNOWN(WdataOutKnown_A, wdata_o)
  `ASSERT_KNOWN(WmaskOutKnown_A, wmask_o)
  `ASSERT_KNOWN(AhbHreadyoutKnown_A, ahb_hreadyout_o)
  `ASSERT_KNOWN(AhbHrespKnown_A, ahb_hresp_o)

endmodule