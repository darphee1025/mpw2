/*=====================================================================
Project    : JWQ79803_MPW
File       : jwq79803_fpga_wrapper.sv
Author     : darphee1025
Date       : 2026-12-11
Function   : Generic FPGA integration boundary
Description: Direct digital-top interface mapping; board pin assignment,
             FPGA OTP replacement and clock constraints remain undefined.
=======================================================================*/
`timescale 1ns/10ps

module jwq79803_fpga_wrapper #(
    parameter integer UDLY = 1
)(
    input  logic                                 A2D_CLK28M_VV1P8V            ,// from external interface: 28 MHz system clock
    // from external interface: active-low system reset
    input  logic                                 A2D_RST_N_VDD1P8V            ,// from external interface: pass-through
    // from external interface: SPI serial data from the host
    input  logic                                 A2D_MOSI_VDD1P8V             ,// from external interface: pass-through
    // from external interface: SPI serial clock from the host
    input  logic                                 A2D_SCK_VDD1P8V              ,// from external interface: pass-through
    // from external interface: SPI chip select, active low
    input  logic                                 A2D_CSN_VDD1P8V              ,// from external interface: pass-through
    // to external interface: SPI serial data to the host
    output logic                                 D2A_MISO_VDD1P8V             ,// to external interface: pass-through
    // from external interface: phase 1 high-side request, active low
    input  logic                                 A2D_IH1_N_VDD1P8V            ,// from external interface: pass-through
    // from external interface: phase 2 high-side request, active low
    input  logic                                 A2D_IH2_N_VDD1P8V            ,// from external interface: pass-through
    // from external interface: phase 3 high-side request, active low
    input  logic                                 A2D_IH3_N_VDD1P8V            ,// from external interface: pass-through
    // from external interface: phase 1 low-side request, active high
    input  logic                                 A2D_IL1_VDD1P8V              ,// from external interface: pass-through
    // from external interface: phase 2 low-side request, active high
    input  logic                                 A2D_IL2_VDD1P8V              ,// from external interface: pass-through
    // from external interface: phase 3 low-side request, active high
    input  logic                                 A2D_IL3_VDD1P8V              ,// from external interface: pass-through
    // to external interface: phase 1 high-side gate command
    output logic                                 D2A_GH1_VDD1P8V              ,// to external interface: pass-through
    // to external interface: phase 2 high-side gate command
    output logic                                 D2A_GH2_VDD1P8V              ,// to external interface: pass-through
    // to external interface: phase 3 high-side gate command
    output logic                                 D2A_GH3_VDD1P8V              ,// to external interface: pass-through
    // to external interface: phase 1 low-side gate command
    output logic                                 D2A_GL1_VDD1P8V              ,// to external interface: pass-through
    // to external interface: phase 2 low-side gate command
    output logic                                 D2A_GL2_VDD1P8V              ,// to external interface: pass-through
    // to external interface: phase 3 low-side gate command
    output logic                                 D2A_GL3_VDD1P8V              ,// to external interface: pass-through
    // from external interface: ADC initialization complete, one bit per channel
    input  logic [2:0]                           A2D_DADC_INIT_DONE_VDD1P8V   ,// from external interface: pass-through
    // from external interface: ADC conversion complete and data valid, one bit per channel
    input  logic [2:0]                           A2D_DADC_CONV_END_VDD1P8V    ,// from external interface: pass-through
    // from external interface: channel 1 ADC result, MSB is sign
    input  logic [7:0]                           A2D_DADC_DATA_OUT1_VDD1P8V   ,// from external interface: pass-through
    // from external interface: channel 2 ADC result, MSB is sign
    input  logic [7:0]                           A2D_DADC_DATA_OUT2_VDD1P8V   ,// from external interface: pass-through
    // from external interface: channel 3 ADC result, MSB is sign
    input  logic [7:0]                           A2D_DADC_DATA_OUT3_VDD1P8V   ,// from external interface: pass-through
    // to external interface: ADC enable, one bit per channel
    output logic [2:0]                           D2A_DADC_EN_VDD1P8V          ,// to external interface: pass-through
    // to external interface: analog differential ADC clock, typical 28 MHz
    output logic                                 D2A_DADC_CLK_VDD1P8V         ,// to external interface: pass-through
    // to external interface: ADC conversion enable, one bit per channel
    output logic [2:0]                           D2A_DADC_EN_CONV_VDD1P8V     ,// to external interface: pass-through
    // to external interface: analog ADC reset, active low, one bit per channel
    output logic [2:0]                           D2A_DADC_RESET_N_VDD1P8V     ,// to external interface: pass-through
    // to external interface: SAR comparison count, shared by the three channels
    output logic [3:0]                           D2A_DADC_SAR_STEPS_VDD1P8V   ,// to external interface: pass-through
    // to external interface: ADC sample selection per channel: 0 low-side, 1 high-side
    output logic [2:0]                           D2A_DADC_HSVDS_VDD1P8V       ,// to external interface: pass-through
    // to external interface: ADC input switch enable, active high per channel
    output logic [2:0]                           D2A_DADC_SENSE_EN_VDD1P8V    ,// to external interface: pass-through
    // to external interface: shared sample node selection: 0 VDHP, 1 VDHX
    output logic                                 D2A_DADC_SEL_VDHX_VDD1P8V    ,// to external interface: pass-through
    // to external interface: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    output logic [2:0]                           D2A_DADC_COMP_MODE_VDD1P8V   ,// to external interface: pass-through
    // to external interface: channel 1 comparison threshold from registers
    output logic [7:0]                           D2A_DADC_COMP_VTH1_VDD1P8V   ,// to external interface: pass-through
    // to external interface: channel 2 comparison threshold from registers
    output logic [7:0]                           D2A_DADC_COMP_VTH2_VDD1P8V   ,// to external interface: pass-through
    // to external interface: channel 3 comparison threshold from registers
    output logic [7:0]                           D2A_DADC_COMP_VTH3_VDD1P8V   ,// to external interface: pass-through
    // to external interface: analog differential ADC bypass control
    output logic                                 D2A_BYPASS_ADC_ANA_VDD1P8V   ,// to external interface: pass-through
    // to external interface: 80-bit register interface bus to analog
    output logic [79:0]                          D2A_REG_VDD1P8V              ,// to external interface: pass-through
    // from external interface: 40-bit register interface bus from analog
    input  logic [39:0]                          A2D_REG_VDD1P8V              ,// from external interface: pass-through
    // from external interface: 5 V OTP EHV, direct to OTP only
    input  logic                                 A2D_OTP_EHV_VDD5P0V          ,// from external interface: pass-through
    // from external interface: OTP VRR undervoltage, active high per otp_top; analog polarity pending confirmation
    input  logic                                 A2D_OTP_VRRUV_VDD1P8V        ,// from external interface: pass-through
    input  logic                                 A2D_OTP_CK_VDD1P8V           ,// from external interface: manual OTP clock
    input  logic                                 A2D_OTP_SEL_VDD1P8V          ,// from external interface: manual OTP select
    // from external interface: manual OTP write enable
    input  logic                                 A2D_OTP_WE_VDD1P8V           ,// from external interface: pass-through
    output logic                                 D2A_OTP_CK_VDD1P8V           ,// to external interface: automatic OTP clock
    output logic                                 D2A_OTP_SEL_VDD1P8V          ,// to external interface: automatic OTP select
    // to external interface: automatic OTP write enable
    output logic                                 D2A_OTP_WE_VDD1P8V           ,// to external interface: pass-through
    // to external interface: OTP VPP enable; polarity and connection pending confirmation
    output logic                                 D2A_OTP_VPP_EN_VDD1P8V       ,// to external interface: pass-through
    // to external interface: OTP VRR control; two bits, bit order pending confirmation
    output logic [1:0]                           D2A_OTP_VRR_CTRL_VDD1P8V     ,// to external interface: pass-through
    // OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VREF                     ,// from external interface: pass-through
    // OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VDD                      ,// from external interface: pass-through
    // OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VSS                      ,// from external interface: pass-through
    // OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VPP                      ,// from external interface: pass-through
    // OTP analog supply pass-through; macro connection pending
    inout  wire                                  OTP_VRR                      ,// from external interface: pass-through
    // from external interface: active-high latched scan mode returned by analog
    input  logic                                 A2D_SCAN_MODE_VDD1P8V        ,// from external interface: pass-through
    // from external interface: scan shift and capture clock
    input  logic                                 A2D_SCAN_CLK_VDD1P8V         ,// from external interface: pass-through
    input  logic                                 A2D_SCAN_RST_N_VDD1P8V       ,// from external interface: active-low scan reset
    // from external interface: scan enable: 1 shift, 0 capture
    input  logic                                 A2D_SCAN_EN_VDD1P8V          ,// from external interface: pass-through
    // from external interface: active-high latched compressed scan selection from analog
    input  logic                                 A2D_SCAN_FAST_VDD1P8V        ,// from external interface: pass-through
    // from external interface: scan chain 0 serial data input
    input  logic                                 A2D_SCAN_DI0_VDD1P8V         ,// from external interface: pass-through
    // to external interface: scan chain 0 serial data output
    output logic                                 D2A_SCAN_DO0_VDD1P8V         ,// to external interface: pass-through
    // from external interface: active-high factory test authorization from analog
    input  logic                                 A2D_FACTORY_TEST_MODE_VDD1P8V,// from external interface: pass-through
    // to external interface: scan mode request to analog, user register local 0x22
    output logic                                 D2A_SCAN_MODE_OUT_VDD1P8V    ,// to external interface: pass-through
    // to external interface: compressed scan request to analog, user register local 0x20
    output logic                                 D2A_SCAN_FAST_OUT_VDD1P8V    ,// to external interface: pass-through
    // to external interface: active-high IDDQ measurement preparation request to analog
    output logic                                 D2A_EN_IDDQ_VDD1P8V          ,// to external interface: pass-through
    // from external interface: PLL bypass indication from analog for OCC test clock control
    input  logic                                 A2D_PLL_BYPASS_VDD1P8V       ,// from external interface: pass-through
    // to external interface: PLL bypass control to analog for OCC test
    output logic                                 D2A_PLL_BYPASS_VDD1P8V       ,// to external interface: pass-through
    // from external interface: active-low PLL reset from analog for OCC test
    input  logic                                 A2D_PLL_RESET_N_VDD1P8V      ,// from external interface: pass-through
    // from external interface: ATE clock input for OCC test clock path
    input  logic                                 A2D_ATE_CLK_VDD1P8V           // from external interface: pass-through
);

    dig_top #(
        .UDLY ( UDLY )
    ) u_dig_top (
        .A2D_CLK28M_VV1P8V             ( A2D_CLK28M_VV1P8V             ),
        .A2D_RST_N_VDD1P8V             ( A2D_RST_N_VDD1P8V             ),
        .A2D_MOSI_VDD1P8V              ( A2D_MOSI_VDD1P8V              ),
        .A2D_SCK_VDD1P8V               ( A2D_SCK_VDD1P8V               ),
        .A2D_CSN_VDD1P8V               ( A2D_CSN_VDD1P8V               ),
        .D2A_MISO_VDD1P8V              ( D2A_MISO_VDD1P8V              ),
        .A2D_IH1_N_VDD1P8V             ( A2D_IH1_N_VDD1P8V             ),
        .A2D_IH2_N_VDD1P8V             ( A2D_IH2_N_VDD1P8V             ),
        .A2D_IH3_N_VDD1P8V             ( A2D_IH3_N_VDD1P8V             ),
        .A2D_IL1_VDD1P8V               ( A2D_IL1_VDD1P8V               ),
        .A2D_IL2_VDD1P8V               ( A2D_IL2_VDD1P8V               ),
        .A2D_IL3_VDD1P8V               ( A2D_IL3_VDD1P8V               ),
        .D2A_GH1_VDD1P8V               ( D2A_GH1_VDD1P8V               ),
        .D2A_GH2_VDD1P8V               ( D2A_GH2_VDD1P8V               ),
        .D2A_GH3_VDD1P8V               ( D2A_GH3_VDD1P8V               ),
        .D2A_GL1_VDD1P8V               ( D2A_GL1_VDD1P8V               ),
        .D2A_GL2_VDD1P8V               ( D2A_GL2_VDD1P8V               ),
        .D2A_GL3_VDD1P8V               ( D2A_GL3_VDD1P8V               ),
        .A2D_DADC_INIT_DONE_VDD1P8V    ( A2D_DADC_INIT_DONE_VDD1P8V    ),
        .A2D_DADC_CONV_END_VDD1P8V     ( A2D_DADC_CONV_END_VDD1P8V     ),
        .A2D_DADC_DATA_OUT1_VDD1P8V    ( A2D_DADC_DATA_OUT1_VDD1P8V    ),
        .A2D_DADC_DATA_OUT2_VDD1P8V    ( A2D_DADC_DATA_OUT2_VDD1P8V    ),
        .A2D_DADC_DATA_OUT3_VDD1P8V    ( A2D_DADC_DATA_OUT3_VDD1P8V    ),
        .D2A_DADC_EN_VDD1P8V           ( D2A_DADC_EN_VDD1P8V           ),
        .D2A_DADC_CLK_VDD1P8V          ( D2A_DADC_CLK_VDD1P8V          ),
        .D2A_DADC_EN_CONV_VDD1P8V      ( D2A_DADC_EN_CONV_VDD1P8V      ),
        .D2A_DADC_RESET_N_VDD1P8V      ( D2A_DADC_RESET_N_VDD1P8V      ),
        .D2A_DADC_SAR_STEPS_VDD1P8V    ( D2A_DADC_SAR_STEPS_VDD1P8V    ),
        .D2A_DADC_HSVDS_VDD1P8V        ( D2A_DADC_HSVDS_VDD1P8V        ),
        .D2A_DADC_SENSE_EN_VDD1P8V     ( D2A_DADC_SENSE_EN_VDD1P8V     ),
        .D2A_DADC_SEL_VDHX_VDD1P8V     ( D2A_DADC_SEL_VDHX_VDD1P8V     ),
        .D2A_DADC_COMP_MODE_VDD1P8V    ( D2A_DADC_COMP_MODE_VDD1P8V    ),
        .D2A_DADC_COMP_VTH1_VDD1P8V    ( D2A_DADC_COMP_VTH1_VDD1P8V    ),
        .D2A_DADC_COMP_VTH2_VDD1P8V    ( D2A_DADC_COMP_VTH2_VDD1P8V    ),
        .D2A_DADC_COMP_VTH3_VDD1P8V    ( D2A_DADC_COMP_VTH3_VDD1P8V    ),
        .D2A_BYPASS_ADC_ANA_VDD1P8V    ( D2A_BYPASS_ADC_ANA_VDD1P8V    ),
        .D2A_REG_VDD1P8V               ( D2A_REG_VDD1P8V               ),
        .A2D_REG_VDD1P8V               ( A2D_REG_VDD1P8V               ),
        .A2D_OTP_EHV_VDD5P0V           ( A2D_OTP_EHV_VDD5P0V           ),
        .A2D_OTP_VRRUV_VDD1P8V         ( A2D_OTP_VRRUV_VDD1P8V         ),
        .A2D_OTP_CK_VDD1P8V            ( A2D_OTP_CK_VDD1P8V            ),
        .A2D_OTP_SEL_VDD1P8V           ( A2D_OTP_SEL_VDD1P8V           ),
        .A2D_OTP_WE_VDD1P8V            ( A2D_OTP_WE_VDD1P8V            ),
        .D2A_OTP_CK_VDD1P8V            ( D2A_OTP_CK_VDD1P8V            ),
        .D2A_OTP_SEL_VDD1P8V           ( D2A_OTP_SEL_VDD1P8V           ),
        .D2A_OTP_WE_VDD1P8V            ( D2A_OTP_WE_VDD1P8V            ),
        .D2A_OTP_VPP_EN_VDD1P8V        ( D2A_OTP_VPP_EN_VDD1P8V        ),
        .D2A_OTP_VRR_CTRL_VDD1P8V      ( D2A_OTP_VRR_CTRL_VDD1P8V      ),
        .OTP_VREF                      ( OTP_VREF                      ),
        .OTP_VDD                       ( OTP_VDD                       ),
        .OTP_VSS                       ( OTP_VSS                       ),
        .OTP_VPP                       ( OTP_VPP                       ),
        .OTP_VRR                       ( OTP_VRR                       ),
        .A2D_SCAN_MODE_VDD1P8V         ( A2D_SCAN_MODE_VDD1P8V         ),
        .A2D_SCAN_CLK_VDD1P8V          ( A2D_SCAN_CLK_VDD1P8V          ),
        .A2D_SCAN_RST_N_VDD1P8V        ( A2D_SCAN_RST_N_VDD1P8V        ),
        .A2D_SCAN_EN_VDD1P8V           ( A2D_SCAN_EN_VDD1P8V           ),
        .A2D_SCAN_FAST_VDD1P8V         ( A2D_SCAN_FAST_VDD1P8V         ),
        .A2D_SCAN_DI0_VDD1P8V          ( A2D_SCAN_DI0_VDD1P8V          ),
        .D2A_SCAN_DO0_VDD1P8V          ( D2A_SCAN_DO0_VDD1P8V          ),
        .A2D_FACTORY_TEST_MODE_VDD1P8V ( A2D_FACTORY_TEST_MODE_VDD1P8V ),
        .D2A_SCAN_MODE_OUT_VDD1P8V     ( D2A_SCAN_MODE_OUT_VDD1P8V     ),
        .D2A_SCAN_FAST_OUT_VDD1P8V     ( D2A_SCAN_FAST_OUT_VDD1P8V     ),
        .D2A_EN_IDDQ_VDD1P8V           ( D2A_EN_IDDQ_VDD1P8V           ),
        .A2D_PLL_BYPASS_VDD1P8V        ( A2D_PLL_BYPASS_VDD1P8V        ),
        .D2A_PLL_BYPASS_VDD1P8V        ( D2A_PLL_BYPASS_VDD1P8V        ),
        .A2D_PLL_RESET_N_VDD1P8V       ( A2D_PLL_RESET_N_VDD1P8V       ),
        .A2D_ATE_CLK_VDD1P8V           ( A2D_ATE_CLK_VDD1P8V           )
    );
endmodule
