/*=====================================================================
Project    : JWQ79803
File       : level2pulse.sv
Author     : Darphee
Date       : 2024-12-18
Function   : Synchronized level-to-pulse conversion
Description: Synchronizes an input level and emits a pulse on the selected
             transition polarity after the configured pipeline depth.
=======================================================================*/
`timescale 1ns/10ps

module level2pulse #(
    parameter POLY      = 0,
    parameter REG_NUM   = 3,
    parameter POSE_EDGE = 1
) (
    //clk a domain
    input  logic                                 i_clk    ,
    input  logic                                 i_rst_n  ,
    input  logic                                 i_a      ,
    output logic                                 o_b      ,
    output logic                                 sync_done
);

    //-----------------------------------------------------
    //-----------------------clk b domain -----------------
    //-----------------------------------------------------
    localparam UDLY = 1;

    logic [REG_NUM -1 : 0] i_a_dff;
    assign sync_done = i_a_dff[1];

    generate
        if (POSE_EDGE == 1) begin
            assign o_b = !i_a_dff[REG_NUM-1] && i_a_dff[REG_NUM-2];
        end else begin
            assign o_b = i_a_dff[REG_NUM-1] && !i_a_dff[REG_NUM-2];
        end
    endgenerate

    generate
        if (POLY == 1) begin
            always_ff @(posedge i_clk, negedge i_rst_n) begin : SYNC_REQ_A
                if (!i_rst_n) i_a_dff <= #UDLY{REG_NUM{1'b1}};
                else i_a_dff <= #UDLY{i_a_dff[REG_NUM-2:0], i_a};
            end
        end else begin
            always_ff @(posedge i_clk, negedge i_rst_n) begin : SYNC_REQ_A
                if (!i_rst_n) i_a_dff <= #UDLY{REG_NUM{1'b0}};
                else i_a_dff <= #UDLY{i_a_dff[REG_NUM-2:0], i_a};
            end
        end
    endgenerate

endmodule
