`include "prim_assert.sv"

module flash_top
  import flash_ctrl_pkg::*;  import flash_ctrl_reg_pkg::*;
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

  // ...life-cycle/OTP/keymgr signals identical to flash_ctrl...
  // Bus interface replacement (AHB slave)
  input  logic                       hsel_i,
  input  logic [top_pkg::TL_AW-1:0]  haddr_i,
  input  logic                       hwrite_i,
  input  logic [1:0]                 htrans_i,
  input  logic [2:0]                 hsize_i,
  input  logic [2:0]                 hburst_i,
  input  logic [top_pkg::TL_DW-1:0]  hwdata_i,
  input  logic                       hready_i,
  input  logic                       hmastlock_i,
  input  logic [3:0]                 hprot_i,
  output logic [top_pkg::TL_DW-1:0]  hrdata_o,
  output logic                       hreadyout_o,
  output logic [1:0]                 hresp_o,

  // Read‑only AHB slave for mem_tl (data port)
  input  logic                       mem_hsel_i,
  input  logic [top_pkg::TL_AW-1:0]  mem_haddr_i,
  input  logic [1:0]                 mem_htrans_i,
  input  logic [2:0]                 mem_hsize_i,
  input  logic [2:0]                 mem_hburst_i,
  input  logic                       mem_hready_i,
  input  logic [3:0]                 mem_hprot_i,
  output logic [top_pkg::TL_DW-1:0]  mem_hrdata_o,
  output logic                       mem_hreadyout_o,
  output logic [1:0]                 mem_hresp_o,
  // note: no mem_hwrite_i / mem_hwdata_i / mem_hmastlock_i for read‑only port

  // Bus Interface
  input        tlul_pkg::tl_h2d_t prim_tl_i,
  output       tlul_pkg::tl_d2h_t prim_tl_o,
  //input        tlul_pkg::tl_h2d_t mem_tl_i,
  //output       tlul_pkg::tl_d2h_t mem_tl_o,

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
  
  // ...prim_tl_i/o, mem_tl_i/o, otp/lc/pwrmgr/keymgr, JTAG, interrupts, alerts,
  // observability, flash test pins, scan signals remain exactly as in flash_ctrl...
);

  // ...declarations for every original passthrough port (same as flash_ctrl)...

  tlul_pkg::tl_h2d_t core_tl_h2d;
  tlul_pkg::tl_d2h_t core_tl_d2h;

  // TL for read‑only data port
  tlul_pkg::tl_h2d_t mem_tl_h2d;
  tlul_pkg::tl_d2h_t mem_tl_d2h;

  // AHB -> TL adapter for core (R/W)
  tlul_adapter_ahb u_ahb2tl_core (
    .clk_i      (clk_i),
    .rst_ni     (rst_ni),
    .tl_h2d_o   (core_tl_h2d),
    .tl_d2h_i   (core_tl_d2h),
    .hsel_i     (hsel_i),
    .haddr_i    (haddr_i),
    .hwrite_i   (hwrite_i),
    .htrans_i   (htrans_i),
    .hsize_i    (hsize_i),
    .hburst_i   (hburst_i),
    .hwdata_i   (hwdata_i),
    .hready_i   (hready_i),
    .hmastlock_i(hmastlock_i),
    .hprot_i    (hprot_i),
    .hrdata_o   (hrdata_o),
    .hreadyout_o(hreadyout_o),
    .hresp_o    (hresp_o)
  );

  // AHB -> TL adapter for mem port (read‑only)
  tlul_adapter_ahb #(
    // if the adapter has a parameter to disable writes, set it here, otherwise
    // writes will just return error/OKAY by default logic.
    // .ReadOnly(1'b1)
  ) u_ahb2tl_mem (
    .clk_i      (clk_i),
    .rst_ni     (rst_ni),
    .tl_h2d_o   (mem_tl_h2d),
    .tl_d2h_i   (mem_tl_d2h),
    .hsel_i     (mem_hsel_i),
    .haddr_i    (mem_haddr_i),
    // tie‑off write‑related signals for read‑only functionality
    .hwrite_i   (1'b0),
    .htrans_i   (mem_htrans_i),
    .hsize_i    (mem_hsize_i),
    .hburst_i   (mem_hburst_i),
    .hwdata_i   ('0),
    .hready_i   (mem_hready_i),
    .hmastlock_i(1'b0),
    .hprot_i    (mem_hprot_i),
    .hrdata_o   (mem_hrdata_o),
    .hreadyout_o(mem_hreadyout_o),
    .hresp_o    (mem_hresp_o)
  );

  // Connect TLUL mem port to adapter instead of external pins
  //assign mem_tl_i = mem_tl_h2d;
  //assign mem_tl_d2h = mem_tl_o;

  flash_ctrl #(
    .AlertAsyncOn   (AlertAsyncOn),
    .RndCnstAddrKey (RndCnstAddrKey),
    .RndCnstDataKey (RndCnstDataKey),
    .RndCnstAllSeeds(RndCnstAllSeeds),
    .RndCnstLfsrSeed(RndCnstLfsrSeed),
    .RndCnstLfsrPerm(RndCnstLfsrPerm),
    .ProgFifoDepth  (ProgFifoDepth),
    .RdFifoDepth    (RdFifoDepth),
    .SecScrambleEn  (SecScrambleEn)
  ) u_flash_ctrl (
    .core_tl_i(core_tl_h2d),
    .core_tl_o(core_tl_d2h),
    .mem_tl_i (mem_tl_h2d),
    .mem_tl_o (mem_tl_d2h),
    // ...existing connections...
    .*
  );

endmodule
