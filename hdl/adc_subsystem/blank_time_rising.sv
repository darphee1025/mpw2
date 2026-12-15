`timescale 1ns/10ps


module blank_time_rising (
    input  wire             clk                     ,
    input  wire             rst_n                   ,
    input  wire             en_adc                  ,

    input  wire  [1:0]      clk_div_sel             ,
    input  wire  [2:0]      f_bl                    ,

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

reg       [8:0]      cnt_init                ;
reg                  gate_in_r               ;
reg       [8:0]      bl_cnt                  ;
reg                  bl_active               ;


//------------------------------------------------
// main block
//------------------------------------------------

always @(*)
begin
    case({clk_div_sel, f_bl})
        //28MHz
        {2'b00, 3'b000} : cnt_init = 9'd20;
        {2'b00, 3'b001} : cnt_init = 9'd28;
        {2'b00, 3'b010} : cnt_init = 9'd42;
        {2'b00, 3'b011} : cnt_init = 9'd56;
        {2'b00, 3'b100} : cnt_init = 9'd98;
        {2'b00, 3'b101} : cnt_init = 9'd140;
        {2'b00, 3'b110} : cnt_init = 9'd280;
        {2'b00, 3'b111} : cnt_init = 9'd420;

        //14MHz
        {2'b01, 3'b000} : cnt_init = 9'd10;
        {2'b01, 3'b001} : cnt_init = 9'd14;
        {2'b01, 3'b010} : cnt_init = 9'd21;
        {2'b01, 3'b011} : cnt_init = 9'd28;
        {2'b01, 3'b100} : cnt_init = 9'd49;
        {2'b01, 3'b101} : cnt_init = 9'd70;
        {2'b01, 3'b110} : cnt_init = 9'd140;
        {2'b01, 3'b111} : cnt_init = 9'd210;

        //7MHz
        {2'b10, 3'b000} : cnt_init = 9'd5;
        {2'b10, 3'b001} : cnt_init = 9'd7;
        {2'b10, 3'b010} : cnt_init = 9'd11;
        {2'b10, 3'b011} : cnt_init = 9'd14;
        {2'b10, 3'b100} : cnt_init = 9'd25;
        {2'b10, 3'b101} : cnt_init = 9'd35;
        {2'b10, 3'b110} : cnt_init = 9'd70;
        {2'b10, 3'b111} : cnt_init = 9'd105;

        //3.5MHz
        {2'b11, 3'b000} : cnt_init = 9'd3;
        {2'b11, 3'b001} : cnt_init = 9'd4;
        {2'b11, 3'b010} : cnt_init = 9'd6;
        {2'b11, 3'b011} : cnt_init = 9'd7;
        {2'b11, 3'b100} : cnt_init = 9'd13;
        {2'b11, 3'b101} : cnt_init = 9'd18;
        {2'b11, 3'b110} : cnt_init = 9'd35;
        {2'b11, 3'b111} : cnt_init = 9'd53;

        default         : cnt_init = 9'd56;  //28MHz 2us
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

        if(gate_in == 1'b0)
        begin
            bl_active        <= #UDLY 1'b0;
            bl_cnt           <= #UDLY 9'd0;
            blank_done       <= #UDLY 1'b0;
        end
        else if(gate_in && ~gate_in_r && ~bl_active)
        begin
            bl_active        <= #UDLY 1'b1;
            bl_cnt           <= #UDLY cnt_init;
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


endmodule   //blank_time_rising
