module tlul_adapter_ahb
  import tlul_pkg::*;
  import top_pkg::*;
(
  input  logic                      clk_i,
  input  logic                      rst_ni,
  output tlul_pkg::tl_h2d_t         tl_h2d_o,
  input  tlul_pkg::tl_d2h_t         tl_d2h_i,
  input  logic                      hsel_i,
  input  logic [top_pkg::TL_AW-1:0] haddr_i,
  input  logic                      hwrite_i,
  input  logic [1:0]                htrans_i,
  input  logic [2:0]                hsize_i,
  input  logic [2:0]                hburst_i,
  input  logic [top_pkg::TL_DW-1:0] hwdata_i,
  input  logic                      hready_i,
  input  logic                      hmastlock_i,
  input  logic [3:0]                hprot_i,
  output logic [top_pkg::TL_DW-1:0] hrdata_o,
  output logic                      hreadyout_o,
  output logic [1:0]                hresp_o
);

  localparam int unsigned MaskBytes  = top_pkg::TL_DW / 8;
  localparam int unsigned MaskShiftW = (MaskBytes > 1) ? $clog2(MaskBytes) : 1;
  localparam int unsigned MaxSizeVal = (MaskBytes > 1) ? $clog2(MaskBytes) : 0;

  function automatic logic [MaskBytes-1:0] gen_mask(
    input logic [2:0] size,
    input logic [MaskShiftW-1:0] addr);
    logic [MaskBytes-1:0] base;
    logic [MaskShiftW-1:0] lane;
    int unsigned bytes;
    begin
      bytes = 1 << ((size <= MaxSizeVal) ? size : MaxSizeVal);
      if (bytes > MaskBytes) bytes = MaskBytes;
      base = (MaskBytes'(1) << bytes) - MaskBytes'(1);
      lane = addr & ~MaskShiftW'(bytes - 1);
      gen_mask = base << lane;
    end
  endfunction

  logic trans_active;
  assign trans_active = hsel_i & hready_i & htrans_i[1];

  tlul_pkg::tl_h2d_t tl_cmd;
  always_comb begin
    tl_cmd              = '0;
    tl_cmd.a_valid      = trans_active;
    tl_cmd.a_opcode     = hwrite_i ? tlul_pkg::PutFullData : tlul_pkg::Get;
    tl_cmd.a_address    = haddr_i;
    tl_cmd.a_size       = hsize_i;
    tl_cmd.a_mask       = gen_mask(hsize_i, haddr_i[MaskShiftW-1:0]);
    tl_cmd.a_data       = hwdata_i;
    tl_cmd.d_ready      = 1'b1;
  end

  assign tl_h2d_o    = tl_cmd;
  assign hrdata_o    = tl_d2h_i.d_data;
  assign hresp_o     = tl_d2h_i.d_valid ? {tl_d2h_i.d_error, 1'b0} : 2'b00;
  assign hreadyout_o = ~trans_active | tl_d2h_i.d_valid;

  logic unused_sideband;
  assign unused_sideband = hmastlock_i | (|hprot_i) | (|hburst_i);

endmodule
