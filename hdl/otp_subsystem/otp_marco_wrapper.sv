/*=====================================================================
Project    : ILB_OTP
File       : otp_marco_wrapper.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : OTP macro connection and manual/scan selection
Description: Selects macro pins between automatic and external manual
             control. Scan clamps digital controls and macro Q to zero.
=======================================================================*/
`timescale 1ns/10ps

module otp_marco_wrapper #(
    parameter integer UDLY = 1
)(
    input  logic                                 scan_mode_i           ,// from otp_top: scan clamp
    input  logic                                 manual_mode_i         ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual selection
    input  logic                                 auto_ck_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic macro pulse
    input  logic                                 auto_sel_i            ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic select
    input  logic                                 auto_we_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic write enable
    input  logic [7:0]                           auto_addr_i           ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic address
    input  logic [7:0]                           auto_data_i           ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic write data
    input  logic [7:0]                           auto_mr_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic mode
    input  logic                                 man_ck_i              ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: external manual macro clock
    input  logic                                 man_sel_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: external manual select
    input  logic                                 man_we_i              ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: external manual write enable
    input  logic [7:0]                           reg_addr_i            ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual address
    input  logic [7:0]                           reg_data_i            ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual data
    input  logic [7:0]                           reg_mr_i              ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual mode register
    input  logic                                 otp_ehv_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic EHV input
    input  logic                                 reg_ehv_i             ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual EHV
    input  logic                                 auto_vpp_en_i         ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic VPP request
    input  logic                                 reg_vpp_en_i          ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual VPP request
    input  logic [1:0]                           auto_vrr_ctrl_i       ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: automatic VRR selection
    input  logic [1:0]                           reg_vrr_ctrl_i        ,// from otp_marco_ctrl, reg_bus_reg_ctrl or top pins: manual VRR selection
    output logic                                 otp_vpp_en_o          ,// to otp_top or OTP macro: VPP control output
    output logic [1:0]                           otp_vrr_ctrl_o        ,// to otp_top or OTP macro: VRR control output
    output logic [7:0]                           macro_q_o             ,// to otp_top: macro Q, clamped low in scan
    inout  wire                                  OTP_VREF              ,// to otp_top or OTP macro: macro reference
    inout  wire                                  OTP_VDD               ,// to otp_top or OTP macro: macro power
    inout  wire                                  OTP_VSS               ,// to otp_top or OTP macro: macro ground
    inout  wire                                  OTP_VPP               ,// to otp_top or OTP macro: macro program voltage
    inout  wire                                  OTP_VRR                // to otp_top or OTP macro: macro read voltage
);
    wire        macro_ck   ;
    wire        macro_sel  ;
    wire        macro_we   ;
    wire        macro_oe   ;
    wire  [7:0] macro_addr ;
    wire  [7:0] macro_data ;
    wire  [7:0] macro_mr   ;
    wire  [7:0] macro_q    ;

    // These are macro clock-path selectors, not logic using clock as data.
    // Integration must use an appropriate glitch-free clock mux and level shift.
    assign macro_ck       = scan_mode_i ? 1'b0  : (manual_mode_i ? man_ck_i       : auto_ck_i);
    assign macro_sel      = scan_mode_i ? 1'b0  : (manual_mode_i ? man_sel_i      : auto_sel_i);
    assign macro_we       = scan_mode_i ? 1'b0  : (manual_mode_i ? man_we_i       : auto_we_i);
    assign macro_oe       = 1'b1;
    assign macro_addr     = scan_mode_i ? 8'h00 : (manual_mode_i ? reg_addr_i     : auto_addr_i);
    assign macro_data     = scan_mode_i ? 8'h00 : (manual_mode_i ? reg_data_i     : auto_data_i);
    assign macro_mr       = scan_mode_i ? 8'h00 : (manual_mode_i ? reg_mr_i       : auto_mr_i);
    assign otp_vpp_en_o   = scan_mode_i ? 1'b0  : (manual_mode_i ? reg_vpp_en_i   : auto_vpp_en_i);
    assign otp_vrr_ctrl_o = scan_mode_i ? 2'b00 : (manual_mode_i ? reg_vrr_ctrl_i : auto_vrr_ctrl_i);
    // Isolate potentially unknown macro data from downstream scan logic.
    assign macro_q_o      = scan_mode_i ? 8'h00 : macro_q;

`ifdef OTP_SIM_MODEL
`ifdef OTP_INIT_FILE
    otp_model256x8 #(
        .romContentFile ( `OTP_INIT_FILE )
    ) u_otp_model256x8 (
`else
    otp_model256x8 u_otp_model256x8 (
`endif
`else
    slp_b_tsmc180bcd50_256x8_cm16s_eb u_otp_model256x8 (
`endif
        .A    ( macro_addr ),
        .CK   ( macro_ck   ),
        .D    ( macro_data ),
        .MR   ( macro_mr   ),
        .OE   ( macro_oe   ),
        .Q    ( macro_q    ),
        .SEL  ( macro_sel  ),
        .WE   ( macro_we   ),
        .VREF ( OTP_VREF   ),
        .EHV  ( otp_ehv_i  ),//must direct connect, voltage 5.0v
        .VPP  ( OTP_VPP    ),
        .VRR  ( OTP_VRR    )
`ifndef OTP_SIM_MODEL
       ,.VDD  ( OTP_VDD    )
       ,.VSS  ( OTP_VSS    )
`endif
    );
    // The delivered simulation view hides VDD/VSS; physical view pins require confirmation.
endmodule
