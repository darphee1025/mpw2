`timescale 1ns/10ps
/*
* as lbist enable 
*               lbist_status0      lbist_status1
* idle                0                  0
* pass                0                  1
* running             1                  0
* failed              1                  1
*/
module lbist_model(
    input  wire         clk          ,
    input  wire         rstn         ,
    input  wire         lbist_enable ,
    input  wire         lbist_start  ,
    input  wire [29:0]  user_misr_signature,
    input  wire [30:0]  user_prpg_seed,
    input  wire [15:0]  user_pattern_count_data,
    output reg          lbist_status0,
    output reg          lbist_status1
);

wire                    lbist_res   ;
wire                    lbist_state ;
reg           [19:0]    lbist_cnt   ;
reg                     lbist_start_d  ;
reg                     lbist_start_d1 ;

assign lbist_res = 1'h0;

localparam UDLY   = 1;

localparam LBIST_TIME = 20'd70000;

// Configuration ports model the insertion boundary only. This fixed-delay
// model does not compute MISR, generate PRPG patterns, or use pattern count.

always @(*) begin
    if(~lbist_enable)
        lbist_status0 = 1'h0;
    else if(~lbist_start_d1)
        lbist_status0 = 1'h0;
    else if(lbist_cnt < LBIST_TIME)
        lbist_status0 = 1'h1;
    else
        lbist_status0 = lbist_res;
end

assign lbist_state = (lbist_enable & lbist_start);

always @(posedge clk or negedge rstn)
begin
    if(~rstn)begin
        lbist_start_d  <= #UDLY 1'h0;
        lbist_start_d1 <= #UDLY 1'h0;
    end
    else begin
        lbist_start_d  <= #UDLY lbist_start;
        lbist_start_d1 <= #UDLY lbist_start_d;
    end
end

always @(posedge clk or negedge rstn)
begin
    if(~rstn)begin
        lbist_cnt <= #UDLY 20'h0;
    end
    else if(~lbist_enable)begin
        lbist_cnt <= #UDLY 20'h0;
    end
    else if(lbist_state)begin
        lbist_cnt <= #UDLY lbist_cnt + 20'h1;
    end
end

always @(*) begin
    if(~lbist_enable)
        lbist_status1 = 1'h0;
    else if(lbist_cnt < LBIST_TIME)
        lbist_status1 = 1'h0;
    else if(lbist_start)
        lbist_status1 = 1'h1;
    else
        lbist_status1 = 1'h0;
end

endmodule
