`timescale 1ns/10ps


module blank_time_falling (
    input  wire             clk                     ,
    input  wire             rst_n                   ,
    input  wire             en_adc                  ,

    input  wire  [1:0]      f_bl                    ,

    input  wire             gate_in                 ,
    output reg              blank_done
);


//------------------------------------------------
// parameter definition
//------------------------------------------------

localparam UDLY              = 1                     ;


//------------------------------------------------
// wire and reg signals definition
//------------------------------------------------

reg       [7:0]      cnt_init                ;
reg                  gate_in_r               ;
reg       [8:0]      bl_cnt                  ;
reg                  bl_active               ;


//------------------------------------------------
// main block
//------------------------------------------------

always @(*)
begin
    case(f_bl)
        2'b00    : cnt_init = 8'd1;
        2'b01    : cnt_init = 8'd15;
        2'b10    : cnt_init = 8'd63;
        2'b11    : cnt_init = 8'd255;
        default  : cnt_init = 8'd15;
    endcase
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        gate_in_r        <= #UDLY 1'b0;
        bl_cnt           <= #UDLY 9'd0;
        bl_active        <= #UDLY 1'b0;
        blank_done       <= #UDLY 1'b0;
    end
    else if(en_adc == 1'b0)
    begin
        gate_in_r        <= #UDLY 1'b0;
        bl_cnt           <= #UDLY 9'd0;
        bl_active        <= #UDLY 1'b0;
        blank_done       <= #UDLY 1'b0;
    end
    else
    begin
        gate_in_r        <= #UDLY gate_in;
//      blank_done       <= #UDLY 1'b0;

        if(gate_in == 1'b1)
        begin
            bl_active        <= #UDLY 1'b0;
            bl_cnt           <= #UDLY 9'd0;
            blank_done       <= #UDLY 1'b0;
        end
        else if(~gate_in && gate_in_r && ~bl_active)
        begin
            bl_active        <= #UDLY 1'b1;
            bl_cnt           <= #UDLY cnt_init;
            blank_done       <= #UDLY (f_bl == 2'b00) ? 1'b1 : blank_done;
        end
        else if(bl_active == 1'b1)
        begin
            bl_cnt           <= #UDLY bl_cnt - 9'd1;
            if(bl_cnt == 9'd1)
            begin
                bl_active        <= #UDLY 1'b0;
                blank_done       <= #UDLY 1'b1;
            end
        end
    end
end


endmodule   //blank_time_falling

