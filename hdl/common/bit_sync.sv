/*=====================================================================
Project    : JWQ79803
File       : bit_sync.sv
Author     : dfxiao
Date       : 2026-07-12
Function   : Single-bit clock-domain synchronizer
Description: Synchronizes one asynchronous level through at least two stages.
=======================================================================*/
`timescale 1ns/10ps

module bit_sync #(
    parameter int unsigned SYNC_STAGES = 2
) (
    input  logic                                 clk_i  ,
    input  logic                                 rst_ni ,
    input  logic                                 async_i,
    output logic                                 sync_o
);
    localparam int unsigned STAGE_COUNT = (SYNC_STAGES < 2) ? 2 : SYNC_STAGES;
    (* async_reg = "true" *) logic [STAGE_COUNT-1:0] sync_q;
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) sync_q <= '0;
        else sync_q <= {sync_q[STAGE_COUNT-2:0], async_i};
    end
    assign sync_o = sync_q[STAGE_COUNT-1];
endmodule
