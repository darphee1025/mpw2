/*=====================================================================
Project    : JWQ79803_MPW
File       : scan_ctrl.sv
Author     : dfxiao
Date       : 2026-11-29
Function   : Functional boundary wiring
Description: Functional interface preview. Scan policy and core implementation are pending.
=======================================================================*/
`timescale 1ns/10ps

module scan_ctrl #(
    parameter integer UDLY = 1
)(
    input  logic                                 pad_i_mosi              ,// from dig_top: SPI serial data from the host
    output logic                                 core_i_mosi             ,// to dig_core: SPI serial data from the host
    output logic                                 pad_o_miso              ,// to dig_top: SPI serial data to the host
    input  logic                                 core_o_miso             ,// from dig_core: SPI serial data to the host
    input  logic                                 pad_i_ih1_n             ,// from dig_top: phase 1 high-side request, active low
    output logic                                 core_i_ih1_n            ,// to dig_core: phase 1 high-side request, active low
    input  logic                                 pad_i_ih2_n             ,// from dig_top: phase 2 high-side request, active low
    output logic                                 core_i_ih2_n            ,// to dig_core: phase 2 high-side request, active low
    input  logic                                 pad_i_ih3_n             ,// from dig_top: phase 3 high-side request, active low
    output logic                                 core_i_ih3_n            ,// to dig_core: phase 3 high-side request, active low
    input  logic                                 pad_i_il1               ,// from dig_top: phase 1 low-side request, active high
    output logic                                 core_i_il1              ,// to dig_core: phase 1 low-side request, active high
    input  logic                                 pad_i_il2               ,// from dig_top: phase 2 low-side request, active high
    output logic                                 core_i_il2              ,// to dig_core: phase 2 low-side request, active high
    input  logic                                 pad_i_il3               ,// from dig_top: phase 3 low-side request, active high
    output logic                                 core_i_il3              ,// to dig_core: phase 3 low-side request, active high
    output logic                                 pad_o_gh1               ,// to dig_top: phase 1 high-side gate command
    input  logic                                 core_o_gh1              ,// from dig_core: phase 1 high-side gate command
    output logic                                 pad_o_gh2               ,// to dig_top: phase 2 high-side gate command
    input  logic                                 core_o_gh2              ,// from dig_core: phase 2 high-side gate command
    output logic                                 pad_o_gh3               ,// to dig_top: phase 3 high-side gate command
    input  logic                                 core_o_gh3              ,// from dig_core: phase 3 high-side gate command
    output logic                                 pad_o_gl1               ,// to dig_top: phase 1 low-side gate command
    input  logic                                 core_o_gl1              ,// from dig_core: phase 1 low-side gate command
    output logic                                 pad_o_gl2               ,// to dig_top: phase 2 low-side gate command
    input  logic                                 core_o_gl2              ,// from dig_core: phase 2 low-side gate command
    output logic                                 pad_o_gl3               ,// to dig_top: phase 3 low-side gate command
    input  logic                                 core_o_gl3              ,// from dig_core: phase 3 low-side gate command
    input  logic [2:0]                           pad_i_dadc_init_done    ,// from dig_top: ADC initialization complete, one bit per channel
    output logic [2:0]                           core_i_dadc_init_done   ,// to dig_core: ADC initialization complete, one bit per channel
    input  logic [2:0]                           pad_i_dadc_conv_end     ,// from dig_top: ADC conversion complete and data valid, one bit per channel
    output logic [2:0]                           core_i_dadc_conv_end    ,// to dig_core: ADC conversion complete and data valid, one bit per channel
    input  logic [7:0]                           pad_i_dadc_data_out1    ,// from dig_top: channel 1 ADC result, MSB is sign
    output logic [7:0]                           core_i_dadc_data_out1   ,// to dig_core: channel 1 ADC result, MSB is sign
    input  logic [7:0]                           pad_i_dadc_data_out2    ,// from dig_top: channel 2 ADC result, MSB is sign
    output logic [7:0]                           core_i_dadc_data_out2   ,// to dig_core: channel 2 ADC result, MSB is sign
    input  logic [7:0]                           pad_i_dadc_data_out3    ,// from dig_top: channel 3 ADC result, MSB is sign
    output logic [7:0]                           core_i_dadc_data_out3   ,// to dig_core: channel 3 ADC result, MSB is sign
    output logic [2:0]                           pad_o_dadc_en           ,// to dig_top: ADC enable, one bit per channel
    input  logic [2:0]                           core_o_dadc_en          ,// from dig_core: ADC enable, one bit per channel
    output logic                                 pad_o_dadc_clk          ,// to dig_top: analog differential ADC clock, typical 28 MHz
    input  logic                                 core_o_dadc_clk         ,// from dig_core: analog differential ADC clock, typical 28 MHz
    output logic [2:0]                           pad_o_dadc_en_conv      ,// to dig_top: ADC conversion enable, one bit per channel
    input  logic [2:0]                           core_o_dadc_en_conv     ,// from dig_core: ADC conversion enable, one bit per channel
    output logic [2:0]                           pad_o_dadc_reset_n      ,// to dig_top: analog ADC reset, active low, one bit per channel
    input  logic [2:0]                           core_o_dadc_reset_n     ,// from dig_core: analog ADC reset, active low, one bit per channel
    output logic [3:0]                           pad_o_dadc_sar_steps    ,// to dig_top: SAR comparison count, shared by the three channels
    input  logic [3:0]                           core_o_dadc_sar_steps   ,// from dig_core: SAR comparison count, shared by the three channels
    output logic [2:0]                           pad_o_dadc_hsvds        ,// to dig_top: ADC sample selection per channel: 0 low-side, 1 high-side
    input  logic [2:0]                           core_o_dadc_hsvds       ,// from dig_core: ADC sample selection per channel: 0 low-side, 1 high-side
    output logic [2:0]                           pad_o_dadc_sense_en     ,// to dig_top: ADC input switch enable, active high per channel
    input  logic [2:0]                           core_o_dadc_sense_en    ,// from dig_core: ADC input switch enable, active high per channel
    output logic                                 pad_o_dadc_sel_vdhx     ,// to dig_top: shared sample node selection: 0 VDHP, 1 VDHX
    input  logic                                 core_o_dadc_sel_vdhx    ,// from dig_core: shared sample node selection: 0 VDHP, 1 VDHX
    output logic [2:0]                           pad_o_dadc_comp_mode    ,// to dig_top: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    input  logic [2:0]                           core_o_dadc_comp_mode   ,// from dig_core: shared mode broadcast to 3 channels: 0 ADC, 1 VDS comparison
    output logic [7:0]                           pad_o_dadc_comp_vth1    ,// to dig_top: channel 1 comparison threshold from registers
    input  logic [7:0]                           core_o_dadc_comp_vth1   ,// from dig_core: channel 1 comparison threshold from registers
    output logic [7:0]                           pad_o_dadc_comp_vth2    ,// to dig_top: channel 2 comparison threshold from registers
    input  logic [7:0]                           core_o_dadc_comp_vth2   ,// from dig_core: channel 2 comparison threshold from registers
    output logic [7:0]                           pad_o_dadc_comp_vth3    ,// to dig_top: channel 3 comparison threshold from registers
    input  logic [7:0]                           core_o_dadc_comp_vth3   ,// from dig_core: channel 3 comparison threshold from registers
    output logic                                 pad_o_bypass_adc_ana    ,// to dig_top: analog differential ADC bypass control
    input  logic                                 core_o_bypass_adc_ana   ,// from dig_core: analog differential ADC bypass control
    output logic [79:0]                          pad_o_reg               ,// to dig_top: 80-bit register interface bus to analog
    input  logic [79:0]                          core_o_reg              ,// from dig_core: 80-bit register interface bus to analog
    input  logic [39:0]                          pad_i_reg               ,// from dig_top: 40-bit register interface bus from analog
    output logic [39:0]                          core_i_reg              ,// to dig_core: 40-bit register interface bus from analog
    input  logic                                 pad_i_otp_vrruv         ,// from dig_top: OTP VRR undervoltage, active high per otp_top; analog polarity pending confirmation
    input  logic                                 pad_i_otp_ck            ,// from dig_top: manual OTP clock
    output logic                                 core_i_otp_ck           ,// to dig_core: manual OTP clock
    input  logic                                 pad_i_otp_sel           ,// from dig_top: manual OTP select
    output logic                                 core_i_otp_sel          ,// to dig_core: manual OTP select
    input  logic                                 pad_i_otp_we            ,// from dig_top: manual OTP write enable
    output logic                                 core_i_otp_we           ,// to dig_core: manual OTP write enable
    output logic                                 pad_o_otp_ck            ,// to dig_top: automatic OTP clock
    input  logic                                 core_o_otp_ck           ,// from dig_core: automatic OTP clock
    output logic                                 pad_o_otp_sel           ,// to dig_top: automatic OTP select
    input  logic                                 core_o_otp_sel          ,// from dig_core: automatic OTP select
    output logic                                 pad_o_otp_we            ,// to dig_top: automatic OTP write enable
    input  logic                                 core_o_otp_we           ,// from dig_core: automatic OTP write enable
    output logic                                 core_i_otp_vrruv        ,// to dig_core: OTP VRR undervoltage, active high per otp_top; analog polarity pending confirmation
    output logic                                 pad_o_otp_vpp_en        ,// to dig_top: OTP VPP enable; polarity and connection pending confirmation
    input  logic                                 core_o_otp_vpp_en       ,// from dig_core: OTP VPP enable; polarity and connection pending confirmation
    output logic [1:0]                           pad_o_otp_vrr_ctrl      ,// to dig_top: OTP VRR control; two bits, bit order pending confirmation
    input  logic [1:0]                           core_o_otp_vrr_ctrl     ,// from dig_core: OTP VRR control; two bits, bit order pending confirmation
    input  logic                                 pad_i_scan_mode         ,// from dig_top: active-high latched scan mode returned by analog
    output logic                                 core_i_scan_mode        ,// to dig_core: active-high latched scan mode returned by analog
    input  logic                                 pad_i_scan_en           ,// from dig_top: scan enable: 1 shift, 0 capture
    output logic                                 core_i_scan_en          ,// to dig_core: scan enable: 1 shift, 0 capture
    input  logic                                 pad_i_scan_fast         ,// from dig_top: active-high latched compressed scan selection from analog
    output logic                                 core_i_scan_fast        ,// to dig_core: active-high latched compressed scan selection from analog
    input  logic                                 pad_i_scan_di0          ,// from dig_top: scan chain 0 serial data input
    output logic                                 core_i_scan_di0         ,// to dig_core: scan chain 0 serial data input
    output logic                                 pad_o_scan_do0          ,// to dig_top: scan chain 0 serial data output
    input  logic                                 core_o_scan_do0         ,// from dig_core: scan chain 0 serial data output
    input  logic                                 pad_i_factory_test_mode ,// from dig_top: active-high factory test authorization from analog
    output logic                                 core_i_factory_test_mode,// to dig_core: active-high factory test authorization from analog
    output logic                                 pad_o_scan_mode_out     ,// to dig_top: scan mode request to analog, user register local 0x22
    input  logic                                 core_o_scan_mode_out    ,// from dig_core: scan mode request to analog, user register local 0x22
    output logic                                 pad_o_scan_fast_out     ,// to dig_top: compressed scan request to analog, user register local 0x20
    input  logic                                 core_o_scan_fast_out    ,// from dig_core: compressed scan request to analog, user register local 0x20
    output logic                                 pad_o_en_iddq           ,// to dig_top: active-high IDDQ measurement preparation request to analog
    input  logic                                 core_o_en_iddq          ,// from dig_core: active-high IDDQ measurement preparation request to analog
    input  logic                                 pad_i_pll_bypass        ,// from dig_top: PLL bypass indication from analog for OCC test clock control
    output logic                                 core_i_pll_bypass       ,// to dig_core: PLL bypass indication from analog for OCC test clock control
    output logic                                 pad_o_pll_bypass        ,// to dig_top: PLL bypass control to analog for OCC test
    input  logic                                 core_o_pll_bypass        // from dig_core: PLL bypass control to analog for OCC test
);

    // Boundary signals pass through in this functional preview.
    assign core_i_mosi              = pad_i_mosi             ;
    assign pad_o_miso               = core_o_miso            ;
    assign core_i_ih1_n             = pad_i_ih1_n            ;
    assign core_i_ih2_n             = pad_i_ih2_n            ;
    assign core_i_ih3_n             = pad_i_ih3_n            ;
    assign core_i_il1               = pad_i_il1              ;
    assign core_i_il2               = pad_i_il2              ;
    assign core_i_il3               = pad_i_il3              ;
    assign pad_o_gh1                = core_o_gh1             ;
    assign pad_o_gh2                = core_o_gh2             ;
    assign pad_o_gh3                = core_o_gh3             ;
    assign pad_o_gl1                = core_o_gl1             ;
    assign pad_o_gl2                = core_o_gl2             ;
    assign pad_o_gl3                = core_o_gl3             ;
    assign core_i_dadc_init_done    = pad_i_dadc_init_done   ;
    assign core_i_dadc_conv_end     = pad_i_dadc_conv_end    ;
    assign core_i_dadc_data_out1    = pad_i_dadc_data_out1   ;
    assign core_i_dadc_data_out2    = pad_i_dadc_data_out2   ;
    assign core_i_dadc_data_out3    = pad_i_dadc_data_out3   ;
    assign pad_o_dadc_en            = core_o_dadc_en         ;
    assign pad_o_dadc_clk           = core_o_dadc_clk        ;
    assign pad_o_dadc_en_conv       = core_o_dadc_en_conv    ;
    assign pad_o_dadc_reset_n       = core_o_dadc_reset_n    ;
    assign pad_o_dadc_sar_steps     = core_o_dadc_sar_steps  ;
    assign pad_o_dadc_hsvds         = core_o_dadc_hsvds      ;
    assign pad_o_dadc_sense_en      = core_o_dadc_sense_en   ;
    assign pad_o_dadc_sel_vdhx      = core_o_dadc_sel_vdhx   ;
    assign pad_o_dadc_comp_mode     = core_o_dadc_comp_mode  ;
    assign pad_o_dadc_comp_vth1     = core_o_dadc_comp_vth1  ;
    assign pad_o_dadc_comp_vth2     = core_o_dadc_comp_vth2  ;
    assign pad_o_dadc_comp_vth3     = core_o_dadc_comp_vth3  ;
    assign pad_o_bypass_adc_ana     = core_o_bypass_adc_ana  ;
    assign pad_o_reg                = core_o_reg             ;
    assign core_i_reg               = pad_i_reg              ;
    assign core_i_otp_vrruv           = pad_i_otp_vrruv           ;
    assign core_i_otp_ck              = pad_i_otp_ck              ;
    assign core_i_otp_sel             = pad_i_otp_sel             ;
    assign core_i_otp_we              = pad_i_otp_we              ;
    assign pad_o_otp_ck               = core_o_otp_ck             ;
    assign pad_o_otp_sel              = core_o_otp_sel            ;
    assign pad_o_otp_we               = core_o_otp_we             ;
    assign pad_o_otp_vpp_en           = core_o_otp_vpp_en         ;
    assign pad_o_otp_vrr_ctrl         = core_o_otp_vrr_ctrl       ;
    assign core_i_scan_mode         = pad_i_scan_mode        ;
    assign core_i_scan_en           = pad_i_scan_en          ;
    assign core_i_scan_fast         = pad_i_scan_fast        ;
    assign core_i_scan_di0          = pad_i_scan_di0         ;
    assign pad_o_scan_do0           = core_o_scan_do0        ;
    assign core_i_factory_test_mode = pad_i_factory_test_mode;
    assign pad_o_scan_mode_out      = core_o_scan_mode_out   ;
    assign pad_o_scan_fast_out      = core_o_scan_fast_out   ;
    assign pad_o_en_iddq            = core_o_en_iddq         ;
    assign core_i_pll_bypass        = pad_i_pll_bypass       ;
    assign pad_o_pll_bypass         = core_o_pll_bypass      ;

endmodule // scan_ctrl
