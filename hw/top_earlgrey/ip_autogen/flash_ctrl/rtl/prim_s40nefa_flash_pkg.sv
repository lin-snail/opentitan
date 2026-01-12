// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// S40NEFA Flash Package - Parameters and Types for SMIC 40nm Flash
//

package prim_s40nefa_flash_pkg;

  // S40NEFA128KX150 Macro Parameters
  // Main array: 128K words x 150 bits = 2.4MB per macro
  parameter int unsigned S40NEFA_ADDR_WIDTH = 17;       // Address width (A[16:0])
  parameter int unsigned S40NEFA_DATA_WIDTH = 150;      // Data output width (DOUT[149:0])
  parameter int unsigned S40NEFA_DIN_WIDTH  = 75;       // Data input width (DIN[74:0])
  parameter int unsigned S40NEFA_WORD_WIDTH = 5;        // Word address bits (Y address)
  parameter int unsigned S40NEFA_PAGE_WIDTH = 12;       // Page address bits (X address)

  // S40NEFA8KX150 Macro Parameters (for info partitions)
  parameter int unsigned S40NEFA_INFO_ADDR_WIDTH = 13;  // Address width for info partition
  parameter int unsigned S40NEFA_INFO_DATA_WIDTH = 150; // Data width same as main

  // Timing parameters (in ns)
  parameter int unsigned T_READ_ACCESS   = 20;    // Tacc - Read access time
  parameter int unsigned T_PROG_MIN      = 8000;  // Tprogmin - Program time min
  parameter int unsigned T_PROG_MAX      = 10000; // Tprogmax - Program time max
  parameter int unsigned T_ERASE_MIN     = 16_000_000;  // Terasemin - Erase time min (sector)
  parameter int unsigned T_ERASE_MAX     = 20_000_000;  // Terasemax - Erase time max
  parameter int unsigned T_RECOVERY_PROG = 8000;  // Trcv_pg - Recovery after program
  parameter int unsigned T_RECOVERY_SEC  = 50000; // Trcv_sce - Recovery after sector erase
  parameter int unsigned T_CLOCK_HIGH    = 3;     // Tckh - Clock high time
  parameter int unsigned T_CLOCK_LOW     = 3;     // Tckl - Clock low time

  // Control signal definitions
  typedef struct packed {
    logic        rd_req;          // Read request
    logic        prog_req;        // Program request
    logic        pg_erase_req;    // Page/Sector erase request
    logic        bk_erase_req;    // Block/Bank erase request
    logic        erase_suspend;   // Erase suspend request
    logic [16:0] addr;            // Address
    logic [74:0] prog_data;       // Program data (half of 150-bit word)
    logic        prog_last;       // Last program beat
    logic        part;            // Partition select (0=main, 1=info)
    logic [1:0]  info_sel;        // Info partition type select
  } s40nefa_flash_req_t;

  typedef struct packed {
    logic         ack;            // Request acknowledged
    logic         done;           // Operation done
    logic [149:0] rdata;          // Read data
    logic         err;            // Error indication
  } s40nefa_flash_rsp_t;

  // FSM States for flash controller
  typedef enum logic [3:0] {
    StIdle       = 4'h0,
    StReadSetup  = 4'h1,
    StReadWait   = 4'h2,
    StReadDone   = 4'h3,
    StProgSetup  = 4'h4,
    StProgExec   = 4'h5,
    StProgWait   = 4'h6,
    StProgDone   = 4'h7,
    StEraseSetup = 4'h8,
    StEraseExec  = 4'h9,
    StEraseWait  = 4'hA,
    StEraseDone  = 4'hB,
    StError      = 4'hF
  } s40nefa_state_e;

  // Partition types
  typedef enum logic [1:0] {
    PartMain     = 2'h0,  // Main array
    PartInfo0    = 2'h1,  // Info partition 0 (NVR)
    PartInfo1    = 2'h2,  // Info partition 1 (Redundancy)
    PartConfig   = 2'h3   // Configuration (NVR_CFG)
  } s40nefa_part_e;

endpackage : prim_s40nefa_flash_pkg
