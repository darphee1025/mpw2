/*=====================================================================
Project    : JWQ79803
File       : ilb_reg_bank_user.sv
Function   : Generated ILB register bank
Description: Register storage, field decode and zero-wait access.
=======================================================================*/
`timescale 1ns/10ps

module ilb_reg_bank_user #(
    parameter UDLY = 1
)(
    output logic                   dadc_en           , // 0x12 : RMW : 1'b0
    output logic                   dadc_reset_z      , // 0x12 : RMW : 1'b0
    output logic                   dadc_sense_en     , // 0x12 : RMW : 1'b0
    output logic                   dadc_hsvds        , // 0x12 : RMW : 1'b0
    output logic            [1:0]  f_bl_rdm          , // 0x12 : RMW : 2'b00
    output logic                   dadc_sel_vdhx     , // 0x12 : RMW : 1'b0
    output logic                   dadc_hadc_trig    , // 0x12 : RMW : 1'b0
    output logic            [1:0]  dadc_comp_hys2    , // 0x13 : RMW : 2'b00
    output logic            [1:0]  dadc_comp_hys1    , // 0x13 : RMW : 2'b00
    output logic            [1:0]  dadc_comp_hys0    , // 0x13 : RMW : 2'b00
    output logic            [1:0]  dadc_sample_time  , // 0x13 : RMW : 2'b00
    output logic            [3:0]  dadc_sar_steps    , // 0x14 : RMW : 4'b1001
    output logic                   dadc_trigger_mode , // 0x14 : RMW : 1'b0
    output logic                   dadc_comp_mode2   , // 0x14 : RMW : 1'b0
    output logic                   dadc_comp_mode1   , // 0x14 : RMW : 1'b0
    output logic                   dadc_comp_mode0   , // 0x14 : RMW : 1'b0
    output logic            [7:0]  dadc_comp_vth2    , // 0x15 : RMW : 8'b00000000
    output logic            [7:0]  dadc_comp_vth1    , // 0x16 : RMW : 8'b00000000
    output logic            [7:0]  dadc_comp_vth0    , // 0x17 : RMW : 8'b00000000
    output logic            [2:0]  dadc_pfb          , // 0x18 : RMW : 3'b000
    output logic            [7:0]  scan_fast_out     , // 0x20 : RW  : 8'b11111111
    output logic            [7:0]  pll_bypass_out    , // 0x21 : RW  : 8'b11111111
    output logic            [7:0]  scan_mode_out     , // 0x22 : RW  : 8'b00000000
    output logic            [7:0]  iddq_en_out       , // 0x23 : RW  : 8'b00000000
    output logic            [7:0]  ana_test0         , // 0x25 : RW  : 8'b00000000
    output logic            [7:0]  ana_test1         , // 0x26 : RW  : 8'b00000000
    output logic            [7:0]  ana_test2         , // 0x27 : RW  : 8'b00000000
    output logic            [7:0]  ana_test3         , // 0x28 : RW  : 8'b00000000
    output logic            [7:0]  ana_test4         , // 0x29 : RW  : 8'b00000000
    output logic            [7:0]  ana_test5         , // 0x2A : RW  : 8'b00000000
    output logic            [7:0]  ana_test6         , // 0x2B : RW  : 8'b00000000
    output logic            [7:0]  ana_test7         , // 0x2C : RW  : 8'b00000000
    output logic            [7:0]  ana_test8         , // 0x2D : RW  : 8'b00000000
    output logic            [7:0]  ana_test9         , // 0x2E : RW  : 8'b00000000
    input  logic            [7:0]  ana_test_rd0      , // 0x30 : R   : 8'b00000000
    input  logic            [7:0]  ana_test_rd1      , // 0x31 : R   : 8'b00000000
    input  logic            [7:0]  ana_test_rd2      , // 0x32 : R   : 8'b00000000
    input  logic            [7:0]  ana_test_rd3      , // 0x33 : R   : 8'b00000000
    input  logic            [7:0]  ana_test_rd4      , // 0x34 : R   : 8'b00000000
    output logic                   goto_idle         , // 0x35 : RWC : 1'b1
    input  logic                   goto_idle_clr     , // 0x35 : RWC : 1'b1
    output logic                   goto_init         , // 0x35 : RWC : 1'b1
    input  logic                   goto_init_clr     , // 0x35 : RWC : 1'b1
    output logic            [1:0]  csa_clk_sel       , // 0x35 : RW  : 2'b10
    output logic            [1:0]  sadc_clk_sel      , // 0x35 : RW  : 2'b01
    output logic            [1:0]  dadc_clk_sel      , // 0x35 : RW  : 2'b00
    output logic                   currupt_en        , // 0x36 : RW  : 1'b0
    output logic                   wwd_always_open   , // 0x36 : RW  : 1'b0
    output logic                   osc_check_en      , // 0x36 : RWC : 1'b0
    input  logic                   osc_check_en_clr  , // 0x36 : RWC : 1'b0
    output logic                   gate_path_en      , // 0x37 : RW  : 1'b0
    output logic                   dt_bypass         , // 0x37 : RW  : 1'b0
    input  logic                   lbist_done        , // 0x40 : R   : 1'b0
    input  logic                   abist_done        , // 0x40 : R   : 1'b0
    input  logic            [1:0]  lbist_status      , // 0x40 : R   : 2'b00
    input  logic                   lbist_o           , // 0x40 : R   : 1'b0
    output logic                   dadc_bypass_ana   , // 0x41 : RW  : 1'b0
    input  logic            [7:0]  vs_adc_out        , // 0x50 : R   : 8'b00000000
    input  logic            [7:0]  vdhp_adc_out      , // 0x51 : R   : 8'b00000000
    input  logic            [7:0]  cb_adc_out        , // 0x52 : R   : 8'b00000000
    input  logic            [7:0]  vcc_adc_out       , // 0x53 : R   : 8'b00000000
    input  logic            [7:0]  hs1_temp_adc_out  , // 0x54 : R   : 8'b00000000
    input  logic            [7:0]  hs2_temp_adc_out  , // 0x55 : R   : 8'b00000000
    input  logic            [7:0]  hs3_temp_adc_out  , // 0x56 : R   : 8'b00000000
    input  logic            [7:0]  ls1_temp_adc_out  , // 0x57 : R   : 8'b00000000
    input  logic            [7:0]  ls2_temp_adc_out  , // 0x58 : R   : 8'b00000000
    input  logic            [7:0]  ls3_temp_adc_out  , // 0x59 : R   : 8'b00000000
    input  logic            [7:0]  res_dvdd          , // 0x5A : R   : 8'b00000000
    input  logic            [7:0]  res_avdd          , // 0x5B : R   : 8'b00000000
    input  logic            [7:0]  res_pvdd          , // 0x5C : R   : 8'b00000000
    input  logic            [7:0]  res_csa1_vdd      , // 0x5D : R   : 8'b00000000
    input  logic            [7:0]  res_csa2_vdd      , // 0x5E : R   : 8'b00000000
    input  logic            [7:0]  res_csa3_vdd      , // 0x5F : R   : 8'b00000000
    input  logic                   page1_st_0xff     , // 0x7F : R   : 1'b0
    output logic            [3:0]  soft_addrbit7_dis , // 0x7F : RW  : 4'b0000
    input  logic                   factory_write_en_i, // factory write permission
    input  logic                   clk_i             ,
    input  logic                   rst_n_i           ,
           reg_bus_if.slave        reg_bus
);

// Internal field declarations
logic [7:0]      otp_password;

// ILB request decode
logic       addr_hit;
logic [7:0] read_data;

wire [7:0]  wr_addr = reg_bus.reg_addr;
wire [7:0]  rd_addr = reg_bus.reg_addr;
wire [7:0]  wr_data = reg_bus.reg_wdata;
wire        wr_en   = reg_bus.reg_ready && !reg_bus.reg_error && reg_bus.reg_write;
wire        rd_en   = reg_bus.reg_ready && !reg_bus.reg_error && !reg_bus.reg_write;

assign reg_bus.reg_ready = reg_bus.reg_req   && reg_bus.reg_sel;
assign reg_bus.reg_error = reg_bus.reg_ready && !addr_hit;

// Register addresses
localparam logic [7:0] ADDR_DADC_CTRL0       = 8'h12;
localparam logic [7:0] ADDR_DADC_CTRL1       = 8'h13;
localparam logic [7:0] ADDR_DADC_CTRL2       = 8'h14;
localparam logic [7:0] ADDR_DADC_CTRL3       = 8'h15;
localparam logic [7:0] ADDR_DADC_CTRL4       = 8'h16;
localparam logic [7:0] ADDR_DADC_CTRL5       = 8'h17;
localparam logic [7:0] ADDR_DADC_CTRL6       = 8'h18;
localparam logic [7:0] ADDR_SCAN_FAST_OUT    = 8'h20;
localparam logic [7:0] ADDR_PLL_BYPASS_OUT   = 8'h21;
localparam logic [7:0] ADDR_SCAN_MODE_OUT    = 8'h22;
localparam logic [7:0] ADDR_IDDQ_EN_OUT      = 8'h23;
localparam logic [7:0] ADDR_OTP_PASSWORD     = 8'h24;
localparam logic [7:0] ADDR_ANA_TEST0        = 8'h25;
localparam logic [7:0] ADDR_ANA_TEST1        = 8'h26;
localparam logic [7:0] ADDR_ANA_TEST2        = 8'h27;
localparam logic [7:0] ADDR_ANA_TEST3        = 8'h28;
localparam logic [7:0] ADDR_ANA_TEST4        = 8'h29;
localparam logic [7:0] ADDR_ANA_TEST5        = 8'h2a;
localparam logic [7:0] ADDR_ANA_TEST6        = 8'h2b;
localparam logic [7:0] ADDR_ANA_TEST7        = 8'h2c;
localparam logic [7:0] ADDR_ANA_TEST8        = 8'h2d;
localparam logic [7:0] ADDR_ANA_TEST9        = 8'h2e;
localparam logic [7:0] ADDR_ANA_TEST_RD0     = 8'h30;
localparam logic [7:0] ADDR_ANA_TEST_RD1     = 8'h31;
localparam logic [7:0] ADDR_ANA_TEST_RD2     = 8'h32;
localparam logic [7:0] ADDR_ANA_TEST_RD3     = 8'h33;
localparam logic [7:0] ADDR_ANA_TEST_RD4     = 8'h34;
localparam logic [7:0] ADDR_USER_SYS_CTRL0   = 8'h35;
localparam logic [7:0] ADDR_USER_SYS_CTRL1   = 8'h36;
localparam logic [7:0] ADDR_GATE_PATH_CTRL   = 8'h37;
localparam logic [7:0] ADDR_BIST_STATUS      = 8'h40;
localparam logic [7:0] ADDR_ADC_BYPASS_CTRL  = 8'h41;
localparam logic [7:0] ADDR_VS_ADC_OUT       = 8'h50;
localparam logic [7:0] ADDR_VDHP_ADC_OUT     = 8'h51;
localparam logic [7:0] ADDR_CB_ADC_OUT       = 8'h52;
localparam logic [7:0] ADDR_VCC_ADC_OUT      = 8'h53;
localparam logic [7:0] ADDR_HS1_TEMP_ADC_OUT = 8'h54;
localparam logic [7:0] ADDR_HS2_TEMP_ADC_OUT = 8'h55;
localparam logic [7:0] ADDR_HS3_TEMP_ADC_OUT = 8'h56;
localparam logic [7:0] ADDR_LS1_TEMP_ADC_OUT = 8'h57;
localparam logic [7:0] ADDR_LS2_TEMP_ADC_OUT = 8'h58;
localparam logic [7:0] ADDR_LS3_TEMP_ADC_OUT = 8'h59;
localparam logic [7:0] ADDR_RES_DVDD         = 8'h5a;
localparam logic [7:0] ADDR_RES_AVDD         = 8'h5b;
localparam logic [7:0] ADDR_RES_PVDD         = 8'h5c;
localparam logic [7:0] ADDR_RES_CSA1_VDD     = 8'h5d;
localparam logic [7:0] ADDR_RES_CSA2_VDD     = 8'h5e;
localparam logic [7:0] ADDR_RES_CSA3_VDD     = 8'h5f;
localparam logic [7:0] ADDR_PAGE0_EN         = 8'h7f;

// Register declarations
wire [7:0] dadc_ctrl0_reg      ; // 0x12
wire [7:0] dadc_ctrl1_reg      ; // 0x13
wire [7:0] dadc_ctrl2_reg      ; // 0x14
wire [7:0] dadc_ctrl3_reg      ; // 0x15
wire [7:0] dadc_ctrl4_reg      ; // 0x16
wire [7:0] dadc_ctrl5_reg      ; // 0x17
wire [7:0] dadc_ctrl6_reg      ; // 0x18
wire [7:0] scan_fast_out_reg   ; // 0x20
wire [7:0] pll_bypass_out_reg  ; // 0x21
wire [7:0] scan_mode_out_reg   ; // 0x22
wire [7:0] iddq_en_out_reg     ; // 0x23
wire [7:0] otp_password_reg    ; // 0x24
wire [7:0] ana_test0_reg       ; // 0x25
wire [7:0] ana_test1_reg       ; // 0x26
wire [7:0] ana_test2_reg       ; // 0x27
wire [7:0] ana_test3_reg       ; // 0x28
wire [7:0] ana_test4_reg       ; // 0x29
wire [7:0] ana_test5_reg       ; // 0x2A
wire [7:0] ana_test6_reg       ; // 0x2B
wire [7:0] ana_test7_reg       ; // 0x2C
wire [7:0] ana_test8_reg       ; // 0x2D
wire [7:0] ana_test9_reg       ; // 0x2E
wire [7:0] ana_test_rd0_reg    ; // 0x30
wire [7:0] ana_test_rd1_reg    ; // 0x31
wire [7:0] ana_test_rd2_reg    ; // 0x32
wire [7:0] ana_test_rd3_reg    ; // 0x33
wire [7:0] ana_test_rd4_reg    ; // 0x34
wire [7:0] user_sys_ctrl0_reg  ; // 0x35
wire [7:0] user_sys_ctrl1_reg  ; // 0x36
wire [7:0] gate_path_ctrl_reg  ; // 0x37
wire [7:0] bist_status_reg     ; // 0x40
wire [7:0] adc_bypass_ctrl_reg ; // 0x41
wire [7:0] vs_adc_out_reg      ; // 0x50
wire [7:0] vdhp_adc_out_reg    ; // 0x51
wire [7:0] cb_adc_out_reg      ; // 0x52
wire [7:0] vcc_adc_out_reg     ; // 0x53
wire [7:0] hs1_temp_adc_out_reg; // 0x54
wire [7:0] hs2_temp_adc_out_reg; // 0x55
wire [7:0] hs3_temp_adc_out_reg; // 0x56
wire [7:0] ls1_temp_adc_out_reg; // 0x57
wire [7:0] ls2_temp_adc_out_reg; // 0x58
wire [7:0] ls3_temp_adc_out_reg; // 0x59
wire [7:0] res_dvdd_reg        ; // 0x5A
wire [7:0] res_avdd_reg        ; // 0x5B
wire [7:0] res_pvdd_reg        ; // 0x5C
wire [7:0] res_csa1_vdd_reg    ; // 0x5D
wire [7:0] res_csa2_vdd_reg    ; // 0x5E
wire [7:0] res_csa3_vdd_reg    ; // 0x5F
wire [7:0] page0_en_reg        ; // 0x7F

// Register write/read enable logic
wire dadc_ctrl0_wr        = (wr_addr == ADDR_DADC_CTRL0      ) && wr_en;
wire dadc_ctrl1_wr        = (wr_addr == ADDR_DADC_CTRL1      ) && wr_en;
wire dadc_ctrl2_wr        = (wr_addr == ADDR_DADC_CTRL2      ) && wr_en;
wire dadc_ctrl3_wr        = (wr_addr == ADDR_DADC_CTRL3      ) && wr_en;
wire dadc_ctrl4_wr        = (wr_addr == ADDR_DADC_CTRL4      ) && wr_en;
wire dadc_ctrl5_wr        = (wr_addr == ADDR_DADC_CTRL5      ) && wr_en;
wire dadc_ctrl6_wr        = (wr_addr == ADDR_DADC_CTRL6      ) && wr_en;
wire scan_fast_out_wr     = (wr_addr == ADDR_SCAN_FAST_OUT   ) && wr_en;
wire pll_bypass_out_wr    = (wr_addr == ADDR_PLL_BYPASS_OUT  ) && wr_en;
wire scan_mode_out_wr     = (wr_addr == ADDR_SCAN_MODE_OUT   ) && wr_en;
wire iddq_en_out_wr       = (wr_addr == ADDR_IDDQ_EN_OUT     ) && wr_en;
wire otp_password_wr      = (wr_addr == ADDR_OTP_PASSWORD    ) && wr_en;
wire ana_test0_wr         = (wr_addr == ADDR_ANA_TEST0       ) && wr_en;
wire ana_test1_wr         = (wr_addr == ADDR_ANA_TEST1       ) && wr_en;
wire ana_test2_wr         = (wr_addr == ADDR_ANA_TEST2       ) && wr_en;
wire ana_test3_wr         = (wr_addr == ADDR_ANA_TEST3       ) && wr_en;
wire ana_test4_wr         = (wr_addr == ADDR_ANA_TEST4       ) && wr_en;
wire ana_test5_wr         = (wr_addr == ADDR_ANA_TEST5       ) && wr_en;
wire ana_test6_wr         = (wr_addr == ADDR_ANA_TEST6       ) && wr_en;
wire ana_test7_wr         = (wr_addr == ADDR_ANA_TEST7       ) && wr_en;
wire ana_test8_wr         = (wr_addr == ADDR_ANA_TEST8       ) && wr_en;
wire ana_test9_wr         = (wr_addr == ADDR_ANA_TEST9       ) && wr_en;
wire user_sys_ctrl0_wr    = (wr_addr == ADDR_USER_SYS_CTRL0  ) && wr_en;
wire user_sys_ctrl1_wr    = (wr_addr == ADDR_USER_SYS_CTRL1  ) && wr_en;
wire gate_path_ctrl_wr    = (wr_addr == ADDR_GATE_PATH_CTRL  ) && wr_en;
wire adc_bypass_ctrl_wr   = (wr_addr == ADDR_ADC_BYPASS_CTRL ) && wr_en;
wire page0_en_wr          = (wr_addr == ADDR_PAGE0_EN        ) && wr_en;

////////////// dadc_ctrl0 register block (0x12) ///////////////
/* type: RMW; addr: 0x12; bitposition: 7; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_EN
    if (!rst_n_i)
        dadc_en <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_en <= #UDLY wr_data[7];
end

/* type: RMW; addr: 0x12; bitposition: 6; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_RESET_Z
    if (!rst_n_i)
        dadc_reset_z <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_reset_z <= #UDLY wr_data[6];
end

/* type: RMW; addr: 0x12; bitposition: 5; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_SENSE_EN
    if (!rst_n_i)
        dadc_sense_en <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_sense_en <= #UDLY wr_data[5];
end

/* type: RMW; addr: 0x12; bitposition: 4; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_HSVDS
    if (!rst_n_i)
        dadc_hsvds <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_hsvds <= #UDLY wr_data[4];
end

/* type: RMW; addr: 0x12; bitposition: 2; size: 2
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XF_BL_RDM
    if (!rst_n_i)
        f_bl_rdm <= #UDLY 2'b00;
    else if (dadc_ctrl0_wr)
        f_bl_rdm <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x12; bitposition: 1; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_SEL_VDHX
    if (!rst_n_i)
        dadc_sel_vdhx <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_sel_vdhx <= #UDLY wr_data[1];
end

/* type: RMW; addr: 0x12; bitposition: 0; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_DADC_CTRL0XDADC_HADC_TRIG
    if (!rst_n_i)
        dadc_hadc_trig <= #UDLY 1'b0;
    else if (dadc_ctrl0_wr)
        dadc_hadc_trig <= #UDLY wr_data[0];
end


////////////// dadc_ctrl1 register block (0x13) ///////////////
/* type: RMW; addr: 0x13; bitposition: 6; size: 2
DADC comparator hysteresis for channel 2.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_DADC_CTRL1XDADC_COMP_HYS2
    if (!rst_n_i)
        dadc_comp_hys2 <= #UDLY 2'b00;
    else if (dadc_ctrl1_wr)
        dadc_comp_hys2 <= #UDLY wr_data[7:6];
end

/* type: RMW; addr: 0x13; bitposition: 4; size: 2
DADC comparator hysteresis for channel 1.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_DADC_CTRL1XDADC_COMP_HYS1
    if (!rst_n_i)
        dadc_comp_hys1 <= #UDLY 2'b00;
    else if (dadc_ctrl1_wr)
        dadc_comp_hys1 <= #UDLY wr_data[5:4];
end

/* type: RMW; addr: 0x13; bitposition: 2; size: 2
DADC comparator hysteresis for channel 0.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_DADC_CTRL1XDADC_COMP_HYS0
    if (!rst_n_i)
        dadc_comp_hys0 <= #UDLY 2'b00;
    else if (dadc_ctrl1_wr)
        dadc_comp_hys0 <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x13; bitposition: 0; size: 2
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_DADC_CTRL1XDADC_SAMPLE_TIME
    if (!rst_n_i)
        dadc_sample_time <= #UDLY 2'b00;
    else if (dadc_ctrl1_wr)
        dadc_sample_time <= #UDLY wr_data[1:0];
end


////////////// dadc_ctrl2 register block (0x14) ///////////////
/* type: RMW; addr: 0x14; bitposition: 4; size: 4
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H14_DADC_CTRL2XDADC_SAR_STEPS
    if (!rst_n_i)
        dadc_sar_steps <= #UDLY 4'b1001;
    else if (dadc_ctrl2_wr)
        dadc_sar_steps <= #UDLY wr_data[7:4];
end

/* type: RMW; addr: 0x14; bitposition: 3; size: 1
to adc_subsystem/hv-adc
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H14_DADC_CTRL2XDADC_TRIGGER_MODE
    if (!rst_n_i)
        dadc_trigger_mode <= #UDLY 1'b0;
    else if (dadc_ctrl2_wr)
        dadc_trigger_mode <= #UDLY wr_data[3];
end

/* type: RMW; addr: 0x14; bitposition: 2; size: 1
dadc comp mode2
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H14_DADC_CTRL2XDADC_COMP_MODE2
    if (!rst_n_i)
        dadc_comp_mode2 <= #UDLY 1'b0;
    else if (dadc_ctrl2_wr)
        dadc_comp_mode2 <= #UDLY wr_data[2];
end

/* type: RMW; addr: 0x14; bitposition: 1; size: 1
dadc comp mode1
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H14_DADC_CTRL2XDADC_COMP_MODE1
    if (!rst_n_i)
        dadc_comp_mode1 <= #UDLY 1'b0;
    else if (dadc_ctrl2_wr)
        dadc_comp_mode1 <= #UDLY wr_data[1];
end

/* type: RMW; addr: 0x14; bitposition: 0; size: 1
dadc comp mode0
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H14_DADC_CTRL2XDADC_COMP_MODE0
    if (!rst_n_i)
        dadc_comp_mode0 <= #UDLY 1'b0;
    else if (dadc_ctrl2_wr)
        dadc_comp_mode0 <= #UDLY wr_data[0];
end


////////////// dadc_ctrl3 register block (0x15) ///////////////
/* type: RMW; addr: 0x15; bitposition: 0; size: 8
DADC comparator threshold for channel 2.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H15_DADC_CTRL3XDADC_COMP_VTH2
    if (!rst_n_i)
        dadc_comp_vth2 <= #UDLY 8'b00000000;
    else if (dadc_ctrl3_wr)
        dadc_comp_vth2 <= #UDLY wr_data[7:0];
end


////////////// dadc_ctrl4 register block (0x16) ///////////////
/* type: RMW; addr: 0x16; bitposition: 0; size: 8
DADC comparator threshold for channel 1.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H16_DADC_CTRL4XDADC_COMP_VTH1
    if (!rst_n_i)
        dadc_comp_vth1 <= #UDLY 8'b00000000;
    else if (dadc_ctrl4_wr)
        dadc_comp_vth1 <= #UDLY wr_data[7:0];
end


////////////// dadc_ctrl5 register block (0x17) ///////////////
/* type: RMW; addr: 0x17; bitposition: 0; size: 8
DADC comparator threshold for channel 0.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H17_DADC_CTRL5XDADC_COMP_VTH0
    if (!rst_n_i)
        dadc_comp_vth0 <= #UDLY 8'b00000000;
    else if (dadc_ctrl5_wr)
        dadc_comp_vth0 <= #UDLY wr_data[7:0];
end


////////////// dadc_ctrl6 register block (0x18) ///////////////
// dadc_ctrl6 [7:3] reserved, reset 5'b00000
/* type: RMW; addr: 0x18; bitposition: 0; size: 3
MPW software feedback. Bits 0, 1, 2 drive i_pfb_1, i_pfb_2, i_pfb_3 respectively.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H18_DADC_CTRL6XDADC_PFB
    if (!rst_n_i)
        dadc_pfb <= #UDLY 3'b000;
    else if (dadc_ctrl6_wr)
        dadc_pfb <= #UDLY wr_data[2:0];
end


////////////// scan_fast_out register block (0x20) ///////////////
/* type: RW; addr: 0x20; bitposition: 0; size: 8
scan compress mode password (0x11); decoded output is separate.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H20_SCAN_FAST_OUTXSCAN_FAST_OUT
    if (!rst_n_i)
        scan_fast_out <= #UDLY 8'b11111111;
    else if (scan_fast_out_wr)
        scan_fast_out <= #UDLY wr_data[7:0];
end


////////////// pll_bypass_out register block (0x21) ///////////////
/* type: RW; addr: 0x21; bitposition: 0; size: 8
PLL bypass password for OCC (0x22); decoded output is separate.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H21_PLL_BYPASS_OUTXPLL_BYPASS_OUT
    if (!rst_n_i)
        pll_bypass_out <= #UDLY 8'b11111111;
    else if (pll_bypass_out_wr)
        pll_bypass_out <= #UDLY wr_data[7:0];
end


////////////// scan_mode_out register block (0x22) ///////////////
/* type: RW; addr: 0x22; bitposition: 0; size: 8
scan mode soft entry password (0x33); decoded output is separate.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H22_SCAN_MODE_OUTXSCAN_MODE_OUT
    if (!rst_n_i)
        scan_mode_out <= #UDLY 8'b00000000;
    else if (scan_mode_out_wr && factory_write_en_i)
        scan_mode_out <= #UDLY wr_data[7:0];
end


////////////// iddq_en_out register block (0x23) ///////////////
/* type: RW; addr: 0x23; bitposition: 0; size: 8
IDDQ test soft entry password (0x44); decoded output is separate.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H23_IDDQ_EN_OUTXIDDQ_EN_OUT
    if (!rst_n_i)
        iddq_en_out <= #UDLY 8'b00000000;
    else if (iddq_en_out_wr && factory_write_en_i)
        iddq_en_out <= #UDLY wr_data[7:0];
end


////////////// otp_password register block (0x24) ///////////////
/* type: RW; addr: 0x24; bitposition: 0; size: 8
OTP register soft entry password (0x55).
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OTP_PASSWORDXOTP_PASSWORD
    if (!rst_n_i)
        otp_password <= #UDLY 8'b00000000;
    else if (otp_password_wr)
        otp_password <= #UDLY wr_data[7:0];
end


////////////// ana_test0 register block (0x25) ///////////////
/* type: RW; addr: 0x25; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H25_ANA_TEST0XANA_TEST0
    if (!rst_n_i)
        ana_test0 <= #UDLY 8'b00000000;
    else if (ana_test0_wr)
        ana_test0 <= #UDLY wr_data[7:0];
end


////////////// ana_test1 register block (0x26) ///////////////
/* type: RW; addr: 0x26; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H26_ANA_TEST1XANA_TEST1
    if (!rst_n_i)
        ana_test1 <= #UDLY 8'b00000000;
    else if (ana_test1_wr)
        ana_test1 <= #UDLY wr_data[7:0];
end


////////////// ana_test2 register block (0x27) ///////////////
/* type: RW; addr: 0x27; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H27_ANA_TEST2XANA_TEST2
    if (!rst_n_i)
        ana_test2 <= #UDLY 8'b00000000;
    else if (ana_test2_wr)
        ana_test2 <= #UDLY wr_data[7:0];
end


////////////// ana_test3 register block (0x28) ///////////////
/* type: RW; addr: 0x28; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H28_ANA_TEST3XANA_TEST3
    if (!rst_n_i)
        ana_test3 <= #UDLY 8'b00000000;
    else if (ana_test3_wr)
        ana_test3 <= #UDLY wr_data[7:0];
end


////////////// ana_test4 register block (0x29) ///////////////
/* type: RW; addr: 0x29; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H29_ANA_TEST4XANA_TEST4
    if (!rst_n_i)
        ana_test4 <= #UDLY 8'b00000000;
    else if (ana_test4_wr)
        ana_test4 <= #UDLY wr_data[7:0];
end


////////////// ana_test5 register block (0x2A) ///////////////
/* type: RW; addr: 0x2A; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2A_ANA_TEST5XANA_TEST5
    if (!rst_n_i)
        ana_test5 <= #UDLY 8'b00000000;
    else if (ana_test5_wr)
        ana_test5 <= #UDLY wr_data[7:0];
end


////////////// ana_test6 register block (0x2B) ///////////////
/* type: RW; addr: 0x2B; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_ANA_TEST6XANA_TEST6
    if (!rst_n_i)
        ana_test6 <= #UDLY 8'b00000000;
    else if (ana_test6_wr)
        ana_test6 <= #UDLY wr_data[7:0];
end


////////////// ana_test7 register block (0x2C) ///////////////
/* type: RW; addr: 0x2C; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2C_ANA_TEST7XANA_TEST7
    if (!rst_n_i)
        ana_test7 <= #UDLY 8'b00000000;
    else if (ana_test7_wr)
        ana_test7 <= #UDLY wr_data[7:0];
end


////////////// ana_test8 register block (0x2D) ///////////////
/* type: RW; addr: 0x2D; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2D_ANA_TEST8XANA_TEST8
    if (!rst_n_i)
        ana_test8 <= #UDLY 8'b00000000;
    else if (ana_test8_wr)
        ana_test8 <= #UDLY wr_data[7:0];
end


////////////// ana_test9 register block (0x2E) ///////////////
/* type: RW; addr: 0x2E; bitposition: 0; size: 8
ana test, register direct to a/d interface
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2E_ANA_TEST9XANA_TEST9
    if (!rst_n_i)
        ana_test9 <= #UDLY 8'b00000000;
    else if (ana_test9_wr)
        ana_test9 <= #UDLY wr_data[7:0];
end


////////////// ana_test_rd0 register block (0x30) ///////////////
/* type: R; addr: 0x30; bitposition: 0; size: 8
ana test readback from a/d interface
*/
wire [7:0] ana_test_rd0_ro = ana_test_rd0;

////////////// ana_test_rd1 register block (0x31) ///////////////
/* type: R; addr: 0x31; bitposition: 0; size: 8
ana test readback from a/d interface
*/
wire [7:0] ana_test_rd1_ro = ana_test_rd1;

////////////// ana_test_rd2 register block (0x32) ///////////////
/* type: R; addr: 0x32; bitposition: 0; size: 8
ana test readback from a/d interface
*/
wire [7:0] ana_test_rd2_ro = ana_test_rd2;

////////////// ana_test_rd3 register block (0x33) ///////////////
/* type: R; addr: 0x33; bitposition: 0; size: 8
ana test readback from a/d interface
*/
wire [7:0] ana_test_rd3_ro = ana_test_rd3;

////////////// ana_test_rd4 register block (0x34) ///////////////
/* type: R; addr: 0x34; bitposition: 0; size: 8
ana test readback from a/d interface
*/
wire [7:0] ana_test_rd4_ro = ana_test_rd4;

////////////// user_sys_ctrl0 register block (0x35) ///////////////
/* type: RWC; addr: 0x35; bitposition: 7; size: 1
fast into selftest
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_USER_SYS_CTRL0XGOTO_IDLE
    if (!rst_n_i)
        goto_idle <= #UDLY 1'b1;
    else if (user_sys_ctrl0_wr)
        goto_idle <= #UDLY wr_data[7];
    else if (|goto_idle_clr)
        goto_idle <= #UDLY '0;
end

/* type: RWC; addr: 0x35; bitposition: 6; size: 1
fast into config mode
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_USER_SYS_CTRL0XGOTO_INIT
    if (!rst_n_i)
        goto_init <= #UDLY 1'b1;
    else if (user_sys_ctrl0_wr)
        goto_init <= #UDLY wr_data[6];
    else if (|goto_init_clr)
        goto_init <= #UDLY '0;
end

/* type: RW; addr: 0x35; bitposition: 4; size: 2
to cru module
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_USER_SYS_CTRL0XCSA_CLK_SEL
    if (!rst_n_i)
        csa_clk_sel <= #UDLY 2'b10;
    else if (user_sys_ctrl0_wr)
        csa_clk_sel <= #UDLY wr_data[5:4];
end

/* type: RW; addr: 0x35; bitposition: 2; size: 2
to cru/adc_subsystem module
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_USER_SYS_CTRL0XSADC_CLK_SEL
    if (!rst_n_i)
        sadc_clk_sel <= #UDLY 2'b01;
    else if (user_sys_ctrl0_wr)
        sadc_clk_sel <= #UDLY wr_data[3:2];
end

/* type: RW; addr: 0x35; bitposition: 0; size: 2
to cru/adc_subsystem module
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_USER_SYS_CTRL0XDADC_CLK_SEL
    if (!rst_n_i)
        dadc_clk_sel <= #UDLY 2'b00;
    else if (user_sys_ctrl0_wr)
        dadc_clk_sel <= #UDLY wr_data[1:0];
end


////////////// user_sys_ctrl1 register block (0x36) ///////////////
// user_sys_ctrl1 [7:3] reserved, reset 5'b00000
/* type: RW; addr: 0x36; bitposition: 2; size: 1
disable efuse crc compare
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_USER_SYS_CTRL1XCURRUPT_EN
    if (!rst_n_i)
        currupt_en <= #UDLY 1'b0;
    else if (user_sys_ctrl1_wr)
        currupt_en <= #UDLY wr_data[2];
end

/* type: RW; addr: 0x36; bitposition: 1; size: 1
to wwd module
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_USER_SYS_CTRL1XWWD_ALWAYS_OPEN
    if (!rst_n_i)
        wwd_always_open <= #UDLY 1'b0;
    else if (user_sys_ctrl1_wr)
        wwd_always_open <= #UDLY wr_data[1];
end

/* type: RWC; addr: 0x36; bitposition: 0; size: 1
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_USER_SYS_CTRL1XOSC_CHECK_EN
    if (!rst_n_i)
        osc_check_en <= #UDLY 1'b0;
    else if (user_sys_ctrl1_wr)
        osc_check_en <= #UDLY wr_data[0];
    else if (|osc_check_en_clr)
        osc_check_en <= #UDLY '0;
end


////////////// gate_path_ctrl register block (0x37) ///////////////
// gate_path_ctrl [7:2] reserved, reset 6'b000000
/* type: RW; addr: 0x37; bitposition: 1; size: 1
0: disable all six gate outputs (reset). 1: allow external IH_N/IL control subject to interlock, half-bridge enable and shutdown.
Scan and LBIST inhibit outputs. Set dt_bypass with gate_path_en=0 before enabling.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H37_GATE_PATH_CTRLXGATE_PATH_EN
    if (!rst_n_i)
        gate_path_en <= #UDLY 1'b0;
    else if (gate_path_ctrl_wr)
        gate_path_en <= #UDLY wr_data[1];
end

/* type: RW; addr: 0x37; bitposition: 0; size: 1
0: internal dead time (reset). 1: external timing, all six outputs. Interlock and protections remain active.
Readback is the request. Sampled on clk28m while output_stage_en_i is low.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H37_GATE_PATH_CTRLXDT_BYPASS
    if (!rst_n_i)
        dt_bypass <= #UDLY 1'b0;
    else if (gate_path_ctrl_wr)
        dt_bypass <= #UDLY wr_data[0];
end


////////////// bist_status register block (0x40) ///////////////
/* type: R; addr: 0x40; bitposition: 7; size: 1
*/
wire  lbist_done_ro = lbist_done;
/* type: R; addr: 0x40; bitposition: 6; size: 1
*/
wire  abist_done_ro = abist_done;
/* type: R; addr: 0x40; bitposition: 4; size: 2
*/
wire [1:0] lbist_status_ro = lbist_status;
/* type: R; addr: 0x40; bitposition: 3; size: 1
*/
wire  lbist_o_ro = lbist_o;

////////////// adc_bypass_ctrl register block (0x41) ///////////////
/* type: RW; addr: 0x41; bitposition: 6; size: 1
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ADC_BYPASS_CTRLXDADC_BYPASS_ANA
    if (!rst_n_i)
        dadc_bypass_ana <= #UDLY 1'b0;
    else if (adc_bypass_ctrl_wr)
        dadc_bypass_ana <= #UDLY wr_data[6];
end


////////////// vs_adc_out register block (0x50) ///////////////
/* type: R; addr: 0x50; bitposition: 0; size: 8
sadc data hold, for debug
*/
wire [7:0] vs_adc_out_ro = vs_adc_out;

////////////// vdhp_adc_out register block (0x51) ///////////////
/* type: R; addr: 0x51; bitposition: 0; size: 8
*/
wire [7:0] vdhp_adc_out_ro = vdhp_adc_out;

////////////// cb_adc_out register block (0x52) ///////////////
/* type: R; addr: 0x52; bitposition: 0; size: 8
*/
wire [7:0] cb_adc_out_ro = cb_adc_out;

////////////// vcc_adc_out register block (0x53) ///////////////
/* type: R; addr: 0x53; bitposition: 0; size: 8
*/
wire [7:0] vcc_adc_out_ro = vcc_adc_out;

////////////// hs1_temp_adc_out register block (0x54) ///////////////
/* type: R; addr: 0x54; bitposition: 0; size: 8
*/
wire [7:0] hs1_temp_adc_out_ro = hs1_temp_adc_out;

////////////// hs2_temp_adc_out register block (0x55) ///////////////
/* type: R; addr: 0x55; bitposition: 0; size: 8
*/
wire [7:0] hs2_temp_adc_out_ro = hs2_temp_adc_out;

////////////// hs3_temp_adc_out register block (0x56) ///////////////
/* type: R; addr: 0x56; bitposition: 0; size: 8
*/
wire [7:0] hs3_temp_adc_out_ro = hs3_temp_adc_out;

////////////// ls1_temp_adc_out register block (0x57) ///////////////
/* type: R; addr: 0x57; bitposition: 0; size: 8
*/
wire [7:0] ls1_temp_adc_out_ro = ls1_temp_adc_out;

////////////// ls2_temp_adc_out register block (0x58) ///////////////
/* type: R; addr: 0x58; bitposition: 0; size: 8
*/
wire [7:0] ls2_temp_adc_out_ro = ls2_temp_adc_out;

////////////// ls3_temp_adc_out register block (0x59) ///////////////
/* type: R; addr: 0x59; bitposition: 0; size: 8
*/
wire [7:0] ls3_temp_adc_out_ro = ls3_temp_adc_out;

////////////// res_dvdd register block (0x5A) ///////////////
/* type: R; addr: 0x5A; bitposition: 0; size: 8
*/
wire [7:0] res_dvdd_ro = res_dvdd;

////////////// res_avdd register block (0x5B) ///////////////
/* type: R; addr: 0x5B; bitposition: 0; size: 8
*/
wire [7:0] res_avdd_ro = res_avdd;

////////////// res_pvdd register block (0x5C) ///////////////
/* type: R; addr: 0x5C; bitposition: 0; size: 8
*/
wire [7:0] res_pvdd_ro = res_pvdd;

////////////// res_csa1_vdd register block (0x5D) ///////////////
/* type: R; addr: 0x5D; bitposition: 0; size: 8
*/
wire [7:0] res_csa1_vdd_ro = res_csa1_vdd;

////////////// res_csa2_vdd register block (0x5E) ///////////////
/* type: R; addr: 0x5E; bitposition: 0; size: 8
*/
wire [7:0] res_csa2_vdd_ro = res_csa2_vdd;

////////////// res_csa3_vdd register block (0x5F) ///////////////
/* type: R; addr: 0x5F; bitposition: 0; size: 8
*/
wire [7:0] res_csa3_vdd_ro = res_csa3_vdd;

////////////// page0_en register block (0x7F) ///////////////
/* type: R; addr: 0x7F; bitposition: 4; size: 1
0: 0xff page 0 status,
1: 0xff page 1 status
*/
wire  page1_st_0xff_ro = page1_st_0xff;
/* type: RW; addr: 0x7F; bitposition: 0; size: 4
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H7F_PAGE0_ENXSOFT_ADDRBIT7_DIS
    if (!rst_n_i)
        soft_addrbit7_dis <= #UDLY 4'b0000;
    else if (page0_en_wr)
        soft_addrbit7_dis <= #UDLY wr_data[3:0];
end


// Register bit assign logic
assign dadc_ctrl0_reg[7]         = dadc_en                 ; // 0x12
assign dadc_ctrl0_reg[6]         = dadc_reset_z            ; // 0x12
assign dadc_ctrl0_reg[5]         = dadc_sense_en           ; // 0x12
assign dadc_ctrl0_reg[4]         = dadc_hsvds              ; // 0x12
assign dadc_ctrl0_reg[3:2]       = f_bl_rdm                ; // 0x12
assign dadc_ctrl0_reg[1]         = dadc_sel_vdhx           ; // 0x12
assign dadc_ctrl0_reg[0]         = dadc_hadc_trig          ; // 0x12
assign dadc_ctrl1_reg[7:6]       = dadc_comp_hys2          ; // 0x13
assign dadc_ctrl1_reg[5:4]       = dadc_comp_hys1          ; // 0x13
assign dadc_ctrl1_reg[3:2]       = dadc_comp_hys0          ; // 0x13
assign dadc_ctrl1_reg[1:0]       = dadc_sample_time        ; // 0x13
assign dadc_ctrl2_reg[7:4]       = dadc_sar_steps          ; // 0x14
assign dadc_ctrl2_reg[3]         = dadc_trigger_mode       ; // 0x14
assign dadc_ctrl2_reg[2]         = dadc_comp_mode2         ; // 0x14
assign dadc_ctrl2_reg[1]         = dadc_comp_mode1         ; // 0x14
assign dadc_ctrl2_reg[0]         = dadc_comp_mode0         ; // 0x14
assign dadc_ctrl3_reg[7:0]       = dadc_comp_vth2          ; // 0x15
assign dadc_ctrl4_reg[7:0]       = dadc_comp_vth1          ; // 0x16
assign dadc_ctrl5_reg[7:0]       = dadc_comp_vth0          ; // 0x17
assign dadc_ctrl6_reg[7:3]       = 5'b00000                ; // 0x18
assign dadc_ctrl6_reg[2:0]       = dadc_pfb                ; // 0x18
assign scan_fast_out_reg[7:0]    = scan_fast_out           ; // 0x20
assign pll_bypass_out_reg[7:0]   = pll_bypass_out          ; // 0x21
assign scan_mode_out_reg[7:0]    = scan_mode_out           ; // 0x22
assign iddq_en_out_reg[7:0]      = iddq_en_out             ; // 0x23
assign otp_password_reg[7:0]     = otp_password            ; // 0x24
assign ana_test0_reg[7:0]        = ana_test0               ; // 0x25
assign ana_test1_reg[7:0]        = ana_test1               ; // 0x26
assign ana_test2_reg[7:0]        = ana_test2               ; // 0x27
assign ana_test3_reg[7:0]        = ana_test3               ; // 0x28
assign ana_test4_reg[7:0]        = ana_test4               ; // 0x29
assign ana_test5_reg[7:0]        = ana_test5               ; // 0x2A
assign ana_test6_reg[7:0]        = ana_test6               ; // 0x2B
assign ana_test7_reg[7:0]        = ana_test7               ; // 0x2C
assign ana_test8_reg[7:0]        = ana_test8               ; // 0x2D
assign ana_test9_reg[7:0]        = ana_test9               ; // 0x2E
assign ana_test_rd0_reg[7:0]     = ana_test_rd0_ro         ; // 0x30
assign ana_test_rd1_reg[7:0]     = ana_test_rd1_ro         ; // 0x31
assign ana_test_rd2_reg[7:0]     = ana_test_rd2_ro         ; // 0x32
assign ana_test_rd3_reg[7:0]     = ana_test_rd3_ro         ; // 0x33
assign ana_test_rd4_reg[7:0]     = ana_test_rd4_ro         ; // 0x34
assign user_sys_ctrl0_reg[7]     = goto_idle               ; // 0x35
assign user_sys_ctrl0_reg[6]     = goto_init               ; // 0x35
assign user_sys_ctrl0_reg[5:4]   = csa_clk_sel             ; // 0x35
assign user_sys_ctrl0_reg[3:2]   = sadc_clk_sel            ; // 0x35
assign user_sys_ctrl0_reg[1:0]   = dadc_clk_sel            ; // 0x35
assign user_sys_ctrl1_reg[7:3]   = 5'b00000                ; // 0x36
assign user_sys_ctrl1_reg[2]     = currupt_en              ; // 0x36
assign user_sys_ctrl1_reg[1]     = wwd_always_open         ; // 0x36
assign user_sys_ctrl1_reg[0]     = osc_check_en            ; // 0x36
assign gate_path_ctrl_reg[7:2]   = 6'b000000               ; // 0x37
assign gate_path_ctrl_reg[1]     = gate_path_en            ; // 0x37
assign gate_path_ctrl_reg[0]     = dt_bypass               ; // 0x37
assign bist_status_reg[7]        = lbist_done_ro           ; // 0x40
assign bist_status_reg[6]        = abist_done_ro           ; // 0x40
assign bist_status_reg[5:4]      = lbist_status_ro         ; // 0x40
assign bist_status_reg[3]        = lbist_o_ro              ; // 0x40
assign bist_status_reg[0]        = 1'b0                    ; // 0x40 unmapped
assign bist_status_reg[1]        = 1'b0                    ; // 0x40 unmapped
assign bist_status_reg[2]        = 1'b0                    ; // 0x40 unmapped
assign adc_bypass_ctrl_reg[6]    = dadc_bypass_ana         ; // 0x41
assign adc_bypass_ctrl_reg[0]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[1]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[2]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[3]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[4]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[5]    = 1'b0                    ; // 0x41 unmapped
assign adc_bypass_ctrl_reg[7]    = 1'b0                    ; // 0x41 unmapped
assign vs_adc_out_reg[7:0]       = vs_adc_out_ro           ; // 0x50
assign vdhp_adc_out_reg[7:0]     = vdhp_adc_out_ro         ; // 0x51
assign cb_adc_out_reg[7:0]       = cb_adc_out_ro           ; // 0x52
assign vcc_adc_out_reg[7:0]      = vcc_adc_out_ro          ; // 0x53
assign hs1_temp_adc_out_reg[7:0] = hs1_temp_adc_out_ro     ; // 0x54
assign hs2_temp_adc_out_reg[7:0] = hs2_temp_adc_out_ro     ; // 0x55
assign hs3_temp_adc_out_reg[7:0] = hs3_temp_adc_out_ro     ; // 0x56
assign ls1_temp_adc_out_reg[7:0] = ls1_temp_adc_out_ro     ; // 0x57
assign ls2_temp_adc_out_reg[7:0] = ls2_temp_adc_out_ro     ; // 0x58
assign ls3_temp_adc_out_reg[7:0] = ls3_temp_adc_out_ro     ; // 0x59
assign res_dvdd_reg[7:0]         = res_dvdd_ro             ; // 0x5A
assign res_avdd_reg[7:0]         = res_avdd_ro             ; // 0x5B
assign res_pvdd_reg[7:0]         = res_pvdd_ro             ; // 0x5C
assign res_csa1_vdd_reg[7:0]     = res_csa1_vdd_ro         ; // 0x5D
assign res_csa2_vdd_reg[7:0]     = res_csa2_vdd_ro         ; // 0x5E
assign res_csa3_vdd_reg[7:0]     = res_csa3_vdd_ro         ; // 0x5F
assign page0_en_reg[4]           = page1_st_0xff_ro        ; // 0x7F
assign page0_en_reg[3:0]         = soft_addrbit7_dis       ; // 0x7F
assign page0_en_reg[5]           = 1'b0                    ; // 0x7F unmapped
assign page0_en_reg[6]           = 1'b0                    ; // 0x7F unmapped
assign page0_en_reg[7]           = 1'b0                    ; // 0x7F unmapped

// Address hit and read mux
always_comb begin
    addr_hit = 1'b1;
    case (rd_addr)
        ADDR_DADC_CTRL0       : read_data = dadc_ctrl0_reg;
        ADDR_DADC_CTRL1       : read_data = dadc_ctrl1_reg;
        ADDR_DADC_CTRL2       : read_data = dadc_ctrl2_reg;
        ADDR_DADC_CTRL3       : read_data = dadc_ctrl3_reg;
        ADDR_DADC_CTRL4       : read_data = dadc_ctrl4_reg;
        ADDR_DADC_CTRL5       : read_data = dadc_ctrl5_reg;
        ADDR_DADC_CTRL6       : read_data = dadc_ctrl6_reg;
        ADDR_SCAN_FAST_OUT    : read_data = scan_fast_out_reg;
        ADDR_PLL_BYPASS_OUT   : read_data = pll_bypass_out_reg;
        ADDR_SCAN_MODE_OUT    : read_data = scan_mode_out_reg;
        ADDR_IDDQ_EN_OUT      : read_data = iddq_en_out_reg;
        ADDR_OTP_PASSWORD     : read_data = otp_password_reg;
        ADDR_ANA_TEST0        : read_data = ana_test0_reg;
        ADDR_ANA_TEST1        : read_data = ana_test1_reg;
        ADDR_ANA_TEST2        : read_data = ana_test2_reg;
        ADDR_ANA_TEST3        : read_data = ana_test3_reg;
        ADDR_ANA_TEST4        : read_data = ana_test4_reg;
        ADDR_ANA_TEST5        : read_data = ana_test5_reg;
        ADDR_ANA_TEST6        : read_data = ana_test6_reg;
        ADDR_ANA_TEST7        : read_data = ana_test7_reg;
        ADDR_ANA_TEST8        : read_data = ana_test8_reg;
        ADDR_ANA_TEST9        : read_data = ana_test9_reg;
        ADDR_ANA_TEST_RD0     : read_data = ana_test_rd0_reg;
        ADDR_ANA_TEST_RD1     : read_data = ana_test_rd1_reg;
        ADDR_ANA_TEST_RD2     : read_data = ana_test_rd2_reg;
        ADDR_ANA_TEST_RD3     : read_data = ana_test_rd3_reg;
        ADDR_ANA_TEST_RD4     : read_data = ana_test_rd4_reg;
        ADDR_USER_SYS_CTRL0   : read_data = user_sys_ctrl0_reg;
        ADDR_USER_SYS_CTRL1   : read_data = user_sys_ctrl1_reg;
        ADDR_GATE_PATH_CTRL   : read_data = gate_path_ctrl_reg;
        ADDR_BIST_STATUS      : read_data = bist_status_reg;
        ADDR_ADC_BYPASS_CTRL  : read_data = adc_bypass_ctrl_reg;
        ADDR_VS_ADC_OUT       : read_data = vs_adc_out_reg;
        ADDR_VDHP_ADC_OUT     : read_data = vdhp_adc_out_reg;
        ADDR_CB_ADC_OUT       : read_data = cb_adc_out_reg;
        ADDR_VCC_ADC_OUT      : read_data = vcc_adc_out_reg;
        ADDR_HS1_TEMP_ADC_OUT : read_data = hs1_temp_adc_out_reg;
        ADDR_HS2_TEMP_ADC_OUT : read_data = hs2_temp_adc_out_reg;
        ADDR_HS3_TEMP_ADC_OUT : read_data = hs3_temp_adc_out_reg;
        ADDR_LS1_TEMP_ADC_OUT : read_data = ls1_temp_adc_out_reg;
        ADDR_LS2_TEMP_ADC_OUT : read_data = ls2_temp_adc_out_reg;
        ADDR_LS3_TEMP_ADC_OUT : read_data = ls3_temp_adc_out_reg;
        ADDR_RES_DVDD         : read_data = res_dvdd_reg;
        ADDR_RES_AVDD         : read_data = res_avdd_reg;
        ADDR_RES_PVDD         : read_data = res_pvdd_reg;
        ADDR_RES_CSA1_VDD     : read_data = res_csa1_vdd_reg;
        ADDR_RES_CSA2_VDD     : read_data = res_csa2_vdd_reg;
        ADDR_RES_CSA3_VDD     : read_data = res_csa3_vdd_reg;
        ADDR_PAGE0_EN         : read_data = page0_en_reg;
        default: begin
            addr_hit  = 1'b0;
            read_data = '0;
        end
    endcase
end

// Registered ILB read response
always_ff @(posedge clk_i or negedge rst_n_i) begin : BLOCK_READ
    if (!rst_n_i)
        reg_bus.reg_rdata <= '0;
    else if (rd_en)
        reg_bus.reg_rdata <= read_data;
end
endmodule : ilb_reg_bank_user
