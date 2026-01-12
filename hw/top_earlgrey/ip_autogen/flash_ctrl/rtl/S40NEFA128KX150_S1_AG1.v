/***********************************************************************************
** DISCLAIMER                                                                     **
**                                                                                **
**   SMIC hereby provides the quality information to you but makes no claims,     **
** promises or guarantees about the accuracy, completeness, or adequacy of the    **
** information herein. The information contained herein is provided on an "AS IS" **
** basis without any warranty, and SMIC assumes no obligation to provide support  **
** of any kind or otherwise maintain the information.                             **
**   SMIC disclaims any representation that the information does not infringe any **
** intellectual property rights or proprietary rights of any third parties.SMIC   **
** makes no other warranty, whether express, implied or statutory as to any       **
** matter whatsoever,including but not limited to the accuracy or sufficiency of  **
** any information or the merchantability and fitness for a particular purpose.   **
** Neither SMIC nor any of its representatives shall be liable for any cause of   **
** action incurred to connect to this service.                                    **
**                                                                                **
** STATEMENT OF USE AND CONFIDENTIALITY                                           **
**                                                                                **
**   The following/attached material contains confidential and proprietary        **
** information of SMIC. This material is based upon information which SMIC        **
** considers reliable, but SMIC neither represents nor warrants that such         **
** information is accurate or complete, and it must not be relied upon as such.   **
** This information was prepared for informational purposes and is for the use    **
** by SMIC's customer only. SMIC reserves the right to make changes in the        **
** information at any time without notice.                                        **
**   No part of this information may be reproduced, transmitted, transcribed,     **
** stored in a retrieval system, or translated into any human or computer         **
** language, in any form or by any means, electronic, mechanical, magnetic,       **
** optical, chemical, manual, or otherwise, without the prior written consent of  **
** SMIC. Any unauthorized use or disclosure of this material is strictly          **
** prohibited and may be unlawful. By accepting this material, the receiving      **
** party shall be deemed to have acknowledged, accepted, and agreed to be bound   **
** by the foregoing limitations and restrictions. Thank you.                      **
************************************************************************************
**  Check tool version:
**  Galaxsim:  Release_23.11.00.r001
** 
************************************************************************************
**  Project : S40NEFA128KX150_S1_AG1 (IP DesignKit)                                
**                                                                                 
************************************************************************************
**  History:                                                                       
**  Version   Date         Author       Description                                
************************************************************************************
**  V0.1      2024/07/25   A.C.         Initial version
** 
***********************************************************************************/
//********************************************************************************
//--------------------------------------------------------------------------------
// Not supports :
//--------------------------------------------------------------------------------
// This model does not support all functions in the data sheet.
//--------------------------------------------------------------------------------
// Error or Warnings :
//--------------------------------------------------------------------------------
// This model will output below messages:
// WARNING  : Unrecommended operation, non-fatal problems, no memory will be
//            affected.
// WARNINGX : Unrecommended operation, non-fatal problems, current address range
//            memory will be set to 'x'.
// ERROR    : Forbidden operation, non-fatal problems, no memory will be affected.
// ERRORX   : Forbidden operation, non-fatal problems, current address range
//            memory will be set to 'x' or only output data will be set to 'x'. 
// FATAL    : Forbidden operation, fatal problems, all memory will be set to 'x'.
//--------------------------------------------------------------------------------
// Macro define information :
//--------------------------------------------------------------------------------
// 1.no_flash_unknown : disable the memory corrupted
// 2.UPF_MODE : uniform power format.
// 3.ARR_CHK : display waring information if main,nvr,rdn,nvrcfg select wrong
//--------------------------------------------------------------------------------
// Load memory : 
//--------------------------------------------------------------------------------
// This model will set Flash memory to all 'FF' on starting at time 0ns.
// If customer want to load their self initial flash content into the flash, 
// need to do as below:
//
// initial 
// begin
//   #1;
//   $readmemh("file_name",<path>.Imain.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Invr.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Irrdn0.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Irrdn1.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Irrdn2.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Irrdn3.mem[,start_addr[,finish_addr]]);
//   $readmemh("file_name",<path>.Invr_cfg.mem[,start_addr[,finish_addr]]);
// end
//================================================================================
// Flash IP top module
//================================================================================

