`timescale 1ns/10ps


module glitch_filter_hv(
  input wire          clk                  ,
  input wire          rst_n                ,
  input wire          en_adc               ,

  input wire  [1:0]   clk_div_sel          ,
  input wire  [1:0]   flt_sel              ,
  input wire          blank_done           ,

  input wire          gate_in              ,
  input wire          data_in              ,

  output reg          data_out
);


//----------------------------------------------
// parameter definition
//----------------------------------------------

localparam UDLY           = 1            ;


//----------------------------------------------
// wire and reg signals definition
//----------------------------------------------

reg       [7:0]               fit_cnt_init         ;
reg                           fit_en               ;
reg       [7:0]               fit_cnt              ;
reg                           blank_pass           ;


//----------------------------------------------
// main block
//----------------------------------------------

always @(*)
begin
  case({clk_div_sel, flt_sel})
    //28MHz
    {2'b00, 2'b00}     : fit_cnt_init = 8'd35;
    {2'b00, 2'b01}     : fit_cnt_init = 8'd56;
    {2'b00, 2'b10}     : fit_cnt_init = 8'd107;
    {2'b00, 2'b11}     : fit_cnt_init = 8'd163;
    //14MHz
    {2'b01, 2'b00}     : fit_cnt_init = 8'd18;
    {2'b01, 2'b01}     : fit_cnt_init = 8'd28;
    {2'b01, 2'b10}     : fit_cnt_init = 8'd54;
    {2'b01, 2'b11}     : fit_cnt_init = 8'd82;
    //7MHz
    {2'b10, 2'b00}     : fit_cnt_init = 8'd9;
    {2'b10, 2'b01}     : fit_cnt_init = 8'd14;
    {2'b10, 2'b10}     : fit_cnt_init = 8'd27;
    {2'b10, 2'b11}     : fit_cnt_init = 8'd41;
    //3.5MHz
    {2'b11, 2'b00}     : fit_cnt_init = 8'd5;
    {2'b11, 2'b01}     : fit_cnt_init = 8'd7;
    {2'b11, 2'b10}     : fit_cnt_init = 8'd14;
    {2'b11, 2'b11}     : fit_cnt_init = 8'd21;
    default            : fit_cnt_init = 8'd107;
  endcase

end

always @(posedge clk or negedge rst_n)
begin
  if(rst_n == 1'b0)
    begin
      fit_en           <= #UDLY 1'b0;
      fit_cnt          <= #UDLY 8'd0;
      blank_pass       <= #UDLY 1'b0;
      data_out         <= #UDLY 1'b0;
    end
  else if(en_adc == 1'b0)
    begin
      fit_en           <= #UDLY 1'b0;
      fit_cnt          <= #UDLY 8'd0;
      blank_pass       <= #UDLY 1'b0;
      data_out         <= #UDLY 1'b0;
    end
  else if(blank_done == 1'b1)
    blank_pass         <= #UDLY 1'b1;
// else if(fit_en && ~data_in)
  else if(data_in == 1'b0)
    begin
      fit_en           <= #UDLY 1'b0;
      fit_cnt          <= #UDLY 8'd0;
      data_out         <= #UDLY 1'b0;
    end
  else if(data_out == 1'b1)
    begin
      fit_en           <= #UDLY 1'b0;
      fit_cnt          <= #UDLY 8'd0;
    end
  else if(gate_in == 1'b0)
    begin
      fit_en           <= #UDLY 1'b0;
      fit_cnt          <= #UDLY 8'd0;
      blank_pass       <= #UDLY 1'b0;
    end
  else if(blank_pass && ~fit_en && data_in)
    begin
      fit_en           <= #UDLY 1'b1;
      fit_cnt          <= #UDLY fit_cnt_init;
    end
  else if(fit_en && data_in)
    begin
      fit_cnt          <= #UDLY fit_cnt - 8'd1;
      if(fit_cnt == 8'd1)
        begin
          fit_en       <= #UDLY 1'b0;
          fit_cnt      <= #UDLY 8'd0;
          data_out     <= #UDLY 1'b1;
        end
    end
end


endmodule
