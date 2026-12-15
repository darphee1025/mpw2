/*=====================================================================
Project    : JWQ79803
File       : deglitch_cnt.sv
Author     : dfxiao
Date       : 2025-11-11 11:06:51
Function   : Counter-based input deglitch filter
Description: Accepts an input transition after the configured stable interval;
             TIME must be at least five clock cycles.
=======================================================================*/
`timescale 1ns/10ps

module deglitch_cnt #(
    parameter UDLY = 1 ,
    parameter POLY = 1 ,  //default active high
    parameter TIME = 14   //1us
) (
    input  logic                                 clk      ,
    input  logic                                 rst_n    ,
    input  logic                                 scan_mode,
    input  logic                                 sel      ,
    input  logic                                 data_in  ,
    output logic                                 data_out
);
    // ====================================================================
    // LOCALPARMA DESCRIPTION
    // ====================================================================
    localparam CNT_WIDTH = $clog2(TIME);
    // ====================================================================
    // LOGIC DESCRIPTION
    // ====================================================================
    logic [          1:0] data_in_dff                 ;
    logic [CNT_WIDTH-1:0] dglt_cnt                    ;
    logic                 dglt_cnt_flag, dglt_cnt_meet;
    logic                 data_in_dc, data_in_edge    ;
    // ====================================================================
    // FUNCTION LOGIC
    // ====================================================================
    always_comb begin : SCAN_MODE_HANDLE
        data_in_dc = scan_mode ? dglt_cnt[0] : data_in;
    end

    always_comb begin : DATA_IN_EDGE
        data_in_edge = data_in_dff[1] ^ data_in_dff[0];
    end

    always_ff @(posedge clk, negedge rst_n) begin : DATA_IN_DFF
        if (!rst_n) data_in_dff <= #UDLY '0;
        else if (sel) data_in_dff <= #UDLY{data_in_dff[0], data_in_dc};
    end

    always_comb begin : DGLT_CNT_MEET
        dglt_cnt_meet = dglt_cnt == (TIME - 2);  //cause flag need one cycle
    end

    always_ff @(posedge clk, negedge rst_n) begin : DGLT_CNT_FLAG
        if (!rst_n) dglt_cnt_flag <= #UDLY '0;
        else if (dglt_cnt_meet) dglt_cnt_flag <= #UDLY '0;
        else if (data_in_edge) dglt_cnt_flag <= #UDLY '1;
    end

    always_ff @(posedge clk, negedge rst_n) begin : DGLT_CNT
        if (!rst_n) dglt_cnt <= #UDLY '0;
        else if (data_in_edge) dglt_cnt <= #UDLY '0;
        else if (dglt_cnt_flag) dglt_cnt <= #UDLY dglt_cnt + 1'b1;
        else dglt_cnt <= #UDLY '0;
    end

    generate
        if (POLY == 1) begin  //avitve high , default 0
            always_ff @(posedge clk, negedge rst_n) begin
                if (!rst_n) data_out <= #UDLY '0;
                else if (dglt_cnt_meet) data_out <= #UDLY data_in_dff[0];
            end
        end else begin  //avitve low , default 1
            always_ff @(posedge clk, negedge rst_n) begin
                if (!rst_n) data_out <= #UDLY '1;
                else if (dglt_cnt_meet) data_out <= #UDLY data_in_dff[0];
            end
        end
    endgenerate

endmodule
