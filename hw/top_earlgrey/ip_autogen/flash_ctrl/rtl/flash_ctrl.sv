// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// Flash Controller Module
//
//

`include "prim_assert.sv"

module flash_ctrl
  import flash_ctrl_pkg::*;  import flash_ctrl_reg_pkg::*;
  import flash_ahb_pkg::*; // 引入 AHB 接口定义
#(
  parameter logic [NumAlerts-1:0] AlertAsyncOn    = {NumAlerts{1'b1}},
  parameter flash_key_t           RndCnstAddrKey  = RndCnstAddrKeyDefault,
  parameter flash_key_t           RndCnstDataKey  = RndCnstDataKeyDefault,
  parameter all_seeds_t           RndCnstAllSeeds = RndCnstAllSeedsDefault,
  parameter lfsr_seed_t           RndCnstLfsrSeed = RndCnstLfsrSeedDefault,
  parameter lfsr_perm_t           RndCnstLfsrPerm = RndCnstLfsrPermDefault,
  parameter int                   ProgFifoDepth   = MaxFifoDepth,
  parameter int                   RdFifoDepth     = MaxFifoDepth,
  parameter bit                   SecScrambleEn   = 1'b1
) (
  input        clk_i,
  input        rst_ni,
  input        rst_shadowed_ni,

  // TL-UL to AHB bridge interface for core registers
  input        tlul_pkg::tl_h2d_t core_tl2ahb_i,
  output       tlul_pkg::tl_d2h_t core_tl2ahb_o,

  // TL-UL to AHB bridge interface for memory (eflash direct read)
  input        tlul_pkg::tl_h2d_t mem_tl2ahb_i,
  output       tlul_pkg::tl_d2h_t mem_tl2ahb_o,

  input        clk_otp_i,
  input        rst_otp_ni,

  // life cycle interface
  // SEC_CM: LC_CTRL.INTERSIG.MUBI
  input lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_escalate_en_i,
  input lc_ctrl_pkg::lc_tx_t lc_nvm_debug_en_i,

  // Bus Interface
  input        tlul_pkg::tl_h2d_t core_tl_i,
  output       tlul_pkg::tl_d2h_t core_tl_o,
  input        tlul_pkg::tl_h2d_t prim_tl_i,
  output       tlul_pkg::tl_d2h_t prim_tl_o,
  input        tlul_pkg::tl_h2d_t mem_tl_i,
  output       tlul_pkg::tl_d2h_t mem_tl_o,

  // otp/lc/pwrmgr/keymgr Interface
  // SEC_CM: SCRAMBLE.KEY.SIDELOAD
  output       otp_ctrl_pkg::flash_otp_key_req_t otp_o,
  input        otp_ctrl_pkg::flash_otp_key_rsp_t otp_i,
  input        lc_ctrl_pkg::lc_tx_t rma_req_i,
  input        lc_ctrl_pkg::lc_flash_rma_seed_t rma_seed_i,
  output       lc_ctrl_pkg::lc_tx_t rma_ack_o,
  output       pwrmgr_pkg::pwr_flash_t pwrmgr_o,
  output       keymgr_flash_t keymgr_o,

  // IOs
  input cio_tck_i,
  input cio_tms_i,
  input cio_tdi_i,
  output logic cio_tdo_en_o,
  output logic cio_tdo_o,

  // Interrupts
  output logic intr_corr_err_o,   // Correctable errors encountered
  output logic intr_prog_empty_o, // Program fifo is empty
  output logic intr_prog_lvl_o,   // Program fifo is empty
  output logic intr_rd_full_o,    // Read fifo is full
  output logic intr_rd_lvl_o,     // Read fifo is full
  output logic intr_op_done_o,    // Requested flash operation (wr/erase) done

  // Alerts
  input  prim_alert_pkg::alert_rx_t [flash_ctrl_reg_pkg::NumAlerts-1:0] alert_rx_i,
  output prim_alert_pkg::alert_tx_t [flash_ctrl_reg_pkg::NumAlerts-1:0] alert_tx_o,

  // Observability
  input ast_pkg::ast_obs_ctrl_t obs_ctrl_i,
  output logic [7:0] fla_obs_o,

  // Flash test interface
  input scan_en_i,
  input prim_mubi_pkg::mubi4_t scanmode_i,
  input scan_rst_ni,
  input prim_mubi_pkg::mubi4_t flash_bist_enable_i,
  input flash_power_down_h_i,
  input flash_power_ready_h_i,
  inout [1:0] flash_test_mode_a_io,
  inout flash_test_voltage_h_io
);

  ahb_h2d_t core_ahb_i;
  ahb_d2h_t core_ahb_o;

  // TL-UL to AHB adapter for core registers
  tlul_to_ahb_adapter u_core_tl2ahb (
    .clk_i (clk_i),
    .rst_ni(rst_ni),
    .tl_i  (core_tl2ahb_i),
    .tl_o  (core_tl2ahb_o),
    .ahb_o (core_ahb_i),
    .ahb_i (core_ahb_o)
  );

  ahb_h2d_t mem_ahb_i;
  ahb_d2h_t mem_ahb_o;

  // TL-UL to AHB adapter for memory interface (eflash direct read)
  tlul_to_ahb_adapter u_mem_tl2ahb (
    .clk_i (clk_i),
    .rst_ni(rst_ni),
    .tl_i  (mem_tl2ahb_i),
    .tl_o  (mem_tl2ahb_o),
    .ahb_o (mem_ahb_i),
    .ahb_i (mem_ahb_o)
  );

  flash_ctrl_ahb #(
    .AlertAsyncOn    (AlertAsyncOn),
    .RndCnstAddrKey  (RndCnstAddrKey),
    .RndCnstDataKey  (RndCnstDataKey),
    .RndCnstAllSeeds (RndCnstAllSeeds),
    .RndCnstLfsrSeed (RndCnstLfsrSeed),
    .RndCnstLfsrPerm (RndCnstLfsrPerm),
    .ProgFifoDepth   (ProgFifoDepth),
    .RdFifoDepth     (RdFifoDepth),
    .SecScrambleEn   (SecScrambleEn)
  ) u_flash_ctrl_ahb (
    .clk_i                          (clk_i),
    .rst_ni                         (rst_ni),
    .rst_shadowed_ni                (rst_shadowed_ni),
    .core_ahb_i                     (core_ahb_i),
    .core_ahb_o                     (core_ahb_o),
    .clk_otp_i                      (clk_otp_i),
    .rst_otp_ni                     (rst_otp_ni),
    .lc_creator_seed_sw_rw_en_i     (lc_creator_seed_sw_rw_en_i),
    .lc_owner_seed_sw_rw_en_i       (lc_owner_seed_sw_rw_en_i),
    .lc_iso_part_sw_rd_en_i         (lc_iso_part_sw_rd_en_i),
    .lc_iso_part_sw_wr_en_i         (lc_iso_part_sw_wr_en_i),
    .lc_seed_hw_rd_en_i             (lc_seed_hw_rd_en_i),
    .lc_escalate_en_i               (lc_escalate_en_i),
    .lc_nvm_debug_en_i              (lc_nvm_debug_en_i),
    .prim_tl_i                      (prim_tl_i),
    .prim_tl_o                      (prim_tl_o),
    .mem_ahb_i                      (mem_ahb_i),
    .mem_ahb_o                      (mem_ahb_o),
    .otp_o                          (otp_o),
    .otp_i                          (otp_i),
    .rma_req_i                      (rma_req_i),
    .rma_seed_i                     (rma_seed_i),
    .rma_ack_o                      (rma_ack_o),
    .pwrmgr_o                       (pwrmgr_o),
    .keymgr_o                       (keymgr_o),
    .cio_tck_i                      (cio_tck_i),
    .cio_tms_i                      (cio_tms_i),
    .cio_tdi_i                      (cio_tdi_i),
    .cio_tdo_en_o                   (cio_tdo_en_o),
    .cio_tdo_o                      (cio_tdo_o),
    .intr_corr_err_o                (intr_corr_err_o),
    .intr_prog_empty_o              (intr_prog_empty_o),
    .intr_prog_lvl_o                (intr_prog_lvl_o),
    .intr_rd_full_o                 (intr_rd_full_o),
    .intr_rd_lvl_o                  (intr_rd_lvl_o),
    .intr_op_done_o                 (intr_op_done_o),
    .alert_rx_i                     (alert_rx_i),
    .alert_tx_o                     (alert_tx_o),
    .obs_ctrl_i                     (obs_ctrl_i),
    .fla_obs_o                      (fla_obs_o),
    .scan_en_i                      (scan_en_i),
    .scanmode_i                     (scanmode_i),
    .scan_rst_ni                    (scan_rst_ni),
    .flash_bist_enable_i            (flash_bist_enable_i),
    .flash_power_down_h_i           (flash_power_down_h_i),
    .flash_power_ready_h_i          (flash_power_ready_h_i),
    .flash_test_mode_a_io           (flash_test_mode_a_io),
    .flash_test_voltage_h_io        (flash_test_voltage_h_io)
  );

endmodule
