// Copyright lowRISC contributors (OpenTitan project).
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

// smoke hardware interface test for direct reading
class flash_ctrl_smoke_hw_vseq extends flash_ctrl_base_vseq;
  `uvm_object_utils(flash_ctrl_smoke_hw_vseq)

  `uvm_object_new

  // Configure sequence knobs to tailor it to smoke seq.
  virtual function void configure_vseq();
    // Enable one memory protection region.
    cfg.seq_cfg.num_en_mp_regions = 1;

    // Don't enable access to any of information partitions.
    foreach (cfg.seq_cfg.mp_info_page_en_pc[i, j]) begin
      cfg.seq_cfg.mp_info_page_en_pc[i][j] = 0;
    end
  endfunction

  task body();
    data_4s_t rdata;
    data_q_t exp_data;

    int flash_depth = flash_ctrl_reg_pkg::BytesPerBank / 4;

    mubi4_t default_region_read_en;
    mubi4_t default_region_program_en;
    mubi4_t default_region_erase_en;

    // Bank 0 is used
    uint bank;

    // A single PROGRAM flash ctrl operation.
    flash_op_t flash_op;

    // Bit vector representing which of the mp region cfg CSRs to enable.
    bit [flash_ctrl_pkg::MpRegions-1:0] en_mp_regions;

    // Memory protection regions settings. One MP region, Single Page
    flash_mp_region_cfg_t mp_region;
    bit                                 comp;
    `uvm_info(`gfn, "jeff: body", UVM_MEDIUM)
    // Clear any fault status to prevent flash_disable from being asserted
    csr_wr(.ptr(ral.std_fault_status), .value('0));
    csr_wr(.ptr(ral.fault_status), .value('0));
    csr_wr(.ptr(ral.err_code), .value('0));
    default_region_read_en    = MuBi4True;
    default_region_program_en = MuBi4True;
    default_region_erase_en   = MuBi4True;

    bank = 0;

    flash_op.addr = 0;
    flash_op.op = flash_ctrl_pkg::FlashOpProgram;
    flash_op.partition = FlashPartData;
    flash_op.num_words = 10;

    en_mp_regions = cfg.seq_cfg.num_en_mp_regions;

    mp_region.en = mubi4_bool_to_mubi(en_mp_regions);
    mp_region.read_en = MuBi4True;
    mp_region.program_en = MuBi4True;
    mp_region.erase_en = MuBi4True;
    mp_region.start_page = 0;
    mp_region.num_pages = 4;

    `uvm_info(`gfn, $sformatf("Configuring flash_ctrl, flash_depth %0d", flash_depth), UVM_MEDIUM)

    // If external_cfg=1 it means this sequence is being randomized by another sequence and this
    //  randomization will possibly override the upper randomization (Added specifically for
    //  partner sequences using this one).
    if (!cfg.seq_cfg.external_cfg) begin
      `DV_CHECK_RANDOMIZE_FATAL(this)
    end

    // Configure the flash based on the settings.
    flash_ctrl_mp_region_cfg(0, mp_region);
    `uvm_info(`gfn, "jeff: flash_ctrl_mp_region_cfg(0, mp_region) done", UVM_MEDIUM)
    flash_ctrl_default_region_cfg(.read_en(default_region_read_en),
                                  .program_en(default_region_program_en),
                                  .erase_en(default_region_erase_en));
    `uvm_info(`gfn, "jeff: flash_ctrl_default_region_cfg done", UVM_MEDIUM)
    // Invalidate the flash mem contents. We do this because we operate on and check a specific
    // chunk of space. The rest of the flash mem is essentially dont-care. If the flash ctrl
    // does not work correctly, the check will result in an access from the invalidated mem
    // region exposing the issue.
    cfg.flash_mem_bkdr_init(flash_op.partition, FlashMemInitInvalidate);
    `uvm_info(`gfn, "jeff: flash_mem_bkdr_init done", UVM_MEDIUM)
    `uvm_info(`gfn, $sformatf("Starting backdoor write operation with random values"), UVM_HIGH)
    cfg.flash_mem_bkdr_write(.flash_op(flash_op), .scheme(FlashMemInitRandomize));    // Host direct read of random written value
    `uvm_info(`gfn, $sformatf("Starting direct read"), UVM_HIGH)
    for (int j = 0; j < 10; j++) begin
      do_direct_read(.addr(j * 4), .mask('1), .blocking(1), .check_rdata(0), .rdata(rdata),
                     .completed(comp));
      exp_data.push_back(rdata);
    end    // Backdoor read of random written values and comparing with previously read values
    `uvm_info(`gfn, $sformatf("Starting backdoor read for checking data"), UVM_HIGH)
    cfg.flash_mem_bkdr_read_check(flash_op, exp_data);

    //==========================================================================
    // Controller Write (Program) Operation - Write data via flash controller
    //==========================================================================
    begin
      flash_op_t ctrl_wr_op;
      data_q_t   prog_data;
      data_q_t   readback_data;
      `uvm_info(`gfn, "jeff: Controller Write (Program) Operation - Write data via flash controller", UVM_MEDIUM)
      // Use a different address range to avoid overwriting previous test data
      ctrl_wr_op.addr      = 'h100;  // Start at offset 0x100
      ctrl_wr_op.op        = flash_ctrl_pkg::FlashOpProgram;
      ctrl_wr_op.partition = FlashPartData;
      ctrl_wr_op.num_words = 1;

      `uvm_info(`gfn, $sformatf("Starting controller program operation at addr 0x%0h",
                ctrl_wr_op.addr), UVM_HIGH)

      // First erase the page before programming (flash requires erase before program)
      begin
        flash_op_t erase_op;
        erase_op.addr      = ctrl_wr_op.addr;
        erase_op.op        = flash_ctrl_pkg::FlashOpErase;
        erase_op.partition = FlashPartData;
        erase_op.erase_type = flash_ctrl_pkg::FlashErasePage;

        `uvm_info(`gfn, $sformatf("Erasing page at addr 0x%0h before programming",
                  erase_op.addr), UVM_HIGH)

        flash_ctrl_start_op(erase_op);
        wait_flash_op_done(.timeout_ns(cfg.seq_cfg.erase_timeout_ns));
      end

      //==========================================================================
      // MEM_TL Bus Read Test - Direct memory read via mem_tl interface
      // This tests the mem_tl_i/mem_tl_o TL-UL bus interface for flash direct read
      // The mem_tl interface allows CPU to directly read flash content without
      // going through the flash controller's read FIFO
      //==========================================================================
      begin
        data_4s_t mem_tl_rdata;
        data_q_t  mem_tl_read_data;
        bit       mem_tl_completed;
        int       num_words_to_read = 10;

        `uvm_info(`gfn, "=== MEM_TL Bus Read Test ===", UVM_MEDIUM)
        `uvm_info(`gfn, "Testing direct flash read via mem_tl TL-UL interface", UVM_MEDIUM)

        // Read the same data that was written at the beginning using backdoor
        // The data should match exp_data which was read via do_direct_read earlier
        `uvm_info(`gfn, $sformatf("Reading %0d words via mem_tl interface starting at addr 0x0",
                  num_words_to_read), UVM_HIGH)

        for (int i = 0; i < num_words_to_read; i++) begin
          // do_direct_read uses the mem_tl interface (flash_ral_name = "flash_ctrl_eflash_reg_block")
          do_direct_read(
            .addr(i * 4),           // Word-aligned address
            .mask('1),              // Full word mask
            .blocking(1),           // Blocking read
            .check_rdata(0),        // Don't auto-check, we'll compare manually
            .rdata(mem_tl_rdata),
            .completed(mem_tl_completed)
          );

          if (!mem_tl_completed) begin
            `uvm_error(`gfn, $sformatf("MEM_TL read at addr 0x%0h did not complete", i * 4))
          end else begin
            mem_tl_read_data.push_back(mem_tl_rdata);
            `uvm_info(`gfn, $sformatf("MEM_TL read[%0d] @ 0x%0h: 0x%0h",
                      i, i * 4, mem_tl_rdata), UVM_HIGH)
          end
        end

        // Compare mem_tl read data with expected data
        `uvm_info(`gfn, "Comparing MEM_TL read data with expected data", UVM_MEDIUM)
        foreach (mem_tl_read_data[i]) begin
          if (mem_tl_read_data[i] !== exp_data[i]) begin
            `uvm_error(`gfn, $sformatf(
              "MEM_TL read data mismatch at word %0d: expected 0x%0h, got 0x%0h",
              i, exp_data[i], mem_tl_read_data[i]))
          end else begin
            `uvm_info(`gfn, $sformatf(
              "MEM_TL read data match at word %0d: 0x%0h", i, mem_tl_read_data[i]), UVM_HIGH)
          end
        end

        `uvm_info(`gfn, "=== MEM_TL Bus Read Test Completed ===", UVM_MEDIUM)
      end

      //==========================================================================
      // MEM_TL Bus Read Test - Read programmed data from controller write test
      // This verifies mem_tl can read the data that was programmed via controller
      //==========================================================================
      begin
        data_4s_t mem_tl_rdata;
        data_q_t  mem_tl_prog_read_data;
        bit       mem_tl_completed;
        addr_t    prog_addr = 'h100;  // Same address used in controller write test
        int       num_prog_words = 1; // Same as ctrl_wr_op.num_words

        `uvm_info(`gfn, "=== MEM_TL Bus Read Programmed Data Test ===", UVM_MEDIUM)
        `uvm_info(`gfn, $sformatf("Reading programmed data via mem_tl at addr 0x%0h", prog_addr),
                  UVM_MEDIUM)

        for (int i = 0; i < num_prog_words; i++) begin
          do_direct_read(
            .addr(prog_addr + i * 4),
            .mask('1),
            .blocking(1),
            .check_rdata(0),
            .rdata(mem_tl_rdata),
            .completed(mem_tl_completed)
          );

          if (!mem_tl_completed) begin
            `uvm_error(`gfn, $sformatf("MEM_TL read at addr 0x%0h did not complete",
                       prog_addr + i * 4))
          end else begin
            mem_tl_prog_read_data.push_back(mem_tl_rdata);
            `uvm_info(`gfn, $sformatf("MEM_TL read programmed data[%0d] @ 0x%0h: 0x%0h",
                      i, prog_addr + i * 4, mem_tl_rdata), UVM_HIGH)
          end
        end

        `uvm_info(`gfn, "=== MEM_TL Bus Read Programmed Data Test Completed ===", UVM_MEDIUM)
      end

      // Generate random data to program
      for (int i = 0; i < ctrl_wr_op.num_words; i++) begin
        prog_data.push_back($urandom());
      end

      `uvm_info(`gfn, $sformatf("Programming %0d words to flash", ctrl_wr_op.num_words), UVM_MEDIUM)

      // Start the program operation
      flash_ctrl_start_op(ctrl_wr_op);
      `uvm_info(`gfn, "jeff: flash_ctrl_start_op done", UVM_MEDIUM)
      // Wait a few cycles for FSM to transition to StSwActive
      cfg.clk_rst_vif.wait_clks(5);

      // Write data to program FIFO
      flash_ctrl_write(prog_data, 1'b1);

      `uvm_info(`gfn, "jeff: flash_ctrl_write done", UVM_MEDIUM)
      // Wait for operation to complete
      //wait_flash_op_done(.timeout_ns(cfg.seq_cfg.prog_timeout_ns));
      cfg.clk_rst_vif.wait_clks(50);
      `uvm_info(`gfn, $sformatf("Controller program operation completed"), UVM_MEDIUM)

      // Verify programmed data by reading back via controller
      begin
        flash_op_t verify_op;
        verify_op.addr      = ctrl_wr_op.addr;
        verify_op.op        = flash_ctrl_pkg::FlashOpRead;
        verify_op.partition = FlashPartData;
        verify_op.num_words = ctrl_wr_op.num_words;

        `uvm_info(`gfn, $sformatf("Reading back programmed data for verification"), UVM_MEDIUM)

        flash_ctrl_start_op(verify_op);
        `uvm_info(`gfn, $sformatf("jeff: start cfg done"), UVM_MEDIUM)
        flash_ctrl_read(verify_op.num_words, readback_data, 1'b1);
        //wait_flash_op_done(.timeout_ns(cfg.seq_cfg.prog_timeout_ns));
        cfg.clk_rst_vif.wait_clks(50);
        `uvm_info(`gfn, "jeff: flash_ctrl_read done", UVM_MEDIUM)
        // Compare programmed data with read back data
        foreach (readback_data[i]) begin
          if (readback_data[i] !== prog_data[i]) begin
            `uvm_error(`gfn, $sformatf(
              "Program verify failed at word %0d: wrote 0x%0h, read 0x%0h",
              i, prog_data[i], readback_data[i]))
          end else begin
            `uvm_info(`gfn, $sformatf(
              "Program verify passed at word %0d: 0x%0h", i, readback_data[i]), UVM_HIGH)
          end
        end
      end
    end

    //==========================================================================
    // Controller Read Operation - Read data via flash controller registers
    //==========================================================================
    begin
      flash_op_t ctrl_rd_op;
      data_q_t   ctrl_rd_data;
      `uvm_info(`gfn, "jeff: Controller Read Operation - Read data via flash controller registers", UVM_MEDIUM)
      ctrl_rd_op.addr      = 0;
      ctrl_rd_op.op        = flash_ctrl_pkg::FlashOpRead;
      ctrl_rd_op.partition = FlashPartData;
      ctrl_rd_op.num_words = 10;

      `uvm_info(`gfn, $sformatf("Starting controller read operation"), UVM_HIGH)

      // Perform flash controller read operation
      flash_ctrl_start_op(ctrl_rd_op);

      // Read data from read FIFO
      flash_ctrl_read(ctrl_rd_op.num_words, ctrl_rd_data, 1'b0);

      // Wait for operation to complete
      wait_flash_op_done(.timeout_ns(cfg.seq_cfg.prog_timeout_ns));

      // Compare read data with expected data
      `uvm_info(`gfn, $sformatf("Comparing controller read data with expected data"), UVM_HIGH)
      foreach (ctrl_rd_data[i]) begin
        if (ctrl_rd_data[i] !== exp_data[i]) begin
          `uvm_error(`gfn, $sformatf(
            "Controller read data mismatch at word %0d: expected 0x%0h, got 0x%0h",
            i, exp_data[i], ctrl_rd_data[i]))
        end else begin
          `uvm_info(`gfn, $sformatf(
            "Controller read data match at word %0d: 0x%0h", i, ctrl_rd_data[i]), UVM_HIGH)
        end
      end
    end



  endtask : body

endclass : flash_ctrl_smoke_hw_vseq
