/*=====================================================================
Project    : JWQ79803
File       : clk_div_even.sv
Author     : dfxiao
Date       : 2026-07-13 14:49:50
Function   : Selectable even clock divider
Description: Generates glitch-gated divide-by-1/2/4/8 clocks. The divider
             selection must only change while the output is disabled.
=======================================================================*/
`timescale 1ns/10ps

module clk_div_even #(
    parameter UDLY = 1
) (
    input  logic                                 clk_i    ,
    input  logic                                 rst_n_i  ,
    input  logic                                 en_i     ,
    input  logic [1:0]                           div_sel_i,
    output logic                                 clk_o
);
    // ====================================================================
    // LOCALPARMA DESCRIPTION
    // ====================================================================
    localparam logic [1:0] DIV1 = 2'b00;
    localparam logic [1:0] DIV2 = 2'b01;
    localparam logic [1:0] DIV4 = 2'b10;
    localparam logic [1:0] DIV8 = 2'b11;

    // ====================================================================
    // LOGIC DESCRIPTION
    // ====================================================================
    logic [2:0] state      ;  //3-bit counter state
    logic [2:0] cnt_step   ;  //current mode counter step
    logic       div1_sel   ;
    logic       divided_clk;
    // ====================================================================
    // FUNCTION LOGIC
    // ====================================================================
    always_comb begin
        case (div_sel_i)
            DIV2:    cnt_step = 3'h4;  //0->4->0->4
            DIV4:    cnt_step = 3'h2;  //0->2->4->->6->0->2
            DIV8:    cnt_step = 3'h1;  //0->1->2->3 ... ->7->0
            default: cnt_step = 3'h4;  //0->4->0->4
        endcase
    end

    assign div1_sel = (div_sel_i == DIV1);

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) state <= #UDLY '0;
        else if (!en_i) state <= #UDLY '0;
        else if (!div1_sel) state <= #UDLY state + cnt_step;
    end

    // div_sel_i is a static configuration while enabled. The final gate ensures
    // that en_i=0 leaves the externally visible clock low in every divide mode.
    clk_mux u_clk_mux (
        .clk0_i     ( state         [2] ),
        .clk1_i     ( clk_i             ),
        .clk1_sel_i ( div1_sel          ),
        .clk_o      ( divided_clk       )
    );

    clk_gate u_clk_gate (
        .clk_i     ( divided_clk ),
        .en_i      ( en_i        ),
        .test_en_i ( 1'b0        ),
        .clk_o     ( clk_o       )
    );
endmodule
