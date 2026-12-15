/*=====================================================================
Project    : JWQ79803
File       : level_deb.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Multi-sample level debounce
Description: Updates output only after the synchronized samples agree.
=======================================================================*/
`timescale 1ns/10ps

module level_deb #(
    parameter UDLY    = 1   ,
    parameter STAGES  = 2   ,
    parameter RST_VAL = 1'b0
) (
    input  logic                                 clk  ,
    input  logic                                 rst_n,
    input  logic                                 din  ,
    output logic                                 dout
);
    logic [STAGES:0] meta_reg                        ;
    wire             set_level = &meta_reg[STAGES:1] ;
    wire             clr_level = ~|meta_reg[STAGES:1];
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) meta_reg <= #UDLY{(STAGES + 1) {RST_VAL}};
        else meta_reg <= #UDLY{meta_reg[STAGES-1:0], din};
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) dout <= #UDLY 1'b0;
        else if (set_level) dout <= #UDLY 1'b1;
        else if (clr_level) dout <= #UDLY 1'b0;
    end
endmodule
