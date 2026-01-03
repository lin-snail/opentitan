module tlul_to_ahb_adapter
  import tlul_pkg::*;
  import flash_ahb_pkg::*;
(
  input  logic             clk_i,
  input  logic             rst_ni,
  input  tlul_pkg::tl_h2d_t tl_i,
  output tlul_pkg::tl_d2h_t tl_o,
  output ahb_h2d_t          ahb_o,
  input  ahb_d2h_t          ahb_i
);

  localparam int TL_AIW = top_pkg::TL_AIW;
  localparam int TL_SZW = top_pkg::TL_SZW;
  localparam int TL_DW  = top_pkg::TL_DW;

  typedef enum logic [1:0] {Idle, WaitAhb, Resp} state_e;

  state_e              state_q, state_d;
  ahb_h2d_t            ahb_cmd_q, ahb_cmd_d;
  logic                resp_is_read_q, resp_is_read_d;
  logic [TL_DW-1:0]    resp_data_q, resp_data_d;
  logic                resp_err_q, resp_err_d;
  logic [TL_AIW-1:0]   resp_source_q, resp_source_d;
  logic [TL_SZW-1:0]   resp_size_q, resp_size_d;

  tlul_pkg::tl_d2h_t tl_resp;
  ahb_h2d_t          ahb_cmd;

  // Combinational logic for next state and outputs
  always_comb begin
    state_d        = state_q;
    ahb_cmd_d      = ahb_cmd_q;
    resp_is_read_d = resp_is_read_q;
    resp_data_d    = resp_data_q;
    resp_err_d     = resp_err_q;
    resp_source_d  = resp_source_q;
    resp_size_d    = resp_size_q;

    // Initialize all tl_resp fields explicitly to avoid any X propagation
    tl_resp.d_valid    = (state_q == Resp);
    tl_resp.d_opcode   = (state_q == Resp && resp_is_read_q) ? tlul_pkg::AccessAckData : tlul_pkg::AccessAck;
    tl_resp.d_param    = 3'b0;
    tl_resp.d_size     = (state_q == Resp) ? resp_size_q : {TL_SZW{1'b0}};
    tl_resp.d_source   = (state_q == Resp) ? resp_source_q : {TL_AIW{1'b0}};
    tl_resp.d_sink     = 1'b0;
    tl_resp.d_data     = (state_q == Resp && resp_is_read_q) ? resp_data_q : {TL_DW{1'b0}};
    tl_resp.d_user.rsp_intg  = {tlul_pkg::D2HRspIntgWidth{1'b1}};
    tl_resp.d_user.data_intg = {tlul_pkg::DataIntgWidth{1'b1}};
    tl_resp.d_error    = (state_q == Resp) ? resp_err_q : 1'b0;
    tl_resp.a_ready    = (state_q == Idle);

    ahb_cmd         = '0;
    ahb_cmd.hready  = 1'b1;

    unique case (state_q)
      Idle: begin
        if (tl_i.a_valid && tl_resp.a_ready) begin
          logic is_write;
          is_write = (tl_i.a_opcode inside {tlul_pkg::PutFullData, tlul_pkg::PutPartialData});
          ahb_cmd_d           = '0;
          ahb_cmd_d.hsel      = 1'b1;
          ahb_cmd_d.htrans    = 2'b10;
          ahb_cmd_d.hwrite    = is_write;
          ahb_cmd_d.haddr     = tl_i.a_address;
          ahb_cmd_d.hsize     = tl_i.a_size;
          ahb_cmd_d.hwdata    = tl_i.a_data;
          ahb_cmd_d.hready    = 1'b1;
          resp_is_read_d      = ~is_write;
          resp_source_d       = tl_i.a_source;
          resp_size_d         = tl_i.a_size;
          state_d             = WaitAhb;
        end
      end

      WaitAhb: begin
        ahb_cmd = ahb_cmd_q;
        if (ahb_i.hreadyout) begin
          resp_data_d = ahb_i.hrdata;
          resp_err_d  = ahb_i.hresp;
          state_d     = Resp;
        end
      end

      Resp: begin
        if (tl_i.d_ready && tl_resp.d_valid) begin
          state_d = Idle;
        end
      end

      default: state_d = Idle;
    endcase

    // Output assignments
    tl_o = tl_resp;
    
    // AHB output - drive during WaitAhb state
    // For writes: address phase is in WaitAhb, data phase hwdata is sampled in same cycle
    // For reads: address phase is in WaitAhb, data returns in same cycle via hreadyout
    if (state_q == WaitAhb) begin
      ahb_o = ahb_cmd;
    end else if (state_q == Idle && tl_i.a_valid && tl_resp.a_ready) begin
      // Drive AHB signals immediately when accepting TL transaction
      // This ensures address phase signals are valid at the rising edge
      ahb_o.hsel      = 1'b1;
      ahb_o.htrans    = 2'b10;  // NONSEQ
      ahb_o.hwrite    = (tl_i.a_opcode inside {tlul_pkg::PutFullData, tlul_pkg::PutPartialData});
      ahb_o.haddr     = tl_i.a_address;
      ahb_o.hsize     = tl_i.a_size;
      ahb_o.hwdata    = tl_i.a_data;
      ahb_o.hburst    = 3'b0;
      ahb_o.hprot     = 4'b0;
      ahb_o.hmastlock = 1'b0;
      ahb_o.hready    = 1'b1;
    end else begin
      ahb_o.hsel      = 1'b0;
      ahb_o.haddr     = '0;
      ahb_o.htrans    = 2'b00;
      ahb_o.hwrite    = 1'b0;
      ahb_o.hsize     = 3'b0;
      ahb_o.hburst    = 3'b0;
      ahb_o.hprot     = 4'b0;
      ahb_o.hwdata    = '0;
      ahb_o.hmastlock = 1'b0;
      ahb_o.hready    = 1'b1;
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q        <= Idle;
      ahb_cmd_q      <= '0;
      resp_is_read_q <= 1'b0;
      resp_data_q    <= '0;
      resp_err_q     <= 1'b0;
      resp_source_q  <= '0;
      resp_size_q    <= '0;
    end else begin
      state_q        <= state_d;
      ahb_cmd_q      <= ahb_cmd_d;
      resp_is_read_q <= resp_is_read_d;
      resp_data_q    <= resp_data_d;
      resp_err_q     <= resp_err_d;
      resp_source_q  <= resp_source_d;
      resp_size_q    <= resp_size_d;
    end
  end

endmodule
