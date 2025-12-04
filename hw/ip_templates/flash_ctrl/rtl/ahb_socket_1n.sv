// Copyright lowRISC contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// AHB-Lite socket 1:N module
//
// configuration settings
//   device_count: parameter N (default 4)
//
// Requests from a single AHB master are steered to one of N AHB slaves
// using dev_select_i. If dev_select_i encodes an illegal value and such
// value is representable, this module returns an ERROR response.

`include "prim_assert.sv"
import flash_ahb_pkg::*;

module ahb_socket_1n #(
  parameter int unsigned  N            = 3,
  parameter bit           ExplicitErrs = 1'b1,

  // The width of dev_select_i. We must be able to select any of the N devices
  // (i.e. values 0..N-1). If ExplicitErrs is set, we also need to be able to
  // represent N.
  localparam int unsigned NWD = $clog2(ExplicitErrs ? N+1 : N)
) (
  // 使用 flash_ahb_pkg.sv 中的 AHB interface
  // master 侧：单个 AHB 主机
  input  logic                 clk_i,
  input  logic                 rst_ni,

  // master interface（modport 名称根据 flash_ahb_pkg.sv 实际定义调整）
  input  ahb_h2d_t            ahb_h2d_i,
  output ahb_d2h_t            ahb_d2h_o,
  output ahb_h2d_t            ahb_h2d_o [N],
  input  ahb_d2h_t            ahb_d2h_i [N],

  // device select
  input  logic [NWD-1:0]       dev_select_i
);

  `ASSERT_INIT(maxN, N < 64)

  // decode device select
  logic [N-1:0] dev_sel_onehot;
  logic         sel_is_valid;

  always_comb begin
    dev_sel_onehot = '0;
    sel_is_valid   = 1'b0;
    for (int i = 0; i < N; i++) begin
      if (dev_select_i == NWD'(i)) begin
        dev_sel_onehot[i] = 1'b1;
        sel_is_valid      = 1'b1;
      end
    end
  end

  // determine if we use explicit error responder
  localparam bit HasErrResp = ($clog2(N+1) <= NWD);

  // ---------------------------------------------------------------------------
  // Drive slave side
  // ---------------------------------------------------------------------------

  for (genvar i = 0; i < N; i++) begin : gen_ahb_out
    // HSEL 由本模块根据 dev_select_i 决定，不从 master 直接透传
    assign ahb_h2d_o[i].hsel      = ahb_h2d_i.hsel & dev_sel_onehot[i];
    assign ahb_h2d_o[i].haddr     = ahb_h2d_i.haddr;
    assign ahb_h2d_o[i].htrans    = ahb_h2d_i.htrans;
    assign ahb_h2d_o[i].hwrite    = ahb_h2d_i.hwrite;
    assign ahb_h2d_o[i].hsize     = ahb_h2d_i.hsize;
    assign ahb_h2d_o[i].hburst    = ahb_h2d_i.hburst;
    assign ahb_h2d_o[i].hprot     = ahb_h2d_i.hprot;
    assign ahb_h2d_o[i].hwdata    = ahb_h2d_i.hwdata;
    assign ahb_h2d_o[i].hmastlock = ahb_h2d_i.hmastlock;
    assign ahb_h2d_o[i].hready    = ahb_h2d_i.hready;
  end

  // ---------------------------------------------------------------------------
  // Error responder
  // ---------------------------------------------------------------------------

  logic [AHB_DATA_WIDTH-1:0] err_HRDATA;
  logic                      err_HREADYOUT;
  logic                      err_HRESP;

  generate
    if (HasErrResp) begin : gen_err_slave
      // 简单组合错误应答：当 dev_select_i 非法时使用
      always_comb begin
        err_HREADYOUT = 1'b1;
        err_HRESP     = 1'b1;
        err_HRDATA    = '0;
      end
    end else begin : gen_no_err_slave
      assign err_HREADYOUT = 1'b1;
      assign err_HRESP     = 1'b0;
      assign err_HRDATA    = '0;
    end
  endgenerate

  // ---------------------------------------------------------------------------
  // Return path mux
  // ---------------------------------------------------------------------------

  logic [AHB_DATA_WIDTH-1:0] mux_HRDATA;
  logic                      mux_HREADY;
  logic                      mux_HRESP;

  always_comb begin
    mux_HRDATA = '0;
    mux_HREADY = 1'b1;
    mux_HRESP  = 1'b0;

    if (sel_is_valid) begin
      // 从选中的 slave interface 取回响应
      for (int i = 0; i < N; i++) begin
        if (dev_sel_onehot[i]) begin
          mux_HRDATA = ahb_d2h_i[i].hrdata;
          mux_HREADY = ahb_d2h_i[i].hreadyout;
          mux_HRESP  = ahb_d2h_i[i].hresp;
        end
      end
    end else if (HasErrResp) begin
      mux_HRDATA = err_HRDATA;
      mux_HREADY = err_HREADYOUT;
      mux_HRESP  = err_HRESP;
    end
  end

  // 将多路复用结果返回给 master interface
  assign ahb_d2h_o.hrdata    = mux_HRDATA;
  assign ahb_d2h_o.hreadyout = mux_HREADY;
  assign ahb_d2h_o.hresp     = mux_HRESP;

endmodule
