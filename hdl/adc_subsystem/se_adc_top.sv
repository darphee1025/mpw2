/*=====================================================================
Project    : JWQ79803
File       : se_adc_top.sv
Author     : dfxiao
Date       : 2026-07-16 15:56:19
Function   : Single-ended ADC digital control
Description: Controls SADC conversion sequencing and exposes sampled supply,
             temperature, and diagnostic results to the digital subsystem.
=======================================================================*/
`timescale 1ns/10ps

module se_adc_top #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk                ,
    input  logic                                 clkn               ,
    input  logic                                 rst_n              ,
    input  logic                                 inh_n              ,
    input  logic                                 init_done          ,//signal-end adc initial done ,form dig_top
    input  logic [7:0]                           adc_out            ,//signal-end adc output data ,from dig_top
    input  logic                                 conv_end           ,//signal-end adc conver end
    input  logic                                 flip_msb           ,//
    input  logic                                 stop_conv          ,//

    input  logic [3:0]                           conv_step          ,
    //input  logic                                 long_step          ,
    //input  logic                                 short_step         ,
    input  logic [4:0]                           chn_sel_reg        ,
    input  logic                                 vcc_select         ,
    input  logic [1:0]                           clk_div_sel        ,
    input  logic                                 en_adc_reg         ,
    input  logic                                 en_sample_clk_reg  ,
    input  logic                                 reset_z_reg        ,
    input  logic                                 trigger_mode       ,
    input  logic                                 sadc_trig          ,//pulse need sync to sadc_clk
    input  logic                                 idle_m             ,
    input  logic [1:0]                           sample_time        ,

    input  logic                                 i_ot_w             ,
    input  logic                                 i_ot_sd            ,

    input  logic                                 dis_ov_ld_vdhp     ,
    input  logic                                 dis_sd_vdh         ,

    input  logic [3:0]                           tl_ov_vs           ,
    input  logic [3:0]                           tl_uv_vs           ,
    input  logic [3:0]                           tl_ov_vdh          ,
    input  logic [3:0]                           tl_uv_vdh          ,
    input  logic [3:0]                           tl_uv_cb           ,
    input  logic [1:0]                           tl_ov_vcc          ,
    input  logic [1:0]                           tl_uv_vcc          ,

    input  logic [1:0]                           f_uv_vs            ,
    input  logic [1:0]                           f_uv_vdp           ,
    input  logic [1:0]                           f_uv_cb            ,
    input  logic [1:0]                           f_uv_vcc           ,

    input  logic [1:0]                           f_ov_vs            ,
    input  logic [1:0]                           f_ov_vdh           ,
    input  logic [1:0]                           f_ov_vcc           ,
    input  logic [1:0]                           f_ot_w             ,

    input  logic                                 f_ot_sd            ,

    output logic                                 en_adc             ,//to dig_top
    output logic                                 en_sample_clk      ,//to dig_top
    output logic [4:0]                           chn_sel            ,//to dig_top
    output logic                                 reset_z            ,//to dig_top
    output logic                                 en_conv            ,//to dig_top

    output logic [7:0]                           vs_adc_out         ,//to register
    output logic [7:0]                           vdhp_adc_out       ,//to register
    output logic [7:0]                           cb_adc_out         ,//to register
    output logic [7:0]                           vcc_adc_out        ,//to register
    output logic [7:0]                           hs1_temp_adc_out   ,//to register
    output logic [7:0]                           hs2_temp_adc_out   ,//to register
    output logic [7:0]                           hs3_temp_adc_out   ,//to register
    output logic [7:0]                           ls1_temp_adc_out   ,//to register
    output logic [7:0]                           ls2_temp_adc_out   ,//to register
    output logic [7:0]                           ls3_temp_adc_out   ,//to register
    output logic [7:0]                           v5v_dvdd_adc_out   ,//to register
    output logic [7:0]                           v5v_avdd_adc_out   ,//to register
    output logic [7:0]                           v5v_pvdd_adc_out   ,//to register
    output logic [7:0]                           v5v_csavdd1_adc_out,//to register
    output logic [7:0]                           v5v_csavdd2_adc_out,//to register
    output logic [7:0]                           v5v_csavdd3_adc_out,//to register

    output logic                                 err_uv_cb          ,//fault source
    output logic                                 err_uv_vs          ,//fault source
    output logic                                 err_uv_vcc         ,//fault source
    output logic                                 err_uv_vdh         ,//fault source

    output logic                                 err_ov_vs          ,//fault source
    output logic                                 err_ov_vdh         ,//fault source
    output logic                                 err_ov_vcc         ,//fault source
    output logic                                 err_ot             ,//fault source

    output logic                                 err_op3_ov         ,//fault source
    output logic                                 err_op3_uv         ,//fault source
    output logic                                 err_op2_ov         ,//fault source
    output logic                                 err_op2_uv         ,//fault source
    output logic                                 err_op1_ov         ,//fault source
    output logic                                 err_op1_uv         ,//fault source

    output logic                                 sd_ot              ,//fault source
    output logic                                 sd_ov_vs           ,//fault source
    output logic                                 sd_ov_vdh          ,//fault source
    output logic                                 sd_uv_cb           ,//fault source

    output logic                                 err_ov_ld_vdh       //fault source

);

    assign en_adc        = '0;  //to dig_top
    assign en_sample_clk = '0;  //to dig_top
    assign chn_sel       = '0;  //to dig_top
    assign reset_z       = '0;  //to dig_top
    assign en_conv       = '0;  //to dig_top

    assign vs_adc_out          = '0;  //to register
    assign vdhp_adc_out        = '0;  //to register
    assign cb_adc_out          = '0;  //to register
    assign vcc_adc_out         = '0;  //to register
    assign hs1_temp_adc_out    = '0;  //to register
    assign hs2_temp_adc_out    = '0;  //to register
    assign hs3_temp_adc_out    = '0;  //to register
    assign ls1_temp_adc_out    = '0;  //to register
    assign ls2_temp_adc_out    = '0;  //to register
    assign ls3_temp_adc_out    = '0;  //to register
    assign v5v_dvdd_adc_out    = '0;  //to register
    assign v5v_avdd_adc_out    = '0;  //to register
    assign v5v_pvdd_adc_out    = '0;  //to register
    assign v5v_csavdd1_adc_out = '0;  //to register
    assign v5v_csavdd2_adc_out = '0;  //to register
    assign v5v_csavdd3_adc_out = '0;  //to register

    assign err_uv_cb  = '0;  //fault source
    assign err_uv_vs  = '0;  //fault source
    assign err_uv_vcc = '0;  //fault source
    assign err_uv_vdh = '0;  //fault source

    assign err_ov_vs  = '0;  //fault source
    assign err_ov_vdh = '0;  //fault source
    assign err_ov_vcc = '0;  //fault source
    assign err_ot     = '0;  //fault source

    assign err_op3_ov = '0;  //fault source
    assign err_op3_uv = '0;  //fault source
    assign err_op2_ov = '0;  //fault source
    assign err_op2_uv = '0;  //fault source
    assign err_op1_ov = '0;  //fault source
    assign err_op1_uv = '0;  //fault source

    assign sd_ot     = '0;  //fault source
    assign sd_ov_vs  = '0;  //fault source
    assign sd_ov_vdh = '0;  //fault source
    assign sd_uv_cb  = '0;  //fault source

    assign err_ov_ld_vdh = '0;  //fault source

endmodule
