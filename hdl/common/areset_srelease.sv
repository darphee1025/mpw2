/*=====================================================================
Project    : JWQ79803
File       : areset_srelease.sv
Author     : Darphee
Date       : 2024-12-25
Function   : Asynchronous-assert synchronous-release reset synchronizer
Description: Asynchronously asserts reset and synchronously releases it after
             at least two destination-clock stages.
=======================================================================*/
`timescale 1ns/10ps

module areset_srelease #(
    parameter int unsigned SYNC_STAGES = 2
) (
    input  logic                                 clk_i       ,
    input  logic                                 rst_async_ni,
    output logic                                 rst_sync_no
);
    localparam int unsigned STAGE_COUNT = (SYNC_STAGES < 2) ? 2 : SYNC_STAGES;
    logic [STAGE_COUNT-1:0] rst_sync_q;
    always_ff @(posedge clk_i or negedge rst_async_ni) begin
        if (!rst_async_ni) rst_sync_q <= '0;
        else rst_sync_q <= {rst_sync_q[STAGE_COUNT-2:0], 1'b1};
    end
    assign rst_sync_no = rst_sync_q[STAGE_COUNT-1];
endmodule
