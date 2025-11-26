package flash_ahb_pkg;

  // 数据位宽参数，可根据需要覆盖
  parameter int unsigned AHB_DATA_WIDTH = 32;

  typedef struct packed {
    // HCLK domain: master to slave (host to device)
    logic                        hsel;
    logic [AHB_DATA_WIDTH-1:0]   haddr;
    logic [1:0]                  htrans;
    logic                        hwrite;
    logic [2:0]                  hsize;
    //logic [2:0]                  hburst;     // 新增: AHB burst type
    //logic [3:0]                  hprot;      // 新增: protection control
    //logic                        hmastlock;  // 新增: locked transfer
    logic [AHB_DATA_WIDTH-1:0]   hwdata;
    logic                        hready;     // input from bus (previous transfer complete)
  } ahb_h2d_t;

  typedef struct packed {
    // HCLK domain: slave to master (device to host)
    logic [AHB_DATA_WIDTH-1:0]   hrdata;
    logic                        hreadyout;  // transfer done from this slave
    logic                        hresp;      // 简化: 0=OKAY, 1=ERROR (如需 2bit 可自行扩展)
    // 如果需要与部分 AHB 2bit 响应兼容，可改写为:
    // logic [1:0] hresp;
  } ahb_d2h_t;

endpackage : flash_ahb_pkg