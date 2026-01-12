// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// Flash implementation selector
// This module selects between different flash implementations based on
// PRIM_DEFAULT_IMPL parameter.
//

`include "prim_assert.sv"

module prim_flash
  import prim_pkg::*;
#(
  parameter int NumBanks       = 2,
  parameter int InfosPerBank   = 4,
  parameter int InfoTypes      = 3,
  parameter int InfoTypesWidth = 2,
  parameter int PagesPerBank   = 256,
  parameter int WordsPerPage   = 256,
  parameter int DataWidth      = 76,
  parameter int TestModeWidth  = 2,

  // Impl selects the implementation
  // Use prim_pkg::ImplGeneric for simulation, prim_pkg::ImplBadbit0 for S40NEFA
  parameter prim_pkg::impl_e Impl = `PRIM_DEFAULT_IMPL
) (
  input  logic clk_i,
  input  logic rst_ni,
  input  flash_phy_pkg::flash_phy_prim_flash_req_t [NumBanks-1:0] flash_req_i,
  output flash_phy_pkg::flash_phy_prim_flash_rsp_t [NumBanks-1:0] flash_rsp_o,
  output logic [flash_phy_pkg::ProgTypes-1:0] prog_type_avail_o,
  output logic init_busy_o,
  input  logic tck_i,
  input  logic tdi_i,
  input  logic tms_i,
  output logic tdo_o,
  input  prim_mubi_pkg::mubi4_t bist_enable_i,
  input  prim_mubi_pkg::mubi4_t scanmode_i,
  input  logic scan_en_i,
  input  logic scan_rst_ni,
  input  logic flash_power_ready_h_i,
  input  logic flash_power_down_h_i,
  inout  wire [TestModeWidth-1:0] flash_test_mode_a_io,
  inout  wire flash_test_voltage_h_io,
  output logic flash_err_o,
  output logic fatal_alert_o,
  output logic recov_alert_o,
  input  tlul_pkg::tl_h2d_t tl_i,
  output tlul_pkg::tl_d2h_t tl_o,
  input  ast_pkg::ast_obs_ctrl_t obs_ctrl_i,
  output logic [7:0] fla_obs_o
);

  // Implementation selection
  if (Impl == prim_pkg::ImplGeneric) begin : gen_generic
    // Generic simulation model
    prim_generic_flash #(
      .NumBanks       (NumBanks),
      .InfosPerBank   (InfosPerBank),
      .InfoTypes      (InfoTypes),
      .InfoTypesWidth (InfoTypesWidth),
      .PagesPerBank   (PagesPerBank),
      .WordsPerPage   (WordsPerPage),
      .DataWidth      (DataWidth),
      .TestModeWidth  (TestModeWidth)
    ) u_impl_generic (
      .clk_i,
      .rst_ni,
      .flash_req_i,
      .flash_rsp_o,
      .prog_type_avail_o,
      .init_busy_o,
      .tck_i,
      .tdi_i,
      .tms_i,
      .tdo_o,
      .bist_enable_i,
      .scanmode_i,
      .scan_en_i,
      .scan_rst_ni,
      .flash_power_ready_h_i,
      .flash_power_down_h_i,
      .flash_test_mode_a_io,
      .flash_test_voltage_h_io,
      .flash_err_o,
      .fatal_alert_o,
      .recov_alert_o,
      .tl_i,
      .tl_o,
      .obs_ctrl_i,
      .fla_obs_o
    );
  end else if (Impl == prim_pkg::ImplBadbit0 || Impl == prim_pkg::ImplBadbit1) begin : gen_s40nefa
    // S40NEFA SMIC 40nm flash macro
    prim_s40nefa_flash #(
      .NumBanks       (NumBanks),
      .InfosPerBank   (InfosPerBank),
      .InfoTypes      (InfoTypes),
      .InfoTypesWidth (InfoTypesWidth),
      .PagesPerBank   (PagesPerBank),
      .WordsPerPage   (WordsPerPage),
      .DataWidth      (DataWidth),
      .TestModeWidth  (TestModeWidth)
    ) u_impl_s40nefa (
      .clk_i,
      .rst_ni,
      .flash_req_i,
      .flash_rsp_o,
      .prog_type_avail_o,
      .init_busy_o,
      .tck_i,
      .tdi_i,
      .tms_i,
      .tdo_o,
      .bist_enable_i,
      .scanmode_i,
      .scan_en_i,
      .scan_rst_ni,
      .flash_power_ready_h_i,
      .flash_power_down_h_i,
      .flash_test_mode_a_io,
      .flash_test_voltage_h_io,
      .flash_err_o,
      .fatal_alert_o,
      .recov_alert_o,
      .tl_i,
      .tl_o,
      .obs_ctrl_i,
      .fla_obs_o
    );
  end else begin : gen_unknown
    // Unknown implementation - generate error
    `PRIM_FLASH_IMPL_ERROR
  end

endmodule : prim_flash