`timescale 1ns / 10ps

primitive main_sel(en,rdn,nvr,nvr_cfg,chpers,blkers);
  input rdn;
  input nvr;
  input nvr_cfg;
  input chpers;
  input blkers;
  output en;

  table
    //  rdn  nvr nvr_cfg chpers blkers :  en
         0    0   0      0        0    :  1;
         ?    ?   0      1        0    :  1;
         ?    0   0      0        1    :  1;
         0    0   1      0        0    :  0;
         0    1   0      0        0    :  0;
         1    0   0      0        0    :  0;
  endtable
endprimitive

primitive nvr_sel(en,rdn,nvr,nvr_cfg,chpers);
  input rdn;
  input nvr;
  input nvr_cfg;
  input chpers;
  output en;

  table
    //  rdn  nvr nvr_cfg chpers :  en
         0    1   0      ?      :  1;
         1    1   0      1      :  1;
         0    0   1      ?      :  0;
         1    0   0      ?      :  0;
         0    0   0      ?      :  0;
  endtable
endprimitive

primitive rdn_sel(en,chpers,rdn,nvr,nvr_cfg);
  input chpers;
  input rdn;
  input nvr;
  input nvr_cfg;
  output en;

  table
     //chpers rdn  nvr nvr_cfg : en
         ?    1    0    0     :  1;
         1    1    1    0     :  1;
         ?    0    0    1     :  0;
         ?    0    1    0     :  0;
         ?    0    0    0     :  0;
  endtable
endprimitive

primitive rdnn_sel(en,chpers,rdnn,rdn_sel);
  input chpers;
  input rdnn;
  input rdn_sel;
  output en;

  table
    //chpers rdnn rdn_sel: en
        0      0       0  :  0;
        0      0       1  :  0;
        0      1       0  :  0;
        0      1       1  :  1;
        1      0       0  :  0;
        1      0       1  :  0;
        1      1       0  :  0;
        1      1       1  :  1;

  endtable
endprimitive

primitive nvr_cfg_sel(en,chpers,rdn,nvr,nvr_cfg);
  input chpers;
  input rdn;
  input nvr;
  input nvr_cfg;
  output en;

  table
    //chpers rdn  nvr nvr_cfg  : en
         0    0    0    1      :  1;
         ?    0    1    0      :  0;
         ?    1    0    0      :  0;
         ?    0    0    0      :  0;
         1    ?    ?    0      :  0;
  endtable
endprimitive


module S40NEFA128KX150_S1_AG1 ( A, DOUT, DIN,DINSEL, CLOCK, RDEN, 
                               NVR, NVR_CFG, LCK_CFG, CEb, WEb,
                               PROG, PROG2, PREPG, ERASE,CHIP,BLOCK,CONFEN,
                               PORb, ARRDN, RECALL,SUPPLYON, DPD, VREAD0, VREAD1,   
                               RETRY,SREAD0, SREAD1,
                               VREF, TMEN, VPP0,VPP1,TM0,
                               CPMPEN, PROGEN, ERASEN, PROGDR, RMPDN,CLNUP, TMBUS, FTBUS, HVBUS, LVBUS 
                               `ifdef UPF_MODE
                               , vdd, vdd11, gnd
                               `endif
                              );

parameter Awidth	=17;
parameter MEMAwidth	=17;
parameter IFRAwidth	=12;//a0-a11
parameter IFRAwidth_real=12;//a0-a11
parameter RDNAwidth	=9; //A0-A6 + sel
parameter RDNAwidth_real=7; //A0-A6
parameter PAGEAwidth	=2;
parameter CONFAwidth	=3;
parameter SECwidth	=7;
parameter YAwidth	=5;
parameter XAwidth	=Awidth-YAwidth;
parameter XAwidth_PRG	=Awidth-YAwidth+1;
parameter DCwidth	=16;
parameter DIwidth	=75;
parameter DINSELwidth	=1;
parameter DOwidth	=150;
parameter BLKAwidth   	=11;//64 blocks
parameter NVRCFGAwidth	=7; //A0-A6

parameter NVR_PROnum	=32; 
parameter ARRDNnum      =4; 
parameter RETRYwidth    =2; 
parameter WORDperSEC	=2**SECwidth; 

parameter TMwidth     	=16;
parameter FTwidth     	=32;
parameter HVwidth     	=4;
parameter LVwidth     	=4;

parameter Trhr		=10_000; 
parameter Trlr		=100; 
parameter Tpus		=500;
parameter Tpds		=100;//-100
parameter Tpup		=1000;
parameter Tpdp		=5;

parameter Tdpdsr    	=100;
parameter Tdpdsw    	=5;
parameter Tdpdh		=10_000;

parameter Vvdd_max      =3.63;
parameter Vvdd_min      =2.25;
parameter Vvdd11_max    =1.21;
parameter Vvdd11_min    =0.99;

parameter Tckh         	=3;
parameter Tckl         	=3;
parameter Toh           =0.1;
parameter Tms          	=5_000;
parameter Tacc          =20;
parameter Tacc_vread    =70;
parameter Tacc_recall   =70;
parameter Tacc_conf     =20;
//parameter tTACC          =200;

parameter Tcfl          =5_000;
parameter Tcfs          =2;//-2
parameter Tconfen       =100;
parameter Tcfh          =30;
parameter Twfs          =2;//-2
parameter Twfh          =30;
parameter Tcfrds        =10;
parameter Tcfrdh        =10;

parameter Tws   	=5;
parameter Twh   	=5;
parameter Talign	=5;
parameter Talign_CEb    =5; 

parameter Tprogmin 	=8_000;
parameter Tprogmax 	=10_000;
parameter Tpgsmin 	=8_000;
parameter Tpgsmax 	=10_000;

parameter Tprepgmin     =2_500;
parameter Tprepgmax     =3_500;
parameter Tprepgsmin    =8_000;
parameter Tprepgsmax    =10_000;

parameter Terasemin     	=16_000_000;	//single sector/block erase
parameter Terasemax     	=20_000_000;
parameter Tscemin 		=16_000_000;	//chip erase
parameter Tscemax 		=20_000_000;
parameter Terasemin_retry	=800_000;	//sector/block erase retry
parameter Terasemax_retry 	=1_000_000;

parameter Trw		=100;
parameter Thv		=1_500_000;
parameter Trcv_pg	=8_000;  //prog
parameter Trcv_sce	=50_000; //sector
parameter Trcv_blk	=50_000; //block
parameter Trcv_er	=200_000;//chip

parameter MAXwidth	    ={(Awidth){1'b1}};
parameter MAX_ADDR_MAIN	    ={(MEMAwidth){1'b1}};
parameter MAX_ADDR_NVR      ={(IFRAwidth){1'b1}};
parameter MAX_ADDR_RDN	    ={(RDNAwidth_real){1'b1}};
parameter MAX_ADDR_NVR_CFG  ={(NVRCFGAwidth){1'b1}};

input [Awidth-1:0] A;
input [DIwidth-1:0] DIN;
input DINSEL;
output [DOwidth-1:0] DOUT;
input CLOCK;
input RDEN;
input NVR;
input CEb;
input NVR_CFG;
input LCK_CFG;
input WEb;
input PROG;
input PROG2;
input PREPG;
input ERASE;
input BLOCK;
input CHIP;
input CONFEN;
input PORb;
input [ARRDNnum-1:0] ARRDN;
input RECALL;
input DPD;
input VREAD0;
input VREAD1;
input [RETRYwidth-1:0] RETRY;
input VREF;
input TMEN;
inout VPP0; 
inout VPP1; 
inout TM0;
input SUPPLYON;
input SREAD0;
input SREAD1;

output [TMwidth-1:0]  TMBUS ;
output [FTwidth-1:0]  FTBUS ;
output  CPMPEN ;
output  PROGEN ;
output  ERASEN ;
output  PROGDR ;
output  RMPDN  ;
output  CLNUP  ;

inout [HVwidth-1:0]  HVBUS ;
inout [LVwidth-1:0]  LVBUS ;

wire [HVwidth-1:0] HVBUS;
wire [LVwidth-1:0] LVBUS;

`ifdef POWERPINS
input vdd;
input vdd11;
input gnd;
`endif

`ifdef UPF_MODE
  import UPF::* ;
  input UPF::supply_net_type vdd;
  input UPF::supply_net_type vdd11;
  input UPF::supply_net_type gnd; 
  wire vdd_flag,vdd11_flag,pwr_ok;
  assign vdd_flag = ((UPF::get_supply_on_state(vdd)===1'b1) && (UPF::get_supply_voltage (vdd) >=Vvdd_min) && (UPF::get_supply_voltage (vdd) <= Vvdd_max));
  assign vdd11_flag = ((UPF::get_supply_on_state(vdd11)===1'b1) && (UPF::get_supply_voltage (vdd11) >=Vvdd11_min) && (UPF::get_supply_voltage (vdd11) <= Vvdd11_max));
`else
  wire vdd_flag = 1'b1;
  wire vdd11_flag = 1'b1;
  wire pwr_ok = SUPPLYON;  //1'b1;
`endif

wire VPP0,VPP1;
assign TM0=1'bz;
wire TM1;
assign TM1=1'b0;
reg PULSE; initial PULSE =0;

reg [DOwidth-1:0] DOUT_reg; initial DOUT_reg=0;
reg sen_clk;initial sen_clk=0;

wire pwroff_flag = ~SUPPLYON && ~PORb;

reg [TMwidth-1:0]  TMBUS_reg ;
reg [FTwidth-1:0]  FTBUS_reg ;
reg  CPMPEN_reg ;
reg  PROGEN_reg ;
reg  ERASEN_reg ;
reg  RMPDN_reg  ;
reg  CLNUP_reg  ;
reg  PROGDR_reg;
bufif0 Ibuf_progen  (PROGEN , PROGEN_reg , pwroff_flag); 
bufif0 Ibuf_cpmpen  (CPMPEN , CPMPEN_reg , pwroff_flag); 
bufif0 Ibuf_erasen  (ERASEN , ERASEN_reg , pwroff_flag);
bufif0 Ibuf_progdr  (PROGDR , PROGDR_reg , pwroff_flag);
bufif0 Ibuf_rmpdn   (RMPDN  , RMPDN_reg  , pwroff_flag);
bufif0 Ibuf_clnup   (CLNUP  , CLNUP_reg  , pwroff_flag);
bufif0 Ibuf_tmbus[TMwidth-1:0]   (TMBUS  , TMBUS_reg  , pwroff_flag);
bufif0 Ibuf_ftbus[FTwidth-1:0]   (FTBUS  , FTBUS_reg  , pwroff_flag);

//================================================================================
// Internal signals
//================================================================================
//global signals
parameter error_allow_time=50;
reg error_allow_flag; initial error_allow_flag = 0;
always @(pwr_ok) begin
  if (pwr_ok) begin
    #(error_allow_time);
    error_allow_flag = 1;
  end
  else begin
    #1;
    error_allow_flag = 0;
  end
end

wire opread          =~CEb &&  WEb && ~DPD  && RDEN     && ~PROG2 && ~PROG && ~ERASE  && ~CHIP && PORb && ~CONFEN && pwr_ok && ~BLOCK && SUPPLYON ; 
wire opread_conf     =~CEb &&  WEb && ~DPD  && RDEN     && ~PROG2 && ~PROG && ~ERASE  &&          PORb &&  CONFEN && pwr_ok           && SUPPLYON ;
wire opread_all      =~CEb &&  WEb && ~DPD  && RDEN     && ~PROG2 && ~PROG && ~ERASE  && ~CHIP && PORb &&            pwr_ok && ~BLOCK && SUPPLYON ;
wire opread_req      =~CEb &&  WEb && ~DPD              && ~PROG2 && ~PROG && ~ERASE  && ~CHIP && PORb && ~CONFEN && pwr_ok && ~BLOCK && SUPPLYON ;
wire opread_req_all  =~CEb &&  WEb && ~DPD              && ~PROG2 && ~PROG && ~ERASE  && ~CHIP && PORb            && pwr_ok && ~BLOCK && SUPPLYON ;

wire  opprog          =~CEb && ~WEb && ~DPD   &&  PROG2 &&  PROG && ~ERASE && ~CHIP && ~BLOCK && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ;
wire #(0, 0.1) opprog_req      =~CEb         && ~DPD             &&  PROG && ~ERASE && ~CHIP && ~BLOCK && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ;
wire  opprog_req_nodelay      =~CEb         && ~DPD             &&  PROG && ~ERASE && ~CHIP && ~BLOCK && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ;
wire #(0, 0.1) opprog_seq_req  =~CEb         && ~DPD   &&  PROG2          && ~ERASE && ~CHIP && ~BLOCK && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;

wire #(0,0.2)tm_opprog           =~CEb && ~WEb && ~DPD   &&  PROG2 &&  PROG && ~ERASE && ~CHIP && PORb && ~CONFEN && ~RECALL && pwr_ok && TMEN && SUPPLYON ; //testmode
wire #(0,0.2)tm_operase          =~CEb && ~WEb && ~DPD   && ~PREPG && ~PROG2 && ~PROG &&  ERASE && PORb && ~CONFEN && ~RECALL && pwr_ok && TMEN && SUPPLYON ; //testmode

//cant support erase in testmode
wire  operase         =~CEb && ~WEb && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE          && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ; //testmode
wire #(0, 0.2) operase_req     =~CEb         && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE          && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ; //testmode
wire operase_req_nodelay     =~CEb         && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE          && PORb && ~CONFEN && ~RECALL && pwr_ok && ~TMEN && SUPPLYON ; //testmode
wire operase_sec_req =~CEb         && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE && ~CHIP && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;//only for checking Tws/Twh in specify block
wire operase_req_nvr =~CEb         && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE &&  NVR  && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;//only for checking Tws/Twh in specify block
wire operase_req_rdn =~CEb         && ~DPD && ~PREPG  && ~PROG2 && ~PROG &&  ERASE && ~NVR  && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;//only for checking Tws/Twh in specify block
wire prg             =~CEb && ~WEb && ~DPD && ~PREPG && PROG  && ~ ERASE         && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;
wire prg_ers_req     =~CEb &&         ~DPD           && (PROG || ERASE)          && PORb && ~CONFEN && ~RECALL && pwr_ok && SUPPLYON ;//only for check "BOTH PROG=1&ERASE=1"

wire opconf         = ~CEb && ~WEb && ~DPD  && ~PREPG   && ~PROG2 && ~PROG && ~ERASE  && PORb &&  CONFEN && ~TMEN && pwr_ok && SUPPLYON ; //no config mode
wire opconf_req     = ~CEb         && ~DPD  && ~PREPG   && ~PROG2 && ~PROG && ~ERASE && PORb             && ~TMEN && pwr_ok && SUPPLYON ;
wire opconf_rd      = ~CEb &&  WEb && ~DPD  && ~PREPG   && ~PROG2 && ~PROG && ~ERASE  && PORb &&  CONFEN && ~TMEN && pwr_ok && SUPPLYON ;
wire opconf_rd_req      = ~CEb &&  WEb && ~DPD  && ~PROG2 && ~PROG && ~ERASE && RDEN && PORb && ~TMEN && pwr_ok && SUPPLYON ;

wire chip_rdy_glb   =~CEb && ~DPD  && PORb &&  pwr_ok && ~TMEN && SUPPLYON ;
wire rdy_operase_4prgers     = chip_rdy_glb  &&  ERASE && SUPPLYON;

wire norl_read_flag     = ~RECALL && ~SREAD0 && ~SREAD1  && ~VREAD0 && ~VREAD1   && ~CONFEN && ~TMEN && SUPPLYON && sen_clk ;
wire vread_read_flag    = ~RECALL && ~SREAD0 && ~SREAD1  &&  (VREAD0 || VREAD1)  && ~CONFEN && ~TMEN && SUPPLYON && sen_clk ;
wire sread_read_flag    = ~RECALL && (SREAD0 || SREAD1)  && ~VREAD0 && ~VREAD1   && ~CONFEN && ~TMEN && SUPPLYON && sen_clk ;
wire recall_read_flag   =  RECALL && ~SREAD0 && ~SREAD1  && ~VREAD0 && ~VREAD1   && ~CONFEN && ~TMEN && SUPPLYON && sen_clk ;
wire conf_read_flag     =  CONFEN&& ~TMEN && SUPPLYON && sen_clk;
wire testmode_read_flag =  TMEN && sen_clk && SUPPLYON ; //testmode
wire prog_ers_req_chk = PORb && ~CONFEN && ~DPD && ~RECALL && ~TMEN && pwr_ok && SUPPLYON ;
wire prg_ers    =~CEb && ~WEb && ~DPD && PROG && PORb && ~CONFEN && ~RECALL && pwr_ok  && ~TMEN && SUPPLYON;
wire #(0,0.1) opprog_req_chk      =~CEb         && ~DPD  &&  PROG && ~ERASE && ~CHIP && PORb   && ~RECALL&& ~CONFEN  && pwr_ok && ~TMEN && SUPPLYON ; //testmode

wire secsel= ~CHIP && ~BLOCK;
wire chpsel=  CHIP && ~BLOCK;
wire blksel= ~CHIP &&  BLOCK;
wire blksel_ifr=0;

wire chpers = operase_req && chpsel;
wire blkers = operase_req && blksel;
wire secers = operase_req && secsel;

wire arrdn_error_flag;
wire nvr_cfg_error_flag;
wire nvr_error_flag;

reg nvr_lat; initial nvr_lat = 0;
reg nvr_cfg_lat; initial nvr_cfg_lat = 0;
reg [ARRDNnum-1:0] rrdn_lat; initial rrdn_lat = 0;
wire [ARRDNnum-1:0] rrdn_en;

wire arrdn_sel,nvr_en,nvr_cfg_en;
always @(posedge CLOCK or negedge opread_req)
begin
  if (opread || ~opread_req) begin
    nvr_lat  = NVR;
    rrdn_lat = ARRDN;
    nvr_cfg_lat = NVR_CFG;
  end
end

wire lck_cfg = LCK_CFG;
assign arrdn_sel = opread_req ? (|rrdn_lat) : (|ARRDN);    
assign nvr_en = opread_req ? nvr_lat : NVR;
assign rrdn_en = opread_req ? rrdn_lat : ARRDN;
assign nvr_cfg_en = opread_req ? nvr_cfg_lat : NVR_CFG;

wire main_sel,nvr_sel,nvr_cfg_sel,rdn_sel,rdn0_sel,rdn1_sel,rdn2_sel,rdn3_sel;
main_sel (main_sel,arrdn_sel,nvr_en,nvr_cfg_en,chpers,blkers);
nvr_sel  (nvr_sel,arrdn_sel,nvr_en,nvr_cfg_en,chpers);
nvr_cfg_sel  (nvr_cfg_sel,chpers,arrdn_sel,nvr_en,nvr_cfg_en);
rdn_sel  (rdn_sel,chpers,arrdn_sel,nvr_en,nvr_cfg_en);
rdnn_sel (rdn0_sel,chpers,rrdn_en[0],rdn_sel);
rdnn_sel (rdn1_sel,chpers,rrdn_en[1],rdn_sel);
rdnn_sel (rdn2_sel,chpers,rrdn_en[2],rdn_sel);
rdnn_sel (rdn3_sel,chpers,rrdn_en[3],rdn_sel);

wire rdnm_sel = (arrdn_error_flag==1)? (((chpers||blkers) && ~nvr_cfg_en)? 1 : 0) : 1; //don't support more than 1bit in ARRDN[n] except chip/block erase
//wire nvrblk_sel = (nvr_error_flag==1)? 1'b0 : 1'b1;                                  //Try to keep datas in NVR arrary remains no changed during block erase

wire mainen  = ~CEb && main_sel && pwr_ok && SUPPLYON;
wire infren  = ~CEb && nvr_sel  && ~BLOCK && pwr_ok && SUPPLYON;
//wire infren  = ~CEb && nvr_sel  && nvrblk_sel && pwr_ok && SUPPLYON;                 //Try to keep datas in NVR arrary remains no changed during block erase 
wire rrdnen0 = ~CEb && rdn0_sel && rdnm_sel && pwr_ok && SUPPLYON;
wire rrdnen1 = ~CEb && rdn1_sel && rdnm_sel && pwr_ok && SUPPLYON;
wire rrdnen2 = ~CEb && rdn2_sel && rdnm_sel && pwr_ok && SUPPLYON;
wire rrdnen3 = ~CEb && rdn3_sel && rdnm_sel && pwr_ok && SUPPLYON;
wire rrdnen  = rrdnen0 || rrdnen1||rrdnen2 || rrdnen3;
wire conf_en = ~CEb && CONFEN  && pwr_ok && SUPPLYON;
wire nvr_cfgen  = ~CEb && nvr_cfg_sel && ~BLOCK && pwr_ok && SUPPLYON;
wire nvr_cfg_recall = RECALL && ~VREAD0 && ~VREAD1  && ~SREAD0 && ~SREAD1 && ~TMEN && ~NVR && ~ARRDN && NVR_CFG && pwr_ok && SUPPLYON;

wire [NVR_PROnum-1:0] NVR_PRO = 'h0;
wire [IFRAwidth-YAwidth-1:0] XADD_nvr=A[IFRAwidth-1:YAwidth];
wire [RDNAwidth-YAwidth-1:0] XADD_rdn=A[RDNAwidth-1:YAwidth];
wire [YAwidth-1:0] YADD=A[YAwidth-1:0];

reg [Awidth-1:0] addr; initial addr=0;
//reg [(Awidth+DINSELwidth)-1:0] addr; initial addr=0;
wire [MEMAwidth-1:0] memaddr=addr[MEMAwidth-1:0];
wire [IFRAwidth-1:0] ifraddr=addr[IFRAwidth_real-1:0];
wire [RDNAwidth_real-1:0] rdnaddr=addr[RDNAwidth_real-1:0];
wire [NVRCFGAwidth-1:0] nvrcfgaddr=addr[NVRCFGAwidth-1:0];
wire [BLKAwidth-1:0] blkaddr=addr[BLKAwidth-1:0];

wire [Awidth-1:0]  ADD=A;
wire [XAwidth-1:0] XADD=A[Awidth-1:YAwidth];
wire [IFRAwidth-YAwidth-1:0] IFRXADD=A[IFRAwidth-1:YAwidth];
//wire [RDNAwidth-YAwidth-1:0] RDNXADD=A[RDNAwidth-1:YAwidth];
wire [RDNAwidth_real-YAwidth-1:0] RDNXADD=A[RDNAwidth_real-1:YAwidth];

wire thvchk_mainen = mainen && ~TMEN;         //testmode
wire thvchk_infren = infren && ~TMEN;         //testmode
wire thvchk_rrdnen0 = rrdnen0 && ~TMEN;       //testmode
wire thvchk_rrdnen1 = rrdnen1 && ~TMEN;       //testmode
wire thvchk_rrdnen2 = rrdnen2 && ~TMEN;       //testmode
wire thvchk_rrdnen3 = rrdnen3 && ~TMEN;       //testmode
wire TMENb = ~TMEN && PORb && SUPPLYON;  //testmode
wire chk_en = PORb && ~CEb && SUPPLYON;
wire chk_conf = PORb && ~CEb & ~WEb && SUPPLYON;
wire CE      = ~TMEN && ~CEb && PORb && SUPPLYON;
wire CE_chip = CE && CHIP   && (!BLOCK) && SUPPLYON;
wire CE_sec  = CE && (!CHIP) && SUPPLYON;

wire [DIwidth-1:0] Din=DIN;
wire [DOwidth-1:0] Dout_bus;
wire [DCwidth-1:0] Dout_conf;
wire [(2**(MEMAwidth-SECwidth))-1:0] unprot_sector_main = {2**(MEMAwidth-SECwidth){1'b1}}; 
wire [NVR_PROnum-1:0] unprot_sector_infr = {NVR_PROnum{1'b1}};  //{NVR_PROnum{1'b1}}; 
wire unprot_sector_rrdn0 = 1'b1; 
wire unprot_sector_rrdn1 = 1'b1; 
wire unprot_sector_rrdn2 = 1'b1; 
wire unprot_sector_rrdn3 = 1'b1; 
wire unprot_sector_nvr_cfg   = LCK_CFG ? 1'b0 : 1'b1; 

reg opfread_tmp; initial opfread_tmp=0;
always @(posedge CLOCK)
begin
  if (opread_req &&  RDEN ) begin  //testmode
    opfread_tmp = 1;
  end
  else
  begin
    opfread_tmp = 0;
  end
end

wire opfread_ck = opfread_tmp&& ~TMEN ;//testmode
wire opfread_ck_conf = opfread_tmp&&CONFEN&& ~TMEN ;//testmode
wire opfread_req_ck = opread_req_all&& ~TMEN ;//testmode

reg opfread_all_tmp; initial opfread_all_tmp=0;
always @(posedge CLOCK)
begin
  if (opread_req_all &&  RDEN ) begin  //testmode
    opfread_all_tmp = 1;
  end
  else
  begin
    opfread_all_tmp = 0;
  end
end

wire opfread_all_ck = opfread_all_tmp&& ~TMEN ;//testmode
wire #(0,0.1) opfread_all_clk_ck = opfread_all_tmp&& ~TMEN;
//wire opfread_all_req_ck = opread_req_all&& ~TMEN ;//testmode

reg [2:0] FLASH_ID;initial FLASH_ID=0;
task set_flash_id;
  input [2:0] num;
  begin
     FLASH_ID=num;
	 if(num>8)
     $display ("%.2fns %m#\n FLASH ID must be during 0 and 7,the set ID value is  [%d].\n",$realtime,num);
	 else
    $display ("%.2fns %m#\n connect FLASH ID is [%d].\n",$realtime,num);
  end	 
endtask

//memory corrupt flag
reg op_termination; initial op_termination=0;

always @(negedge PROG or negedge ERASE or negedge PORb or negedge pwr_ok)
begin
  op_termination=0;
end

reg DPD_check=1;

event dpd_chk;
always @(negedge DPD or posedge PORb ) begin
   disable dpd_process;
  ->dpd_chk;
end
always @(dpd_chk) begin
  if(PORb) begin : dpd_process
    DPD_check =0;
    #20000  DPD_check =1;
  end
end

wire opfread_ck_dpd = opfread_ck && DPD_check;

`ifdef IP
`undef IP
`endif

`define IP S40NEFA128KX150_S1_AG1

//integer  i;
integer  error_index;
integer  error_index_addrchk;
integer  error_index_setconf;
integer  error_index_trwchk;
integer  error_index_vrefctrl;
integer  error_index_dpdctrl;
integer  error_index_poweron;
integer  error_index_thvchk;
integer  error_index_thvchk_nvr;
integer  error_index_thvchk_half;
integer  error_index_prg_ers_chk;
integer  error_index_vdd_chk;
integer  error_index_tprogchk;
integer  error_index_terasechk;
integer  error_index_readchk;
integer  error_index_retryvalue_chk;
integer  error_index_tpuchk;
integer  error_index_tonwaitchk;
//integer  error_index_rdchk;
integer  error_index_ARRDN_chk;
integer  error_index_Tonh_chk;
integer  error_index_webpulse_chk;
integer  error_index_flashcore;
integer  error_index_flashcore_half;
integer  error_index_nvr_cfg_chk;
integer  error_index_nvr_chk;
integer  error_index_dpdsr_chk;
integer  error_index_dpdsw_chk;
integer  error_index_tm_flashcore;
integer  error_index_tm_flashcore_half;

//current address
`define CUR_ERR 0
//whole sector
`define SEC_ERR 1
//current range (sector/block/chip)
`define RNG_ERR 2
//whole array
`define ALL_ERR 3

//--------------------------------------------------------------------------------
// notify register define and initial
//--------------------------------------------------------------------------------
reg notifier_Tckl;	    initial notifier_Tckl=0;
reg notifier_Tckh;	    initial notifier_Tckh=0;
reg notifier_Tck;	    initial notifier_Tck=0;
//reg notifier_Tconfen;	    initial notifier_Tconfen=0;
reg notifier_Tcfh;	    initial notifier_Tcfh=0;
reg notifier_Twfh;	    initial notifier_Twfh=0;
reg notifier_Tcrc;	    initial notifier_Tcrc=0; 
reg notifier_Tcrm;	    initial notifier_Tcrm=0; 
reg notifier_Tas;	    initial notifier_Tas=0;
reg notifier_Tah;	    initial notifier_Tah=0;
reg notifier_Tcfrds;	    initial notifier_Tcfrds=0;
reg notifier_Tcfrdh;	    initial notifier_Tcfrdh=0;
reg notifier_Tms;	    initial notifier_Tms=0;
reg notifier_Tmh;	    initial notifier_Tmh=0;
reg notifier_Tws;           initial notifier_Tws=0;
reg notifier_Twh;           initial notifier_Twh=0;
reg notifier_Tnvs;	    initial notifier_Tnvs=0;
reg notifier_Tads;	    initial notifier_Tads=0;
reg notifier_Tadh;	    initial notifier_Tadh=0;
//reg notifier_Tpgs;	    initial notifier_Tpgs=0;
reg notifier_Tpgh;	    initial notifier_Tpgh=0;
//reg notifier_Tprepgs;     initial notifier_Tprepgs=0;
reg notifier_Tprepgh;       initial notifier_Tprepgh=0;
reg notifier_Trcv_er;	    initial notifier_Trcv_er=0;
reg notifier_Trcv_ser;	    initial notifier_Trcv_ser=0;
reg notifier_Trcv_pg;	    initial notifier_Trcv_pg=0;
//reg notifier_Tons;	    initial notifier_Tons=0;
//reg notifier_Tonh;	    initial notifier_Tonh=0;
//reg notifier_Tcfg;        initial notifier_Tcfg=0;
reg notifier_Twebs;         initial notifier_Twebs=0;
//reg notifier_vrefchk;	initial notifier_vrefchk=0;

//--------------------------------------------------------------------------------
// Specify block
//--------------------------------------------------------------------------------
specify
  specparam Tol_spec		  = 5;
 // specparam Tscan_spec            = 9;
  specparam Tckh_spec		  = 3;
  specparam Tckl_spec		  = 3;
  specparam Tck_spec		  = 10;
  specparam Tas_spec		  = 1;
  specparam Tah_spec		  = 1;
  specparam Tcfrds_spec		  = 10;
  specparam Tcfrdh_spec           = 10;
  specparam Toh_spec		  = 0.1;
  specparam Tms_spec		  = 5_000;
  specparam Tmh_spec		  = 100;
  specparam Tnvs_spec		  = 4_000;
  specparam Tadh_spec		  = 15;
  specparam Tads_spec		  = 15;
//  specparam Tpgs_spec		  = 8_000;
  specparam Tpgh_spec		  = 15;
//  specparam Tprepgs_spec	  = 5_000;
  specparam Tprepgh_spec	  = 15;
  specparam Trcv_er_spec	  = 200_000;
  specparam Trcv_ser_spec	  = 50_000;
  specparam Trcv_pg_spec	  = 8_000;
  specparam Tacc_recall_spec  	  = 70;
  specparam Tacc_vread_spec	  = 70;
  specparam Tacc_sread_spec	  = 20;
  specparam Tacc_spec		  = 20;
  specparam Tcfh_spec		  = 30;
  specparam Twfh_spec		  = 30;
//  specparam Tconfen_spec	  = 100; 
  specparam Tacc_conf_spec     	  = 20;
  specparam Tws_spec        	  = 5;
  specparam Twh_spec         	  = 5;
  specparam Tcrc_spec       	  = 1;
  specparam Tcrm_spec       	  = 1;
//  specparam Ttacc_spec	  = 500; //testmode 
//  specparam Awidth_spec 	  = 17; 
//  specparam YAwidth_spec 	  = 5; 
  specparam Twebs_spec            = 100;

//--------------------------------------------------------------------------------
// Specify output delay
//--------------------------------------------------------------------------------
  if (norl_read_flag) (posedge CLOCK *> (DOUT[149] : DOUT_reg[149])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[148] : DOUT_reg[148])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[147] : DOUT_reg[147])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[146] : DOUT_reg[146])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[145] : DOUT_reg[145])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[144] : DOUT_reg[144])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[143] : DOUT_reg[143])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[142] : DOUT_reg[142])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[141] : DOUT_reg[141])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[140] : DOUT_reg[140])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[139] : DOUT_reg[139])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[138] : DOUT_reg[138])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[137] : DOUT_reg[137])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[136] : DOUT_reg[136])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[135] : DOUT_reg[135])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[134] : DOUT_reg[134])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[133] : DOUT_reg[133])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[132] : DOUT_reg[132])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[131] : DOUT_reg[131])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[130] : DOUT_reg[130])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[129] : DOUT_reg[129])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[128] : DOUT_reg[128])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[127] : DOUT_reg[127])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[126] : DOUT_reg[126])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[125] : DOUT_reg[125])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[124] : DOUT_reg[124])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[123] : DOUT_reg[123])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[122] : DOUT_reg[122])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[121] : DOUT_reg[121])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[120] : DOUT_reg[120])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[119] : DOUT_reg[119])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[118] : DOUT_reg[118])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[117] : DOUT_reg[117])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[116] : DOUT_reg[116])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[115] : DOUT_reg[115])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[114] : DOUT_reg[114])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[113] : DOUT_reg[113])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[112] : DOUT_reg[112])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[111] : DOUT_reg[111])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[110] : DOUT_reg[110])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[109] : DOUT_reg[109])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[108] : DOUT_reg[108])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[107] : DOUT_reg[107])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[106] : DOUT_reg[106])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[105] : DOUT_reg[105])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[104] : DOUT_reg[104])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[103] : DOUT_reg[103])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[102] : DOUT_reg[102])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[101] : DOUT_reg[101])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[100] : DOUT_reg[100])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[99] : DOUT_reg[99])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[98] : DOUT_reg[98])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[97] : DOUT_reg[97])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[96] : DOUT_reg[96])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[95] : DOUT_reg[95])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[94] : DOUT_reg[94])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[93] : DOUT_reg[93])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[92] : DOUT_reg[92])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[91] : DOUT_reg[91])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[90] : DOUT_reg[90])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[89] : DOUT_reg[89])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[88] : DOUT_reg[88])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[87] : DOUT_reg[87])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[86] : DOUT_reg[86])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[85] : DOUT_reg[85])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[84] : DOUT_reg[84])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[83] : DOUT_reg[83])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[82] : DOUT_reg[82])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[81] : DOUT_reg[81])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[80] : DOUT_reg[80])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[79] : DOUT_reg[79])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[78] : DOUT_reg[78])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[77] : DOUT_reg[77])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[76] : DOUT_reg[76])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[75] : DOUT_reg[75])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[74] : DOUT_reg[74])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[73] : DOUT_reg[73])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[72] : DOUT_reg[72])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[71] : DOUT_reg[71])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[70] : DOUT_reg[70])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[69] : DOUT_reg[69])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[68] : DOUT_reg[68])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[67] : DOUT_reg[67])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[66] : DOUT_reg[66])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[65] : DOUT_reg[65])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[64] : DOUT_reg[64])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[63] : DOUT_reg[63])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[62] : DOUT_reg[62])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[61] : DOUT_reg[61])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[60] : DOUT_reg[60])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[59] : DOUT_reg[59])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[58] : DOUT_reg[58])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[57] : DOUT_reg[57])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[56] : DOUT_reg[56])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[55] : DOUT_reg[55])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[54] : DOUT_reg[54])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[53] : DOUT_reg[53])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[52] : DOUT_reg[52])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[51] : DOUT_reg[51])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[50] : DOUT_reg[50])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[49] : DOUT_reg[49])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[48] : DOUT_reg[48])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[47] : DOUT_reg[47])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[46] : DOUT_reg[46])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[45] : DOUT_reg[45])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[44] : DOUT_reg[44])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[43] : DOUT_reg[43])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[42] : DOUT_reg[42])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[41] : DOUT_reg[41])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[40] : DOUT_reg[40])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[39] : DOUT_reg[39])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[38] : DOUT_reg[38])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[37] : DOUT_reg[37])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[36] : DOUT_reg[36])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[35] : DOUT_reg[35])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[34] : DOUT_reg[34])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[33] : DOUT_reg[33])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[32] : DOUT_reg[32])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[31] : DOUT_reg[31])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[30] : DOUT_reg[30])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[29] : DOUT_reg[29])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[28] : DOUT_reg[28])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[27] : DOUT_reg[27])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[26] : DOUT_reg[26])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[25] : DOUT_reg[25])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[24] : DOUT_reg[24])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[23] : DOUT_reg[23])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[22] : DOUT_reg[22])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[21] : DOUT_reg[21])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[20] : DOUT_reg[20])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[19] : DOUT_reg[19])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[18] : DOUT_reg[18])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[17] : DOUT_reg[17])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[16] : DOUT_reg[16])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[15] : DOUT_reg[15])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[14] : DOUT_reg[14])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[13] : DOUT_reg[13])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[12] : DOUT_reg[12])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[11] : DOUT_reg[11])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[10] : DOUT_reg[10])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[9] : DOUT_reg[9])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[8] : DOUT_reg[8])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[7] : DOUT_reg[7])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[6] : DOUT_reg[6])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[5] : DOUT_reg[5])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[4] : DOUT_reg[4])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[3] : DOUT_reg[3])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[2] : DOUT_reg[2])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[1] : DOUT_reg[1])) = (Tacc_spec,Tacc_spec,Toh_spec);
  if (norl_read_flag) (posedge CLOCK *> (DOUT[0] : DOUT_reg[0])) = (Tacc_spec,Tacc_spec,Toh_spec);

  if (vread_read_flag) (posedge CLOCK *> (DOUT[149] : DOUT_reg[149])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[148] : DOUT_reg[148])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[147] : DOUT_reg[147])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[146] : DOUT_reg[146])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[145] : DOUT_reg[145])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[144] : DOUT_reg[144])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[143] : DOUT_reg[143])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[142] : DOUT_reg[142])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[141] : DOUT_reg[141])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[140] : DOUT_reg[140])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[139] : DOUT_reg[139])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[138] : DOUT_reg[138])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[137] : DOUT_reg[137])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[136] : DOUT_reg[136])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[135] : DOUT_reg[135])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[134] : DOUT_reg[134])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[133] : DOUT_reg[133])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[132] : DOUT_reg[132])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[131] : DOUT_reg[131])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[130] : DOUT_reg[130])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[129] : DOUT_reg[129])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[128] : DOUT_reg[128])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[127] : DOUT_reg[127])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[126] : DOUT_reg[126])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[125] : DOUT_reg[125])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[124] : DOUT_reg[124])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[123] : DOUT_reg[123])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[122] : DOUT_reg[122])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[121] : DOUT_reg[121])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[120] : DOUT_reg[120])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[119] : DOUT_reg[119])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[118] : DOUT_reg[118])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[117] : DOUT_reg[117])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[116] : DOUT_reg[116])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[115] : DOUT_reg[115])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[114] : DOUT_reg[114])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[113] : DOUT_reg[113])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[112] : DOUT_reg[112])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[111] : DOUT_reg[111])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[110] : DOUT_reg[110])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[109] : DOUT_reg[109])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[108] : DOUT_reg[108])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[107] : DOUT_reg[107])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[106] : DOUT_reg[106])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[105] : DOUT_reg[105])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[104] : DOUT_reg[104])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[103] : DOUT_reg[103])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[102] : DOUT_reg[102])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[101] : DOUT_reg[101])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[100] : DOUT_reg[100])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[99]   : DOUT_reg[99])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[98]   : DOUT_reg[98])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[97]   : DOUT_reg[97])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[96]   : DOUT_reg[96])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[95]   : DOUT_reg[95])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[94]   : DOUT_reg[94])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[93]   : DOUT_reg[93])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[92]   : DOUT_reg[92])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[91]   : DOUT_reg[91])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[90]   : DOUT_reg[90])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[89]   : DOUT_reg[89])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[88]   : DOUT_reg[88])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[87]   : DOUT_reg[87])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[86]   : DOUT_reg[86])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[85]   : DOUT_reg[85])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[84]   : DOUT_reg[84])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[83]   : DOUT_reg[83])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[82]   : DOUT_reg[82])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[81]   : DOUT_reg[81])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[80]   : DOUT_reg[80])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[79]   : DOUT_reg[79])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[78]   : DOUT_reg[78])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[77]   : DOUT_reg[77])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[76]   : DOUT_reg[76])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[75]   : DOUT_reg[75])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[74]   : DOUT_reg[74])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[73]   : DOUT_reg[73])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[72]   : DOUT_reg[72])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[71]   : DOUT_reg[71])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[70]   : DOUT_reg[70])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[69]   : DOUT_reg[69])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[68]   : DOUT_reg[68])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[67]   : DOUT_reg[67])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[66]   : DOUT_reg[66])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[65]   : DOUT_reg[65])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[64]   : DOUT_reg[64])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[63]   : DOUT_reg[63])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[62]   : DOUT_reg[62])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[61]   : DOUT_reg[61])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[60]   : DOUT_reg[60])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[59]   : DOUT_reg[59])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[58]   : DOUT_reg[58])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[57]   : DOUT_reg[57])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[56]   : DOUT_reg[56])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[55]   : DOUT_reg[55])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[54]   : DOUT_reg[54])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[53]   : DOUT_reg[53])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[52]   : DOUT_reg[52])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[51]   : DOUT_reg[51])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[50]   : DOUT_reg[50])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[49]   : DOUT_reg[49])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[48]   : DOUT_reg[48])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[47]   : DOUT_reg[47])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[46]   : DOUT_reg[46])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[45]   : DOUT_reg[45])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[44]   : DOUT_reg[44])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[43]   : DOUT_reg[43])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[42]   : DOUT_reg[42])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[41]   : DOUT_reg[41])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[40]   : DOUT_reg[40])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[39]   : DOUT_reg[39])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[38]   : DOUT_reg[38])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[37]   : DOUT_reg[37])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[36]   : DOUT_reg[36])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[35]   : DOUT_reg[35])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[34]   : DOUT_reg[34])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[33]   : DOUT_reg[33])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[32]   : DOUT_reg[32])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[31]   : DOUT_reg[31])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[30]   : DOUT_reg[30])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[29]   : DOUT_reg[29])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[28]   : DOUT_reg[28])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[27]   : DOUT_reg[27])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[26]   : DOUT_reg[26])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[25]   : DOUT_reg[25])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[24]   : DOUT_reg[24])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[23]   : DOUT_reg[23])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[22]   : DOUT_reg[22])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[21]   : DOUT_reg[21])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[20]   : DOUT_reg[20])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[19]   : DOUT_reg[19])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[18]   : DOUT_reg[18])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[17]   : DOUT_reg[17])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[16]   : DOUT_reg[16])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[15]   : DOUT_reg[15])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[14]   : DOUT_reg[14])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[13]   : DOUT_reg[13])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[12]   : DOUT_reg[12])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[11]   : DOUT_reg[11])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[10]   : DOUT_reg[10])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[9]     : DOUT_reg[9])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[8]     : DOUT_reg[8])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[7]     : DOUT_reg[7])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[6]     : DOUT_reg[6])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[5]     : DOUT_reg[5])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[4]     : DOUT_reg[4])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[3]     : DOUT_reg[3])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[2]     : DOUT_reg[2])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[1]     : DOUT_reg[1])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  if (vread_read_flag) (posedge CLOCK *> (DOUT[0]     : DOUT_reg[0])) = (Tacc_vread_spec,Tacc_vread_spec,Toh_spec);
  
  if (sread_read_flag) (posedge CLOCK *> (DOUT[149] : DOUT_reg[149])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[148] : DOUT_reg[148])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[147] : DOUT_reg[147])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[146] : DOUT_reg[146])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[145] : DOUT_reg[145])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[144] : DOUT_reg[144])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[143] : DOUT_reg[143])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[142] : DOUT_reg[142])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[141] : DOUT_reg[141])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[140] : DOUT_reg[140])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[139] : DOUT_reg[139])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[138] : DOUT_reg[138])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[137] : DOUT_reg[137])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[136] : DOUT_reg[136])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[135] : DOUT_reg[135])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[134] : DOUT_reg[134])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[133] : DOUT_reg[133])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[132] : DOUT_reg[132])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[131] : DOUT_reg[131])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[130] : DOUT_reg[130])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[129] : DOUT_reg[129])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[128] : DOUT_reg[128])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[127] : DOUT_reg[127])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[126] : DOUT_reg[126])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[125] : DOUT_reg[125])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[124] : DOUT_reg[124])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[123] : DOUT_reg[123])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[122] : DOUT_reg[122])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[121] : DOUT_reg[121])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[120] : DOUT_reg[120])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[119] : DOUT_reg[119])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[118] : DOUT_reg[118])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[117] : DOUT_reg[117])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[116] : DOUT_reg[116])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[115] : DOUT_reg[115])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[114] : DOUT_reg[114])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[113] : DOUT_reg[113])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[112] : DOUT_reg[112])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[111] : DOUT_reg[111])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[110] : DOUT_reg[110])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[109] : DOUT_reg[109])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[108] : DOUT_reg[108])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[107] : DOUT_reg[107])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[106] : DOUT_reg[106])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[105] : DOUT_reg[105])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[104] : DOUT_reg[104])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[103] : DOUT_reg[103])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[102] : DOUT_reg[102])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[101] : DOUT_reg[101])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[100] : DOUT_reg[100])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[99]   : DOUT_reg[99])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[98]   : DOUT_reg[98])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[97]   : DOUT_reg[97])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[96]   : DOUT_reg[96])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[95]   : DOUT_reg[95])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[94]   : DOUT_reg[94])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[93]   : DOUT_reg[93])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[92]   : DOUT_reg[92])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[91]   : DOUT_reg[91])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[90]   : DOUT_reg[90])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[89]   : DOUT_reg[89])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[88]   : DOUT_reg[88])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[87]   : DOUT_reg[87])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[86]   : DOUT_reg[86])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[85]   : DOUT_reg[85])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[84]   : DOUT_reg[84])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[83]   : DOUT_reg[83])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[82]   : DOUT_reg[82])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[81]   : DOUT_reg[81])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[80]   : DOUT_reg[80])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[79]   : DOUT_reg[79])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[78]   : DOUT_reg[78])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[77]   : DOUT_reg[77])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[76]   : DOUT_reg[76])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[75]   : DOUT_reg[75])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[74]   : DOUT_reg[74])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[73]   : DOUT_reg[73])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[72]   : DOUT_reg[72])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[71]   : DOUT_reg[71])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[70]   : DOUT_reg[70])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[69]   : DOUT_reg[69])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[68]   : DOUT_reg[68])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[67]   : DOUT_reg[67])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[66]   : DOUT_reg[66])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[65]   : DOUT_reg[65])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[64]   : DOUT_reg[64])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[63]   : DOUT_reg[63])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[62]   : DOUT_reg[62])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[61]   : DOUT_reg[61])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[60]   : DOUT_reg[60])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[59]   : DOUT_reg[59])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[58]   : DOUT_reg[58])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[57]   : DOUT_reg[57])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[56]   : DOUT_reg[56])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[55]   : DOUT_reg[55])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[54]   : DOUT_reg[54])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[53]   : DOUT_reg[53])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[52]   : DOUT_reg[52])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[51]   : DOUT_reg[51])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[50]   : DOUT_reg[50])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[49]   : DOUT_reg[49])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[48]   : DOUT_reg[48])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[47]   : DOUT_reg[47])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[46]   : DOUT_reg[46])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[45]   : DOUT_reg[45])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[44]   : DOUT_reg[44])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[43]   : DOUT_reg[43])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[42]   : DOUT_reg[42])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[41]   : DOUT_reg[41])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[40]   : DOUT_reg[40])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[39]   : DOUT_reg[39])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[38]   : DOUT_reg[38])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[37]   : DOUT_reg[37])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[36]   : DOUT_reg[36])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[35]   : DOUT_reg[35])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[34]   : DOUT_reg[34])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[33]   : DOUT_reg[33])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[32]   : DOUT_reg[32])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[31]   : DOUT_reg[31])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[30]   : DOUT_reg[30])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[29]   : DOUT_reg[29])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[28]   : DOUT_reg[28])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[27]   : DOUT_reg[27])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[26]   : DOUT_reg[26])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[25]   : DOUT_reg[25])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[24]   : DOUT_reg[24])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[23]   : DOUT_reg[23])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[22]   : DOUT_reg[22])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[21]   : DOUT_reg[21])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[20]   : DOUT_reg[20])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[19]   : DOUT_reg[19])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[18]   : DOUT_reg[18])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[17]   : DOUT_reg[17])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[16]   : DOUT_reg[16])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[15]   : DOUT_reg[15])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[14]   : DOUT_reg[14])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[13]   : DOUT_reg[13])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[12]   : DOUT_reg[12])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[11]   : DOUT_reg[11])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[10]   : DOUT_reg[10])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[9]     : DOUT_reg[9])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[8]     : DOUT_reg[8])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[7]     : DOUT_reg[7])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[6]     : DOUT_reg[6])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[5]     : DOUT_reg[5])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[4]     : DOUT_reg[4])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[3]     : DOUT_reg[3])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[2]     : DOUT_reg[2])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[1]     : DOUT_reg[1])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);
  if (sread_read_flag) (posedge CLOCK *> (DOUT[0]     : DOUT_reg[0])) = (Tacc_sread_spec,Tacc_sread_spec,Toh_spec);

  if (recall_read_flag) (posedge CLOCK *> (DOUT[149] : DOUT_reg[149])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[148] : DOUT_reg[148])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[147] : DOUT_reg[147])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[146] : DOUT_reg[146])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[145] : DOUT_reg[145])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[144] : DOUT_reg[144])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[143] : DOUT_reg[143])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[142] : DOUT_reg[142])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[141] : DOUT_reg[141])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[140] : DOUT_reg[140])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[139] : DOUT_reg[139])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[138] : DOUT_reg[138])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[137] : DOUT_reg[137])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[136] : DOUT_reg[136])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[135] : DOUT_reg[135])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[134] : DOUT_reg[134])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[133] : DOUT_reg[133])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[132] : DOUT_reg[132])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[131] : DOUT_reg[131])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[130] : DOUT_reg[130])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[129] : DOUT_reg[129])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[128] : DOUT_reg[128])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[127] : DOUT_reg[127])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[126] : DOUT_reg[126])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[125] : DOUT_reg[125])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[124] : DOUT_reg[124])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[123] : DOUT_reg[123])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[122] : DOUT_reg[122])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[121] : DOUT_reg[121])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[120] : DOUT_reg[120])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[119] : DOUT_reg[119])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[118] : DOUT_reg[118])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[117] : DOUT_reg[117])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[116] : DOUT_reg[116])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[115] : DOUT_reg[115])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[114] : DOUT_reg[114])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[113] : DOUT_reg[113])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[112] : DOUT_reg[112])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[111] : DOUT_reg[111])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[110] : DOUT_reg[110])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[109] : DOUT_reg[109])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[108] : DOUT_reg[108])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[107] : DOUT_reg[107])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[106] : DOUT_reg[106])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[105] : DOUT_reg[105])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[104] : DOUT_reg[104])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[103] : DOUT_reg[103])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[102] : DOUT_reg[102])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[101] : DOUT_reg[101])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[100] : DOUT_reg[100])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[99]   : DOUT_reg[99])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[98]   : DOUT_reg[98])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[97]   : DOUT_reg[97])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[96]   : DOUT_reg[96])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[95]   : DOUT_reg[95])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[94]   : DOUT_reg[94])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[93]   : DOUT_reg[93])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[92]   : DOUT_reg[92])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[91]   : DOUT_reg[91])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[90]   : DOUT_reg[90])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[89]   : DOUT_reg[89])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[88]   : DOUT_reg[88])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[87]   : DOUT_reg[87])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[86]   : DOUT_reg[86])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[85]   : DOUT_reg[85])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[84]   : DOUT_reg[84])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[83]   : DOUT_reg[83])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[82]   : DOUT_reg[82])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[81]   : DOUT_reg[81])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[80]   : DOUT_reg[80])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[79]   : DOUT_reg[79])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[78]   : DOUT_reg[78])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[77]   : DOUT_reg[77])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[76]   : DOUT_reg[76])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[75]   : DOUT_reg[75])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[74]   : DOUT_reg[74])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[73]   : DOUT_reg[73])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[72]   : DOUT_reg[72])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[71]   : DOUT_reg[71])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[70]   : DOUT_reg[70])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[69]   : DOUT_reg[69])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[68]   : DOUT_reg[68])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[67]   : DOUT_reg[67])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[66]   : DOUT_reg[66])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[65]   : DOUT_reg[65])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[64]   : DOUT_reg[64])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[63]   : DOUT_reg[63])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[62]   : DOUT_reg[62])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[61]   : DOUT_reg[61])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[60]   : DOUT_reg[60])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[59]   : DOUT_reg[59])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[58]   : DOUT_reg[58])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[57]   : DOUT_reg[57])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[56]   : DOUT_reg[56])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[55]   : DOUT_reg[55])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[54]   : DOUT_reg[54])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[53]   : DOUT_reg[53])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[52]   : DOUT_reg[52])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[51]   : DOUT_reg[51])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[50]   : DOUT_reg[50])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[49]   : DOUT_reg[49])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[48]   : DOUT_reg[48])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[47]   : DOUT_reg[47])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[46]   : DOUT_reg[46])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[45]   : DOUT_reg[45])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[44]   : DOUT_reg[44])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[43]   : DOUT_reg[43])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[42]   : DOUT_reg[42])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[41]   : DOUT_reg[41])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[40]   : DOUT_reg[40])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[39]   : DOUT_reg[39])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[38]   : DOUT_reg[38])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[37]   : DOUT_reg[37])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[36]   : DOUT_reg[36])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[35]   : DOUT_reg[35])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[34]   : DOUT_reg[34])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[33]   : DOUT_reg[33])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[32]   : DOUT_reg[32])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[31]   : DOUT_reg[31])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[30]   : DOUT_reg[30])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[29]   : DOUT_reg[29])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[28]   : DOUT_reg[28])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[27]   : DOUT_reg[27])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[26]   : DOUT_reg[26])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[25]   : DOUT_reg[25])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[24]   : DOUT_reg[24])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[23]   : DOUT_reg[23])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[22]   : DOUT_reg[22])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[21]   : DOUT_reg[21])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[20]   : DOUT_reg[20])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[19]   : DOUT_reg[19])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[18]   : DOUT_reg[18])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[17]   : DOUT_reg[17])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[16]   : DOUT_reg[16])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[15]   : DOUT_reg[15])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[14]   : DOUT_reg[14])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[13]   : DOUT_reg[13])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[12]   : DOUT_reg[12])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[11]   : DOUT_reg[11])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[10]   : DOUT_reg[10])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[9]     : DOUT_reg[9])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[8]     : DOUT_reg[8])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[7]     : DOUT_reg[7])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[6]     : DOUT_reg[6])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[5]     : DOUT_reg[5])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[4]     : DOUT_reg[4])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[3]     : DOUT_reg[3])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[2]     : DOUT_reg[2])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[1]     : DOUT_reg[1])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  if (recall_read_flag) (posedge CLOCK *> (DOUT[0]     : DOUT_reg[0])) = (Tacc_recall_spec,Tacc_recall_spec,Toh_spec);
  
  if (conf_read_flag) (posedge CLOCK *> (DOUT[15]   : DOUT_reg[15])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[14]   : DOUT_reg[14])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[13]   : DOUT_reg[13])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[12]   : DOUT_reg[12])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[11]   : DOUT_reg[11])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[10]   : DOUT_reg[10])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[9]     : DOUT_reg[9])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[8]     : DOUT_reg[8])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[7]     : DOUT_reg[7])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[6]     : DOUT_reg[6])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[5]     : DOUT_reg[5])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[4]     : DOUT_reg[4])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[3]     : DOUT_reg[3])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[2]     : DOUT_reg[2])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[1]     : DOUT_reg[1])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);
  if (conf_read_flag) (posedge CLOCK *> (DOUT[0]     : DOUT_reg[0])) = (Tacc_conf_spec,Tacc_conf_spec,Toh_spec);

  (posedge CEb *> (DOUT[149] : DOUT_reg[149])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[148] : DOUT_reg[148])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[147] : DOUT_reg[147])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[146] : DOUT_reg[146])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[145] : DOUT_reg[145])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[144] : DOUT_reg[144])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[143] : DOUT_reg[143])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[142] : DOUT_reg[142])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[141] : DOUT_reg[141])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[140] : DOUT_reg[140])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[139] : DOUT_reg[139])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[138] : DOUT_reg[138])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[137] : DOUT_reg[137])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[136] : DOUT_reg[136])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[135] : DOUT_reg[135])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[134] : DOUT_reg[134])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[133] : DOUT_reg[133])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[132] : DOUT_reg[132])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[131] : DOUT_reg[131])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[130] : DOUT_reg[130])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[129] : DOUT_reg[129])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[128] : DOUT_reg[128])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[127] : DOUT_reg[127])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[126] : DOUT_reg[126])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[125] : DOUT_reg[125])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[124] : DOUT_reg[124])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[123] : DOUT_reg[123])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[122] : DOUT_reg[122])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[121] : DOUT_reg[121])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[120] : DOUT_reg[120])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[119] : DOUT_reg[119])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[118] : DOUT_reg[118])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[117] : DOUT_reg[117])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[116] : DOUT_reg[116])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[115] : DOUT_reg[115])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[114] : DOUT_reg[114])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[113] : DOUT_reg[113])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[112] : DOUT_reg[112])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[111] : DOUT_reg[111])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[110] : DOUT_reg[110])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[109] : DOUT_reg[109])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[108] : DOUT_reg[108])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[107] : DOUT_reg[107])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[106] : DOUT_reg[106])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[105] : DOUT_reg[105])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[104] : DOUT_reg[104])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[103] : DOUT_reg[103])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[102] : DOUT_reg[102])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[101] : DOUT_reg[101])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[100] : DOUT_reg[100])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[99] : DOUT_reg[99])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[98] : DOUT_reg[98])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[97] : DOUT_reg[97])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[96] : DOUT_reg[96])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[95] : DOUT_reg[95])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[94] : DOUT_reg[94])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[93] : DOUT_reg[93])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[92] : DOUT_reg[92])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[91] : DOUT_reg[91])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[90] : DOUT_reg[90])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[89] : DOUT_reg[89])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[88] : DOUT_reg[88])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[87] : DOUT_reg[87])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[86] : DOUT_reg[86])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[85] : DOUT_reg[85])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[84] : DOUT_reg[84])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[83] : DOUT_reg[83])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[82] : DOUT_reg[82])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[81] : DOUT_reg[81])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[80] : DOUT_reg[80])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[79] : DOUT_reg[79])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[78] : DOUT_reg[78])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[77] : DOUT_reg[77])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[76] : DOUT_reg[76])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[75] : DOUT_reg[75])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[74] : DOUT_reg[74])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[73] : DOUT_reg[73])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[72] : DOUT_reg[72])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[71] : DOUT_reg[71])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[70] : DOUT_reg[70])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[69] : DOUT_reg[69])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[68] : DOUT_reg[68])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[67] : DOUT_reg[67])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[66] : DOUT_reg[66])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[65] : DOUT_reg[65])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[64] : DOUT_reg[64])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[63] : DOUT_reg[63])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[62] : DOUT_reg[62])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[61] : DOUT_reg[61])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[60] : DOUT_reg[60])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[59] : DOUT_reg[59])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[58] : DOUT_reg[58])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[57] : DOUT_reg[57])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[56] : DOUT_reg[56])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[55] : DOUT_reg[55])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[54] : DOUT_reg[54])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[53] : DOUT_reg[53])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[52] : DOUT_reg[52])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[51] : DOUT_reg[51])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[50] : DOUT_reg[50])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[49] : DOUT_reg[49])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[48] : DOUT_reg[48])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[47] : DOUT_reg[47])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[46] : DOUT_reg[46])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[45] : DOUT_reg[45])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[44] : DOUT_reg[44])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[43] : DOUT_reg[43])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[42] : DOUT_reg[42])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[41] : DOUT_reg[41])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[40] : DOUT_reg[40])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[39] : DOUT_reg[39])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[38] : DOUT_reg[38])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[37] : DOUT_reg[37])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[36] : DOUT_reg[36])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[35] : DOUT_reg[35])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[34] : DOUT_reg[34])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[33] : DOUT_reg[33])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[32] : DOUT_reg[32])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[31] : DOUT_reg[31])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[30] : DOUT_reg[30])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[29] : DOUT_reg[29])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[28] : DOUT_reg[28])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[27] : DOUT_reg[27])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[26] : DOUT_reg[26])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[25] : DOUT_reg[25])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[24] : DOUT_reg[24])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[23] : DOUT_reg[23])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[22] : DOUT_reg[22])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[21] : DOUT_reg[21])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[20] : DOUT_reg[20])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[19] : DOUT_reg[19])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[18] : DOUT_reg[18])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[17] : DOUT_reg[17])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[16] : DOUT_reg[16])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[15] : DOUT_reg[15])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[14] : DOUT_reg[14])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[13] : DOUT_reg[13])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[12] : DOUT_reg[12])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[11] : DOUT_reg[11])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[10] : DOUT_reg[10])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[9] : DOUT_reg[9])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[8] : DOUT_reg[8])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[7] : DOUT_reg[7])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[6] : DOUT_reg[6])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[5] : DOUT_reg[5])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[4] : DOUT_reg[4])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[3] : DOUT_reg[3])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[2] : DOUT_reg[2])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[1] : DOUT_reg[1])) = (Tol_spec,Tol_spec);
  (posedge CEb *> (DOUT[0] : DOUT_reg[0])) = (Tol_spec,Tol_spec);

