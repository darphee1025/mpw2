`timescale 1ns/10ps
module lbist_ctrl(
    input  wire        clk                     ,
    input  wire        rst_n                   ,

    input  wire        otp_lbist_en            ,
    input  wire        en_lbist_sel            ,
    input  wire        fsm_lbist_en            ,
    input  wire        lbist_status0           , // lbist status0,from lbist_top module
    input  wire        lbist_status1           , // lbist status1,from lbist_top module

    input  wire        st_err_clr              ,

    output wire        st_parity_ok            ,
    output wire        st_onehot_ok            ,
    output reg         st_err                  ,

    output reg         lbist_clk_en            , // lbist clock enable,to cru module
    output reg         lbist_en                , // lbist enable,to lbist_top module
    output reg         lbist_start             , // lbist start,to lbist_top module

    output wire        lbist_state             , // when lbist_state is high,lbist is working

    output reg         lbist_o                 , // lbist result,low is pass
    output reg         lbist_done              , // lbist complete
    output reg  [1:0]  lbist_status            , // lbist status,to register
    output reg         lbist_rst_n             , // lbist trigger reset for lbist_top,to cru module
    output reg         recover                   // recover some signal after lbist_rst_n
);


//-----------------------------------------------
// parameter definition
//-----------------------------------------------

localparam    UDLY        = 1'b1              ;

localparam    IDLE        = 8'b00000001       ;
localparam    LCLKEN      = 8'b00000010       ;
localparam    LBISTEN     = 8'b00000100       ;
localparam    LBISTST     = 8'b00001000       ;
localparam    LBISTDE     = 8'b00010000       ;
localparam    LCLKDE      = 8'b00100000       ;
localparam    RESET       = 8'b01000000       ;
localparam    RECOVER     = 8'b10000000       ;


//-----------------------------------------------
// wire and reg signals definition
//-----------------------------------------------

reg     [7:0]  st_curr                        ;
reg     [7:0]  st_nxt                         ;
reg            parity_curr                    ;
reg            parity_nxt                     ;

reg            lbist_trig_d1                  ;
reg            lbist_trig_d2                  ;
reg     [3:0]  lbist_en_cnt                   ;
reg     [3:0]  reset_count                    ;
reg            recover_p                      ;
reg            recover_p_d                    ;
reg            lbist_done_i_d                 ;
reg            bist_cnt_work                  ;
reg     [9:0]  ms_cnt                         ;
reg     [5:0]  cnt                            ;
reg            lbist_done_d                   ;
reg     [4:0]  cnt28                          ;

wire    [8:0]  st_comb                        ;
wire           st_ok                          ;
wire           lbist_trig                     ;
wire           lbist_trig_rise                ;
wire           lbist_en_ready                 ;
wire           lbist_en_p                     ;
wire           lbist_start_p                  ;
wire           reset_count_reach              ;
wire           lbist_done_i_r                 ;
wire           ms_reach                       ;
wire           bist_wd_reach                  ;
wire           lbist_done_r                   ;
wire           en_1us                         ;

//-----------------------------------------------
// main block
//-----------------------------------------------

assign st_comb          = {parity_curr, st_curr};

assign st_parity_ok     = (^st_comb) == 1'b0;
assign st_onehot_ok     = (st_curr != 8'd0) && ((st_curr & (st_curr - 8'd1)) == 8'd0);
assign st_ok            = st_parity_ok && st_onehot_ok;

assign lbist_trig       = otp_lbist_en && (en_lbist_sel || fsm_lbist_en);
assign lbist_trig_rise  = lbist_trig_d1 && !lbist_trig_d2;
assign lbist_en_ready   = (lbist_en_cnt == 4'hf);
assign lbist_en_p       = (st_curr == LBISTEN) || (st_curr == LBISTST) || (st_curr == LBISTDE);
assign lbist_start_p    = (st_curr == LBISTST);
assign reset_count_reach = (reset_count == 4'hf);
assign lbist_done_i_r   = lbist_status1 && !lbist_done_i_d;
assign lbist_done_r     = lbist_done && !lbist_done_d;
assign lbist_state      = (st_curr == LBISTDE) ||
                          (st_curr == LBISTEN) ||
                          (st_curr == LBISTST) ||
                          (st_curr == RESET) ||
                          (st_curr == LCLKDE) ||
                          (st_curr == RECOVER);

assign ms_reach        = (ms_cnt[9:0] == 10'd999) & en_1us;
assign bist_wd_reach   = (cnt == 6'h3);
assign en_1us          = (cnt28 == 5'd27);


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        begin
            lbist_trig_d1   <= #UDLY 1'b0;
            lbist_trig_d2   <= #UDLY 1'b0;
        end
    else
        begin
            lbist_trig_d1   <= #UDLY lbist_trig;
            lbist_trig_d2   <= #UDLY lbist_trig_d1;
        end
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        cnt28           <= #UDLY 5'd0;
    else if(cnt28 == 5'd27)
        cnt28           <= #UDLY 5'd0;
    else
        cnt28           <= #UDLY cnt28 + 5'd1;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        begin
            st_curr         <= #UDLY IDLE;
            parity_curr     <= #UDLY ^IDLE;
        end
    else
        begin
            st_curr         <= #UDLY st_nxt;
            parity_curr     <= #UDLY parity_nxt;
        end
end


always @(*) begin
    st_nxt     = st_curr;

    case(st_curr)
        IDLE     : begin
            if(lbist_trig_rise == 1'b1)
                st_nxt = LCLKEN;
            else
                st_nxt = IDLE;
        end
        LCLKEN   : begin
            if(lbist_en_ready == 1'b1)
                st_nxt = LBISTEN;
            else
                st_nxt = LCLKEN;
        end
        LBISTEN  : begin
            if(lbist_en_ready == 1'b1)
                st_nxt = LBISTST;
            else
                st_nxt = LBISTEN;
        end
        LBISTST  : begin
            if(lbist_done_r == 1'b1)
                st_nxt = LBISTDE;
            else
                st_nxt = LBISTST;
        end
        LBISTDE  : begin
            if(lbist_en_ready == 1'b1)
                st_nxt = LCLKDE;
            else
                st_nxt = LBISTDE;
        end
        LCLKDE   : begin
            if(lbist_en_ready == 1'b1)
                st_nxt = RESET;
            else
                st_nxt = LCLKDE;
        end
        RESET    : begin
            if(reset_count_reach == 1'b1)
                st_nxt = RECOVER;
            else
                st_nxt = RESET;
        end
        RECOVER  : begin
            if(recover == 1'b1)
                st_nxt = IDLE;
            else
                st_nxt = RECOVER;
        end
        default  : begin
            st_nxt = IDLE;
        end
    endcase
    parity_nxt = ^st_nxt;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        st_err          <= #UDLY 1'b0;
    else if(st_err_clr == 1'b1)
        st_err          <= #UDLY 1'b0;
    else if(st_ok == 1'b0)
        st_err          <= #UDLY 1'b1;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_en_cnt    <= #UDLY 4'h0;
    else if((st_curr == LBISTEN) || (st_curr == LBISTDE) || (st_curr == LCLKEN) || (st_curr == LCLKDE))
        lbist_en_cnt    <= #UDLY lbist_en_cnt + 4'h1;
    else
        lbist_en_cnt    <= #UDLY 4'h0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_clk_en    <= #UDLY 1'h0;
    else if(lbist_trig == 1'b1)
        lbist_clk_en    <= #UDLY 1'h1;
    else if((st_curr == LCLKDE) && lbist_en_ready)
        lbist_clk_en    <= #UDLY 1'h0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_en        <= #UDLY 1'h0;
    else
        lbist_en        <= #UDLY lbist_en_p;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_start     <= #UDLY 1'h0;
    else
        lbist_start     <= #UDLY lbist_start_p;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_rst_n     <= #UDLY 1'h1;
    else if((st_curr == LCLKDE) && (st_nxt == RESET))
        lbist_rst_n     <= #UDLY 1'h0;
    else
        lbist_rst_n     <= #UDLY 1'h1;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        reset_count     <= #UDLY 4'h0;
    else if(reset_count_reach == 1'b1)
        reset_count     <= #UDLY 4'h0;
    else if(st_curr == RESET)
        reset_count     <= #UDLY reset_count + 4'd1;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        recover_p       <= #UDLY 1'h0;
    else if((st_curr == RESET) && (st_nxt == RECOVER))
        recover_p       <= #UDLY 1'h1;
    else
        recover_p       <= #UDLY 1'h0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        begin
            recover_p_d     <= #UDLY 1'h0;
            recover         <= #UDLY 1'h0;
        end
    else
        begin
            recover_p_d     <= #UDLY recover_p;
            recover         <= #UDLY recover_p_d;
        end
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_done_i_d  <= #UDLY 1'd0;
    else
        lbist_done_i_d  <= #UDLY lbist_status1;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_done      <= #UDLY 1'h0;
    else if(lbist_trig_rise == 1'b1)
        lbist_done      <= #UDLY 1'h0;
    else if(lbist_state && bist_wd_reach)
        lbist_done      <= #UDLY 1'h1;
    else if((st_curr == LBISTST) && lbist_done_i_r)
        lbist_done      <= #UDLY 1'h1;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_done_d    <= #UDLY 1'h0;
    else if(lbist_trig == 1'b1)
        lbist_done_d    <= #UDLY 1'h0;
    else
        lbist_done_d    <= #UDLY lbist_done;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_o         <= #UDLY 1'h0;
    else if(lbist_trig_rise == 1'b1)
        lbist_o         <= #UDLY 1'h0;
    else if(lbist_state && bist_wd_reach)
        lbist_o         <= #UDLY 1'h1;
    else if((st_curr == LBISTST) && lbist_done_r && lbist_status0)
        lbist_o         <= #UDLY lbist_status0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        bist_cnt_work   <= #UDLY 1'h0;
    else if(lbist_trig == 1'b1)
        bist_cnt_work   <= #UDLY 1'h1;
    else if(lbist_done == 1'b1)
        bist_cnt_work   <= #UDLY 1'h0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ms_cnt[9:0]     <= #UDLY 10'h0;
    else if(~bist_cnt_work || ms_reach)
        ms_cnt[9:0]     <= #UDLY 10'h0;
    else if(en_1us == 1'b1)
        ms_cnt[9:0]     <= #UDLY ms_cnt[9:0] + 10'h1;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        cnt[5:0]        <= #UDLY 6'h0;
    else if(~bist_cnt_work || bist_wd_reach)
        cnt[5:0]        <= #UDLY 6'h0;
    else if(ms_reach == 1'b1)
        cnt[5:0]        <= #UDLY cnt[5:0] + 6'h1;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        lbist_status    <= #UDLY 2'h0;
    else if(lbist_trig == 1'b1)
        lbist_status    <= #UDLY 2'h1;
    else if((st_curr == LBISTST) && lbist_done_r)
        lbist_status    <= #UDLY {lbist_status1, lbist_status0};
    else
        ;
end


endmodule //lbist_ctrl
