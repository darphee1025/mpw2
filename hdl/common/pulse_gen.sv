/*=====================================================================
Project    : JWQ79803
File       : pulse_gen.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Configurable periodic pulse generator
Description: Generates one pulse every PERIOD enabled clock cycles.
=======================================================================*/
`timescale 1ns/10ps

module pulse_gen #(
    parameter int unsigned PERIOD = 2
) (
    input  logic                                 clk_i  ,
    input  logic                                 rst_ni ,
    input  logic                                 en_i   ,
    output logic                                 pulse_o
);
    localparam int unsigned PERIOD_SAFE = (PERIOD < 1) ? 1 : PERIOD                   ;
    localparam int unsigned CNT_WIDTH   = (PERIOD_SAFE <= 1) ? 1 : $clog2(PERIOD_SAFE);
    logic [CNT_WIDTH-1:0] cnt_q   ;
    logic [CNT_WIDTH-1:0] cnt_n   ;
    logic                 last_cnt;
    assign last_cnt = cnt_q == CNT_WIDTH'(PERIOD_SAFE - 1) ;
    assign pulse_o  = en_i & last_cnt                      ;
    assign cnt_n    = last_cnt ? '0 : cnt_q + CNT_WIDTH'(1);
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) cnt_q <= '0;
        else if (!en_i) cnt_q <= '0;
        else cnt_q <= cnt_n;
    end
endmodule
