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

  localparam int TL_AIW = tlul_pkg::TL_AIW;
  localparam int TL_SZW = tlul_pkg::TL_SZW;
  localparam int TL_DW  = tlul_pkg::TL_DW;

  typedef enum logic [1:0] {Idle, WaitAhb, Resp} state_e;

  state_e              state_q, state_d;
  ahb_h2d_t            ahb_cmd_q, ahb_cmd_d;
  logic                resp_is_read_q, resp_is_read_d;
  logic [TL_DW-1:0]    resp_data_q, resp_data_d;
  logic                resp_err_q, resp_err_d;
  logic [TL_AIW-1:0]   resp_source_q, resp_source_d;
  logic [TL_SZW-1:0]   resp_size_q, resp_size_d;
  tlul_pkg::tl_d_user_t resp_user_q, resp_user_d;

  tlul_pkg::tl_d2h_t tl_resp;
  ahb_h2d_t          ahb_cmd;

  always_comb begin
    state_d        = state_q;
    ahb_cmd_d      = ahb_cmd_q;
    resp_is_read_d = resp_is_read_q;
    resp_data_d    = resp_data_q;
    resp_err_d     = resp_err_q;
    resp_source_d  = resp_source_q;
    resp_size_d    = resp_size_q;
    resp_user_d    = resp_user_q;

    tl_resp            = '0;
    tl_resp.a_ready    = (state_q == Idle);
    tl_resp.d_valid    = (state_q == Resp);
    tl_resp.d_opcode   = resp_is_read_q ? tlul_pkg::AccessAckData : tlul_pkg::AccessAck;
    tl_resp.d_data     = resp_is_read_q ? resp_data_q : '0;
    tl_resp.d_error    = resp_err_q;
    tl_resp.d_size     = resp_size_q;
    tl_resp.d_source   = resp_source_q;
    tl_resp.d_user     = resp_user_q;

    ahb_cmd         = '0;
    ahb_cmd.hreadyin = 1'b1;

    unique case (state_q)
      Idle: begin
        if (tl_i.a_valid && tl_resp.a_ready) begin
          logic is_write = (tl_i.a_opcode inside {tlul_pkg::PutFullData, tlul_pkg::PutPartialData});
          ahb_cmd_d           = '0;
          ahb_cmd_d.hsel      = 1'b1;
          ahb_cmd_d.htrans    = 2'b10;
          ahb_cmd_d.hwrite    = is_write;
          ahb_cmd_d.haddr     = tl_i.a_address;
          ahb_cmd_d.hsize     = tl_i.a_size;
          ahb_cmd_d.hwdata    = tl_i.a_data;
          ahb_cmd_d.hreadyin  = 1'b1;
          resp_is_read_d      = ~is_write;
          resp_source_d       = tl_i.a_source;
          resp_size_d         = tl_i.a_size;
          resp_user_d         = tlul_pkg::tl_d_user_t'(tl_i.a_user);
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

    tl_o = tl_resp;
    if (state_q == WaitAhb) begin
      ahb_o = ahb_cmd;
    end else begin
      ahb_o = '0;
      ahb_o.hreadyin = 1'b1;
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
      resp_user_q    <= '0;
    end else begin
      state_q        <= state_d;
      ahb_cmd_q      <= ahb_cmd_d;
      resp_is_read_q <= resp_is_read_d;
      resp_data_q    <= resp_data_d;
      resp_err_q     <= resp_err_d;
      resp_source_q  <= resp_source_d;
      resp_size_q    <= resp_size_d;
      resp_user_q    <= resp_user_d;
    end
  end

endmodule
