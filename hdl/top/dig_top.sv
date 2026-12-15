/*=====================================================================
Project    : JWQ79803_MPW
File       : dig_top.sv
Author     : dfxiao
Date       : 2026-11-29
Function   : Analog/digital structural top
Description: Functional interface preview. Scan policy and core implementation are pending.
=======================================================================*/
`timescale 1ns/10ps

module dig_top #(
    parameter integer UDLY = 1
)(
    input  logic                                 A2D_CLK28M_VV1P8V            ,// from analog interface: 28 MHz system clock
    input  logic                                 A2D_RST_N_VDD1P8V            ,// from analog interface: active-low system reset
    input  logic                                 A2D_MOSI_VDD1P8V             ,// from analog interface: SPI serial data from the host
    input  logic                                 A2D_SCK_VDD1P8V              ,// from analog interface: SPI serial clock from the host
    input  logic                                 A2D_CSN_VDD1P8V              ,// from analog interface: SPI chip select, active low
    output logic                                 D2A_MISO_VDD1P8V             ,// to analog interface: SPI serial data to the host
    input  logic                                 A2D_IH1_N_VDD1P8V            ,// from analog interface: phase 1 high-side request, active low
    input  logic                                 A2D_IH2_N_VDD1P8V            ,// from analog interface: phase 2 high-side request, active low
    input  logic                                 A2D_IH3_N_VDD1P8V            ,// from analog interface: phase 3 high-side request, active low
    input  logic                                 A2D_IL1_VDD1P8V              ,// from analog interface: phase 1 low-side request, active high
    input  logic                                 A2D_IL2_VDD1P8V              ,// from analog interface: phase 2 low-side request, active high
    input  logic                                 A2D_IL3_VDD1P8V              ,// from analog interface: phase 3 low-side request, active high
    output logic                                 D2A_GH1_VDD1P8V              ,// to analog interface: phase 1 high-side gate command
    output logic                                 D2A_GH2_VDD1P8V              ,// to analog interface: phase 2 high-side gate command
    output logic                                 D2A_GH3_VDD1P8V              ,// to analog interface: phase 3 high-side gate command
    output logic                                 D2A_GL1_VDD1P8V              ,// to analog interface: phase 1 low-side gate command
    output logic                                 D2A_GL2_VDD1P8V              ,// to analog interface: phase 2 low-side gate command
    output logic                                 D2A_GL3_VDD1P8V              ,// to analog interface: phase 3 low-side gate command
    input  logic [2:0]                           A2D_DADC_INIT_DONE_VDD1P8V   ,// from analog interface: ADC initialization complete, one bit per channel
    input  logic [2:0]                           A2D_DADC_CONV_END_VDD1P8V    ,// from analog interface: ADC conversion complete and data valid, one bit per channel
    input  logic [7:0]                           A2D_DADC_DATA_OUT1_VDD1P8V   ,// from analog interface: channel 1 ADC result, MSB is sign
    input  logic [7:0]                           A2D_DADC_DATA_OUT2_VDD1P8V   ,// from analog interface: channel 2 ADC result, MSB is sign
    input  logic [7:0]                           A2D_DADC_DATA_OUT3_VDD1P8V   ,// from analog interface: channel 3 ADC result, MSB is sign
    output logic [2:0]                           D2A_DADC_EN_VDD1P8V          ,// to analog interface: ADC enable, one bit per channel
    output logic                                 D2A_DADC_CLK_VDD1P8V         ,// to analog interface: analog differential ADC clock, typical 28 MHz
    output logic [2:0]                           D2A_DADC_EN_CONV_VDD1P8V     ,// to analog interface: ADC conversion enable, one bit per channel
    output logic [2:0]                           D2A_DADC_RESET_N_VDD1P8V     ,// to analog interface: analog ADC reset, active low, one bit per channel
    output logic [3:0]                           D2A_DADC_SAR_STEPS_VDD1P8V   ,// to analog interface: SAR comparison count, shared by the three channels
    output logic [2:0]                           D2A_DADC_HSVDS_VDD1P8V       ,// to analog interface: ADC sample selection per channel: 0 low-side, 1 high-side
    output logic [2:0]                           D2A_DADC_SENSE_EN_VDD1P8V    ,// to analog interface: ADC input switch enable, active high per channel
    output logic                                 D2A_DADC_SEL_VDHX_VDD1P8V    ,// to analog interface: shared sample node selection: 0 VDHP, 1 VDHX
    output logic [2:0]                           D2A_DADC_COMP_MODE_VDD1P8V   ,// to analog interface: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    output logic [7:0]                           D2A_DADC_COMP_VTH1_VDD1P8V   ,// to analog interface: channel 1 comparison threshold from registers
    output logic [7:0]                           D2A_DADC_COMP_VTH2_VDD1P8V   ,// to analog interface: channel 2 comparison threshold from registers
    output logic [7:0]                           D2A_DADC_COMP_VTH3_VDD1P8V   ,// to analog interface: channel 3 comparison threshold from registers
    output logic                                 D2A_BYPASS_ADC_ANA_VDD1P8V   ,// to analog interface: analog differential ADC bypass control
    output logic [79:0]                          D2A_REG_VDD1P8V              ,// to analog interface: 80-bit register interface bus to analog
    input  logic [39:0]                          A2D_REG_VDD1P8V              ,// from analog interface: 40-bit register interface bus from analog
    input  logic                                 A2D_OTP_EHV_VDD5P0V          ,// from analog interface: 5 V OTP EHV, direct to OTP only
    input  logic                                 A2D_OTP_VRRUV_VDD1P8V        ,// from analog interface: OTP VRR undervoltage, active high per otp_top; analog polarity pending confirmation
    input  logic                                 A2D_OTP_CK_VDD1P8V           ,// from analog interface: manual OTP clock
    input  logic                                 A2D_OTP_SEL_VDD1P8V          ,// from analog interface: manual OTP select
    input  logic                                 A2D_OTP_WE_VDD1P8V           ,// from analog interface: manual OTP write enable
    output logic                                 D2A_OTP_CK_VDD1P8V           ,// to analog interface: automatic OTP clock
    output logic                                 D2A_OTP_SEL_VDD1P8V          ,// to analog interface: automatic OTP select
    output logic                                 D2A_OTP_WE_VDD1P8V           ,// to analog interface: automatic OTP write enable
    output logic                                 D2A_OTP_VPP_EN_VDD1P8V       ,// to analog interface: OTP VPP enable; polarity and connection pending confirmation
    output logic [1:0]                           D2A_OTP_VRR_CTRL_VDD1P8V     ,// to analog interface: OTP VRR control; two bits, bit order pending confirmation
    inout  wire                                  OTP_VREF                     ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VDD                      ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VSS                      ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VPP                      ,// OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VRR                      ,// OTP analog supply pass-through; macro connection pending
    input  logic                                 A2D_SCAN_MODE_VDD1P8V        ,// from analog interface: active-high latched scan mode returned by analog
    input  logic                                 A2D_SCAN_CLK_VDD1P8V         ,// from analog interface: scan shift and capture clock
    input  logic                                 A2D_SCAN_RST_N_VDD1P8V       ,// from analog interface: active-low scan reset
    input  logic                                 A2D_SCAN_EN_VDD1P8V          ,// from analog interface: scan enable: 1 shift, 0 capture
    input  logic                                 A2D_SCAN_FAST_VDD1P8V        ,// from analog interface: active-high latched compressed scan selection from analog
    input  logic                                 A2D_SCAN_DI0_VDD1P8V         ,// from analog interface: scan chain 0 serial data input
    output logic                                 D2A_SCAN_DO0_VDD1P8V         ,// to analog interface: scan chain 0 serial data output
    input  logic                                 A2D_FACTORY_TEST_MODE_VDD1P8V,// from analog interface: active-high factory test authorization from analog
    output logic                                 D2A_SCAN_MODE_OUT_VDD1P8V    ,// to analog interface: scan mode request to analog, user register local 0x22
    output logic                                 D2A_SCAN_FAST_OUT_VDD1P8V    ,// to analog interface: compressed scan request to analog, user register local 0x20
    output logic                                 D2A_EN_IDDQ_VDD1P8V          ,// to analog interface: active-high IDDQ measurement preparation request to analog
    input  logic                                 A2D_PLL_BYPASS_VDD1P8V       ,// from analog interface: PLL bypass indication from analog for OCC test clock control
    output logic                                 D2A_PLL_BYPASS_VDD1P8V       ,// to analog interface: PLL bypass control to analog for OCC test
    input  logic                                 A2D_PLL_RESET_N_VDD1P8V      ,// from analog interface: active-low PLL reset from analog for OCC test
    input  logic                                 A2D_ATE_CLK_VDD1P8V           // from analog interface: ATE clock input for OCC test clock path
);

    logic              w_i_mosi             ;
    logic              w_o_miso             ;
    logic              w_i_ih1_n            ;
    logic              w_i_ih2_n            ;
    logic              w_i_ih3_n            ;
    logic              w_i_il1              ;
    logic              w_i_il2              ;
    logic              w_i_il3              ;
    logic              w_o_gh1              ;
    logic              w_o_gh2              ;
    logic              w_o_gh3              ;
    logic              w_o_gl1              ;
    logic              w_o_gl2              ;
    logic              w_o_gl3              ;
    logic [2:0]        w_i_dadc_init_done   ;
    logic [2:0]        w_i_dadc_conv_end    ;
    logic [7:0]        w_i_dadc_data_out1   ;
    logic [7:0]        w_i_dadc_data_out2   ;
    logic [7:0]        w_i_dadc_data_out3   ;
    logic [2:0]        w_o_dadc_en          ;
    logic              w_o_dadc_clk         ;
    logic [2:0]        w_o_dadc_en_conv     ;
    logic [2:0]        w_o_dadc_reset_n     ;
    logic [3:0]        w_o_dadc_sar_steps   ;
    logic [2:0]        w_o_dadc_hsvds       ;
    logic [2:0]        w_o_dadc_sense_en    ;
    logic              w_o_dadc_sel_vdhx    ;
    logic [2:0]        w_o_dadc_comp_mode   ;
    logic [7:0]        w_o_dadc_comp_vth1   ;
    logic [7:0]        w_o_dadc_comp_vth2   ;
    logic [7:0]        w_o_dadc_comp_vth3   ;
    logic              w_o_bypass_adc_ana   ;
    logic [79:0]       w_o_reg              ;
    logic [39:0]       w_i_reg              ;
    logic              w_i_otp_vrruv        ;
    logic              w_i_otp_ck           ;
    logic              w_i_otp_sel          ;
    logic              w_i_otp_we           ;
    logic              w_o_otp_ck           ;
    logic              w_o_otp_sel          ;
    logic              w_o_otp_we           ;
    logic              w_o_otp_vpp_en       ;
    logic [1:0]        w_o_otp_vrr_ctrl     ;
    logic              w_i_scan_mode        ;
    logic              w_i_scan_en          ;
    logic              w_i_scan_fast        ;
    logic              w_i_scan_di0         ;
    logic              w_o_scan_do0         ;
    logic              w_i_factory_test_mode;
    logic              w_o_scan_mode_out    ;
    logic              w_o_scan_fast_out    ;
    logic              w_o_en_iddq          ;
    logic              w_i_pll_bypass       ;
    logic              w_o_pll_bypass       ;

    scan_ctrl #(
        .UDLY ( UDLY )
    ) u_scan_ctrl (
        .pad_i_mosi               ( A2D_MOSI_VDD1P8V              ),
        .core_i_mosi              ( w_i_mosi                      ),
        .pad_o_miso               ( D2A_MISO_VDD1P8V              ),
        .core_o_miso              ( w_o_miso                      ),
        .pad_i_ih1_n              ( A2D_IH1_N_VDD1P8V             ),
        .core_i_ih1_n             ( w_i_ih1_n                     ),
        .pad_i_ih2_n              ( A2D_IH2_N_VDD1P8V             ),
        .core_i_ih2_n             ( w_i_ih2_n                     ),
        .pad_i_ih3_n              ( A2D_IH3_N_VDD1P8V             ),
        .core_i_ih3_n             ( w_i_ih3_n                     ),
        .pad_i_il1                ( A2D_IL1_VDD1P8V               ),
        .core_i_il1               ( w_i_il1                       ),
        .pad_i_il2                ( A2D_IL2_VDD1P8V               ),
        .core_i_il2               ( w_i_il2                       ),
        .pad_i_il3                ( A2D_IL3_VDD1P8V               ),
        .core_i_il3               ( w_i_il3                       ),
        .pad_o_gh1                ( D2A_GH1_VDD1P8V               ),
        .core_o_gh1               ( w_o_gh1                       ),
        .pad_o_gh2                ( D2A_GH2_VDD1P8V               ),
        .core_o_gh2               ( w_o_gh2                       ),
        .pad_o_gh3                ( D2A_GH3_VDD1P8V               ),
        .core_o_gh3               ( w_o_gh3                       ),
        .pad_o_gl1                ( D2A_GL1_VDD1P8V               ),
        .core_o_gl1               ( w_o_gl1                       ),
        .pad_o_gl2                ( D2A_GL2_VDD1P8V               ),
        .core_o_gl2               ( w_o_gl2                       ),
        .pad_o_gl3                ( D2A_GL3_VDD1P8V               ),
        .core_o_gl3               ( w_o_gl3                       ),
        .pad_i_dadc_init_done     ( A2D_DADC_INIT_DONE_VDD1P8V    ),
        .core_i_dadc_init_done    ( w_i_dadc_init_done            ),
        .pad_i_dadc_conv_end      ( A2D_DADC_CONV_END_VDD1P8V     ),
        .core_i_dadc_conv_end     ( w_i_dadc_conv_end             ),
        .pad_i_dadc_data_out1     ( A2D_DADC_DATA_OUT1_VDD1P8V    ),
        .core_i_dadc_data_out1    ( w_i_dadc_data_out1            ),
        .pad_i_dadc_data_out2     ( A2D_DADC_DATA_OUT2_VDD1P8V    ),
        .core_i_dadc_data_out2    ( w_i_dadc_data_out2            ),
        .pad_i_dadc_data_out3     ( A2D_DADC_DATA_OUT3_VDD1P8V    ),
        .core_i_dadc_data_out3    ( w_i_dadc_data_out3            ),
        .pad_o_dadc_en            ( D2A_DADC_EN_VDD1P8V           ),
        .core_o_dadc_en           ( w_o_dadc_en                   ),
        .pad_o_dadc_clk           ( D2A_DADC_CLK_VDD1P8V          ),
        .core_o_dadc_clk          ( w_o_dadc_clk                  ),
        .pad_o_dadc_en_conv       ( D2A_DADC_EN_CONV_VDD1P8V      ),
        .core_o_dadc_en_conv      ( w_o_dadc_en_conv              ),
        .pad_o_dadc_reset_n       ( D2A_DADC_RESET_N_VDD1P8V      ),
        .core_o_dadc_reset_n      ( w_o_dadc_reset_n              ),
        .pad_o_dadc_sar_steps     ( D2A_DADC_SAR_STEPS_VDD1P8V    ),
        .core_o_dadc_sar_steps    ( w_o_dadc_sar_steps            ),
        .pad_o_dadc_hsvds         ( D2A_DADC_HSVDS_VDD1P8V        ),
        .core_o_dadc_hsvds        ( w_o_dadc_hsvds                ),
        .pad_o_dadc_sense_en      ( D2A_DADC_SENSE_EN_VDD1P8V     ),
        .core_o_dadc_sense_en     ( w_o_dadc_sense_en             ),
        .pad_o_dadc_sel_vdhx      ( D2A_DADC_SEL_VDHX_VDD1P8V     ),
        .core_o_dadc_sel_vdhx     ( w_o_dadc_sel_vdhx             ),
        .pad_o_dadc_comp_mode     ( D2A_DADC_COMP_MODE_VDD1P8V    ),
        .core_o_dadc_comp_mode    ( w_o_dadc_comp_mode            ),
        .pad_o_dadc_comp_vth1     ( D2A_DADC_COMP_VTH1_VDD1P8V    ),
        .core_o_dadc_comp_vth1    ( w_o_dadc_comp_vth1            ),
        .pad_o_dadc_comp_vth2     ( D2A_DADC_COMP_VTH2_VDD1P8V    ),
        .core_o_dadc_comp_vth2    ( w_o_dadc_comp_vth2            ),
        .pad_o_dadc_comp_vth3     ( D2A_DADC_COMP_VTH3_VDD1P8V    ),
        .core_o_dadc_comp_vth3    ( w_o_dadc_comp_vth3            ),
        .pad_o_bypass_adc_ana     ( D2A_BYPASS_ADC_ANA_VDD1P8V    ),
        .core_o_bypass_adc_ana    ( w_o_bypass_adc_ana            ),
        .pad_o_reg                ( D2A_REG_VDD1P8V               ),
        .core_o_reg               ( w_o_reg                       ),
        .pad_i_reg                ( A2D_REG_VDD1P8V               ),
        .core_i_reg               ( w_i_reg                       ),
        .pad_i_otp_vrruv          ( A2D_OTP_VRRUV_VDD1P8V         ),
        .pad_i_otp_ck             ( A2D_OTP_CK_VDD1P8V            ),
        .core_i_otp_ck            ( w_i_otp_ck                    ),
        .pad_i_otp_sel            ( A2D_OTP_SEL_VDD1P8V           ),
        .core_i_otp_sel           ( w_i_otp_sel                   ),
        .pad_i_otp_we             ( A2D_OTP_WE_VDD1P8V            ),
        .core_i_otp_we            ( w_i_otp_we                    ),
        .pad_o_otp_ck             ( D2A_OTP_CK_VDD1P8V            ),
        .core_o_otp_ck            ( w_o_otp_ck                    ),
        .pad_o_otp_sel            ( D2A_OTP_SEL_VDD1P8V           ),
        .core_o_otp_sel           ( w_o_otp_sel                   ),
        .pad_o_otp_we             ( D2A_OTP_WE_VDD1P8V            ),
        .core_o_otp_we            ( w_o_otp_we                    ),
        .core_i_otp_vrruv         ( w_i_otp_vrruv                 ),
        .pad_o_otp_vpp_en         ( D2A_OTP_VPP_EN_VDD1P8V        ),
        .core_o_otp_vpp_en        ( w_o_otp_vpp_en                ),
        .pad_o_otp_vrr_ctrl       ( D2A_OTP_VRR_CTRL_VDD1P8V      ),
        .core_o_otp_vrr_ctrl      ( w_o_otp_vrr_ctrl              ),
        .pad_i_scan_mode          ( A2D_SCAN_MODE_VDD1P8V         ),
        .core_i_scan_mode         ( w_i_scan_mode                 ),
        .pad_i_scan_en            ( A2D_SCAN_EN_VDD1P8V           ),
        .core_i_scan_en           ( w_i_scan_en                   ),
        .pad_i_scan_fast          ( A2D_SCAN_FAST_VDD1P8V         ),
        .core_i_scan_fast         ( w_i_scan_fast                 ),
        .pad_i_scan_di0           ( A2D_SCAN_DI0_VDD1P8V          ),
        .core_i_scan_di0          ( w_i_scan_di0                  ),
        .pad_o_scan_do0           ( D2A_SCAN_DO0_VDD1P8V          ),
        .core_o_scan_do0          ( w_o_scan_do0                  ),
        .pad_i_factory_test_mode  ( A2D_FACTORY_TEST_MODE_VDD1P8V ),
        .core_i_factory_test_mode ( w_i_factory_test_mode         ),
        .pad_o_scan_mode_out      ( D2A_SCAN_MODE_OUT_VDD1P8V     ),
        .core_o_scan_mode_out     ( w_o_scan_mode_out             ),
        .pad_o_scan_fast_out      ( D2A_SCAN_FAST_OUT_VDD1P8V     ),
        .core_o_scan_fast_out     ( w_o_scan_fast_out             ),
        .pad_o_en_iddq            ( D2A_EN_IDDQ_VDD1P8V           ),
        .core_o_en_iddq           ( w_o_en_iddq                   ),
        .pad_i_pll_bypass         ( A2D_PLL_BYPASS_VDD1P8V        ),
        .core_i_pll_bypass        ( w_i_pll_bypass                ),
        .pad_o_pll_bypass         ( D2A_PLL_BYPASS_VDD1P8V        ),
        .core_o_pll_bypass        ( w_o_pll_bypass                )
    );

    dig_core #(
        .UDLY ( UDLY )
    ) u_dig_core (
        .i_clk28m            ( A2D_CLK28M_VV1P8V       ),
        .i_rst_n             ( A2D_RST_N_VDD1P8V       ),
        .i_mosi              ( w_i_mosi                ),
        .i_sck               ( A2D_SCK_VDD1P8V         ),
        .i_csn               ( A2D_CSN_VDD1P8V         ),
        .o_miso              ( w_o_miso                ),
        .i_ih1_n             ( w_i_ih1_n               ),
        .i_ih2_n             ( w_i_ih2_n               ),
        .i_ih3_n             ( w_i_ih3_n               ),
        .i_il1               ( w_i_il1                 ),
        .i_il2               ( w_i_il2                 ),
        .i_il3               ( w_i_il3                 ),
        .o_gh1               ( w_o_gh1                 ),
        .o_gh2               ( w_o_gh2                 ),
        .o_gh3               ( w_o_gh3                 ),
        .o_gl1               ( w_o_gl1                 ),
        .o_gl2               ( w_o_gl2                 ),
        .o_gl3               ( w_o_gl3                 ),
        .i_dadc_init_done    ( w_i_dadc_init_done      ),
        .i_dadc_conv_end     ( w_i_dadc_conv_end       ),
        .i_dadc_data_out1    ( w_i_dadc_data_out1      ),
        .i_dadc_data_out2    ( w_i_dadc_data_out2      ),
        .i_dadc_data_out3    ( w_i_dadc_data_out3      ),
        .o_dadc_en           ( w_o_dadc_en             ),
        .o_dadc_clk          ( w_o_dadc_clk            ),
        .o_dadc_en_conv      ( w_o_dadc_en_conv        ),
        .o_dadc_reset_n      ( w_o_dadc_reset_n        ),
        .o_dadc_sar_steps    ( w_o_dadc_sar_steps      ),
        .o_dadc_hsvds        ( w_o_dadc_hsvds          ),
        .o_dadc_sense_en     ( w_o_dadc_sense_en       ),
        .o_dadc_sel_vdhx     ( w_o_dadc_sel_vdhx       ),
        .o_dadc_comp_mode    ( w_o_dadc_comp_mode      ),
        .o_dadc_comp_vth1    ( w_o_dadc_comp_vth1      ),
        .o_dadc_comp_vth2    ( w_o_dadc_comp_vth2      ),
        .o_dadc_comp_vth3    ( w_o_dadc_comp_vth3      ),
        .o_bypass_adc_ana    ( w_o_bypass_adc_ana      ),
        .o_reg               ( w_o_reg                 ),
        .i_reg               ( w_i_reg                 ),
        .i_otp_ehv           ( A2D_OTP_EHV_VDD5P0V     ),
        .i_otp_vrruv         ( w_i_otp_vrruv           ),
        .i_otp_ck            ( w_i_otp_ck              ),
        .i_otp_sel           ( w_i_otp_sel             ),
        .i_otp_we            ( w_i_otp_we              ),
        .o_otp_ck            ( w_o_otp_ck              ),
        .o_otp_sel           ( w_o_otp_sel             ),
        .o_otp_we            ( w_o_otp_we              ),
        .o_otp_vpp_en        ( w_o_otp_vpp_en          ),
        .o_otp_vrr_ctrl      ( w_o_otp_vrr_ctrl        ),
        .OTP_VREF            ( OTP_VREF                ),
        .OTP_VDD             ( OTP_VDD                 ),
        .OTP_VSS             ( OTP_VSS                 ),
        .OTP_VPP             ( OTP_VPP                 ),
        .OTP_VRR             ( OTP_VRR                 ),
        .i_scan_mode         ( w_i_scan_mode           ),
        .i_scan_clk          ( A2D_SCAN_CLK_VDD1P8V    ),
        .i_scan_rst_n        ( A2D_SCAN_RST_N_VDD1P8V  ),
        .i_scan_en           ( w_i_scan_en             ),
        .i_scan_fast         ( w_i_scan_fast           ),
        .i_scan_di0          ( w_i_scan_di0            ),
        .o_scan_do0          ( w_o_scan_do0            ),
        .i_factory_test_mode ( w_i_factory_test_mode   ),
        .o_scan_mode_out     ( w_o_scan_mode_out       ),
        .o_scan_fast_out     ( w_o_scan_fast_out       ),
        .o_en_iddq           ( w_o_en_iddq             ),
        .i_pll_bypass        ( w_i_pll_bypass          ),
        .o_pll_bypass        ( w_o_pll_bypass          ),
        .i_pll_reset_n       ( A2D_PLL_RESET_N_VDD1P8V ),
        .i_ate_clk           ( A2D_ATE_CLK_VDD1P8V     )
    );

endmodule // dig_top
