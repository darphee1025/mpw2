/*=====================================================================
Project    : JWQ79803_MPW
File       : dig_top.empty.sv
Author     : dfxiao
Date       : 2026-12-09
Function   : Empty digital top with outputs tied low
Description: Interface-compatible placeholder; output ports are tied low.
             OTP analog supply inouts are undriven; 5 V EHV input is unused.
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
    output logic [2:0]                           D2A_DADC_COMP_MODE_VDD1P8V   ,// to analog interface: per-channel mode: 0 ADC conversion, 1 VDS threshold comparison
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

    assign D2A_MISO_VDD1P8V                 = '0;
    assign D2A_GH1_VDD1P8V                  = '0;
    assign D2A_GH2_VDD1P8V                  = '0;
    assign D2A_GH3_VDD1P8V                  = '0;
    assign D2A_GL1_VDD1P8V                  = '0;
    assign D2A_GL2_VDD1P8V                  = '0;
    assign D2A_GL3_VDD1P8V                  = '0;
    assign D2A_DADC_EN_VDD1P8V              = '0;
    assign D2A_DADC_CLK_VDD1P8V             = '0;
    assign D2A_DADC_EN_CONV_VDD1P8V         = '0;
    assign D2A_DADC_RESET_N_VDD1P8V         = '0;
    assign D2A_DADC_SAR_STEPS_VDD1P8V       = '0;
    assign D2A_DADC_HSVDS_VDD1P8V           = '0;
    assign D2A_DADC_SENSE_EN_VDD1P8V        = '0;
    assign D2A_DADC_SEL_VDHX_VDD1P8V        = '0;
    assign D2A_DADC_COMP_MODE_VDD1P8V       = '0;
    assign D2A_DADC_COMP_VTH1_VDD1P8V       = '0;
    assign D2A_DADC_COMP_VTH2_VDD1P8V       = '0;
    assign D2A_DADC_COMP_VTH3_VDD1P8V       = '0;
    assign D2A_BYPASS_ADC_ANA_VDD1P8V       = '0;
    assign D2A_REG_VDD1P8V                  = '0;
    assign D2A_OTP_CK_VDD1P8V               = '0;
    assign D2A_OTP_SEL_VDD1P8V              = '0;
    assign D2A_OTP_WE_VDD1P8V               = '0;
    assign D2A_OTP_VPP_EN_VDD1P8V           = '0;
    assign D2A_OTP_VRR_CTRL_VDD1P8V         = '0;
    assign D2A_SCAN_DO0_VDD1P8V             = '0;
    assign D2A_SCAN_MODE_OUT_VDD1P8V        = '0;
    assign D2A_SCAN_FAST_OUT_VDD1P8V        = '0;
    assign D2A_EN_IDDQ_VDD1P8V              = '0;
    assign D2A_PLL_BYPASS_VDD1P8V           = '0;

endmodule // dig_top
