/*=====================================================================
Project    : ILB_OTP
File       : otp_marco_ctrl.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : OTP macro pins, phase timer and read capture
Description: Drives pins from the current FSM phase. The FSM owns all
             operation transitions; this module only counts and samples.
=======================================================================*/
`timescale 1ns/10ps

module otp_marco_ctrl #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic                                 phase_start_i         ,// from otp_marco_fsm: first cycle of a new phase
    input  logic [31:0]                          phase_cycles_i        ,// from otp_marco_fsm: duration in complete cycles
    input  logic                                 read_phase_i          ,// from otp_marco_fsm: read setup, high or low
    input  logic                                 write_phase_i         ,// from otp_marco_fsm: program setup, high or recovery
    input  logic                                 ck_high_i             ,// from otp_marco_fsm: registered FSM macro CK phase
    input  logic                                 sample_phase_i        ,// from otp_marco_fsm: capture at end of read-low phase
    input  logic [7:0]                           addr_i                ,// from otp_marco_fsm: held physical address
    input  logic [7:0]                           data_i                ,// from otp_marco_fsm: held one-hot program data
    input  logic [7:0]                           mr_i                  ,// from otp_marco_fsm: held test mode
    input  logic [1:0]                           vrr_i                 ,// from otp_marco_fsm: held voltage selection
    input  logic                                 vpp_i                 ,// from otp_marco_fsm: VPP request
    input  logic [7:0]                           macro_q_i             ,// from otp_marco_fsm: macro output
    output logic                                 phase_done_o          ,// to otp_marco_fsm and otp_marco_wrapper: current phase has elapsed
    output logic [7:0]                           read_data_o           ,// to otp_marco_fsm and otp_marco_wrapper: Q captured after CK falling
    output logic                                 auto_ck_o             ,// to otp_marco_fsm and otp_marco_wrapper: macro CK path
    output logic                                 auto_sel_o            ,// to otp_marco_fsm and otp_marco_wrapper: macro select
    output logic                                 auto_we_o             ,// to otp_marco_fsm and otp_marco_wrapper: macro write enable
    output logic [7:0]                           auto_addr_o           ,// to otp_marco_fsm and otp_marco_wrapper: macro address
    output logic [7:0]                           auto_data_o           ,// to otp_marco_fsm and otp_marco_wrapper: macro data
    output logic [7:0]                           auto_mr_o             ,// to otp_marco_fsm and otp_marco_wrapper: macro mode
    output logic [1:0]                           auto_vrr_o            ,// to otp_marco_fsm and otp_marco_wrapper: voltage selection
    output logic                                 auto_vpp_o             // to otp_marco_fsm and otp_marco_wrapper: VPP request
);
    logic [31:0] elapsed_q      ;
    wire         phase_terminal ;

    // Count complete system periods from each state entry, saturating at limit.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            elapsed_q <= #UDLY 32'd0;
        end else if (phase_start_i) begin
            elapsed_q <= #UDLY 32'd1;
        end else if (!phase_terminal) begin
            elapsed_q <= #UDLY elapsed_q + 1'b1;
        end
    end
    assign phase_terminal = (phase_cycles_i <= 1) || (elapsed_q >= (phase_cycles_i - 1'b1)) ;
    assign phase_done_o   = phase_start_i ? (phase_cycles_i <= 1) : phase_terminal          ;

    // Capture Q at the end of the low phase, after tRACC has elapsed.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            read_data_o <= #UDLY 8'h00;
        end else if (sample_phase_i && phase_done_o) begin
            read_data_o <= #UDLY macro_q_i;
        end
    end
    assign auto_ck_o   = ck_high_i                     ;
    assign auto_sel_o  = read_phase_i || write_phase_i ;
    assign auto_we_o   = write_phase_i                 ;
    assign auto_addr_o = addr_i                        ;
    assign auto_data_o = data_i                        ;
    assign auto_mr_o   = mr_i                          ;
    assign auto_vrr_o  = vrr_i                         ;
    assign auto_vpp_o  = vpp_i                         ;
endmodule