//--------------------------------------------------------------------------------
// Timing checks
//--------------------------------------------------------------------------------
  $width(negedge CLOCK &&& opfread_all_clk_ck,Tckl_spec,0,notifier_Tckl);
  $width(posedge CLOCK &&& opfread_all_clk_ck,Tckh_spec,0,notifier_Tckh);
  $period(posedge CLOCK &&& opfread_all_clk_ck,Tck_spec,notifier_Tck);

//  $width(posedge CONFEN &&& chk_en,Tconfen_spec,0,notifier_Tconfen);
  $hold( negedge CONFEN &&& chk_conf, posedge A[2] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge A[2] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge A[1] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge A[1] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge A[0] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge A[0] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[15] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[15] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[14] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[14] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[13] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[13] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[12] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[12] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[11] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[11] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[10] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[10] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[9] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[9] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[8] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[8] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[7] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[7] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[6] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[6] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[5] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[5] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[4] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[4] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[3] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[3] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[2] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[2] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[1] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[1] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge DIN[0] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, negedge DIN[0] , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_conf, posedge CEb , Tcfh_spec,notifier_Tcfh);
  $hold( negedge CONFEN &&& chk_en, posedge WEb , Twfh_spec,notifier_Twfh);

  $recovery( negedge CEb, posedge CLOCK &&& opfread_all_ck, Tcrc_spec,notifier_Tcrc);
  $removal( negedge CEb, posedge CLOCK &&& opfread_all_ck, Tcrm_spec,notifier_Tcrm);
  
  $setup( posedge A[16], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[16], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[15], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[15], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[14], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[14], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[13], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[13], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[12], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[12], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[11], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[11], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[10], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[10], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[9], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[9], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[8], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[8], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[7], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[7], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[6], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[6], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[5], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[5], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[4], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[4], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[3], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[3], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[2], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[2], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[1], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[1], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( posedge A[0], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( negedge A[0], posedge CLOCK &&& opfread_all_ck, Tas_spec,notifier_Tas);
  $setup( posedge NVR,  posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge NVR,  posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge NVR_CFG, posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge NVR_CFG, posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge ARRDN[3], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge ARRDN[3], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge ARRDN[2], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge ARRDN[2], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge ARRDN[1], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge ARRDN[1], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge ARRDN[0], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( negedge ARRDN[0], posedge CLOCK &&& opfread_ck, Tas_spec,notifier_Tas);
  $setup( posedge RDEN, posedge CLOCK &&& opfread_req_ck, Tas_spec,notifier_Tas);
  $setup( negedge RDEN, posedge CLOCK &&& opfread_req_ck, Tas_spec,notifier_Tas);
  
  $hold( posedge CLOCK &&& opfread_ck, posedge A[16], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[16], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[15], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[15], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[14], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[14], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[13], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[13], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[12], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[12], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[11], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[11], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[10], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[10], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[9], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[9], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[8], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[8], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[7], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[7], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[6], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[6], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[5], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[5], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[4], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[4], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge A[3], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge A[3], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, posedge A[2], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, negedge A[2], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, posedge A[1], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, negedge A[1], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, posedge A[0], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_all_ck, negedge A[0], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge NVR, Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge NVR, Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge NVR_CFG, Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge NVR_CFG, Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge ARRDN[3], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge ARRDN[3], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge ARRDN[2], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge ARRDN[2], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge ARRDN[1], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge ARRDN[1], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, posedge ARRDN[0], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_ck, negedge ARRDN[0], Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_req_ck, posedge RDEN, Tah_spec,notifier_Tah);
  $hold( posedge CLOCK &&& opfread_req_ck, negedge RDEN, Tah_spec,notifier_Tah);

  $setup( posedge RECALL, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( negedge RECALL, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( posedge VREAD0, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( negedge VREAD0, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( posedge VREAD1, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( negedge VREAD1, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( posedge SREAD0, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( negedge SREAD0, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( posedge SREAD1, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $setup( negedge SREAD1, posedge CLOCK &&& opfread_ck, Tms_spec,notifier_Tms);
  $hold( posedge CLOCK &&& opfread_ck, posedge RECALL, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, negedge RECALL, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, posedge VREAD0, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, negedge VREAD0, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, posedge VREAD1, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, negedge VREAD1, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, posedge SREAD0, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, negedge SREAD0, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, posedge SREAD1, Tmh_spec,notifier_Tmh);
  $hold( posedge CLOCK &&& opfread_ck, negedge SREAD1, Tmh_spec,notifier_Tmh);

  $setup( posedge CONFEN, posedge CLOCK &&& opconf_rd_req, Tcfrds_spec,notifier_Tcfrds);
  $setup( negedge CONFEN, posedge CLOCK &&& opconf_rd_req, Tcfrds_spec,notifier_Tcfrds);
  $hold( posedge CLOCK &&& opconf_rd_req, posedge CONFEN, Tcfrdh_spec,notifier_Tcfrdh);
  $hold( posedge CLOCK &&& opconf_rd_req, negedge CONFEN, Tcfrdh_spec,notifier_Tcfrdh);

  $setup( posedge A[16], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[16], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[15], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[15], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[14], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[14], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[13], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[13], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[12], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[12], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[11], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[11], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[10], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[10], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[9],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[9],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[8],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[8],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[7],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[7],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[6],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[6],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[5],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[5],  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[3], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[3], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[2], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[2], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[1], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[1], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[0], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[0], posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge CEb,      posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge NVR,      posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge NVR,      posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge LCK_CFG,  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge LCK_CFG,  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge NVR_CFG,  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge NVR_CFG,  posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge PREPG,      posedge PROG &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge PREPG,      posedge PROG &&& chk_en, Tws_spec,notifier_Tws);

  $setup( posedge WEb,      posedge PROG &&& chk_en,  Twebs_spec,notifier_Twebs);
  
  $setup( posedge A[16], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[16], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[15], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[15], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[14], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[14], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[13], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[13], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[12], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[12], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[11], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[11], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[10], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[10], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[9],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[9],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[8],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[8],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge A[7],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge A[7],  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);

  $setup( posedge ARRDN[3], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[3], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[2], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[2], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[1], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[1], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge ARRDN[0], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge ARRDN[0], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge CHIP,     posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge CHIP,     posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge LCK_CFG,  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge LCK_CFG,  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge NVR,      posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge NVR,      posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge NVR_CFG,  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge NVR_CFG,  posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge RETRY[1], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge RETRY[1], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge RETRY[0], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge RETRY[0], posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( posedge BLOCK,    posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge BLOCK,    posedge ERASE &&& chk_en, Tws_spec,notifier_Tws);
  $setup( negedge CEb,      posedge ERASE &&& chk_en,  Tws_spec,notifier_Tws);

  $setup( posedge WEb,      posedge ERASE &&& chk_en,  Twebs_spec,notifier_Twebs);
  
  $hold( negedge PROG &&& chk_en, posedge ARRDN[3], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge ARRDN[3], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge ARRDN[2], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge ARRDN[2], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge ARRDN[1], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge ARRDN[1], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge ARRDN[0], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge ARRDN[0], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[16], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[16], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[15], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[15], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[14], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[14], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[13], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[13], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[12], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[12], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[11], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[11], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[10], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[10], Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[9] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[9] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[8] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[8] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[7] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[7] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[6] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[6] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge A[5] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge A[5] , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge CEb , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge LCK_CFG , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge LCK_CFG , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge NVR , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge NVR , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, posedge NVR_CFG , Twh_spec,notifier_Twh);
  $hold( negedge PROG &&& chk_en, negedge NVR_CFG , Twh_spec,notifier_Twh);
  
  $hold( negedge ERASE &&& chk_en, posedge A[16], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[16], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[15], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[15], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[14], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[14], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[13], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[13], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[12], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[12], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[11], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[11], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[10], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[10], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[9] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[9] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[8] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[8] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge A[7] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge A[7] , Twh_spec,notifier_Twh);

  $hold( negedge ERASE &&& chk_en, posedge ARRDN[3], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge ARRDN[3], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge ARRDN[2], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge ARRDN[2], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge ARRDN[1], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge ARRDN[1], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge ARRDN[0], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge ARRDN[0], Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge CEb , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge CHIP , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge CHIP , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge LCK_CFG , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge LCK_CFG , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge NVR , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge NVR , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge NVR_CFG , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge NVR_CFG , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge RETRY[1] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge RETRY[1] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge RETRY[0] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge RETRY[0] , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, posedge BLOCK , Twh_spec,notifier_Twh);
  $hold( negedge ERASE &&& chk_en, negedge BLOCK , Twh_spec,notifier_Twh);

  $setup( posedge PROG, negedge WEb  &&& chk_en, Tnvs_spec,notifier_Tnvs);
  $setup( posedge ERASE, negedge WEb &&& chk_en, Tnvs_spec,notifier_Tnvs);

  $setup( posedge DINSEL, posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DINSEL, posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge A[4], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge A[4], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge A[3], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge A[3], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge A[2], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge A[2], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge A[1], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge A[1], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge A[0], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge A[0], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[74], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[74], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[73], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[73], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[72], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[72], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[71], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[71], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[70], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[70], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[69], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[69], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[68], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[68], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[67], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[67], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[66], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[66], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[65], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[65], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[64], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[64], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[63], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[63], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[62], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[62], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[61], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[61], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[60], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[60], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[59], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[59], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[58], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[58], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[57], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[57], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[56], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[56], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[55], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[55], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[54], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[54], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[53], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[53], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[52], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[52], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[51], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[51], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[50], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[50], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[49], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[49], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[48], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[48], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[47], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[47], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[46], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[46], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[45], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[45], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[44], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[44], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[43], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[43], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[42], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[42], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[41], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[41], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[40], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[40], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[39], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[39], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[38], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[38], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[37], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[37], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[36], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[36], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[35], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[35], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[34], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[34], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[33], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[33], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[32], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[32], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[31], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[31], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[30], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[30], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[29], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[29], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[28], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[28], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[27], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[27], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[26], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[26], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[25], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[25], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[24], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[24], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[23], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[23], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[22], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[22], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[21], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[21], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[20], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[20], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[19], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[19], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[18], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[18], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[17], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[17], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[16], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[16], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[15], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[15], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[14], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[14], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[13], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[13], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[12], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[12], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[11], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[11], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[10], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[10], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[9], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[9], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[8], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[8], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[7], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[7], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[6], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[6], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[5], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[5], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[4], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[4], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[3], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[3], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[2], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[2], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[1], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[1], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( posedge DIN[0], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);
  $setup( negedge DIN[0], posedge PROG2 &&& prg_ers, Tads_spec,notifier_Tads);

  $hold( negedge PROG2 &&& prg_ers, posedge DINSEL, Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DINSEL, Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge A[4], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge A[4], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge A[3], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge A[3], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge A[2], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge A[2], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge A[1], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge A[1], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge A[0], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge A[0], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[74], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[74], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[73], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[73], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[72], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[72], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[71], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[71], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[70], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[70], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[69], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[69], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[68], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[68], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[67], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[67], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[66], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[66], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[65], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[65], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[64], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[64], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[63], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[63], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[62], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[62], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[61], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[61], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[60], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[60], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[59], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[59], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[58], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[58], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[57], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[57], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[56], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[56], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[55], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[55], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[54], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[54], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[53], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[53], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[52], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[52], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[51], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[51], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[50], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[50], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[49], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[49], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[48], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[48], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[47], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[47], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[46], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[46], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[45], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[45], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[44], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[44], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[43], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[43], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[42], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[42], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[41], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[41], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[40], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[40], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[39], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[39], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[38], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[38], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[37], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[37], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[36], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[36], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[35], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[35], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[34], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[34], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[33], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[33], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[32], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[32], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[31], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[31], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[30], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[30], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[29], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[29], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[28], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[28], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[27], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[27], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[26], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[26], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[25], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[25], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[24], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[24], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[23], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[23], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[22], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[22], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[21], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[21], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[20], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[20], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[19], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[19], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[18], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[18], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[17], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[17], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[16], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[16], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[15], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[15], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[14], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[14], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[13], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[13], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[12], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[12], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[11], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[11], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[10], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[10], Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[9] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[9] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[8] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[8] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[7] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[7] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[6] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[6] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[5] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[5] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[4] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[4] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[3] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[3] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[2] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[2] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[1] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[1] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, posedge DIN[0] , Tadh_spec,notifier_Tadh);
  $hold( negedge PROG2 &&& prg_ers, negedge DIN[0] , Tadh_spec,notifier_Tadh);

 // $setup( negedge WEb &&& TMENb, posedge PROG2 &&& TMENb, Tpgs_spec,notifier_Tpgs);  //testmode
  $hold( negedge PROG2 &&& prg_ers, posedge WEb , Tpgh_spec,notifier_Tpgh);   //testmode

//  $setup( negedge PREPG, posedge PROG2 &&& TMENb, Tprepgs_spec,notifier_Tprepgs);    //testmode
  $hold( negedge PROG2 &&& TMENb, negedge PREPG, Tprepgh_spec,notifier_Tprepgh);     //testmode

  $setup( posedge WEb &&& CE  , negedge PROG &&& TMENb, Trcv_pg_spec,notifier_Trcv_pg);        //testmode
  $setup( posedge WEb &&& CE_chip  , negedge ERASE &&& TMENb, Trcv_er_spec,notifier_Trcv_er);      //testmode
  $setup( posedge WEb &&& CE_sec  , negedge ERASE &&& TMENb, Trcv_ser_spec,notifier_Trcv_ser);      //testmode

//  $nochange (posedge PORb,VREF,0,0,notifier_vrefchk);



endspecify

//--------------------------------------------------------------------------------
// Timing error processing
//--------------------------------------------------------------------------------
//Clear the notifier of timing check in short time
initial
begin
  wait(pwr_ok);
  #0.1; 
  fork
  
    if (notifier_Tckl===1)      #0.1  notifier_Tckl=0;
    if (notifier_Tckh===1)      #0.1  notifier_Tckh=0;
    if (notifier_Tck===1)       #0.1  notifier_Tck=0;
//    if (notifier_Tconfen===1)   #0.1  notifier_Tconfen=0;
    if (notifier_Tcfh===1)      #0.1  notifier_Tcfh=0;
    if (notifier_Twfh===1)      #0.1  notifier_Twfh=0;
    if (notifier_Tcrc===1)      #0.1  notifier_Tcrc=0; 
    if (notifier_Tcrm===1)      #0.1  notifier_Tcrm=0; 
    if (notifier_Tas===1)       #0.1  notifier_Tas=0;
    if (notifier_Tah===1)       #0.1  notifier_Tah=0;
    if (notifier_Tms===1)       #0.1  notifier_Tms=0;
    if (notifier_Tmh===1)       #0.1  notifier_Tmh=0;
    if (notifier_Tcfrds===1)    #0.1  notifier_Tcfrds=0;
    if (notifier_Tcfrdh===1)    #0.1  notifier_Tcfrdh=0;
    if (notifier_Tws===1)       #0.1  notifier_Tws=0;
    if (notifier_Twh===1)       #0.1  notifier_Twh=0;
    if (notifier_Tnvs===1)      #0.1  notifier_Tnvs=0;
    if (notifier_Tads===1)      #0.1  notifier_Tads=0;
    if (notifier_Tadh===1)      #0.1  notifier_Tadh=0;
//    if (notifier_Tpgs===1)      #0.1  notifier_Tpgs=0;
    if (notifier_Tpgh===1)      #0.1  notifier_Tpgh=0;
//    if (notifier_Tprepgs===1)   #0.1  notifier_Tprepgs=0;
    if (notifier_Tprepgh===1)   #0.1  notifier_Tprepgh=0;
    if (notifier_Trcv_er===1)   #0.1  notifier_Trcv_er=0;
    if (notifier_Trcv_ser===1)  #0.1  notifier_Trcv_ser=0;
    if (notifier_Trcv_pg===1)   #0.1  notifier_Trcv_pg=0;
    if (notifier_Twebs===1)     #0.1  notifier_Twebs=0;

  join
end

always #1 @(notifier_Tckl)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-001! Timing Violation@%.2fns:Tckl,target=%.2fns",$realtime,Tckl_spec);
    `IP.error_index=001;
  end
end
always #1 @(notifier_Tckh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-002! Timing Violation@%.2fns:Tckh,target=%.2fns",$realtime,Tckh_spec);
    `IP.error_index=002;
  end
end

always #1 @(notifier_Tck)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-003! Timing Violation@%.2fns:Tck,target=%.2fns",$realtime,Tck_spec);
    `IP.error_index=003;
  end
end
//always #1 @(notifier_Tconfen)
//begin
//  if(error_allow_flag) begin
//    $display("%m\tERRORX-004! Timing Violation@%.2fns:Tconfen,target=%.2fns",$realtime,Tconfen_spec);
//    `IP.error_index=004;
//  end
//end

always #1 @(notifier_Tcfh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-005! Timing Violation@%.2fns:Tcfh,target=%.2fns",$realtime,Tcfh_spec);
    `IP.error_index=005;
  end
end
always #1 @(notifier_Tcrc)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-006! Timing Violation@%.2fns:Tcrc,target=%.2fns",$realtime,Tcrc_spec);
    `IP.error_index=006;
  end
end
always #1 @(notifier_Tcrm)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-007! Timing Violation@%.2fns:Tcrm,target=%.2fns",$realtime,Tcrm_spec);
    `IP.error_index=007;
  end
end
always #1 @(notifier_Tas)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-008! Timing Violation@%.2fns:Tas,target=%.2fns",$realtime,Tas_spec);
    `IP.error_index=008;
  end
end
always #1 @(notifier_Tah)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-009! Timing Violation@%.2fns:Tah,target=%.2fns",$realtime,Tah_spec);
    `IP.error_index=009;
  end
end
always #1 @(notifier_Tms)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-010! Timing Violation@%.2fns:Tms,target=%.2fns",$realtime,Tms_spec);
    `IP.error_index=010;
  end
end
always #1 @(notifier_Tmh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-011! Timing Violation@%.2fns:Tmh,target=%.2fns",$realtime,Tmh_spec);
    `IP.error_index=011;
  end
end
always #1 @(notifier_Tws)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-012! Timing Violation@%.2fns:Tws,target=%.2fns",$realtime,Tws_spec);
    `IP.error_index=012;
  end
end
always #1 @(notifier_Twh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-013! Timing Violation@%.2fns:Twh,target=%.2fns",$realtime,Twh_spec);
    `IP.error_index=013;
  end
end
always #1 @(notifier_Tnvs)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-014! Timing Violation@%.2fns:Tnvs,target=%.2fns",$realtime,Tnvs_spec);
    `IP.error_index=014;
  end
end
always #1 @(notifier_Tads)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-015! Timing Violation@%.2fns:Tads,target=%.2fns",$realtime,Tads_spec);
    `IP.error_index=015;
  end
end
always #1 @(notifier_Tadh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-016! Timing Violation@%.2fns:Tadh,target=%.2fns",$realtime,Tadh_spec);
    `IP.error_index=016;
  end
end

//always #1 @(notifier_Tpgs)
//begin
//  if(error_allow_flag) begin
//    $display("%m\tERRORX-017! Timing Violation@%.2fns:Tpgs,target=%.2fns",$realtime,Tpgs_spec);
//    `IP.error_index=017;
//  end
//end
always #1 @(notifier_Tpgh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-018! Timing Violation@%.2fns:Tpgh,target=%.2fns",$realtime,Tpgh_spec);
    `IP.error_index=018;
  end
end
//always #1 @(notifier_Tprepgs)
//begin
//  if(error_allow_flag) begin
//    $display("%m\tERRORX-019! Timing Violation@%.2fns:Tprepgs,target=%.2fns",$realtime,Tprepgs_spec);
//    `IP.error_index=019;
//  end
//end
always #1 @(notifier_Tprepgh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-020! Timing Violation@%.2fns:Tprepgh,target=%.2fns",$realtime,Tprepgh_spec);
    `IP.error_index=020;
  end
end
always #1 @(notifier_Trcv_er)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-021! Timing Violation@%.2fns:Trcv_er,target=%.2fns",$realtime,Trcv_er_spec);
    `IP.error_index=021;
  end
end
always #1 @(notifier_Trcv_ser)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-022! Timing Violation@%.2fns:Trcv_ser,target=%.2fns",$realtime,Trcv_ser_spec);
    `IP.error_index=022;
  end
end
always #1 @(notifier_Trcv_pg)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-023! Timing Violation@%.2fns:Trcv_pg,target=%.2fns",$realtime,Trcv_pg_spec);
    `IP.error_index=023;
  end
end
always #1 @(notifier_Tcfrds)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-024! Timing Violation@%.2fns:Tcfrds,target=%.2fns",$realtime,Tcfrds_spec);
    `IP.error_index=024;
  end
end
always #1 @(notifier_Tcfrdh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-025! Timing Violation@%.2fns:Tcfrdh,target=%.2fns",$realtime,Tcfrdh_spec);
    `IP.error_index=025;
  end
end
always #1 @(notifier_Twfh)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-026! Timing Violation@%.2fns:Twfh,target=%.2fns",$realtime,Twfh_spec);
    `IP.error_index=026;
  end
end
always #1 @(notifier_Twebs)
begin
  if(error_allow_flag) begin
    $display("%m\tERRORX-028! Timing Violation@%.2fns:Twebs,target=%.2fns",$realtime,Twebs_spec);
    `IP.error_index=028;
  end
end

//================================================================================
//DATA out function 
//================================================================================

//Address latched
always @(posedge CLOCK) 
begin
  if(opread||opread_conf) begin   
    addr = A;
  end
end
always @(opprog_req or operase_req or opprog_seq_req or A ) 
begin
  if(opprog_req || operase_req || opprog_seq_req) begin
    addr = A;
  end
end

bufif1 Ibuf[DOwidth-1:0] (DOUT,DOUT_reg,SUPPLYON);

//sen_clk generate
always @(posedge CLOCK)
begin
  if(opread_all) begin
    sen_clk=1;
    #(Toh+0.2); 
    sen_clk=0;
  end
end


//DOUT output
wire [DOwidth-1:0] DOUT_from_tm;
wire dis_norlrd_trm_en, dis_norlrd_res_en;
wire dis_norlrd_en = 1'b0;
//assign  dis_norlrd_en = dis_norlrd_trm_en || dis_norlrd_res_en  ;

always @(posedge CEb or negedge PORb) begin
    if(CEb || ~PORb) begin
        disable dout_rst;
        DOUT_reg ={DOwidth{1'b0}};
    end
end

always @(posedge CLOCK ) begin : dout_rst
  if(opread_conf) begin
    DOUT_reg = {DCwidth{1'bx}};
    #Toh;

    DOUT_reg[DCwidth-1:0] = ~Dout_conf;
  end
  else if(opread) begin
    DOUT_reg = {DOwidth{1'bx}};
    #Toh;
    if(~dis_norlrd_en) begin   
      DOUT_reg = Dout_bus;
    end
    else begin
      DOUT_reg = DOUT_from_tm;
    end
  end
end

wire [DINSELwidth-1:0] dinsel = DINSEL;
wire GOX_or_EXT_flag,MEO_flag; 
wire tm_mainen     = ~CEb && PORb && TMEN && (GOX_or_EXT_flag || MEO_flag);
wire tm_nvren     = ~CEb && PORb && TMEN && NVR && (GOX_or_EXT_flag || MEO_flag);
wire tm_rrdnen     = ~CEb && PORb && TMEN && &ARRDN && (GOX_or_EXT_flag || MEO_flag);
wire tm_nvr_cfgen  = 0;

parameter max_retry_num = 20;
parameter REYwidth = 5;
reg new_retry_flag = 0; initial new_retry_flag = 0;
reg [REYwidth-1:0] ERS_RETRY_NUM; initial ERS_RETRY_NUM = 'h0; 

task set_ers_retry_num;
  input [REYwidth-1:0] num;

  begin
    if (num > max_retry_num) begin
      ERS_RETRY_NUM = 'h0;
      $display("%m\tWARNING-001! Wrong Condition@%.2fns:erase retry should be no more than [%d]",$realtime,max_retry_num);
      `IP.error_index = 001;
    end
    else begin
      new_retry_flag = ~new_retry_flag;
      ERS_RETRY_NUM = num;
      if (num == 0) begin
        $display("%.2fns %m#\n normal sector or block erase.\n",$realtime,num);
      end
      else begin
        $display("%.2fns %m#\n retry number in [%d].\n",$realtime,num);
      end
    end
  end
endtask


//================================================================================
// Instance modules
//================================================================================
//common module
S40NEFA128KX150_S1_AG1_flashcore #(MEMAwidth,MAX_ADDR_MAIN,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Imain
(mainen,opprog,operase,secsel,chpsel,memaddr,Din,Dout_bus,op_termination,unprot_sector_main,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_mainen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore #(IFRAwidth,MAX_ADDR_NVR,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Invr
(infren,opprog,operase,secsel,chpsel,ifraddr,Din,Dout_bus,op_termination,unprot_sector_infr,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_nvren,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore_half #(RDNAwidth_real,MAX_ADDR_RDN,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Irrdn0
(rrdnen0,opprog,operase,secsel,chpsel,rdnaddr,Din,Dout_bus,op_termination,unprot_sector_rrdn0,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_rrdnen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore_half #(RDNAwidth_real,MAX_ADDR_RDN,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Irrdn1
(rrdnen1,opprog,operase,secsel,chpsel,rdnaddr,Din,Dout_bus,op_termination,unprot_sector_rrdn1,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_rrdnen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore_half #(RDNAwidth_real,MAX_ADDR_RDN,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Irrdn2
(rrdnen2,opprog,operase,secsel,chpsel,rdnaddr,Din,Dout_bus,op_termination,unprot_sector_rrdn2,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_rrdnen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore_half #(RDNAwidth_real,MAX_ADDR_RDN,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Irrdn3
(rrdnen3,opprog,operase,secsel,chpsel,rdnaddr,Din,Dout_bus,op_termination,unprot_sector_rrdn3,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_rrdnen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_flashcore_half #(NVRCFGAwidth,MAX_ADDR_NVR_CFG,DIwidth,DOwidth,SECwidth,PAGEAwidth,BLKAwidth,WORDperSEC,DINSELwidth,YAwidth,REYwidth) Invr_cfg
(nvr_cfgen,opprog,operase,secsel,chpsel,nvrcfgaddr,Din,Dout_bus,op_termination,unprot_sector_nvr_cfg,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_nvr_cfgen,tm_opprog,tm_operase);

S40NEFA128KX150_S1_AG1_prg_ers_chk #(Awidth,DIwidth,XAwidth,YAwidth,SECwidth,BLKAwidth,ARRDNnum,NVR_PROnum,Talign,Talign_CEb) Iprg_ers_chk (CEb,PROG,PROG2,ERASE,CHIP,DIN,ARRDN,NVR,NVR_PRO,NVR_CFG,LCK_CFG,A,opprog,operase,opprog_req,opprog_seq_req,operase_req,prg_ers_req,error_allow_flag,PREPG,rdy_operase_4prgers,BLOCK);

//disable thv check during testmode
S40NEFA128KX150_S1_AG1_thvchk #(Awidth,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_main  (thvchk_mainen,WEb,XADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
S40NEFA128KX150_S1_AG1_thvchk_nvr #(IFRAwidth,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_nvr  (thvchk_infren,WEb,IFRXADD,opprog_req,operase,secsel,chpsel,blksel_ifr,PREPG);
S40NEFA128KX150_S1_AG1_thvchk_half #(RDNAwidth_real,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_rrdn0 (thvchk_rrdnen0,WEb,RDNXADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
S40NEFA128KX150_S1_AG1_thvchk_half #(RDNAwidth_real,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_rrdn1 (thvchk_rrdnen1,WEb,RDNXADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
S40NEFA128KX150_S1_AG1_thvchk_half #(RDNAwidth_real,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_rrdn2 (thvchk_rrdnen2,WEb,RDNXADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
S40NEFA128KX150_S1_AG1_thvchk_half #(RDNAwidth_real,YAwidth,Thv,SECwidth,BLKAwidth) Ithvchk_rrdn3 (thvchk_rrdnen3,WEb,RDNXADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
//Trw check
S40NEFA128KX150_S1_AG1_trwchk #(Trw) Itrwchk (CLOCK,RDEN,CEb,PROG,ERASE,opread,opprog_req,operase_req);
//Tdpdsr&Tdpdsw check
S40NEFA128KX150_S1_AG1_tdpdsrw_chk #(Awidth,Tdpdsr,Tdpdsw) Itdpdsrwchk (opprog_req_nodelay,operase_req_nodelay,CEb,PORb,DPD,vdd_flag,vdd11_flag,opread,CLOCK,error_allow_flag);
S40NEFA128KX150_S1_AG1_tprogchk #(Tprogmin,Tprogmax,Tprepgmin,Tprepgmax,Tpgsmin,Tpgsmax,Tprepgsmin,Tprepgsmax) Iprog (PREPG,PROG2,WEb,opprog,opprog_req,error_allow_flag);
S40NEFA128KX150_S1_AG1_terasechk  #(Terasemin,Terasemax,Tscemin,Tscemax,Terasemin_retry,Terasemax_retry,REYwidth) Ierase (operase,secsel,chpsel,blksel,ERS_RETRY_NUM,error_allow_flag);
S40NEFA128KX150_S1_AG1_retry_value_chk #(RETRYwidth,REYwidth) Iretry_value_chk(operase,secsel,blksel,chpsel,RETRY,ERS_RETRY_NUM);
S40NEFA128KX150_S1_AG1_poweron #(Trhr,Trlr,Tpus,Tpds,Tpup,Tpdp) Ipoweron (CLOCK,PORb,SUPPLYON,opread_all,opprog_req,operase_req,vdd_flag,vdd11_flag,error_allow_flag);
S40NEFA128KX150_S1_AG1_dpdctrl #(Tdpdh) Idpdctrl (CLOCK,RDEN,DPD,CEb,PORb,PROG,ERASE,error_allow_flag);
S40NEFA128KX150_S1_AG1_setconf #(Awidth,CONFAwidth,DIwidth,DCwidth,Tcfs,Tcfh,Tcfl,Twfs,Tconfen) Isetconf (conf_en,DPD_check,RECALL,CLOCK,PORb,opconf,CEb,WEb,CONFEN,A,DIN,opconf_req,opconf_rd,Dout_conf,opread,opprog_req,operase_req,error_allow_flag);
S40NEFA128KX150_S1_AG1_vrefctrl Ivrefctrl (PORb,VREF,error_allow_flag);
S40NEFA128KX150_S1_AG1_webpulse_chk  Iweb_pulsechk (WEb,CEb,PROG,ERASE,opprog_req,operase_req);
`ifdef UPF_MODE
S40NEFA128KX150_S1_AG1_vdd_chk #(Vvdd_max,Vvdd_min,Vvdd11_max,Vvdd11_min) Ivdd_chk(PORb,ERASE,PROG,pwr_ok,vdd,vdd11,gnd);
`endif
S40NEFA128KX150_S1_AG1_ARRDN_chk #(ARRDNnum) Iarrdn_chk (ARRDN,operase,opprog,opread_req,RDEN,CLOCK,CHIP,BLOCK,NVR,arrdn_error_flag);
S40NEFA128KX150_S1_AG1_nvr_cfg_chk Invr_cfg_chk (operase_req,NVR_CFG,CHIP,BLOCK,nvr_cfg_error_flag);
S40NEFA128KX150_S1_AG1_nvr_chk Invr_chk (operase_req,NVR,BLOCK,nvr_error_flag);
//Pump control
S40NEFA128KX150_S1_AG1_readchk #(ARRDNnum) Ireadchk(CLOCK,opread,ARRDN,NVR,NVR_CFG,RECALL,VREAD0,VREAD1);
S40NEFA128KX150_S1_AG1_pumpctrl #(TMwidth,FTwidth,Trcv_pg,Trcv_er,Trcv_sce) Ipumpctrl (PROG,PROG2,ERASE,WEb,FLASH_ID,CEb,CHIP,PORb,SUPPLYON,PROGEN_reg,PROGDR_reg,ERASEN_reg,CPMPEN_reg,RMPDN_reg,CLNUP_reg,TMBUS_reg,FTBUS_reg);

//S40NEFA128KX150_S1_AG1_testmode_typ_rpt #(MEMAwidth,ARRDNnum,error_allow_time,DOwidth,DIwidth,tTACC) Itestmode_typ_rpt(A,CEb,WEb,DPD,CLOCK,RDEN,PORb,CONFEN,TMEN,ARRDN,NVR,CHIP,PROG2,ERASE,PROG,VPP0,VPP1,TM0,TM1,VREAD1,pwr_ok,error_allow_flag,tm_opprog,tm_operase,opread,DIN,dis_norlrd_res_en,GOX_or_EXT_flag,MEO_flag,REF_PRG_CELL_flag,REF_VERIFY_CELL_flag,REF_SECERS_flag,REF_RD_NORM_RES_flag,REF_RD_VRD1_RES_flag,REF_RD_MRG0_RES_flag,REF_RD_MRG1_RES_flag,tm_exit_en,tm_entry_status,dis_norlrd_trm_en);

//S40NEFA128KX150_S1_AG1_testmode_timing_chk #(XAwidth,ARRDNnum,error_allow_time) Itestmode_timing_chk (XADD,CEb,WEb,DPD,CLOCK,RDEN,PORb,CONFEN,TMEN,ARRDN,NVR,CHIP,PROG2,ERASE,PROG,PREPG,VPP0,VPP1,TM0,TM1,pwr_ok,error_allow_flag,opread,opprog_req,operase,BLOCK,NVR_CFG,LCK_CFG);

//S40NEFA128KX150_S1_AG1_testmode_reference_trim #(MEMAwidth,DOwidth,DIwidth) Itestmode_reference_trim(A,CEb,WEb,CLOCK,RDEN,PORb,TMEN,CHIP,PROG2,VPP0,VPP1,TM0,TM1,VREAD1,pwr_ok,error_allow_flag,tm_opprog,tm_operase,opread,DOUT_from_tm,DIN,tm_exit_en,tm_entry_status,REF_VERIFY_CELL_flag,REF_PRG_CELL_flag,REF_TRIM_NUM_4NORL1,REF_TRIM_NUM_4NORL2,REF_TRIM_NUM_4MRG1,REF_TRIM_NUM_4VRD1,REF_SECERS_flag,dis_norlrd_trm_en);
endmodule


module S40NEFA128KX150_S1_AG1_tdpdsrw_chk (opprog,operase,CEb,PORb,DPD,vdd_flag,vdd11_flag,opread,CLOCK,error_allow_flag);
parameter Awidth        =18;
parameter Tdpdsr     =20_000;
parameter Tdpdsw     =20_000;
input opprog;
input operase;
input CEb;
input PORb;
input DPD;
input vdd_flag;
input vdd11_flag;
input opread;
input CLOCK;
input error_allow_flag;

reg read_flag; initial read_flag=0;
reg write_flag;initial write_flag=0;

realtime tr_read;
realtime tr_write;

always @(posedge CLOCK)
begin
  if (~CEb && PORb && (vdd_flag&&vdd11_flag) && ~DPD && opread) begin
  tr_read = $realtime;
  read_flag=1;
end
end
always @(negedge opprog or negedge operase)
begin
  if (~CEb && PORb && (vdd_flag&&vdd11_flag) && ~DPD ) begin
  tr_write = $realtime;
  write_flag=1;
end
end

always @(DPD or CEb)
begin
  if(DPD && CEb )
  begin
    if(read_flag &&($realtime-tr_read<Tdpdsr))
	begin
      $display("%m\tERROR_Tdpdsr_timing-001! Timing Violation@%.2fns:Tdpdsr,target=%.2fns",$realtime,Tdpdsr);   
	  `IP.error_index_dpdsr_chk = 1;
	end
	if(write_flag &&($realtime-tr_write<Tdpdsw))
	begin
      $display("%m\tERROR_Tdpdsw_timing-001! Timing Violation@%.2fns:Tdpdsw,target=%.2fns",$realtime,Tdpdsw);
	  `IP.error_index_dpdsw_chk = 1;
	end
  end		
end

endmodule

module S40NEFA128KX150_S1_AG1_webpulse_chk(WEb,CEb,PROG,ERASE,opprog_req,operase_req); 
input WEb;
input CEb;
input PROG;
input ERASE;
input opprog_req;
input operase_req;


reg WEb_latch_flag; //web pulse detect
initial WEb_latch_flag=0;

reg opprog_req_flag; initial opprog_req_flag=0;
reg operase_req_flag;initial operase_req_flag=0;

always @(negedge WEb )
begin
 if(opprog_req||operase_req)
   WEb_latch_flag=1'b1;
end

always @(posedge opprog_req)
begin
  opprog_req_flag=1;
end

always @(posedge operase_req)
begin
  operase_req_flag=1;
end

always @(negedge PROG or posedge CEb )
begin
  if(opprog_req_flag) begin
    if (!WEb_latch_flag) begin
      $display("%m\tWARNING-webpulse_chk-001! Wrong Condition@%.2fns:PROG pulse w/o web pulse,next read will fail",$realtime);
      `IP.error_index_webpulse_chk = 1;
      opprog_req_flag=0;
    end
  end 
end

always @(negedge ERASE or posedge CEb )
begin
  if(operase_req_flag) begin
    if (!WEb_latch_flag) begin
      $display("%m\tWARNING-webpulse_chk-002! Wrong Condition@%.2fns:ERASE pulse w/o web pulse,next read will fail",$realtime);
      `IP.error_index_webpulse_chk = 2;
      operase_req_flag=0;
    end
  end 
end

endmodule

module S40NEFA128KX150_S1_AG1_prg_ers_chk (CEb,PROG,PROG2,ERASE,CHIP,DIN,ARRDN,NVR,NVR_PRO,NVR_CFG,LCK_CFG,A,opprog,operase,opprog_req,opprog_seq_req,operase_req,prg_ers_req,error_allow_flag,PREPG,rdy_operase_4prgers,BLOCK);
parameter Awidth	=18;
parameter DIwidth	=35;
parameter XAwidth	=9;
parameter YAwidth	=5;
parameter SECwidth  =7;
parameter BLKAwidth =11;
parameter ARRDNnum	=8;
parameter NVR_PROnum	=5;  

parameter Talign	=5;
parameter Talign_CEb	=5;
input CEb;
input PROG;
input PROG2;
input ERASE;
input CHIP;
input [Awidth-1:0] A;
input [DIwidth-1:0] DIN;
input [ARRDNnum-1:0]ARRDN;
input NVR;
input [NVR_PROnum-1:0] NVR_PRO;
input NVR_CFG;
input LCK_CFG;
input error_allow_flag;
input opprog;
input opprog_req;
input opprog_seq_req;
input operase;
input operase_req;
input prg_ers_req;
input PREPG;
input rdy_operase_4prgers;
input BLOCK;

wire [XAwidth-1:0] XADD_pg=A[Awidth-1:YAwidth];
wire [Awidth-SECwidth-1:0] XADD_ers=A[Awidth-1:SECwidth];
wire [Awidth-BLKAwidth-1:0] XADD_block=A[Awidth-1:BLKAwidth];
wire [YAwidth-1:0] YADD=A[YAwidth-1:0];

//===========================================
// Check Aligned signals      
//===========================================
//
wire dr_PROG;
assign #(Talign,0) dr_PROG=PROG;
reg [XAwidth-1:0] d_XADD_pg; initial d_XADD_pg=XADD_pg;
always @(XADD_pg)
begin
  if  (dr_PROG) 
  begin
    #Talign d_XADD_pg=XADD_pg;
  end 
  else
  begin
    d_XADD_pg=XADD_pg;
  end
end  
always @(d_XADD_pg)
begin
  if ((dr_PROG) && error_allow_flag && opprog_req ) //new add
  begin
    $display("%m\tFATAL_prg_ers_chk-001! Wrong Condition@%.2fns:XADR switched during PROG",$realtime);
    `IP.error_index_prg_ers_chk=001;
  end 
end  

wire dr_ERASE;
assign #(Talign,0) dr_ERASE=ERASE;
reg [Awidth-SECwidth-1:0] d_ADD_ers; initial d_ADD_ers=XADD_ers;
always @(XADD_ers)
begin
  if (dr_ERASE)
  begin
    #Talign d_ADD_ers=XADD_ers;
  end 
  else
  begin
    d_ADD_ers = XADD_ers;
  end
end  

always @(d_ADD_ers)
begin
  if (~CHIP && ~BLOCK && dr_ERASE && error_allow_flag && operase_req) //new add
  begin
    $display("%m\tFATAL_prg_ers_chk-002! Wrong Condition@%.2fns:Address switched during sector ERASE",$realtime);
    `IP.error_index_prg_ers_chk=002;
  end 
end  

reg [Awidth-BLKAwidth-1:0] d_ADD_block; 
initial d_ADD_block=XADD_block;
always @(XADD_block)
begin
  if (dr_ERASE)
  begin
    #Talign d_ADD_block=XADD_block;
  end 
  else
  begin
    d_ADD_block = XADD_block;
  end
end 

always @(d_ADD_block)
begin
  if (BLOCK  && dr_ERASE && error_allow_flag && operase_req) //new add
  begin
    $display("%m\tFATAL_prg_ers_chk-003! Wrong Condition@%.2fns:xADR switched during block ERASE",$realtime);
    `IP.error_index_prg_ers_chk=003;
  end 
end  

reg d_CHIP; initial d_CHIP=CHIP;
always @(CHIP)
begin
  if (dr_ERASE) 
  begin
    #Talign d_CHIP=CHIP;
  end 
  else
  begin
    d_CHIP=CHIP;
  end
end  
always @(d_CHIP)
begin
  if (dr_ERASE && error_allow_flag && operase_req) //new add
  begin
    $display("%m\tFATAL_prg_ers_chk-004! Wrong Condition@%.2fns:CHIP switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=004;
  end 
end 

reg[ARRDNnum-1:0] d_ARRDN; initial d_ARRDN=ARRDN;
always @(ARRDN)
begin
  if (dr_ERASE || dr_PROG)
  begin
    #Talign d_ARRDN=ARRDN;
  end 
  else
  begin
    d_ARRDN=ARRDN;
  end
end  
always @(d_ARRDN)
begin
  if (dr_PROG && error_allow_flag && opprog_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-005! Wrong Condition@%.2fns:ARRDN switched during PROG",$realtime);
    `IP.error_index_prg_ers_chk=005;
  end 
  if (dr_ERASE && error_allow_flag && operase_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-006! Wrong Condition@%.2fns:ARRDN switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=006;
  end 
end  

reg d_NVR; initial d_NVR=NVR;
always @(NVR)
begin
  if (dr_ERASE || dr_PROG)
  begin
    #Talign d_NVR=NVR;
  end 
  else
  begin
    d_NVR=NVR;
  end
end  
always @(d_NVR)
begin
  if (dr_PROG && error_allow_flag && opprog_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-007! Wrong Condition@%.2fns:NVR switched during PROG",$realtime);
    `IP.error_index_prg_ers_chk=007;
  end 
  if (dr_ERASE && error_allow_flag && operase_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-008! Wrong Condition@%.2fns:NVR switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=008;
  end 
end  
reg d_NVR_CFG; initial d_NVR_CFG=NVR_CFG;
always @(NVR_CFG)
begin
  if (dr_ERASE || dr_PROG)
  begin
    #Talign d_NVR_CFG=NVR_CFG;
  end 
  else
  begin
    d_NVR_CFG=NVR_CFG;
  end
end  
always @(d_NVR_CFG)
begin
  if (dr_PROG && error_allow_flag && opprog_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-009! Wrong Condition@%.2fns:NVR_CFG switched during PROG",$realtime);
    `IP.error_index_prg_ers_chk=009;
  end 
  if (dr_ERASE && error_allow_flag && operase_req)
  begin
    $display("%m\tFATAL_prg_ers_chk-010! Wrong Condition@%.2fns:NVR_CFG switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=010;
  end 
end 
reg d_CEb; initial d_CEb=CEb;
always @(CEb)
begin
  if (dr_ERASE || dr_PROG)
  begin
    #Talign_CEb d_CEb=CEb;
  end 
  else
  begin
    d_CEb=CEb;
  end
end  

always @(d_CEb)
begin
  if (dr_PROG && error_allow_flag && PROG)
  begin
    $display("%m\tFATAL_prg_ers_chk-011! Wrong Condition@%.2fns:CEb switched during PROG",$realtime);
    `IP.error_index_prg_ers_chk=011;
  end 
  if (dr_ERASE && error_allow_flag && ERASE)
  begin
    $display("%m\tFATAL_prg_ers_chk-012! Wrong Condition@%.2fns:CEb switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=012;
  end 
end 


//===========================================
// Check non-Aligned signals      
//===========================================
always @(DIN)
begin
  #0;
  if (opprog && error_allow_flag)
  begin
    $display("%m\tERRORX_prg_ers_chk-013! Wrong Condition@%.2fns:DIN switched during PROG2 high",$realtime);
    `IP.error_index_prg_ers_chk=013;
  end 
end  

always @(YADD)
begin
  #0;
  if (opprog_seq_req && error_allow_flag)
  begin
    $display("%m\tERRORX_prg_ers_chk-014! Wrong Condition@%.2fns:YADR switched during PROG2 high",$realtime);
    `IP.error_index_prg_ers_chk=014;
  end 
end  

always @(PROG or ERASE)
begin
  #0;
  if (prg_ers_req && PROG && ERASE && error_allow_flag)
  begin
    $display("%m\tFATAL_prg_ers_chk-015! Wrong Condition@%.2fns:Both PROG and ERASE are high",$realtime);
    `IP.error_index_prg_ers_chk=015;
  end 
end  

always @(PROG2)
begin
  #0
  if (rdy_operase_4prgers && PROG2 && error_allow_flag)
  begin
    $display("%m\tFATAL_prg_ers_chk-016! Wrong Condition@%.2fns:PROG2 is high during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=016;
  end 
end  

reg d_LCK_CFG; initial d_LCK_CFG=LCK_CFG;
always @(LCK_CFG)
begin
  if (dr_ERASE || dr_PROG)
  begin
    #Talign d_LCK_CFG=LCK_CFG;
  end 
  else
  begin
    d_LCK_CFG=LCK_CFG;
  end
end  
always @(d_LCK_CFG)
begin
  if (dr_PROG && error_allow_flag && opprog_req && NVR_CFG)
  begin
    $display("%m\tFATAL_prg_ers_chk-0017! Wrong Condition@%.2fns:LCK_CFG switch during  NVR_CFG PROG",$realtime);
    `IP.error_index_prg_ers_chk=0017;
  end 
  if (dr_ERASE && error_allow_flag && operase_req && NVR_CFG)
  begin
    $display("%m\tFATAL_prg_ers_chk-018! Wrong Condition@%.2fns:LCK_CFG switch during NVR_CFG ERASE",$realtime);
    `IP.error_index_prg_ers_chk=018;
  end 
end  

reg d_BLOCK; initial d_BLOCK=BLOCK;
always @(BLOCK)
begin
  if (dr_ERASE) 
  begin
    #Talign d_BLOCK=BLOCK;
  end 
  else
  begin
    d_BLOCK=BLOCK;
  end
end  
always @(d_BLOCK)
begin
  if (dr_ERASE && error_allow_flag && operase_req) //new add
  begin
    $display("%m\tFATAL_prg_ers_chk-019! Wrong Condition@%.2fns:BLOCK switched during ERASE",$realtime);
    `IP.error_index_prg_ers_chk=019;
  end 
end 

endmodule


module S40NEFA128KX150_S1_AG1_thvchk (en,WEb,XADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
parameter Awidth	=17;
parameter YAwidth	=9;
parameter Thv		=15_000_000;
parameter SECwidth	=5;
parameter BLKAwidth	=11;
input en;
input WEb;
input [Awidth-YAwidth-1:0] XADD;
input opprog_req;
input operase;
input secsel;
input chpsel;
input blksel;
input PREPG;

realtime HVtime [{(Awidth-YAwidth){1'b1}}:0];
realtime tr_WEb=0;
realtime tf_WEb=0;

integer i;

initial
begin
  for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
    HVtime[i]=0;
end

wire WEb_hv = WEb | PREPG;

//always @(WEb)
always @(WEb_hv)
begin
  if (en && opprog_req) begin
    //if (~WEb) begin
    if (~WEb_hv) begin
      tf_WEb=$realtime;
    end
    else begin
      tr_WEb=$realtime;
      HVtime[XADD]=HVtime[XADD]+tr_WEb-tf_WEb;
      if (HVtime[XADD]>Thv) begin
        $display("%m\tERROR_thvchk-001! Timing Violation@%.2fns: Program HV Time (%.2f) of ROW %d is too long [Thv:%.2f]!",$realtime,HVtime[XADD],XADD,Thv);
        `IP.error_index_thvchk=001;
      end
    end
  end
end

always @(operase)
begin
  if (en) begin
    if (secsel)
    begin
      for (i=0;i<={(SECwidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[{XADD[Awidth-YAwidth-1:SECwidth-YAwidth],{(SECwidth-YAwidth){1'b0}}}+i]=1'b1;
      end
    end
	else if (blksel)
    begin
      for (i=0;i<={(BLKAwidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[{XADD[Awidth-YAwidth-1:BLKAwidth-YAwidth],{(BLKAwidth-YAwidth){1'b0}}}+i]=1'b1;
      end
    end
    else if (chpsel)
    begin
      for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[i]=1'b1;
      end
    end
  end
end
endmodule

module S40NEFA128KX150_S1_AG1_thvchk_nvr (en,WEb,XADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
parameter Awidth	=17;
parameter YAwidth	=9;
parameter Thv		=15_000_000;
parameter SECwidth	=5;
parameter BLKAwidth	=11;
input en;
input WEb;
input [Awidth-YAwidth-1:0] XADD;
input opprog_req;
input operase;
input secsel;
input chpsel;
input blksel;
input PREPG;

realtime HVtime [{(Awidth-YAwidth){1'b1}}:0];
realtime tr_WEb=0;
realtime tf_WEb=0;

integer i;

initial
begin
  for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
    HVtime[i]=0;
end

wire WEb_hv = WEb | PREPG;

//always @(WEb)
always @(WEb_hv)
begin
  if (en && opprog_req) begin
    //if (~WEb) begin
    if (~WEb_hv) begin
      tf_WEb=$realtime;
    end
    else begin
      tr_WEb=$realtime;
      HVtime[XADD]=HVtime[XADD]+tr_WEb-tf_WEb;
      if (HVtime[XADD]>Thv) begin
        $display("%m\tERROR_thvchk_nvr-001! Timing Violation@%.2fns: Program HV Time (%.2f) of ROW %d is too long [Thv:%.2f]!",$realtime,HVtime[XADD],XADD,Thv);
        `IP.error_index_thvchk_nvr=001;
      end
    end
  end
end

always @(operase)
begin
  if (en) begin
    if (secsel)
    begin
      for (i=0;i<={(SECwidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[{XADD[Awidth-YAwidth-1:SECwidth-YAwidth],{(SECwidth-YAwidth){1'b0}}}+i]=1'b1;
      end
    end
    else if (chpsel)
    begin
      for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[i]=1'b1;
      end
    end
  end
end
endmodule

module S40NEFA128KX150_S1_AG1_thvchk_half (en,WEb,XADD,opprog_req,operase,secsel,chpsel,blksel,PREPG);
parameter Awidth	=17;
parameter YAwidth	=9;
parameter Thv		=15_000_000;
parameter SECwidth	=5;
parameter BLKAwidth	=11;
input en;
input WEb;
input [Awidth-YAwidth-1:0] XADD;
input opprog_req;
input operase;
input secsel;
input chpsel;
input blksel;
input PREPG;

realtime HVtime [{(Awidth-YAwidth){1'b1}}:0];
realtime tr_WEb=0;
realtime tf_WEb=0;

integer i;

initial
begin
  for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
    HVtime[i]=0;
end

wire WEb_hv = WEb | PREPG;

//always @(WEb)
always @(WEb_hv)
begin
  if (en && opprog_req) begin
    //if (~WEb) begin
    if (~WEb_hv) begin
      tf_WEb=$realtime;
    end
    else begin
      tr_WEb=$realtime;
      HVtime[XADD]=HVtime[XADD]+tr_WEb-tf_WEb;
      if (HVtime[XADD]>Thv) begin
        $display("%m\tERROR_thvchk_half-001! Timing Violation@%.2fns: Program HV Time (%.2f) of ROW %d is too long [Thv:%.2f]!",$realtime,HVtime[XADD],XADD,Thv);
        `IP.error_index_thvchk_half=001;
      end
    end
  end
end

always @(operase)
begin
  if (en) begin
    if (secsel||blksel)
    begin
      for (i=0;i<={(SECwidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[i]=1'b1;
      end
    end
    else if (chpsel)
    begin
      for (i=0;i<={(Awidth-YAwidth){1'b1}};i=i+1)
      begin
        HVtime[i]=1'b1;
      end
    end
  end
end
endmodule

module S40NEFA128KX150_S1_AG1_setconf (conf_en,DPD_check,RECALL,CLOCK,PORb,opconf,CEb,WEb,CONFEN,A,DIN,opconf_req,opconf_rd,Dout_conf,opread,opprog_req,operase_req,error_allow_flag);
parameter Awidth	=18;
parameter CONFAwidth	=3;
parameter DIwidth	=35;
parameter DCwidth	=16;
parameter Tcfs  	=2;
parameter Tcfh	        =15;
parameter Tcfl	        =20000;
parameter Twfs		=2;
parameter Tconfen       =100;
parameter Talign	=5;

input conf_en;
input DPD_check;
input RECALL;
input CLOCK;
input opconf;
input CEb;
input WEb;
input CONFEN;
input [Awidth-1:0] A;
input [DIwidth-1:0] DIN;
input opconf_req;
input opconf_rd;
output [DCwidth-1:0] Dout_conf;
input PORb;
input opread;
input opprog_req;
input operase_req;
input error_allow_flag;

integer i;

wire  [DCwidth-1:0] Dout_conf;
reg [DCwidth-1:0] dout; initial dout=0; 
assign  Dout_conf = conf_en ? dout: {DCwidth{1'bz}};

wire d_CONFEN_cfs;
assign #(Tcfs,0) d_CONFEN_cfs=CONFEN;
wire d_CONFEN_wfs;
assign #(Twfs,0) d_CONFEN_wfs=CONFEN;

reg [DCwidth-1:0] CONF_REG [{CONFAwidth{1'b1}}:0]; 
reg [{CONFAwidth{1'b1}}:0] CONFed_REG;
reg CONFing; initial CONFing = 0;
reg [3:0] cnt_conf; initial cnt_conf = 0;
reg CONFing_last; initial CONFing_last=0;
reg web_flag; initial web_flag=0;
reg [CONFAwidth-1:0] addr_lat;
reg [CONFAwidth-1:0] addr_lat_rd;
reg [DCwidth-1:0] din_lat;

initial
begin
  for (i=0;i<={CONFAwidth{1'b1}};i=i+1)
  begin
    CONF_REG[i]={DCwidth{1'b1}};
    CONFed_REG[i]=0;
  end
end
wire CONFed=&CONFed_REG;
always @(negedge opconf)
begin
  if (PORb) begin
    addr_lat = A[CONFAwidth-1:0];
    din_lat = DIN[DCwidth-1:0];
    CONF_REG[addr_lat]=din_lat;
    CONFed_REG[addr_lat]=1;
    `ifdef DISPLAY 
      $display ("set configuration address is %h, configuration data is %b",addr_lat,din_lat);
	`endif
  end
end

always @(negedge PORb)
begin
  for (i=0;i<={CONFAwidth{1'b1}};i=i+1)
  begin
    CONF_REG[i]={DCwidth{1'b1}};
    CONFed_REG[i]=0;
  end
end
integer pos_CONF;
always @(WEb)begin
  if(!WEb)
  web_flag=1;
  else
  web_flag=0;
end  
always @(posedge CONFEN)
begin
 pos_CONF=$realtime;
end
always @(negedge CONFEN)
begin
  if(($realtime-pos_CONF<Tconfen) && web_flag && error_allow_flag)begin
    $display("%m\tERROR_setconfig_timing-001! Timing Violation@%.2fns:Tconfen,target=%.2fns",$realtime,Tconfen);
    `IP.error_index_setconf=001;
  end
  
end

 integer tr_CONFEN_cfs;
  always @(posedge d_CONFEN_cfs)
  begin
    tr_CONFEN_cfs = $realtime;
  end
  always @(negedge d_CONFEN_cfs)
  begin
    tr_CONFEN_cfs = 0;
  end
  always @(negedge CEb or DIN[DCwidth-1:0] or A[CONFAwidth-1:0] )
  begin
    if (d_CONFEN_cfs && !WEb) begin
      if (($realtime - tr_CONFEN_cfs > 0) && error_allow_flag) begin
        $display("%m\tERROR_setconfig_timing-002! Timing Violation@%.2fns:Tcfs,target=-%.2fns",$realtime,Tcfs);
        `IP.error_index_setconf=002;
      end
    end
  end

integer tr_CONFEN_wfs;
always @(posedge d_CONFEN_wfs)
begin
  tr_CONFEN_wfs = $realtime;
end
always @(negedge d_CONFEN_wfs)
begin
  tr_CONFEN_wfs = 0;
end
 always @(negedge WEb)
  begin
    if (d_CONFEN_wfs) begin
      if (($realtime - tr_CONFEN_wfs > 0) && error_allow_flag) begin
        $display("%m\tERROR_setconfig_timing-003 Timing Violation@%.2fns:Twfs,target=-%.2fns",$realtime,Twfs);
        `IP.error_index_setconf=003;
      end
    end
  end

//read config
always @(A[CONFAwidth-1:0] or opconf_req or WEb)
begin
  if (opconf_req && WEb) begin
    addr_lat_rd = A[CONFAwidth-1:0];
    dout = CONF_REG[addr_lat_rd];
  end
end

always @(posedge CONFEN)
begin
  CONFing = 1;
end

always @(posedge CONFed)
  begin
    CONFing = 0;
  end

always @(negedge CONFEN)
  begin
    if (~CEb && ~WEb) begin
      if (cnt_conf < 4'b1000) begin
        cnt_conf = cnt_conf+1;
      end
      else begin
        cnt_conf = cnt_conf;
      end
    end
  end

  always @(negedge CONFEN)
  begin
    #1;
    if (cnt_conf === 4'b1000) begin
      CONFing_last = 1;
      #(Tcfh+Tcfl-1);
      CONFing_last = 0;
    end
  end
  always @(negedge CONFing_last)
  begin
    if (cnt_conf === 4'b1000) begin
      #Talign;
      cnt_conf = 'h0;
    end
  end
  
  always @(posedge CLOCK)
  begin
    if(opread && !RECALL)
    begin
    if (cnt_conf === 4'b1000) begin 
      if (CONFing_last && DPD_check) begin
        $display("%m\tERROR_setconfig_timing-004! Timing Violation@%.2fns:Tcfl,target=%.2fns",$realtime,Tcfl);
        `IP.error_index_setconf=004;
      end
    end
  end
end

  always @(posedge opprog_req or posedge operase_req)
  begin
      if (cnt_conf === 4'b1000) begin
        if (CONFing_last && DPD_check) begin
          $display("%m\tERROR_setconfig_timing-005! Timing Violation@%.2fns:Tcfl,target=%.2fns",$realtime,Tcfl);
          `IP.error_index_setconf=005;
        end
      end
    end

endmodule

module S40NEFA128KX150_S1_AG1_flashcore (en,opprog,operase,secsel,chpsel,addr,Din,Dout_bus,op_termination,unprot_sector,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_en,tm_opprog,tm_operase);


parameter Awidth	=18;
parameter MAXwidth	={{Awidth}{1'b1}};
parameter DIwidth	=32;
parameter DOwidth	=32;
parameter SECwidth	=12;
parameter PAGEAwidth	=2;
parameter BLKAwidth	=11;
parameter WORDperSEC	=1024;
parameter DINSELwidth	=1;
parameter YAwidth	=6;
parameter REYwidth      =3;

input en;
input opprog;
input operase;
input secsel;
input chpsel;
input [Awidth-1:0] addr;
input [DIwidth-1:0] Din;
input blksel;
output [DOwidth-1:0] Dout_bus;
//output [DIwidth-1:0] Dout_bus;
input op_termination;

input [(2**(Awidth-SECwidth))-1:0] unprot_sector; 
input [DINSELwidth-1:0] dinsel;
input PREPG;
input nvr_cfg_recall;
input [REYwidth-1:0] ERS_RETRY_NUM;
input new_retry_flag;
input tm_en;
input tm_opprog;
input tm_operase;

integer i,j,wl_loop,wd_loop,sec_loop;
reg [DOwidth-1:0] dout; initial dout=0;  

//reg [DIwidth-1:0] do_reg [3:0]; 
reg [Awidth-1:0] addr_lat_rd;initial addr_lat_rd=0;
reg [Awidth-1:0] addr_lat_rd_recall;initial addr_lat_rd_recall=0;
wire [Awidth-1:0] addr_lat = addr;
reg  [Awidth-1:0] tmp_addr;initial tmp_addr=0;
wire [Awidth-1:0] addr_lat_prog = addr_lat;
reg [DIwidth-1:0] di_lat; initial di_lat=0;
reg secsel_lat; initial secsel_lat=0;
reg chpsel_lat; initial chpsel_lat=0;
reg blksel_lat; initial blksel_lat=0;

wire [DOwidth-1:0] Dout_bus;
assign  Dout_bus=en ? dout: {DOwidth{1'bz}};

reg [DOwidth-1:0] mem [0:{Awidth{1'b1}}];
reg [2**(Awidth-SECwidth)-1:0] ers_retry_ok; initial ers_retry_ok = 'h0;
reg [REYwidth-1:0] ers_retry_num [2**(Awidth-SECwidth)-1:0];

initial
begin
  for (i=0;i<={Awidth{1'b1}};i=i+1)
  begin
    mem[i]={DOwidth{1'b1}};
  end 
  for (i=0;i<={(Awidth-SECwidth){1'b1}};i=i+1)
  begin
    ers_retry_num[i]={{(REYwidth-1){1'b0}},1'b1};
  end
end

always @(new_retry_flag)
begin
  for (i=0;i<={(Awidth-SECwidth){1'b1}};i=i+1)
  begin
    ers_retry_num[i]={{(REYwidth-1){1'b0}},1'b1};
  end
  ers_retry_ok = 'h0;
end

always @(operase)
begin
  if (operase && en) begin
    if (chpsel) begin
      ers_retry_ok = {2**(Awidth-SECwidth){1'b1}};
    end
    else if (secsel) begin
      if (ERS_RETRY_NUM === 0) begin
        ers_retry_ok[addr_lat[Awidth-1:SECwidth]] = 1'b1;
      end
      else if (ers_retry_num[addr_lat[Awidth-1:SECwidth]] < ERS_RETRY_NUM) begin
        $display ("%.2fns %m#sector erase need retry!current erase number [%d],need erase number[%d]",$realtime,ers_retry_num[addr_lat[Awidth-1:SECwidth]],ERS_RETRY_NUM);
        ers_retry_num[addr_lat[Awidth-1:SECwidth]] = ers_retry_num[addr_lat[Awidth-1:SECwidth]] + 1;
        ers_retry_ok[addr_lat[Awidth-1:SECwidth]] = 0;
      end
      else if ( (ers_retry_num[addr_lat[Awidth-1:SECwidth]] == ERS_RETRY_NUM) || (ers_retry_num[addr_lat[Awidth-1:SECwidth]] >  ERS_RETRY_NUM) ) begin
        ers_retry_ok[addr_lat[Awidth-1:SECwidth]] = 1;
      end
    end//end secsel
    else if (blksel)begin 
      for (i=0;i<={(BLKAwidth-SECwidth){1'b1}};i=i+1)
      begin
        tmp_addr={addr_lat[Awidth-1:BLKAwidth],i[BLKAwidth-SECwidth-1:0]};
          if (ERS_RETRY_NUM === 0) begin
          ers_retry_ok[tmp_addr] = 1'b1;
        end
	  else if (ers_retry_num[tmp_addr] < ERS_RETRY_NUM) begin
          $display ("%.2fns %m#block erase need retry!current erase number [%d],need erase number[%d]",$realtime,ers_retry_num[tmp_addr],ERS_RETRY_NUM);
          ers_retry_num[tmp_addr] = ers_retry_num[tmp_addr] + 1;
          ers_retry_ok[tmp_addr] = 0;
        end
        else if ( (ers_retry_num[tmp_addr] == ERS_RETRY_NUM) || (ers_retry_num[tmp_addr] >  ERS_RETRY_NUM) ) begin
          ers_retry_ok[tmp_addr] = 1;
        end
	  end 
	end
  end
end

always @(addr or en or mem[addr])
begin
  if(en) begin
    if(addr <= MAXwidth) begin
      addr_lat_rd=  addr; 
	  dout=mem[addr_lat_rd];  
	  addr_lat_rd_recall={addr[Awidth-1:YAwidth+1],~addr[YAwidth],addr[YAwidth-1:0]};
      if (nvr_cfg_recall) begin
        if (mem[addr_lat_rd]!== mem[addr_lat_rd_recall]) begin
          dout = {DOwidth{1'bx}};
        end
      end
    end
    else begin
      dout={DOwidth{1'bx}};
    end
  end
end

wire [DINSELwidth:0] dinsel_int;
assign dinsel_int = {1'b0,dinsel};
reg [DINSELwidth:0] dinsel_int_lat;
reg prepg_err_flag;initial prepg_err_flag = 0;
reg no_prepg_flag;initial no_prepg_flag = 0;
reg pg_err_flag;initial pg_err_flag = 0;
reg [Awidth-1:0] word_addr;initial word_addr = 'h0;

genvar loop;
generate
  for (loop=0 ; loop<={DINSELwidth{1'b1}} ; loop=loop+1) begin
    always @(posedge opprog)
    begin
      #1;
      if (opprog && en) begin
        if (unprot_sector[addr_lat[Awidth-1:SECwidth]]) begin
          if (PREPG) begin //first PROG2 puls or twice PREPG in same address
            if (loop == dinsel_int) begin//loop
              for (i=0; i<DIwidth; i=i+1) begin 
                if ((~mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && ~Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                  prepg_err_flag = 1;
                end
                else if ((~mem[addr_lat_prog][i+dinsel_int*DIwidth] && Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'b1 && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                end
                else if ((mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = 1'bz;
                end
              end //for
              if (prepg_err_flag) begin
                $display("%m\tERROR_flashcore-001! Wrong Condition@%.2fns:preprog 0 cell at addr %h",$realtime,addr_lat);
                `IP.error_index_flashcore = 1;
              end
            end //loop
          end
          else begin //prepg 
            if (loop == dinsel_int) begin
              for (i=0; i<DIwidth; i=i+1) begin 
                if ((mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = 1'bz;
                end
                else begin
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i] ) begin //no prepg
                    no_prepg_flag = 1;
                  end
                  else if (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'b0 && ~Din[i]) begin
                    pg_err_flag = 1;
                  end
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                end
              end
              if (pg_err_flag) begin
                $display("%m\tERROR_flashcore-002! Wrong Condition@%.2fns:prog 0 cell at addr %h",$realtime,addr_lat);
                `IP.error_index_flashcore = 2;
              end
              if (no_prepg_flag) begin
                $display("%m\tWARNING_flashcore-003! Wrong Condition@%.2fns:endurance affected at addr",$realtime,addr_lat);
                `IP.error_index_flashcore = 3;
              end
            end
          end
        end
      end
    end

    always @(negedge opprog)
    begin:real_flash_program
      #1;
      if (en) begin
        if (~op_termination) begin
          if (unprot_sector[addr_lat[Awidth-1:SECwidth]] ) begin
            prepg_err_flag = 0;
            no_prepg_flag = 0;
            pg_err_flag = 0;
            if (loop == dinsel_int) begin
              if (PREPG) begin //first prepg
                for (i=0; i<DIwidth; i=i+1) begin 
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] !== 1'bz) begin //prepg ok
                    mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & Din[i];   
					ers_retry_num[addr_lat_prog[Awidth-1:SECwidth]] ={{(REYwidth-1){1'b0}},1'b1};
                    ers_retry_ok[addr_lat_prog[Awidth-1:SECwidth]] = 0;
                  end
                end
              end
              else begin //
                for (i=0; i<DIwidth; i=i+1) begin 
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] !== 1'bz) begin //prepg ok
                    mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & Din[i];   
					ers_retry_num[addr_lat_prog[Awidth-1:SECwidth]] ={{(REYwidth-1){1'b0}},1'b1};
                    ers_retry_ok[addr_lat_prog[Awidth-1:SECwidth]] = 0;
                  end
                end
              end
            end
          end //if unprot
        end //if op_ter
      end
    end
  end
endgenerate


always @(posedge operase)
begin
  #1;
  if (operase && en) begin
    secsel_lat = secsel;
    chpsel_lat = chpsel;
    blksel_lat = blksel;
    if (secsel_lat) begin
      if (unprot_sector[addr_lat[Awidth-1:SECwidth]]) begin
        for (i=0;i<={SECwidth{1'b1}};i=i+1) begin
          mem[{addr_lat[Awidth-1:SECwidth],{SECwidth{1'b0}}}+i]={DOwidth{1'bx}};
        end
      end
    end
    else if (chpsel_lat) begin
      for (j=0; j<(2**(Awidth-SECwidth)); j=j+1) begin
        if (unprot_sector[j]) begin
          for (i=0;i<={SECwidth{1'b1}};i=i+1) begin
            mem[{j[Awidth-SECwidth-1:0],{SECwidth{1'b0}}}+i]={DOwidth{1'bx}};
          end
        end
      end
    end
   else if (blksel_lat) begin
      for (i=0; i<={BLKAwidth{1'b1}}; i=i+1) begin
        if (unprot_sector[addr_lat[Awidth-1:SECwidth]]) begin
          mem[{addr_lat[Awidth-1:BLKAwidth],{BLKAwidth{1'b0}}}+i]={DOwidth{1'bx}};
        end
      end
    end
  end
end

always @(negedge operase)
begin:real_flash_erase
  #1;
  if (en)
  begin
    if (~op_termination)
    begin
      if (secsel_lat)
      begin
        if (unprot_sector[addr_lat[Awidth-1:SECwidth]] && ers_retry_ok[addr_lat[Awidth-1:SECwidth]]) begin
          for (i=0;i<={SECwidth{1'b1}};i=i+1)
          begin
              mem[{addr_lat[Awidth-1:SECwidth],{SECwidth{1'b0}}}+i]={DOwidth{1'b1}};
          end
        end
      end
      else if (chpsel_lat)
      begin
          for (j=0; j<(2**(Awidth-SECwidth)); j=j+1) begin
            if (unprot_sector[j]) begin
              for (i=0;i<={SECwidth{1'b1}};i=i+1)
              begin
                mem[{j[Awidth-SECwidth-1:0],{SECwidth{1'b0}}}+i]={DOwidth{1'b1}};
              end
            end
          end
      end
      else if (blksel_lat) begin
        for (i=0;i<={BLKAwidth{1'b1}};i=i+1) begin
          if (unprot_sector[addr_lat[Awidth-1:SECwidth]] && ers_retry_ok[addr_lat[Awidth-1:SECwidth]]) begin
              mem[{addr_lat[Awidth-1:BLKAwidth],{BLKAwidth{1'b0}}}+i]={DOwidth{1'b1}};
          end//if unprot_sec
        end
      end
    end
  end
end

endmodule

module S40NEFA128KX150_S1_AG1_flashcore_half(en,opprog,operase,secsel,chpsel,addr,Din,Dout_bus,op_termination,unprot_sector,dinsel,PREPG,nvr_cfg_recall,blksel,ERS_RETRY_NUM,new_retry_flag,tm_en,tm_opprog,tm_operase);

parameter Awidth	=18;
parameter MAXwidth	={{Awidth}{1'b1}};
parameter DIwidth	=32;
parameter DOwidth	=32;
parameter SECwidth	=12;
parameter PAGEAwidth	=2;
parameter BLKAwidth	=13;
parameter WORDperSEC	=1024;
parameter DINSELwidth   =1;
parameter YAwidth       =13;
parameter REYwidth      =3;

input en;
input opprog;
input operase;
input secsel;
input chpsel;
input [Awidth-1:0] addr;
input [DIwidth-1:0] Din;
input tm_en;
input tm_opprog;
input tm_operase;
output [DOwidth-1:0] Dout_bus;
//output [DIwidth-1:0] Dout_bus;
input op_termination;
input [DINSELwidth-1:0] dinsel;
input unprot_sector; 
input PREPG;
input nvr_cfg_recall;
input blksel;
input [REYwidth-1:0] ERS_RETRY_NUM;
input new_retry_flag;

integer i,j,wl_loop,wd_loop;
reg [DOwidth-1:0] dout; initial dout=0;  
reg [Awidth-1:0] addr_lat_rd;initial addr_lat_rd=0;
reg [Awidth-1:0] addr_lat_rd_recall;initial addr_lat_rd_recall=0;
wire [Awidth-1:0] addr_lat = addr;
reg [DIwidth-1:0] di_lat; initial di_lat=0;
wire [Awidth-1:0] addr_lat_prog = addr_lat;
reg secsel_lat; initial secsel_lat=0;
reg chpsel_lat; initial chpsel_lat=0;
reg blksel_lat; initial blksel_lat=0;


assign  Dout_bus=en ? dout: {DOwidth{1'bz}};

reg [DOwidth-1:0] mem [0:MAXwidth];

wire [DINSELwidth:0] dinsel_int;
assign dinsel_int = {1'b0,dinsel};
reg [DINSELwidth:0] dinsel_int_lat;
reg prepg_err_flag;initial prepg_err_flag = 0;
reg no_prepg_flag;initial no_prepg_flag = 0;
reg pg_err_flag;initial pg_err_flag = 0;

reg ers_retry_ok; initial ers_retry_ok = 'h0;
reg [REYwidth-1:0] ers_retry_num; 


initial
begin
  for (i=0;i<=MAXwidth;i=i+1)
  begin
    mem[i]={DOwidth{1'b1}};
  end
  ers_retry_num={{(REYwidth-1){1'b0}},1'b1};
end

always @(new_retry_flag)
begin
  ers_retry_num={{(REYwidth-1){1'b0}},1'b1};
  ers_retry_ok = 0;
end


always @(operase)
begin
  if (operase && en) begin
    if (chpsel) begin
      ers_retry_ok = 1'b1;
    end
    else if (secsel|| blksel) begin
      if (ERS_RETRY_NUM ===0) begin
        ers_retry_ok = 1'b1;
      end
      else if (ers_retry_num < ERS_RETRY_NUM) begin
        $display ("%.2fns %m#sector or block erase need retry!current erase number [%d],need erase number[%d]",$realtime,ers_retry_num,ERS_RETRY_NUM);
        ers_retry_num = ers_retry_num + 1;
        ers_retry_ok = 0;
      end
      else if ( (ers_retry_num == ERS_RETRY_NUM) || (ers_retry_num >  ERS_RETRY_NUM) ) begin
        ers_retry_ok = 1;
      end
    end
  end
end


always @(addr or en or mem[addr])
begin
  if(en) begin
    if(addr <= MAXwidth) begin
      addr_lat_rd= addr;
      dout=mem[addr_lat_rd];
      if (nvr_cfg_recall) begin
        addr_lat_rd_recall={addr[Awidth-1:YAwidth+1],~addr[YAwidth],addr[YAwidth-1:0]};
        if (mem[addr_lat_rd]!== mem[addr_lat_rd_recall]) begin
          dout = {DOwidth{1'bx}};
        end
      end
    end
    else begin
      dout={DOwidth{1'bx}};
    end
  end
end

genvar loop;
generate
for (loop=0 ; loop<={DINSELwidth{1'b1}} ; loop=loop+1) begin
    always @(posedge opprog)
    begin
      #1;
      if (opprog && en) begin
        if (unprot_sector) begin
          if (PREPG) begin //first PROG2 puls or twice PREPG in same address
            if (loop == dinsel_int) begin//loop
              for (i=0; i<DIwidth; i=i+1) begin 
                if ((~mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && ~Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                  prepg_err_flag = 1;
                end
                else if ((~mem[addr_lat_prog][i+dinsel_int*DIwidth] && Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'b1 && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                end
                else if ((mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i]) || (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = 1'bz;
                end
              end //for
              if (prepg_err_flag) begin
                $display("%m\tERROR_flashcore_half-001! Wrong Condition@%.2fns:preprog 0 cell at addr %h",$realtime,addr_lat);
                `IP.error_index_flashcore_half = 1;
              end
            end //loop
          end
          else begin //prepg 
            if (loop == dinsel_int) begin
              for (i=0; i<DIwidth; i=i+1) begin 
                if ((mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'bz && Din[i])) begin
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = 1'bz;
                end
                else begin
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] && ~Din[i] ) begin //no prepg
                    no_prepg_flag = 1;
                  end
                  else if (mem[addr_lat_prog][i+dinsel_int*DIwidth] == 1'b0 && ~Din[i]) begin
                    pg_err_flag = 1;
                  end
                  mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & (Din[i] | {1'bx}); 
                end
              end
              if (pg_err_flag) begin
                $display("%m\tERROR_flashcore_half-002! Wrong Condition@%.2fns:prog 0 cell at addr %h",$realtime,addr_lat);
                `IP.error_index_flashcore_half = 2;
              end
              if (no_prepg_flag) begin
                $display("%m\tWARNING_flashcore_half-003! Wrong Condition@%.2fns:endurance affected at addr",$realtime,addr_lat);
                `IP.error_index_flashcore_half = 3;
              end
            end
          end
        end
      end
    end

    always @(negedge opprog)
    begin:real_flash_program
      #1;
      if (en) begin
        if (~op_termination) begin
          if (unprot_sector ) begin
            prepg_err_flag = 0;
            no_prepg_flag = 0;
            pg_err_flag = 0;
            if (loop == dinsel_int) begin
              if (PREPG) begin //first prepg
                for (i=0; i<DIwidth; i=i+1) begin 
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] !== 1'bz) begin //prepg ok
                    mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & Din[i]; 
                    ers_retry_num={{(REYwidth-1){1'b0}},1'b1};
                    ers_retry_ok = 0;
                  end
                end
              end
              else begin //
                for (i=0; i<DIwidth; i=i+1) begin 
                  if (mem[addr_lat_prog][i+dinsel_int*DIwidth] !== 1'bz) begin //prepg ok
                    mem[addr_lat_prog][i+dinsel_int*DIwidth] = mem[addr_lat_prog][i+dinsel_int*DIwidth] & Din[i]; 
                    ers_retry_num={{(REYwidth-1){1'b0}},1'b1};
                    ers_retry_ok = 0;
				//	prers_num=0;
                  end
                end
              end
            end
          end //if unprot
        end //if op_ter
      end
    end
  end
endgenerate

always @(posedge operase)
begin
  //#1;
  if (operase && en ) begin
    secsel_lat = secsel;
    chpsel_lat = chpsel;
    blksel_lat = blksel;
    if (secsel_lat ||blksel_lat  ) begin
      if (unprot_sector) begin
        for (i=0;i<={SECwidth{1'b1}};i=i+1) begin
          mem[i]={DOwidth{1'bx}};
        end
      end
    end
	else if (chpsel_lat)begin
	  if (unprot_sector) begin
          for (i=0;i<={SECwidth{1'b1}};i=i+1) begin
            mem[i]={DOwidth{1'bx}};
          end
	  end	  
	end
  end
end

always @(negedge operase)
begin:real_flash_erase
  #1;
  if (en )
  begin
    if (~op_termination)
    begin
      if (secsel_lat || blksel_lat || chpsel_lat)
      begin
        if (unprot_sector && ers_retry_ok) begin
          for (i=0;i<={SECwidth{1'b1}};i=i+1)
          begin
              mem[i]={DOwidth{1'b1}};
          end
        end
      end
    end
  end
end

endmodule

module S40NEFA128KX150_S1_AG1_poweron (CLOCK,PORb,SUPPLYON,opread,opprog_req,operase_req,vdd_flag,vdd11_flag,error_allow_flag);

parameter Trhr	=5000;
parameter Trlr  =100;
parameter Tpus	=500;
parameter Tpds	=100;
parameter Tpup	=1000;
parameter Tpdp	=5;

input CLOCK;
input PORb;
input SUPPLYON;
input opread;
input opprog_req;
input operase_req;
input vdd_flag;
input vdd11_flag;
input error_allow_flag;

realtime tr_porb=0;
realtime tf_porb=0;
realtime tr_supplyon=0;
realtime tf_supplyon=0;
realtime tf_ceb=0;
realtime tr_ceb=0;
realtime tr_vdd=0;
realtime tf_vdd=0;
realtime tr_vdd11=0;
realtime tf_vdd11=0;
realtime tf_write=0;

always @(posedge vdd_flag)
begin
  tr_vdd = $realtime;
end

always @(posedge vdd11_flag)
begin
  tr_vdd11 = $realtime;
end

always @(negedge vdd_flag)
begin
  tf_vdd = $realtime;
end

always @(negedge vdd11_flag)
begin
  tf_vdd11 = $realtime;
end

always @(negedge PORb)
begin
  tf_porb = $realtime;
end

always @(SUPPLYON)
begin
  if(SUPPLYON) begin
    tr_supplyon=$realtime;
    if (tr_supplyon - tr_vdd < Tpus && vdd_flag && $realtime > 0) begin
      $display("%m\tERROR_poweron-001! Timing Violation@%.2fns:Tpus,target=%.2fns",$realtime,Tpus);
      `IP.error_index_poweron=001;
    end
    if (tr_supplyon - tr_vdd11 < Tpus && vdd11_flag && $realtime > 0) begin
      $display("%m\tERROR_poweron-002! Timing Violation@%.2fns:Tpus,target=%.2fns",$realtime,Tpus);
      `IP.error_index_poweron=002;
    end
  end 
  else 
    begin
      tf_supplyon=$realtime;
	  if (tf_supplyon - tf_porb < Tpdp  && $realtime > 0) begin
        $display("%m\tERROR_poweron-003! Timing Violation@%.2fns:Tpdp,target=%.2fns",$realtime,Tpdp);
        `IP.error_index_poweron=003;
      end
      if (tf_supplyon - tf_vdd > Tpds && !vdd_flag ) begin
        $display("%m\tERROR_poweron-004! Timing Violation@%.2fns:Tpds,target=-%.2fns",$realtime,Tpds);
        `IP.error_index_poweron=004;
      end
      if (tf_supplyon - tf_vdd11 > Tpds && !vdd11_flag ) begin
        $display("%m\tERROR_poweron-005! Timing Violation@%.2fns:Tpds,target=-%.2fns",$realtime,Tpds);
        `IP.error_index_poweron=005;
      end
  end
end

always @(posedge PORb)
begin
  if(PORb) begin
      tr_porb=$realtime;
      if (tr_porb - tr_supplyon < Tpup && SUPPLYON && error_allow_flag) begin
        $display("%m\tERROR_poweron-006! Timing Violation@%.2fns:Tpup,target=%.2fns",$realtime,Tpup);
        `IP.error_index_poweron=006;
      end
  end
end

always @(posedge CLOCK)
begin
  if(opread)  begin
    tf_ceb=$realtime;
    if (tf_ceb-tr_porb < Trhr &&  error_allow_flag) begin
      $display("%m\tERROR_poweron-007! Timing Violation@%.2fns:Trhr,target=%.2fns",$realtime,Trhr);
      `IP.error_index_poweron=007;
    end
  end
end

always @(opprog_req or operase_req)
begin
  if(opprog_req ||operase_req)begin
    tf_ceb=$realtime;
    if (tf_ceb - tr_porb < Trhr  && error_allow_flag) 
      begin
        $display("%m\tERROR_poweron-008! Timing Violation@%.2fns:Trhr,target=%.2fns",$realtime,Trhr);
        `IP.error_index_poweron=008;
      end
  end
end

always @(negedge opprog_req or negedge operase_req)
begin
  tf_write=$realtime;
end
always @(negedge PORb)
begin
  if(PORb==0)begin
    tf_porb=$realtime;
    if (tf_porb -tf_write < Trlr  && error_allow_flag) 
    begin
      $display("%m\tERROR_poweron-009! Timing Violation@%.2fns:Trlr,target=%.2fns",$realtime,Trlr);
      `IP.error_index_poweron=009;
    end
  end
end
endmodule


module S40NEFA128KX150_S1_AG1_dpdctrl (CLOCK,RDEN,DPD,CEb,PORb,PROG,ERASE,error_allow_flag);
parameter Tdpdh	=5_000;
input CLOCK;
input RDEN;
input DPD;
input CEb;
input PORb;
input PROG;
input ERASE;
//input Timing_1_read;
input error_allow_flag;

wire df_DPD;
assign #(0,Tdpdh) df_DPD=DPD;

always @(posedge CLOCK)
begin
  if( (~CEb) && RDEN)
  begin
  if (df_DPD && ~DPD && PORb && error_allow_flag)
  begin
    $display("%m\tERROR_dpdctrl-001! Timing Violation@%.2fns:Tdpdh,target=%.2fns",$realtime,Tdpdh);
    `IP.error_index_dpdctrl=001;
  end
 end
end

always @(posedge PROG or posedge ERASE)
begin
  if(~CEb) 
  begin
  if(df_DPD && ~DPD && PORb && error_allow_flag)
  begin
    $display("%m\tERROR_dpdctrl-002! Timing Violation@%.2fns:Tdpdh,target=%.2fns",$realtime,Tdpdh);
    `IP.error_index_dpdctrl=002;
    end
  end
end

endmodule

module S40NEFA128KX150_S1_AG1_tprogchk (PREPG,PROG2,WEb,opprog,opprog_req,error_allow_flag);
parameter Tprogmin        =16_000;
parameter Tprogmax        =20_000;
parameter Tprepgmin       =2_500;
parameter Tprepgmax       =3_500;
parameter Tpgsmin        =16_000;
parameter Tpgsmax        =20_000;
parameter Tprepgsmin       =2_500;
parameter Tprepgsmax       =3_500;

input opprog;
input error_allow_flag;
input PREPG;
input PROG2;
input WEb;
input opprog_req;

realtime tr_prog=0;
realtime tf_prog=0;
realtime tr_preprog=0;
realtime tf_preprog=0;
realtime tf_setup=0;		//indicate negedge PREPG 
realtime tf_web=0;		//indicate negedge WEb
realtime tr_prog2=0;		//indicate posedge PROG2, either with or without prepg
realtime tf_prog2=0;
realtime tr=0;			//indicate posedge PROG2, only when without prepg
integer i;
reg [31:0] prg_counter; initial prg_counter = 'h0;
reg [31:0] prepg_counter; initial prepg_counter = 'h0;
always @(opprog)
begin
  if (opprog && ~PREPG) begin
    tr_prog=$realtime;
  end
  else if (~opprog && ~PREPG) begin
    tf_prog=$realtime;
    i=tf_prog-tr_prog;
    if (i<Tprogmin && error_allow_flag) begin
      $display("%m\tERROR_tprogchk-001! Timing Violation@%.2fns: Tprog (%.2f) is too short [Tprog(min):%.2f]!",$realtime,tf_prog-tr_prog,Tprogmin);
      `IP.error_index_tprogchk=001;
    end
    if (i>Tprogmax && error_allow_flag) begin
      $display("%m\tERROR_tprogchk-002! Timing Violation@%.2fns: Tprog (%.2f) is too long [Tprog(max):%.2f]!",$realtime,tf_prog-tr_prog,Tprogmax);
      `IP.error_index_tprogchk=002;
    end
  end
end
always @(opprog)
begin
  if (opprog && PREPG) begin
    tr_preprog=$realtime;
  end
  else if (~opprog && PREPG) begin
    tf_preprog=$realtime;
    i=tf_preprog-tr_preprog;
    if (i<Tprepgmin && error_allow_flag) begin
      $display("%m\tERROR_tprogchk-003! Timing Violation@%.2fns: Tpreprog (%.2f) is too short for preprog [Tpreprog(min):%.2f]!",$realtime,tf_preprog-tr_preprog,Tprepgmin);
      `IP.error_index_tprogchk=003;
    end
    if (i>Tprepgmax && error_allow_flag) begin
      $display("%m\tERROR_tprogchk-004! Timing Violation@%.2fns: Tpreprog (%.2f) is too long for preprog [Tpreprog(max):%.2f]!",$realtime,tf_preprog-tr_preprog,Tprepgmax);
      `IP.error_index_tprogchk=004;
    end
  end
end

always @(PROG2 or opprog_req )
begin
  if(opprog_req && WEb)
    prg_counter =1;
  else if (opprog_req && PROG2)
   #0.1 prg_counter =1+prg_counter;
  else if(~opprog_req)
    prg_counter = 'h0;
end

reg flag ; initial flag=0;
always @(PREPG )
begin
  if(~PREPG&&opprog_req)begin
    tf_setup=$realtime;
	flag=1;
  end	
end

always @(negedge WEb )
begin
  if(~WEb && ~PROG2&&prg_counter==32'h1 )begin
      tf_web=$realtime;
  end
end

always @(posedge PROG2)
begin
  if(~WEb &&PROG2 &&prg_counter==32'h1 )
  begin
     tr_prog2=$realtime;
     i=tr_prog2-tf_web;
     if (i<Tpgsmin && error_allow_flag&& opprog_req) begin
      $display("%m\tERROR_tprogchk-005! Timing Violation@%.2fns: Tpgs (%.2f) is too short  [Tpgs(min):%.2f]!",$realtime,tr_prog2-tf_web,Tpgsmin);
      `IP.error_index_tprogchk=005;
    end
    if (i>Tpgsmax && error_allow_flag&& opprog_req) begin
      $display("%m\tERROR_tprogchk-006! Timing Violation@%.2fns: Tpgs (%.2f) is too long  [Tpgs(max):%.2f]!",$realtime,tr_prog2-tf_web,Tpgsmax);
      `IP.error_index_tprogchk=006;
    end
  end	
  if(~PREPG &&PROG2&&flag)
  begin
    tr=$realtime;
    i=tr-tf_setup;
   if (i<Tprepgsmin && error_allow_flag&& opprog_req) begin
      $display("%m\tERROR_tprogchk-007! Timing Violation@%.2fns: Tprepgs (%.2f) is too short  [Tprepgs(min):%.2f]!",$realtime,tr-tf_setup,Tprepgsmin);
      `IP.error_index_tprogchk=007;
    end
    if (i>Tprepgsmax && error_allow_flag&& opprog_req) begin
      $display("%m\tERROR_tprogchk-008! Timing Violation@%.2fns: Tprepgs (%.2f) is too long  [Tprepgs(max):%.2f]!",$realtime,tr-tf_setup,Tprepgsmax);
      `IP.error_index_tprogchk=008;
    end
	flag=0;
  end	
end


endmodule


module S40NEFA128KX150_S1_AG1_terasechk (operase,secsel,chpsel,blksel,ERS_RETRY_NUM,error_allow_flag);
parameter Terasemin     =16_000_000;
parameter Terasemax     =20_000_000;
parameter Tscemin       =16_000_000;
parameter Tscemax       =20_000_000;
parameter Terasemin_retry       =800_000;
parameter Terasemax_retry       =1_000_000;
parameter REYwidth = 2;

input operase;
input secsel;
input chpsel;
input error_allow_flag;
input blksel;
input [REYwidth-1:0] ERS_RETRY_NUM;



realtime tr_erase=0;
realtime tf_erase=0;
integer i;

always @(operase)
begin
  if (operase) begin
    tr_erase=$realtime;
  end
  else if (~operase) begin
    tf_erase=$realtime;
    i=tf_erase-tr_erase;
    if (secsel||blksel) begin
      if (ERS_RETRY_NUM === 0) begin
          if (i<Terasemin && error_allow_flag) begin
            $display("%m\tERRORX_terase-001! Timing Violation@%.2fns: Tsector/block_erase (%.2f) is too short [Terase(min):%.2f]!",$realtime,tf_erase-tr_erase,Terasemin);
            `IP.error_index_terasechk=001;
          end
          if (i>Terasemax && error_allow_flag) begin
            $display("%m\tERRORX_terase-002! Timing Violation@%.2fns: Tsector/block_erase (%.2f) is too long [Terase(max):%.2f]!",$realtime,tf_erase-tr_erase,Terasemax);
            `IP.error_index_terasechk=002;
          end
      end 
      else begin
          if (i<Terasemin_retry && error_allow_flag) begin
            $display("%m\tERRORX_terase-003! Timing Violation@%.2fns: Tsector/block_retry_erase (%.2f) is too short [Terase_retry(min):%.2f]!",$realtime,tf_erase-tr_erase,Terasemin_retry);
            `IP.error_index_terasechk=003;
          end
          if (i>Terasemax_retry && error_allow_flag) begin
            $display("%m\tERRORX_terase-004! Timing Violation@%.2fns: Tsector/block_retry_erase (%.2f) is too long [Terase_retry(max):%.2f]!",$realtime,tf_erase-tr_erase,Terasemax_retry);
            `IP.error_index_terasechk=004;
          end
      end 
    end
    else if (chpsel) begin
      if (i<Tscemin && error_allow_flag) begin
        $display("%m\tERRORX_terasechk-005! Timing Violation@%.2fns: Tchip_erase (%.2f) is too short [Tsce(min):%.2f]!",$realtime,tf_erase-tr_erase,Tscemin);
        `IP.error_index_terasechk=005;
      end
      if (i>Tscemax && error_allow_flag) begin
        $display("%m\tERRORX_terasechk-006! Timing Violation@%.2fns: Tchip_erase (%.2f) is too long [Tsce(max):%.2f]!",$realtime,tf_erase-tr_erase,Tscemax);
        `IP.error_index_terasechk=006;
      end
    end
  end
end

endmodule

module S40NEFA128KX150_S1_AG1_retry_value_chk (operase,secsel,blksel,chpsel,RETRY,ERS_RETRY_NUM);
parameter RETRYwidth        =2;
parameter REYwidth        =2;

input operase;
input secsel;
input blksel;
input chpsel;
input [RETRYwidth-1:0]  RETRY;
input [REYwidth-1:0] ERS_RETRY_NUM;

always @(posedge operase)
begin
   if (RETRY!=={RETRYwidth{1'b1}} && chpsel) begin
      $display("%m\tERROR_retry_value_chk-002! Wrong Condition@%.2fns: RETRY should be 2'b11 when do chip erase operation, now RETRY = 2'b%b",$realtime,RETRY);
      `IP.error_index_retryvalue_chk=002;
   end
   if (RETRY!=={RETRYwidth{1'b1}} && (secsel||blksel) && ERS_RETRY_NUM === 0) begin
      $display("%m\tERROR_retry_value_chk-001! Wrong Condition@%.2fns: RETRY should be 2'b11 when do single pulse sector/block erase operation, now RETRY = 2'b%b",$realtime,RETRY);
      `IP.error_index_retryvalue_chk=001;
   end
end
endmodule

module S40NEFA128KX150_S1_AG1_readchk (CLOCK,opread,ARRDN,NVR,NVR_CFG,RECALL,VREAD0,VREAD1);
parameter ARRDNnum = 2;
input CLOCK;
input opread;
input [ARRDNnum-1:0] ARRDN;
input NVR;
input NVR_CFG;
input RECALL;
input VREAD0;
input VREAD1;

always @(posedge CLOCK)
begin
   if (opread && RECALL !=1'b1 && VREAD0 !=1'b1 && VREAD1 !=1'b1 && NVR && ~NVR_CFG && ~(|ARRDN))
   begin
    $display("%m\tERROR-readchk-001! Wrong Condition@%.2fns: normal or safety read is not allowed when NVR = 1",$realtime);
    `IP.error_index_readchk=001;
   end

   if (opread && RECALL !=1'b1 && VREAD0 !=1'b1 && VREAD1 !=1'b1 && ~NVR && NVR_CFG && ~(|ARRDN))
   begin
    $display("%m\tERROR-readchk-002! Wrong Condition@%.2fns: normal or safety read is not allowed when NVR_CFG = 1",$realtime);
    `IP.error_index_readchk=002;
   end

   if (opread && RECALL !=1'b0 && ~NVR && ~NVR_CFG && |ARRDN && ((ARRDN & (ARRDN-1)) == {ARRDNnum{1'b0}}))
   begin
    $display("%m\tWARNING-readchk-003! Wrong Condition@%.2fns: RECALL is suggested to be 1'b0 during read ARRDN array,now RECALL = 1'b%b",$realtime,RECALL);
    `IP.error_index_readchk=003;
   end

   if (opread && RECALL !=1'b0 && ~NVR && ~NVR_CFG && ~(|ARRDN))
   begin
    $display("%m\tWARNING-readchk-004! Wrong Condition@%.2fns: RECALL is suggested to be 1'b0 during read MAIN array,now RECALL = 1'b%b",$realtime,RECALL);
    `IP.error_index_readchk=004;
   end
end

endmodule


module S40NEFA128KX150_S1_AG1_vrefctrl (PORb,VREF,error_allow_flag);

input VREF;
input PORb;
input error_allow_flag;


wire vref_flag = VREF;

always @(posedge PORb)
begin
  #0
  if (error_allow_flag) begin
    if (~vref_flag) begin
      $display("%m\tERROR-vrefctrl_001! Wrong Condition@%.2fns:VREF should be high",$realtime);
      `IP.error_index_vrefctrl=001;
    end
  end
end

always @(vref_flag)
begin
  if (PORb && error_allow_flag) begin
    if (~vref_flag) begin
      $display("%m\tERROR-vrefctrl_002! Wrong Condition@%.2fns:VREF should be high",$realtime);
      `IP.error_index_vrefctrl=002;
    end
  end
end
endmodule

module S40NEFA128KX150_S1_AG1_trwchk (CLOCK,RDEN,CEb,PROG,ERASE,opread,opprog_req,operase_req);
parameter Trw           =2000;

input CEb;
input PROG;
input ERASE;
input RDEN;
input CLOCK;
input opread;
input opprog_req;
input operase_req;

realtime tf_PROG;
realtime tf_ERASE;

always @(negedge opprog_req)
begin
  //if (CEb || (~PROG)) begin
  if (~PROG) begin  //only care PROG fallign edge
    tf_PROG=$realtime;
  end
end

always @(negedge operase_req )
begin
  if (~ERASE) begin  //only care ERASE fallign edge
     tf_ERASE=$realtime;
  end
end

always @(posedge opprog_req or posedge operase_req )
begin
    if ($realtime-tf_PROG<Trw || $realtime-tf_ERASE<Trw)
    begin
      $display("%m\tERROR_trwchk-001! Timing Violation@%.2fns:Trw,target=%.2fns",$realtime,Trw);
      `IP.error_index_trwchk=001;
  end
end

always @(posedge CLOCK)
begin
     if(opread) begin
      if ($realtime-tf_PROG<Trw || $realtime-tf_ERASE<Trw)
      begin
        $display("%m\tERROR-trwchk-002! Timing Violation@%.2fns:Trw,target=%.2fns",$realtime,Trw);
        `IP.error_index_trwchk=002;
    end
  end
end

endmodule


`ifdef UPF_MODE
module S40NEFA128KX150_S1_AG1_vdd_chk(PORb,ERASE,PROG,pwr_ok,vdd,vdd11,gnd);
    parameter Vvdd_max = 3.6;
    parameter Vvdd_min = 1.62;
    parameter Vvdd11_max = 1.32;
    parameter Vvdd11_min = 1.08;

    input PORb;
    input ERASE;
    input PROG;
    output pwr_ok;

    import UPF::*;
    input UPF::supply_net_type vdd;
    input UPF::supply_net_type vdd11;
    input UPF::supply_net_type gnd;
    
    
   wire pwr_ok;
   assign pwr_ok = ( ((UPF::get_supply_on_state(vdd)===1'b1) && ((UPF::get_supply_voltage (vdd) >= Vvdd_min) && (UPF::get_supply_voltage (vdd) <= Vvdd_max) )) && ((UPF::get_supply_on_state(vdd11)===1'b1) && (UPF::get_supply_voltage (vdd11) >= Vvdd11_min) && (UPF::get_supply_voltage (vdd11) <= Vvdd11_max)) && (UPF::get_supply_on_state(gnd)===1'b1)  );

    always @(pwr_ok)
    begin
      if (~pwr_ok && PORb && ~ERASE && ~PROG) begin //read
        $display("%m\tERROR_vdd_chk-001! Wrong Condition@%.2fns:VDD is %.3fv,VDD11 is %.3fv, and GND is %.3fv after PORb=1, VDD target=%.3fv-%.3fv,VDD11 target=%.3fv-%.3fv, GND is gnd",$realtime,(UPF::get_supply_voltage (vdd)),(UPF::get_supply_voltage (vdd11)),(UPF::get_supply_voltage (gnd)),Vvdd_min,Vvdd_max,Vvdd11_min,Vvdd11_max);
        `IP.error_index_vdd_chk=001;
      end
      else if (~pwr_ok && PORb && ((ERASE===1'b1) || (PROG===1'b1))) begin //write
        $display("%m\tERROR_vdd_chk-002! Wrong Condition@%.2fns:VDD is %.3fv,VDD11 is %.3fv, and GND is %.3fv after PORb=1, VDD target=%.3fv-%.3fv,VDD11 target=%.3fv-%.3fv, GND is gnd",$realtime,(UPF::get_supply_voltage (vdd)),(UPF::get_supply_voltage (vdd11)),(UPF::get_supply_voltage (gnd)),Vvdd_min,Vvdd_max,Vvdd11_min,Vvdd11_max);
        `IP.error_index_vdd_chk=002;
      end
    end
   

  endmodule
`endif

module S40NEFA128KX150_S1_AG1_ARRDN_chk (ARRDN,operase,opprog,opread_req,RDEN,CLOCK,CHIP,BLOCK,NVR,arrdn_error_flag);
  parameter ARRDNnum = 2;

  input [ARRDNnum-1:0]ARRDN;
  input operase;
  input opprog;
  input opread_req;
  input RDEN;
  input CLOCK;
  input BLOCK;
  input CHIP;
  input NVR;
  output arrdn_error_flag;
  reg arrdn_error_flag; initial arrdn_error_flag = 0;

  always @(posedge CLOCK) begin
    if(opread_req && RDEN && |ARRDN) begin
      if ( (ARRDN & (ARRDN-1)) > 0) begin  //Check if ARRDN have more than one bit 1 // ARRDN & (ARRDN - 1) : change bit 1 in most right to 0.
        $display("%m\tERROR_ARRDN_chk-001! Wrong Condition@%.2fns:rdn sectors cant be selected at the same time except chip/block erase!",$realtime);
        `IP.error_index_ARRDN_chk = 1;
        arrdn_error_flag = 1;
      end
    end
  end

  always @(posedge operase or posedge opprog) begin
    if( |ARRDN && ~CHIP && ~BLOCK) begin
      if ( (ARRDN & (ARRDN-1)) > 0) begin  //Check if ARRDN have more than one bit 1 // ARRDN & (ARRDN - 1) : change bit 1 in most right to 0.
        $display("%m\tERROR_ARRDN_chk-002! Wrong Condition@%.2fns:rdn sectors cant be selected at the same time except chip/block erase!",$realtime);
        `IP.error_index_ARRDN_chk = 2;
        arrdn_error_flag = 1;
      end
    end
    if (operase && CHIP) begin
      if (ARRDN == {ARRDNnum{1'b1}} || ARRDN == {ARRDNnum{1'b0}}) begin
      end
      else begin
        $display("%m\tWARNING_ARRDN_chk-003! Wrong Condition@%.2fns:all ARRDN sectors or none should be selected when chip erase!",$realtime);
        `IP.error_index_ARRDN_chk = 3;
      end
    end
  end

  always @(negedge opread_req or negedge operase or negedge opprog) begin
    #2;
    arrdn_error_flag = 0;
  end

endmodule

module S40NEFA128KX150_S1_AG1_nvr_cfg_chk (operase_req,NVR_CFG,CHIP,BLOCK,nvr_cfg_error_flag);

  input operase_req;
  input NVR_CFG;
  input CHIP;
  input BLOCK;
  output nvr_cfg_error_flag;
  
  reg nvr_cfg_error_flag; initial nvr_cfg_error_flag=0;
  always @(posedge operase_req)
  begin
    #0;
    if(NVR_CFG) begin
      if (CHIP||BLOCK) begin
        $display("%m\tERROR-nvr_cfg_chk_001! Wrong Condition@%.2fns: chip/block erase is not allowed when NVR_CFG=1 ",$realtime);
        `IP.error_index_nvr_cfg_chk=001;
        nvr_cfg_error_flag = 1;
      end
    end
  end
  always @(negedge operase_req)
  begin
    nvr_cfg_error_flag = 0;
  end


endmodule

module S40NEFA128KX150_S1_AG1_nvr_chk (operase_req,NVR,BLOCK,nvr_error_flag);

  input operase_req;
  input NVR;
  input BLOCK;
  output nvr_error_flag;
  
  reg nvr_error_flag; initial nvr_error_flag=0;
  always @(posedge operase_req)
  begin
    #0;
    if(NVR) begin
      if (BLOCK) begin
        $display("%m\tERROR-nvr_chk_001! Wrong Condition@%.2fns:block erase is not allowed when NVR=1 ",$realtime);
        `IP.error_index_nvr_chk=001;
        nvr_error_flag = 1;
      end
    end
  end
  always @(negedge operase_req)
  begin
    nvr_error_flag = 0;
  end


endmodule

module S40NEFA128KX150_S1_AG1_pumpctrl (PROG,PROG2,ERASE,WEb,FLASH_ID,CEb,CHIP,PORb,SUPPLYON,PROGEN,PROGDR,ERASEN,CPMPEN,RMPDN,CLNUP,TMBUS,FTBUS);
parameter TMwidth=11;
parameter FTwidth=37;
parameter Trcv_pg=1_00; 
parameter Trcv_er=1_00; 
parameter Trcv_sce=1_00; 


parameter Trmpdn=1_000; //confirm 
input PROG;
input PROG2;
input ERASE;
input WEb;
input [2:0] FLASH_ID;
input CEb;
input CHIP;
input PORb;
input SUPPLYON;
output PROGEN;
output PROGDR;
output ERASEN;
output CPMPEN;
output RMPDN;
output CLNUP;
output [TMwidth-1:0] TMBUS;
output [FTwidth-1:0] FTBUS;

parameter TMPRGpattern={TMwidth/2{2'b01}}; //confirm
parameter TMERSpattern={TMwidth/2{2'b10}}; //confirm
//parameter FTPRGpattern={FTwidth/2{2'b01}}; //confirm
//parameter FTERSpattern={FTwidth/2{2'b10}}; //confirm

reg PROGEN=0;
reg ERASEN=0;
reg CPMPEN=0;
reg RMPDN=0;
reg CLNUP=0;
reg PROGDR =0;
reg [TMwidth-1:0] TMBUS=0;
reg [FTwidth-1:0] FTBUS=0;
reg [FTwidth-1:0] FTPRGpattern[7:0];
reg [FTwidth-1:0] FTERSpattern[7:0];
reg [TMwidth-1:0] PRGpattern[7:0];
reg [TMwidth-1:0] ERSpattern[7:0];
wire supply = PORb && SUPPLYON;

initial
begin
  FTPRGpattern[0]=32'ha555_5555;
  FTPRGpattern[1]=32'h5a55_5555;
  FTPRGpattern[2]=32'h55a5_5555;
  FTPRGpattern[3]=32'h555a_5555;
  FTPRGpattern[4]=32'h5555_a555;
  FTPRGpattern[5]=32'h5555_5a55;
  FTPRGpattern[6]=32'h5555_55a5;
  FTPRGpattern[7]=32'h5555_555a;
  
  FTERSpattern[0]=32'h5aaa_aaaa;
  FTERSpattern[1]=32'ha5aa_aaaa;
  FTERSpattern[2]=32'haa5a_aaaa;
  FTERSpattern[3]=32'haaa5_aaaa;
  FTERSpattern[4]=32'haaaa_5aaa;
  FTERSpattern[5]=32'haaaa_a5aa;
  FTERSpattern[6]=32'haaaa_aa5a;
  FTERSpattern[7]=32'haaaa_aaa5;

  PRGpattern[0]=16'h9555;
  PRGpattern[1]=16'h6555;
  PRGpattern[2]=16'h5955;
  PRGpattern[3]=16'h5655;
  PRGpattern[4]=16'h5595;
  PRGpattern[5]=16'h5565;
  PRGpattern[6]=16'h5559;
  PRGpattern[7]=16'h5556;

  ERSpattern[0]=16'h6aaa;
  ERSpattern[1]=16'h9aaa;
  ERSpattern[2]=16'ha6aa;
  ERSpattern[3]=16'ha9aa;
  ERSpattern[4]=16'haa6a;
  ERSpattern[5]=16'haa9a;
  ERSpattern[6]=16'haaa6;
  ERSpattern[7]=16'haaa9;
  
end

always @(posedge PROG or posedge ERASE)
begin
  if (supply && !CEb)begin
    if (PROG )
    begin
      PROGEN =1;
      TMBUS=TMPRGpattern;
      FTBUS=FTPRGpattern[FLASH_ID];
    end
    else if (ERASE)
    begin
      ERASEN =1;
      TMBUS=TMERSpattern;
      FTBUS=FTERSpattern[FLASH_ID];
    end
  end
end

always @(posedge PROG2)
begin
  if (supply && !CEb && !WEb)begin
    if (PROG2 )
    begin
      PROGDR =1;
    end
  end
end

//generate CPMPEN pulse
always @(negedge WEb)
begin
  if (supply && $realtime > 0 && (ERASE||PROG)&& !CEb)
    CPMPEN=1;
end

always @(posedge WEb)
begin: enable_prog_erase
  if (supply &&$realtime > 0 && (ERASE || PROG)&& !CEb) begin 
    CPMPEN=0;
    RMPDN=1;
    #(Trmpdn-100);
    CLNUP=1;
    #100 RMPDN=0;
    if (PROG) 
    begin
      PROGEN=0;
    end
    else if (ERASE)
    begin
      ERASEN=0;
    end
    if (ERASE && CHIP&& !CEb) 
      #(Trcv_er-Trmpdn+100);
    else if (ERASE && !CHIP&& !CEb) 
      #(Trcv_sce-Trmpdn+100);
    else if (PROG&& !CEb)
      #(Trcv_pg-Trmpdn+100);
    CLNUP=0;

  end
end

always @(negedge PROG2 )
begin
  PROGDR =0;
end

always @(negedge PROG or negedge ERASE )
begin
  TMBUS=0;
  FTBUS=0;
end

//always @(posedge CEb or negedge PORb or negedge SUPPLYON)
always @(posedge CEb or negedge PORb)
begin
  disable enable_prog_erase;
  PROGEN = 0;
  ERASEN = 0;
  CPMPEN = 0;
  RMPDN = 0;
  CLNUP = 0;
  PROGDR = 0;
  TMBUS = 0;
  FTBUS = 0;
end

endmodule

/*
module S40NEFA128KX150_S1_AG1_testmode_timing_chk (XADD,CEb,WEb,DPD,CLOCK,RDEN,PORb,CONFEN,TMEN,ARRDN,NVR,CHIP,PROG2,ERASE,PROG,PREPG,VPP0,VPP1,TM0,TM1,pwr_ok,error_allow_flag,opread,opprog_req,operase,BLOCK,NVR_CFG,LCK_CFG);

  parameter XAwidth = 11;
  parameter ARRDNnum = 2;
  parameter error_allow_time = 10;
  parameter TMINPUTwidth = 6;  

  input [XAwidth-1:0] XADD;
  input CEb;
  input WEb;
  input DPD;
  input CLOCK;
  input RDEN;
  input PORb;
  input CONFEN;
  input TMEN;
  input [ARRDNnum-1:0] ARRDN;
  input NVR;
  input CHIP;
  input PROG2;
  input ERASE;
  input PROG;
  input PREPG;
  input VPP0;
  input VPP1;
  input TM0;
  input TM1; 
  input pwr_ok;
  input error_allow_flag;
  input opread;
  input opprog_req;
  input operase;
  input BLOCK;
  input NVR_CFG;
  input LCK_CFG;

  parameter tTNXT       = 10_000;
  parameter tTNXT1       = 10_000;
  reg TM_entry_en; initial TM_entry_en = 0;
  reg TM_exit_en;  initial TM_exit_en = 0;
  realtime tr_prog=0;
  realtime tf_prog=0;
  realtime tr_erase=0;
  realtime tf_erase=0;
  integer i;


  wire [TMINPUTwidth-1:0] tm_input;
  assign tm_input = {ARRDN[0],NVR,CHIP,PROG2,ERASE,PROG};

  wire TM_entry,TM_exit;
  assign TM_entry =  CEb && ~WEb && ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time) ;  
  assign TM_exit  = ~CEb &&  WEb && ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time);

  wire TM_entry4chk =  CEb && ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time);
  wire TM_entry4chk2 =  ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time) &&  TMEN;  
  wire TM_exit4chk  = ~CEb &&  WEb && ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time) && TMEN;
  wire TMEN4chk = TMEN && ~TM_entry4chk && ~TM_entry_en && ~TM_exit_en;
  wire tmchk_new =  ~DPD && PORb && ~CONFEN && ($realtime>error_allow_time);
  wire TMEN4chk_new= TMEN && tmchk_new && ~TM_entry_en && ~TM_exit_en;


  wire opread_tm  = ~CEb &&  WEb && ~DPD && RDEN && ~PROG2 && ~PROG && ~ERASE && ~CHIP && PORb && ~CONFEN && pwr_ok && TMEN4chk; 
  wire opprog_tm  = ~CEb && ~WEb && ~DPD && ~RDEN && PROG2  && PROG  && ~ERASE && ~CHIP && PORb && ~CONFEN &&  pwr_ok && TMEN4chk ;   
  wire operase_tm = ~CEb && ~WEb && ~DPD && ~RDEN && ~PROG2 && ~PROG &&  ERASE          && PORb && ~CONFEN &&  pwr_ok && TMEN4chk;   

  wire opprog_req_tm  = ~CEb && ~WEb && ~DPD && ~RDEN && PROG  && ~ERASE && ~CHIP && PORb && ~CONFEN &&  pwr_ok && TMEN4chk ;   
  
  wire secsel_tm = ~CHIP && ~BLOCK;
  wire chpsel_tm = CHIP;
  wire blksel_tm = ~CHIP && BLOCK;
  wire PREPG_tm = 0;
  wire error_allow_flag_tm = TMEN;

  always @(negedge TMEN )
  begin
    if(TM_entry) begin
      TM_entry_en=1'b1;
    end
    else if (TM_exit) begin
      TM_exit_en=1'b1;
    end
  end

  always @(negedge CEb or negedge WEb)
  begin
    if(TM_entry_en) begin
      #1;   //delay for Ttch timing check
      TM_entry_en=0;
    end
    else if(TM_exit_en) begin
      #1;
      TM_exit_en=0;
    end
  end

  realtime tf_TMEN_entry=0;
  realtime tf_TMEN_exit=0;
  always @(negedge TMEN)
  begin
    if (TM_entry) begin
      tf_TMEN_entry = $realtime;
    end
  end
  always @(negedge TMEN)
  begin
    if (TM_exit) begin
      tf_TMEN_exit = $realtime;
    end
  end


  always @(posedge CLOCK)
  begin
    if (opread_tm && TMEN) begin
      if (($realtime - tf_TMEN_entry) < tTNXT) begin
        $display("%m\tERRORX-017! Timing Violation@%.2fns:tTNXT,target=%.2fns",$realtime,tTNXT);
        `IP.error_index=017;
      end
    end
    if (opread && ~TMEN) begin
      if (($realtime - tf_TMEN_exit) < tTNXT1) begin
        $display("%m\tERRORX-018! Timing Violation@%.2fns:tTNXT1,target=%.2fns",$realtime,tTNXT1);
        `IP.error_index=018;
      end
    end
  end
  always @(posedge opprog_req_tm)
  begin
    if (opprog_req_tm && TMEN) begin
      if (($realtime - tf_TMEN_entry) < tTNXT) begin
        $display("%m\tERRORX-019! Timing Violation@%.2fns:tTNXT,target=%.2fns",$realtime,tTNXT);
        `IP.error_index=019;
      end
    end
  end
  always @(posedge opprog_req)
  begin
    if (opprog_req) begin
      if (($realtime - tf_TMEN_exit) < tTNXT1) begin
        $display("%m\tERRORX-020! Timing Violation@%.2fns:tTNXT1,target=%.2fns",$realtime,tTNXT1);
        `IP.error_index=020;
      end
    end
  end
  always @(posedge operase_tm)
  begin
    if (operase_tm && TMEN) begin
      if (($realtime - tf_TMEN_entry) < tTNXT) begin
        $display("%m\tERRORX-021! Timing Violation@%.2fns:tTNXT,target=%.2fns",$realtime,tTNXT);
        `IP.error_index=021;
      end
    end
  end
  always @(posedge operase)
  begin
    if (operase) begin
      if (($realtime - tf_TMEN_exit) < tTNXT1) begin
        $display("%m\tERRORX-022! Timing Violation@%.2fns:tTNXT1,target=%.2fns",$realtime,tTNXT1);
        `IP.error_index=022;
      end
    end
  end


  reg notifier_Ttcs;      initial notifier_Ttcs=0;
  reg notifier_Ttch;      initial notifier_Ttch=0;
  reg notifier_Ttis_tih;  initial notifier_Ttis_tih=0;
  reg notifier_Ttpl;      initial notifier_Ttpl=0;
  reg notifier_Ttwes;     initial notifier_Ttwes=0;
  reg notifier_Ttweh;     initial notifier_Ttweh=0;
  reg notifier_Ttvps;     initial notifier_Ttvps=0;
  reg notifier_Ttws;      initial notifier_Ttws=0;
  reg notifier_Ttpgs;     initial notifier_Ttpgs=0;
  reg notifier_Ttrcv;     initial notifier_Ttrcv=0;
  reg notifier_Ttvph;     initial notifier_Ttvph=0;
  reg notifier_Ttcrc;     initial notifier_Ttcrc=0;
  reg notifier_Tterase;   initial notifier_Tterase =0;
  reg notifier_Ttprog;    initial notifier_Ttprog =0;

  always @(posedge PORb or posedge pwr_ok)
  begin
    fork
      if(notifier_Ttcs);      #0.1 notifier_Ttcs=0;
      if(notifier_Ttch);      #0.1 notifier_Ttch=0;
      if(notifier_Ttis_tih);  #0.1 notifier_Ttis_tih=0;
      if(notifier_Ttpl);      #0.1 notifier_Ttpl=0;
      if(notifier_Ttwes);     #0.1 notifier_Ttwes=0;
      if(notifier_Ttweh);     #0.1 notifier_Ttweh=0;
      if(notifier_Ttvps);     #0.1 notifier_Ttvps=0;
      if(notifier_Ttws);      #0.1 notifier_Ttws=0;
      if(notifier_Ttpgs);     #0.1 notifier_Ttpgs=0;
      if(notifier_Ttrcv);     #0.1 notifier_Ttrcv=0;
      if(notifier_Ttvph);     #0.1 notifier_Ttvph=0;
      if(notifier_Ttcrc);     #0.1 notifier_Ttcrc=0;    
      if(notifier_Ttprog);    #0.1 notifier_Ttprog=0;
      if(notifier_Tterase);   #0.1 notifier_Tterase=0;
    join
  end
 

  specify

    specparam Ttcs_spec         = 50;
    specparam Ttch_spec         = 50;
    specparam Ttis_spec         = 50;
    specparam Ttpl_spec         = 20;
    specparam Ttih_spec         = 50;
    specparam Ttwes_spec        = 50;
    specparam Ttweh_spec        = 50;
    specparam Ttvps_spec	= 10_000;
    specparam Ttws_spec	        = 10_000;
    specparam Ttpgs_spec        = 50_000;
    specparam Ttrcv_spec	= 200_000;
    specparam Ttvph_spec	= 10_000;
    specparam Ttcrc_spec	= 10_000;
    specparam Ttprog_spec	= 8_000;
    specparam Tterase_spec	= 16_000_000;
   
    $setup( posedge TMEN &&& TM_entry4chk, negedge WEb,  Ttcs_spec,notifier_Ttcs);
    $setup( posedge CEb &&& TM_entry4chk2, negedge WEb,  Ttcs_spec,notifier_Ttcs);
    $hold( posedge WEb, negedge CEb &&& TM_entry_en,  Ttch_spec,notifier_Ttch);

    $setuphold( negedge TMEN, posedge tm_input[5] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[5] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, posedge tm_input[4] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[4] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, posedge tm_input[3] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[3] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, posedge tm_input[2] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[2] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, posedge tm_input[1] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[1] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, posedge tm_input[0] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);
    $setuphold( negedge TMEN, negedge tm_input[0] &&& PORb,  Ttis_spec,Ttih_spec,notifier_Ttis_tih);

    $setup( negedge WEb, negedge TMEN &&& PORb,  Ttis_spec,notifier_Ttis_tih);
    $setup( negedge CEb, negedge TMEN &&& PORb,  Ttis_spec,notifier_Ttis_tih);		//??

    $width(negedge TMEN &&& TM_entry_en ,Ttpl_spec,0,notifier_Ttpl);

    $setup( posedge WEb, negedge CEb &&& TM_exit4chk,  Ttwes_spec,notifier_Ttwes);
    $hold( posedge CEb, negedge WEb &&& TM_exit_en ,  Ttweh_spec,notifier_Ttweh);

    $setup( posedge VPP0 &&& TMEN, posedge PROG &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);
    $setup( posedge VPP0 &&& TMEN, posedge ERASE &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);
    $setup( posedge VPP1 &&& TMEN, posedge PROG &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);
    $setup( posedge VPP1 &&& TMEN, posedge ERASE &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);
    $setup( posedge TM0 &&& TMEN, posedge PROG &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);
    $setup( posedge TM0 &&& TMEN, posedge ERASE &&& TMEN4chk,  Ttvps_spec,notifier_Ttvps);

    $setup( negedge CEb &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[11] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[11] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[10] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[10] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[9] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[9] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[8] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[8] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[7] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[7] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[6] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[6] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[5] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[5] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[4] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[4] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[3] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[3] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[2] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[2] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[1] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[1] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[0] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[0] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge ARRDN[3] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[3] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[2] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[2] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[1] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[1] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[0] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[0] &&& TMEN4chk, posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge NVR &&& TMEN4chk,      posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge NVR &&& TMEN4chk,      posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge NVR_CFG &&& TMEN4chk,  posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge NVR_CFG &&& TMEN4chk,  posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge LCK_CFG &&& TMEN4chk,  posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge LCK_CFG &&& TMEN4chk,  posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge PREPG &&& TMEN4chk,    posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge PREPG &&& TMEN4chk,    posedge PROG &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( posedge XADD[11] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[11] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[10] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[10] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[9] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[9] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[8] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[8] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[7] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[7] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[6] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[6] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[5] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[5] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[4] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[4] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[3] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[3] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge XADD[2] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge XADD[2] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);



    $setup( posedge NVR &&& TMEN4chk,     posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge NVR &&& TMEN4chk,     posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[3] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[3] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[2] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[2] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[1] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[1] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge ARRDN[0] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge ARRDN[0] &&& TMEN4chk, posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge NVR_CFG &&& TMEN4chk,  posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge NVR_CFG &&& TMEN4chk,  posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge LCK_CFG &&& TMEN4chk,  posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge LCK_CFG &&& TMEN4chk,  posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( negedge CEb &&& TMEN4chk,      posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge CHIP&&& TMEN4chk,      posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);
    $setup( posedge BLOCK&&& TMEN4chk,     posedge ERASE &&& TMEN4chk,  Ttws_spec,notifier_Ttws);

    $setup( negedge WEb, posedge PROG2 &&& TMEN4chk,  Ttpgs_spec,notifier_Ttpgs);
    $hold( posedge WEb &&& TMEN, negedge PROG &&& TMEN4chk_new,  Ttrcv_spec,notifier_Ttrcv);
    $hold( posedge WEb &&& TMEN, negedge ERASE &&& TMEN4chk_new,  Ttrcv_spec,notifier_Ttrcv);

    $hold( negedge PROG &&& TMEN4chk_new, negedge VPP0 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);
    $hold( negedge ERASE &&& TMEN4chk_new, negedge VPP0 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);
    $hold( negedge PROG &&& TMEN4chk_new, negedge VPP1 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);
    $hold( negedge ERASE &&& TMEN4chk_new, negedge VPP1 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);
    $hold( negedge PROG &&& TMEN4chk_new, negedge TM0 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);
    $hold( negedge ERASE &&& TMEN4chk_new, negedge TM0 &&& TMEN4chk_new,  Ttvph_spec,notifier_Ttvph);

    $recovery( negedge CEb, posedge CLOCK &&& opread_tm,  Ttcrc_spec,notifier_Ttcrc);

  endspecify

  always #1 @(notifier_Ttcs)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-01! Timing Violation@%.2fns:Ttcs,target=%.2fns",$realtime,Ttcs_spec);
    end
  end
  always #1 @(notifier_Ttch)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-02! Timing Violation@%.2fns:Ttch,target=%.2fns",$realtime,Ttch_spec);
    end
  end
  always #1 @(notifier_Ttis_tih)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-03! Timing Violation@%.2fns:Ttis,target=%.2fns",$realtime,Ttis_spec);
      $display("%m\tERRORX-04! Timing Violation@%.2fns:Ttih,target=%.2fns",$realtime,Ttih_spec);
    end
  end
  always #1 @(notifier_Ttpl)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-05! Timing Violation@%.2fns:Ttpl,target=%.2fns",$realtime,Ttpl_spec);
    end
  end
  always #1 @(notifier_Ttwes)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-06! Timing Violation@%.2fns:Ttwes,target=%.2fns",$realtime,Ttwes_spec);
    end
  end
  always #1 @(notifier_Ttweh)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-07! Timing Violation@%.2fns:Ttweh,target=%.2fns",$realtime,Ttweh_spec);
    end
  end
  always #1 @(notifier_Ttvps)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-09! Timing Violation@%.2fns:Ttvps,target=%.2fns",$realtime,Ttvps_spec);
    end
  end
  always #1 @(notifier_Ttvph)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-010! Timing Violation@%.2fns:Ttvph,target=%.2fns",$realtime,Ttvph_spec);
    end
  end
  always #1 @(notifier_Ttcrc)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-011! Timing Violation@%.2fns:Ttcrc,target=%.2fns",$realtime,Ttcrc_spec);
    end
  end
  always #1 @(notifier_Ttpgs)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-12! Timing Violation@%.2fns:Ttpgs,target=%.2fns",$realtime,Ttpgs_spec);
    end
  end
  always #1 @(notifier_Ttws)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-013! Timing Violation@%.2fns:Ttws,target=%.2fns",$realtime,Ttws_spec);
    end
  end
  always #1 @(notifier_Ttrcv)
  begin
    if(error_allow_flag) begin
      $display("%m\tERRORX-014! Timing Violation@%.2fns:Ttrcv,target=%.2fns",$realtime,Ttrcv_spec);
    end
  end


  always @(negedge TMEN)
  begin
    if(TM_entry)
      $display("Testmode%b entry successfully @%.2fns",tm_input,$realtime);
    else if(TM_exit)begin
      $display("Testmode exit successfully @%.2fns",$realtime);
	end  
  end
 
endmodule
*/

`undef CUR_ERR
`undef SEC_ERR
`undef RNG_ERR
`undef ALL_ERR

