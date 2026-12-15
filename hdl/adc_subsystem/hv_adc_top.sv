// hv_adc_top.sv  —  reconstructed from RTL code screenshots
// mapping: file line N == screenshot line N
//   lines   1-35 : not covered by screenshots (placeholder / port notes)
//   lines  36-114: module port list
//   lines 115-1354: module body
/* verilator lint_off NULLPORT */  // screenshot keeps trailing comma after last port
// ---------------------------------------------------------------------------
// Port notes (merged from hv_adc.sv)
// ---------------------------------------------------------------------------
// from register:
//     en_adc_reg, reset_z_reg, sense_en_reg, sel_hsvds_reg, comp_mode,
//     comp_vth_reg, comp_hys, sel_vdhx, trigger_mode, hadc_trig,
//     sample_time, clk_div_sel
// from analog (dig_top):
//     init_done, adc_in, conv_end
// from self-test:
//     st_scd_hs, st_scd_ls, st_hs, st_ls
// to analog:
//     en_conv, en_adc, reset_z, comp_vth, sel_hsvds, sense_en
// to err source:
//     err_scd_hs, err_scd_ls
// to deadtime:
//     hs_extension, ls_extension
// to register:
//     dsm_hs_o, dsm_ls_o, rdm_hs_o, rdm_ls_o
// other (no note in hv_adc.sv):
//     rst_n/clk/clkn, idle_m, self_test_m, i_gh/i_gl/i_pfb,
//     f_bl_scd/f_fi_scd/f_bl_rdm, sc_hs/sc_ls, ds_mark_*, drev_mark_*,
//     spi_rd_*, sd_uv_cb, inh_n, bypass_ana, trim_adc_offset,
//     vdsm_hs_done, vdsm_ls_done
// pulse / timing notes:
//     hadc_trig: pulse, need sync to dadc_clk
//     spi_rd_hs_dsm/ls_dsm/hs_rdm/ls_rdm: read register action, pulse, need sync to dadc_clk
// ---------------------------------------------------------------------------
// (end of port notes)
module hv_adc_top (
   input wire          rst_n                                ,
   input wire          clk                                  , // default 28MHz, can set to 28MHz/14MHz/7MHz
   input wire          clkn                                 ,
   input wire          en_adc_reg                           ,
   input wire          reset_z_reg                          ,
   input wire          sense_en_reg                         ,
   input wire          sel_hsvds_reg                        ,
   input wire          init_done                            ,
   input wire [7:0]    adc_in                               ,
   input wire          conv_end                             ,
// input wire [3:0]    conv_step                            ,
   input wire [1:0]    clk_div_sel                          , // 00:1 01:2 10:4 11:8

   input wire          idle_m                               ,
   input wire          self_test_m                          ,

   input wire          i_gh                                 ,
   input wire          i_gl                                 ,
   input wire          i_pfb                                ,
   input wire          sel_vdhx                             ,
   input wire          trigger_mode                         ,
   input wire          hadc_trig                            ,
   input wire [1:0]    sample_time                          ,

   input wire          comp_mode                            ,
   input wire [7:0]    comp_vth_reg                         ,
   input wire [1:0]    comp_hys                             ,

   input wire [2:0]    f_bl_scd                             ,
   input wire [1:0]    f_fi_scd                             ,
   input wire [1:0]    f_bl_rdm                             ,
   input wire [7:0]    sc_hs                                ,
   input wire [7:0]    sc_ls                                ,
   input wire          ds_mark_hs                           ,
   input wire          ds_mark_ls                           ,
   input wire          drev_mark_hs                         ,
   input wire          drev_mark_ls                         ,
// input wire [1:0]    drev_acc                             ,

   input wire          st_scd_hs                            ,
   input wire          st_scd_ls                            ,
   input wire          st_hs                                ,
   input wire          st_ls                                ,

   input wire          spi_rd_hs_dsm                        ,
   input wire          spi_rd_ls_dsm                        ,
   input wire          spi_rd_hs_rdm                        ,
   input wire          spi_rd_ls_rdm                        ,

   input wire          sd_uv_cb                             ,
   input wire          inh_n                                ,

   input wire          bypass_ana                           ,

   input wire [3:0]    trim_adc_offset                      ,

   output reg          en_conv                              ,

   output wire         en_adc                               ,
   output wire         reset_z                              ,
   output wire [7:0]   comp_vth                             ,
   output wire         sel_hsvds                            ,
   output wire         sense_en                             ,

   output wire         err_scd_hs                           ,
   output wire         err_scd_ls                           ,

   output reg          hs_extension                         ,
   output reg          ls_extension                         ,

   output reg          vdsm_hs_done                         ,
   output reg          vdsm_ls_done                         ,

   output wire [7:0]   dsm_hs_o                             ,
   output wire [7:0]   dsm_ls_o                             ,
   output wire [7:0]   rdm_hs_o                             ,
   output wire [7:0]   rdm_ls_o                             
);


//---------------------------------------------------------------
// parameter definition
//---------------------------------------------------------------

localparam UDLY              = 1'b1                          ;

localparam CNT_RZ_28M        = 4095                          ;
localparam CNT_RZ_14M        = 2047                          ;
localparam CNT_RZ_7M         = 1023                          ;
localparam CNT_RZ_3M5        = 511                           ;


//---------------------------------------------------------------
// wire and reg signals definition
//---------------------------------------------------------------

reg       [ 7:0]    adc_out_d                                ;

reg       [11:0]    cnt_rz                                   ;
reg       [11:0]    rz_cnt_num                               ;

reg                 gh_bl_done_d                             ;
reg                 gl_bl_done_d                             ;
reg       [ 1:0]    gh_bl_rdm_done_d                         ;
reg       [ 1:0]    gl_bl_rdm_done_d                         ;

reg                 en_conv_tmode                            ;
reg                 init_done_sync                           ;
reg                 converting                               ;
reg                 converting_d                             ;
reg       [ 3:0]    conv_end_sync                            ;

reg                 hadc_trig_hold                           ;
reg                 hadc_trig_vld                            ;

reg                 sense_en_logic                           ;
reg                 sense_pre                                ;
reg                 sel_hsvds_logic                          ;

reg       [ 3:0]    hys_value                                ;
reg                 scd_data_latch                           ;
reg                 ov_scd_hs_tmp                            ;
reg                 ov_scd_ls_tmp                            ;

reg                 hs_scd_monitor                           ;
reg                 ls_scd_monitor                           ;
reg                 hs_dsm_measure                           ;
reg                 ls_dsm_measure                           ;
reg                 hs_rdm_measure                           ;
reg                 ls_rdm_measure                           ;

reg                 en_adc_logic                             ;
reg                 reset_z_logic                            ;

reg                 sense_pre_d                              ;
reg                 converting_hold                          ;
reg                 dsm_hs_rd_early_pulse_short              ;
reg                 dsm_ls_rd_early_pulse_short              ;
reg                 rdm_hs_rd_early_pulse_short              ;
reg                 rdm_ls_rd_early_pulse_short              ;

reg       [ 7:0]    comp_vth_norm                            ;
reg       [ 9:0]    en_bypass_shift                          ;
reg       [ 9:0]    stream_check                             ;
reg       [ 9:0]    stream_check_shift                       ;
reg                 bypass_ana_stream                        ;
reg       [ 2:0]    stream_sel                               ;

reg                 ds_mark_hs_check                         ;
reg                 ds_mark_ls_check                         ;

reg       [ 7:0]    rdm_hs_buf0                              ;
reg       [ 7:0]    rdm_hs_buf1                              ;
reg       [ 7:0]    rdm_hs_buf2                              ;
reg       [ 7:0]    rdm_hs_buf3                              ;
reg       [ 7:0]    rdm_ls_buf0                              ;
reg       [ 7:0]    rdm_ls_buf1                              ;
reg       [ 7:0]    rdm_ls_buf2                              ;
reg       [ 7:0]    rdm_ls_buf3                              ;

reg       [ 7:0]    dsm_hs                                   ;
reg       [ 7:0]    dsm_ls                                   ;
reg       [ 7:0]    rdm_hs                                   ;
reg       [ 7:0]    rdm_ls                                   ;

reg       [ 1:0]    rdm_hs_sample_cnt                        ;
reg       [ 1:0]    rdm_ls_sample_cnt                        ;
reg                 rdm_hs_filter_valid                      ;
reg                 rdm_ls_filter_valid                      ;

reg                 st_ls_d                                  ;
reg                 st_hs_d                                  ;
reg                 sense_pos_before_st_hold                  ;

wire      [ 9:0]    rdm_hs_sum                               ;
wire      [ 9:0]    rdm_hs_avg                               ;
wire      [ 9:0]    rdm_ls_sum                               ;
wire      [ 7:0]    rdm_ls_avg                               ;

wire                 gh_bl_done                               ;
wire                 gl_bl_done                               ;
wire                 gh_bl_done_flag                          ;
wire                 gl_bl_done_flag                          ;

wire                 gh_bl_rdm_done                           ;
wire                 gl_bl_rdm_done                           ;
wire                 gh_bl_rdm_done_flag                      ;
wire                 gl_bl_rdm_done_flag                      ;

wire                 rz_cnt_reach                             ;
wire                 en_conv_cmode                            ;
wire                 en_conv_mux                              ;
wire                 conv_end_neg0                            ;
wire                 conv_end_neg1                            ;
wire                 conv_end_neg2                            ;
wire                 conv_end_neg3                            ;

wire                 err_scd_hs_tmp                           ;
wire                 err_scd_ls_tmp                           ;
wire                 sense_pre_pos                            ;

wire      [ 7:0]    vth_rising                               ;
wire      [ 7:0]    vth_falling                              ;


wire                 sense_pos_before_st                       ;

wire      [ 8:0]    trim_data_x2                             ;
wire      [ 8:0]    dsm_hs_ext                               ;
wire      [ 8:0]    dsm_ls_ext                               ;
wire      [ 8:0]    rdm_hs_ext                               ;
wire      [ 8:0]    rdm_ls_ext                               ;
wire      [ 8:0]    dsm_hs_offset                            ;
wire      [ 8:0]    dsm_ls_offset                            ;
wire      [ 8:0]    rdm_hs_offset                            ;
wire      [ 8:0]    rdm_ls_offset                            ;


//---------------------------------------------------------------
// main block
//---------------------------------------------------------------

//blanking time
blank_time_rising u_bl_gh_r(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .clk_div_sel     ( clk_div_sel      ),
    .f_bl            ( f_bl_scd         ),

    .gate_in         ( i_gh             ),
    .blank_done      ( gh_bl_done       )
);

blank_time_rising u_bl_gl_r(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .clk_div_sel     ( clk_div_sel      ),
    .f_bl            ( f_bl_scd         ),

    .gate_in         ( i_gl             ),
    .blank_done      ( gl_bl_done       )
);


blank_time_falling u_bl_gh_f(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .f_bl            ( f_bl_rdm         ),

    .gate_in         ( i_gh             ),
    .blank_done      ( gh_bl_rdm_done   )
);


blank_time_falling u_bl_gl_f(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .f_bl            ( f_bl_rdm         ),

    .gate_in         ( i_gl             ),
    .blank_done      ( gl_bl_rdm_done   )
);


//filter time
assign gh_bl_done_flag = gh_bl_done && ~gh_bl_done_d;
assign gl_bl_done_flag = gl_bl_done && ~gl_bl_done_d;


assign err_scd_hs_tmp = (i_gh && ~i_gl && ~i_pfb) ? 1'b1 :
                        (hs_scd_monitor ? (comp_mode ? scd_data_latch : ov_scd_hs_tmp) : 1'b0);
assign err_scd_ls_tmp = (~i_gh && i_gl && ~i_pfb) ? 1'b1 :
                        (ls_scd_monitor ? (comp_mode ? scd_data_latch : ov_scd_ls_tmp) : 1'b0);

glitch_filter_hv u_scd_hs_gf(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .clk_div_sel     ( clk_div_sel      ),
    .flt_sel         ( f_fi_scd         ),
    .blank_done      ( gh_bl_done_flag  ),
    .gate_in         ( i_gh             ),
    .data_in         ( err_scd_hs_tmp   ),
    .data_out        ( err_scd_hs       )
);


glitch_filter_hv u_scd_ls_gf(
    .clk             ( clk              ),
    .rst_n           ( rst_n            ),
    .en_adc          ( en_adc           ),
    .clk_div_sel     ( clk_div_sel      ),
    .flt_sel         ( f_fi_scd         ),
    .blank_done      ( gl_bl_done_flag  ),
    .gate_in         ( i_gl             ),
    .data_in         ( err_scd_ls_tmp   ),
    .data_out        ( err_scd_ls       )
);



always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        gh_bl_done_d    <= #UDLY 1'b0;
        gl_bl_done_d    <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done))
    begin
        gh_bl_done_d    <= #UDLY 1'b0;
        gl_bl_done_d    <= #UDLY 1'b0;
    end
    else
    begin
        gh_bl_done_d    <= #UDLY gh_bl_done;
        gl_bl_done_d    <= #UDLY gl_bl_done;
    end
end


assign en_adc  = trigger_mode ? en_adc_reg : en_adc_logic;


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        en_adc_logic    <= #UDLY 1'b0;
    else if(sd_uv_cb && ~inh_n && idle_m) // || trigger_mode)
        en_adc_logic    <= #UDLY 1'b0;
    else if(idle_m == 1'b1)
        en_adc_logic    <= #UDLY 1'b1;
    else
        ;
end


//---------------------------------------------------------------
// reset_z
//---------------------------------------------------------------

assign rz_cnt_reach = (cnt_rz >= rz_cnt_num);

assign reset_z = trigger_mode ? reset_z_reg : reset_z_logic;

always @(*)
begin
    case(clk_div_sel)
        2'b00   : rz_cnt_num  = CNT_RZ_28M;
        2'b01   : rz_cnt_num  = CNT_RZ_14M;
        2'b10   : rz_cnt_num  = CNT_RZ_7M ;
        2'b11   : rz_cnt_num  = CNT_RZ_3M5;
        default : rz_cnt_num  = CNT_RZ_14M;
    endcase
end


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        cnt_rz          <= #UDLY 12'd0;
    else if(en_adc_logic == 1'b0) //|| trigger_mode)
        cnt_rz          <= #UDLY 12'd0;
    else if(rz_cnt_reach || reset_z)
        cnt_rz          <= #UDLY 12'd0;
    else
        cnt_rz          <= #UDLY cnt_rz + 12'd1;
end


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        reset_z_logic   <= #UDLY 1'b0;
    else if(en_adc_logic == 1'b0) // || trigger_mode)
        reset_z_logic   <= #UDLY 1'b0;
    else if(rz_cnt_reach == 1'b1)
        reset_z_logic   <= #UDLY 1'b1;
    else
        ;
end


//---------------------------------------------------------------
// en_conv
//---------------------------------------------------------------

assign en_conv_cmode = (sample_time == 2'b11) ? conv_end_neg3 :
                       (sample_time == 2'b10) ? conv_end_neg2 :
                       (sample_time == 2'b01) ? conv_end_neg1 :
                                                conv_end_neg0 ;

assign conv_end_neg0 = conv_end_sync[0] && ~conv_end;
assign conv_end_neg1 = conv_end_sync[1] && ~conv_end_sync[0];
assign conv_end_neg2 = conv_end_sync[2] && ~conv_end_sync[1];
assign conv_end_neg3 = conv_end_sync[3] && ~conv_end_sync[2];

assign converting_neg = ~converting && converting_d;

assign en_conv_mux  = trigger_mode ? en_conv_tmode : en_conv_cmode;


/*
always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        conv_end_sync   <= #UDLY 4'd0;
    else if(~(en_adc && init_done))
        conv_end_sync   <= #UDLY 4'd0;
    else
        conv_end_sync   <= #UDLY {conv_end_sync[2:0], conv_end};
end
*/


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        init_done_sync  <= #UDLY 1'b0;
    else if(en_adc == 1'b0)
        init_done_sync  <= #UDLY 1'b0;
    else
        init_done_sync  <= #UDLY init_done;
end


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        converting      <= #UDLY 1'b0;
    else if(~(en_adc && trigger_mode))
        converting      <= #UDLY 1'b0;
    else if(en_conv == 1'b1)
        converting      <= #UDLY 1'b1;
    else if(conv_end_neg0 == 1'b1)
        converting      <= #UDLY 1'b0;
    else
        ;
end


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        conv_end_sync   <= #UDLY 4'd0;
    else if(en_adc == 1'b0)
        conv_end_sync   <= #UDLY 4'd0;
    else
        conv_end_sync   <= #UDLY {conv_end_sync[2:0], conv_end};
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        hadc_trig_hold  <= #UDLY 1'b0;
    else if(~(en_adc && trigger_mode))
        hadc_trig_hold  <= #UDLY 1'b0;
    else if(converting && hadc_trig)
        hadc_trig_hold  <= #UDLY 1'b1;
    else if(conv_end_neg1 == 1'b1)
        hadc_trig_hold  <= #UDLY 1'b0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        converting_d    <= #UDLY 1'b0;
    else if(~(en_adc && trigger_mode))
        converting_d    <= #UDLY 1'b0;
    else
        converting_d    <= #UDLY converting;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        hadc_trig_vld   <= #UDLY 1'b0;
    else if(~(en_adc && trigger_mode))
        hadc_trig_vld   <= #UDLY 1'b0;
    else if(~converting && hadc_trig)
        hadc_trig_vld   <= #UDLY 1'b1;
    else if(converting_neg && hadc_trig_hold)
        hadc_trig_vld   <= #UDLY 1'b1;
    else
        hadc_trig_vld   <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        en_conv_tmode   <= #UDLY 1'b0;
    else if(~(en_adc && init_done && trigger_mode))
        en_conv_tmode   <= #UDLY 1'b0;
    else if((init_done && ~init_done_sync) || hadc_trig_vld)
        en_conv_tmode   <= #UDLY 1'b1;
    else
        en_conv_tmode   <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        en_conv         <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        en_conv         <= #UDLY 1'b0;
    else
        en_conv         <= #UDLY en_conv_mux;
end


//---------------------------------------------------------------
// hs_scd
//---------------------------------------------------------------

always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        hs_scd_monitor   <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        hs_scd_monitor   <= #UDLY 1'b0;
    else if(gh_bl_done && ~i_gl && i_pfb && (sc_hs != 8'h7f))
        hs_scd_monitor   <= #UDLY 1'b1;
/*
    else if(gh_bl_done && ~i_gl && ~i_pfb)
    begin
        if((self_test_m && st_scd_hs) || ((sc_hs != 8'h7f) && ~ds_mark_hs))
            hs_scd_monitor      <= #UDLY 1'b1;
        else
            hs_scd_monitor      <= #UDLY 1'b0;
    end
*/
    else
        hs_scd_monitor   <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ls_scd_monitor   <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        ls_scd_monitor   <= #UDLY 1'b0;
    else if(gl_bl_done && ~i_gh && ~i_pfb && (sc_ls != 8'h7f))
        ls_scd_monitor   <= #UDLY 1'b1;
/*
    else if(gl_bl_done && ~i_gh && ~i_pfb)
    begin
        if((self_test_m && st_scd_ls) || ((sc_ls != 8'h7f) && ~ds_mark_ls))
            ls_scd_monitor      <= #UDLY 1'b1;
        else
            ls_scd_monitor      <= #UDLY 1'b0;
    end
*/
    else
        ls_scd_monitor   <= #UDLY 1'b0;
end


//if mark set to 1 after gate pull on, or set to 0 then 1, will not measure
always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ds_mark_hs_check <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        ds_mark_hs_check <= #UDLY 1'b0;
    else if((gh_bl_done && ds_mark_hs_check || gh_bl_done_flag) && ~i_gl && i_pfb)
        ds_mark_hs_check    <= #UDLY ds_mark_hs;
    else
        ds_mark_hs_check    <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        hs_dsm_measure      <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        hs_dsm_measure      <= #UDLY 1'b0;
    else if(gh_bl_done && ~i_gl && i_pfb)
    begin
//      if((self_test_m && st_hs) || ds_mark_hs_check)
        if(ds_mark_hs_check == 1'b1)
            hs_dsm_measure      <= #UDLY 1'b1;
        else
            hs_dsm_measure      <= #UDLY 1'b0;
    end
    else
        hs_dsm_measure      <= #UDLY 1'b0;
end


//if mark set to 1 after gate pull on, or set to 0 then 1, will not measure
always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ds_mark_ls_check    <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        ds_mark_ls_check    <= #UDLY 1'b0;
    else if((gl_bl_done && ds_mark_ls_check || gl_bl_done_flag) && ~i_gh && ~i_pfb)
        ds_mark_ls_check    <= #UDLY ds_mark_ls;
    else
        ds_mark_ls_check    <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ls_dsm_measure      <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        ls_dsm_measure      <= #UDLY 1'b0;
    else if(gl_bl_done && ~i_gh && ~i_pfb)
    begin
//      if((self_test_m && st_ls) || ds_mark_ls_check)
        if(ds_mark_ls_check == 1'b1)
            ls_dsm_measure      <= #UDLY 1'b1;
        else
            ls_dsm_measure      <= #UDLY 1'b0;
    end
    else
        ls_dsm_measure      <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        hs_rdm_measure      <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        hs_rdm_measure      <= #UDLY 1'b0;
    else if(gl_bl_rdm_done && ~i_gh && ~i_pfb)
    begin
        if(drev_mark_hs == 1'b1)
            hs_rdm_measure      <= #UDLY 1'b1;
        else
            hs_rdm_measure      <= #UDLY 1'b0;
    end
    else
        hs_rdm_measure      <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        ls_rdm_measure      <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        ls_rdm_measure      <= #UDLY 1'b0;
    else if(gh_bl_rdm_done && ~i_gl && ~i_pfb)
    begin
        if(drev_mark_ls == 1'b1)
            ls_rdm_measure      <= #UDLY 1'b1;
        else
            ls_rdm_measure      <= #UDLY 1'b0;
    end
    else
        ls_rdm_measure      <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        sel_hsvds_logic     <= #UDLY 1'b0;
        sense_pre           <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done) || trigger_mode)
    begin
        sel_hsvds_logic     <= #UDLY 1'b0;
        sense_pre           <= #UDLY 1'b0;
    end
    else if(hs_scd_monitor || hs_dsm_measure || hs_rdm_measure || self_test_m && st_hs)
    begin
        sel_hsvds_logic     <= #UDLY conv_end ? 1'b1 : sel_hsvds_logic;
        sense_pre           <= #UDLY conv_end ? 1'b1 : sense_pre;
    end
    else if(ls_scd_monitor || ls_dsm_measure || ls_rdm_measure || self_test_m && st_ls)
    begin
        sel_hsvds_logic     <= #UDLY conv_end ? 1'b0 : sel_hsvds_logic;
        sense_pre           <= #UDLY conv_end ? 1'b1 : sense_pre;
    end
    else
        sense_pre           <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        sense_pre_d     <= #UDLY 1'b0;
    else if(~(en_adc && init_done) || trigger_mode)
        sense_pre_d     <= #UDLY 1'b0;
    else
        sense_pre_d     <= #UDLY sense_pre;
end


assign sense_pre_pos = sense_pre && ~sense_pre_d;
assign sense_en     = trigger_mode ? sense_en_reg : sense_en_logic;
assign sel_hsvds    = trigger_mode ? sel_hsvds_reg : sel_hsvds_logic;


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        st_hs_d     <= #UDLY 1'b0;
        st_ls_d     <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done) || trigger_mode)
    begin
        st_hs_d     <= #UDLY 1'b0;
        st_ls_d     <= #UDLY 1'b0;
    end
    else
    begin
        st_hs_d     <= #UDLY st_hs && self_test_m;
        st_ls_d     <= #UDLY st_ls && self_test_m;
    end
end


assign st_hs_pos = st_hs && self_test_m && ~st_hs_d;
assign st_ls_pos = st_ls && self_test_m && ~st_ls_d;
assign sense_pos_before_st = (st_hs_pos || st_ls_pos) && sense_pre;


//if sense_pre has high before st hs/ls, sense_en_logic should extension to next conv_end,
//else the conv to conv end cycle is not integral for self_test
always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        sense_pos_before_st_hold <= #UDLY 1'b0;
    else if(~(en_adc && init_done) || trigger_mode)
        sense_pos_before_st_hold <= #UDLY 1'b0;
    else
        sense_pos_before_st_hold <= #UDLY sense_pos_before_st ? 1'b1 : (conv_end ? 1'b0 : sense_pos_before_st_hold);
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        sense_en_logic  <= #UDLY 1'b0;
    else if(~(en_adc && init_done) || trigger_mode)
        sense_en_logic  <= #UDLY 1'b0;
    else if(~i_gh || i_gh || drev_mark_hs || drev_mark_ls ||
            (st_hs || st_ls || self_test_m))
        sense_en_logic  <= #UDLY sense_pre;
    else if(hs_scd_monitor || ls_scd_monitor ||
            hs_dsm_measure && ~st_hs && self_test_m ||
            ls_dsm_measure && ~st_ls && self_test_m ||
            hs_rdm_measure || ls_rdm_measure)
        sense_en_logic  <= #UDLY sense_pre;
    else if((st_hs || st_ls) && self_test_m)
        sense_en_logic  <= #UDLY ((sense_pos_before_st_hold || sense_pre_pos) ? 1'b1 :
                                (conv_end ? 1'b0 : sense_en_logic));
/*
    else if(hs_scd monitor || ls scd monitor ||
        hs dsm measure && st hs || st hs ||
        hs dsm measure && st hs || st ls ||
        hs rdm measure || ls rdm measure)
    sense_en_logic  <= #UDLY sense_pre;
*/
    else
        sense_en_logic  <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        converting_hold     <= #UDLY 1'b0;
    else if(~((en_adc && init_done)))
        converting_hold     <= #UDLY 1'b0;
    else if(en_conv == 1'b1)
        converting_hold     <= #UDLY 1'b1;
    else if(conv_end == 1'b1)
        converting_hold     <= #UDLY 1'b0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        dsm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        dsm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(self_test_m && st_hs)
        dsm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(conv_end == 1'b1)
        dsm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(converting_hold && hs_dsm_measure)
    begin
        if(i_gh == 1'b0)
            dsm_hs_rd_early_pulse_short     <= #UDLY 1'b1;
        else if(spi_rd_hs_dsm == 1'b1)
            dsm_hs_rd_early_pulse_short     <= #UDLY 1'b1;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        dsm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        dsm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(self_test_m && st_ls)
        dsm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(conv_end == 1'b1)
        dsm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(converting_hold && ls_dsm_measure)
    begin
        if(i_gl == 1'b0)
            dsm_ls_rd_early_pulse_short     <= #UDLY 1'b1;
        else if(spi_rd_ls_dsm == 1'b1)
            dsm_ls_rd_early_pulse_short     <= #UDLY 1'b1;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        rdm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        rdm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(conv_end == 1'b1)
        rdm_hs_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(converting_hold && hs_rdm_measure)
    begin
        if(i_gl == 1'b1)
            rdm_hs_rd_early_pulse_short     <= #UDLY 1'b1;
        else if(spi_rd_hs_rdm == 1'b1)
            rdm_hs_rd_early_pulse_short     <= #UDLY 1'b1;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        rdm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        rdm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(conv_end == 1'b1)
        rdm_ls_rd_early_pulse_short     <= #UDLY 1'b0;
    else if(converting_hold && ls_rdm_measure)
    begin
        if(i_gh == 1'b1)
            rdm_ls_rd_early_pulse_short     <= #UDLY 1'b1;
        else if(spi_rd_ls_rdm == 1'b1)
            rdm_ls_rd_early_pulse_short     <= #UDLY 1'b1;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        dsm_hs      <= #UDLY 8'd0;
    else if(~(en_adc && init_done) || comp_mode)
        dsm_hs      <= #UDLY 8'd0;
    else if(self_test_m && st_hs)
        dsm_hs      <= #UDLY 8'h7f;
    else if(gh_bl_done_flag && ~i_gh && i_pfb && ds_mark_hs)
        dsm_hs      <= #UDLY 8'h80;
    else if(dsm_hs_rd_early_pulse_short == 1'b1)
        dsm_hs      <= #UDLY 8'h80;
    else if(conv_end && (hs_dsm_measure || st_hs && self_test_m))
        dsm_hs      <= #UDLY adc_in;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        dsm_ls      <= #UDLY 8'd0;
    else if(~(en_adc && init_done) || comp_mode)
        dsm_ls      <= #UDLY 8'd0;
    else if(self_test_m && st_scd_ls)
        dsm_ls      <= #UDLY 8'h80;
    else if(gh_bl_done_flag && ~i_gl && ~i_pfb && ds_mark_ls)
        dsm_ls      <= #UDLY 8'h80;
    else if(dsm_ls_rd_early_pulse_short == 1'b1)
        dsm_ls      <= #UDLY 8'h80;
    else if(conv_end && (ls_dsm_measure || st_ls && self_test_m))
        dsm_ls      <= #UDLY adc_in;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        vdsm_hs_done    <= #UDLY 1'b0;
    else if(~(en_adc && init_done && self_test_m && st_hs))
        vdsm_hs_done    <= #UDLY 1'b0;
    else if(conv_end && sense_en)
        vdsm_hs_done    <= #UDLY 1'b1;
    else
        vdsm_hs_done    <= #UDLY 1'b0;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        vdsm_ls_done    <= #UDLY 1'b0;
    else if(~(en_adc && init_done && self_test_m && st_ls))
        vdsm_ls_done    <= #UDLY 1'b0;
    else if(conv_end && sense_en)
        vdsm_ls_done    <= #UDLY 1'b1;
    else
        vdsm_ls_done    <= #UDLY 1'b0;
end


///rdm_hs smooth filter
assign rdm_hs_sum = {2'd0, rdm_hs_buf0} + {2'd0, rdm_hs_buf1} +
                    {2'd0, rdm_hs_buf2} + {2'd0, rdm_hs_buf3};

assign rdm_hs_avg = rdm_hs_filter_valid ? (rdm_hs_sum[9:2] + rdm_hs_sum[1]) : 8'h7f;



always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        rdm_hs_buf0     <= #UDLY 8'd0;
        rdm_hs_buf1     <= #UDLY 8'd0;
        rdm_hs_buf2     <= #UDLY 8'd0;
        rdm_hs_buf3     <= #UDLY 8'd0;
        rdm_hs_sample_cnt   <= #UDLY 2'd0;
        rdm_hs_filter_valid <= #UDLY 1'b0;
    end
    else if(~((en_adc && init_done)) || comp_mode)
    begin
        rdm_hs_buf0     <= #UDLY 8'd0;
        rdm_hs_buf1     <= #UDLY 8'd0;
        rdm_hs_buf2     <= #UDLY 8'd0;
        rdm_hs_buf3     <= #UDLY 8'd0;
        rdm_hs_sample_cnt   <= #UDLY 2'd0;
        rdm_hs_filter_valid <= #UDLY 1'b0;
    end
    else if(gl_bl_rdm_done_flag && ~i_gh && i_pfb && drev_mark_hs)
    begin
        rdm_hs_buf0     <= #UDLY 8'h7f;
        rdm_hs_buf1     <= #UDLY 8'h7f;
        rdm_hs_buf2     <= #UDLY 8'h7f;
        rdm_hs_buf3     <= #UDLY 8'h7f;
        rdm_hs_sample_cnt   <= #UDLY 2'd0;
        rdm_hs_filter_valid <= #UDLY 1'b0;
    end
    else if(rdm_hs_rd_early_pulse_short == 1'b1)
    begin
        rdm_hs_buf0     <= #UDLY 8'h7f;
        rdm_hs_buf1     <= #UDLY 8'h7f;
        rdm_hs_buf2     <= #UDLY 8'h7f;
        rdm_hs_buf3     <= #UDLY 8'h7f;
        rdm_hs_sample_cnt   <= #UDLY 2'd0;
        rdm_hs_filter_valid <= #UDLY 1'b0;
    end
    else if(conv_end && hs_rdm_measure)
    begin
        rdm_hs_buf0     <= #UDLY adc_in;
        rdm_hs_buf1     <= #UDLY rdm_hs_buf0;
        rdm_hs_buf2     <= #UDLY rdm_hs_buf1;
        rdm_hs_buf3     <= #UDLY rdm_hs_buf2;
        rdm_hs_sample_cnt   <= #UDLY (rdm_hs_sample_cnt == 2'd3) ? 2'd3 :
                                    (rdm_hs_sample_cnt + 2'd1);
        rdm_hs_filter_valid <= #UDLY (rdm_hs_sample_cnt == 2'd3) ? 1'b1 : 1'b0;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        rdm_hs      <= #UDLY 8'd0;
    else if(~(en_adc && init_done) || comp_mode)
        rdm_hs      <= #UDLY 8'd0;
    else if(gl_bl_rdm_done_flag && ~i_gh && i_pfb && drev_mark_hs)
        rdm_hs      <= #UDLY 8'h7f;
    else if(rdm_hs_rd_early_pulse_short == 1'b1)
        rdm_hs      <= #UDLY 8'h7f;
    else if(conv_end && hs_rdm_measure && rdm_hs_filter_valid)
        rdm_hs      <= #UDLY rdm_hs_avg;
    else
        ;
end


//rdm_ls smooth filter
assign rdm_ls_sum = {2'd0, rdm_ls_buf0} + {2'd0, rdm_ls_buf1} +
                    {2'd0, rdm_ls_buf2} + {2'd0, rdm_ls_buf3};

assign rdm_ls_avg = rdm_ls_filter_valid ? {rdm_ls_sum[9:2] + rdm_ls_sum[1]} : 8'h7f;


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        rdm_ls_buf0     <= #UDLY 8'd0;
        rdm_ls_buf1     <= #UDLY 8'd0;
        rdm_ls_buf2     <= #UDLY 8'd0;
        rdm_ls_buf3     <= #UDLY 8'd0;
        rdm_ls_sample_cnt   <= #UDLY 2'd0;
        rdm_ls_filter_valid <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done) || comp_mode)
    begin
        rdm_ls_buf0     <= #UDLY 8'd0;
        rdm_ls_buf1     <= #UDLY 8'd0;
        rdm_ls_buf2     <= #UDLY 8'd0;
        rdm_ls_buf3     <= #UDLY 8'd0;
        rdm_ls_sample_cnt   <= #UDLY 2'd0;
        rdm_ls_filter_valid <= #UDLY 1'b0;
    end
    else if(gh_bl_rdm_done_flag && ~i_gh && ~i_pfb && drev_mark_ls)
    begin
        rdm_ls_buf0     <= #UDLY 8'h7f;
        rdm_ls_buf1     <= #UDLY 8'h7f;
        rdm_ls_buf2     <= #UDLY 8'h7f;
        rdm_ls_buf3     <= #UDLY 8'h7f;
        rdm_ls_sample_cnt   <= #UDLY 2'd0;
        rdm_ls_filter_valid <= #UDLY 1'b0;
    end
    else if(rdm_ls_rd_early_pulse_short == 1'b1)
    begin
        rdm_ls_buf0     <= #UDLY 8'h7f;
        rdm_ls_buf1     <= #UDLY 8'h7f;
        rdm_ls_buf2     <= #UDLY 8'h7f;
        rdm_ls_buf3     <= #UDLY 8'h7f;
        rdm_ls_sample_cnt   <= #UDLY 2'd0;
        rdm_ls_filter_valid <= #UDLY 1'b0;
    end
    else if(conv_end && ls_rdm_measure)
    begin
        rdm_ls_buf0     <= #UDLY adc_in;
        rdm_ls_buf1     <= #UDLY rdm_ls_buf0;
        rdm_ls_buf2     <= #UDLY rdm_ls_buf1;
        rdm_ls_buf3     <= #UDLY rdm_ls_buf2;
        rdm_ls_sample_cnt   <= #UDLY (rdm_ls_sample_cnt == 2'd3) ? 2'd3 :
                                    (rdm_ls_sample_cnt + 2'd1);
        rdm_ls_filter_valid <= #UDLY (rdm_ls_sample_cnt == 2'd3) ? 1'b1 : 1'b0;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        rdm_ls      <= #UDLY 8'd0;
    else if(~(en_adc && init_done) || comp_mode)
        rdm_ls      <= #UDLY 8'd0;
    else if(gh_bl_rdm_done_flag && ~i_gh && ~i_pfb && drev_mark_ls)
        rdm_ls      <= #UDLY 8'h7f;
    else if(rdm_ls_rd_early_pulse_short == 1'b1)
        rdm_ls      <= #UDLY 8'h7f;
    else if(conv_end && ls_rdm_measure && rdm_ls_filter_valid)
        rdm_ls      <= #UDLY rdm_ls_avg;
    else
        ;
end


assign trim_data_x2 = {5'd0, trim_adc_offset[2:0], 1'b0};

assign dsm_hs_ext = {dsm_hs[7], dsm_hs};
assign dsm_ls_ext = {dsm_ls[7], dsm_ls};
assign rdm_hs_ext = {rdm_hs[7], rdm_hs};
assign rdm_ls_ext = {rdm_ls[7], rdm_ls};

assign dsm_hs_offset = trim_adc_offset[3] ?
                       (dsm_hs_ext + trim_data_x2) :
                       (dsm_hs_ext - trim_data_x2);

assign dsm_ls_offset = trim_adc_offset[3] ?
                       (dsm_ls_ext + trim_data_x2) :
                       (dsm_ls_ext - trim_data_x2);

assign rdm_hs_offset = trim_adc_offset[3] ?
                       (rdm_hs_ext + trim_data_x2) :
                       (rdm_hs_ext - trim_data_x2);

assign rdm_ls_offset = trim_adc_offset[3] ?
                       (rdm_ls_ext + trim_data_x2) :
                       (rdm_ls_ext - trim_data_x2);

assign dsm_hs_o = (dsm_hs_offset[8] ^ dsm_hs_offset[7]) ?
                  {dsm_hs_offset[8], {7{~dsm_hs_offset[8]}}} : dsm_hs_offset[7:0];

assign dsm_ls_o = (dsm_ls_offset[8] ^ dsm_ls_offset[7]) ?
                  {dsm_ls_offset[8], {7{~dsm_ls_offset[8]}}} : dsm_ls_offset[7:0];

assign rdm_hs_o = (rdm_hs_offset[8] ^ rdm_hs_offset[7]) ?
                  {rdm_hs_offset[8], {7{~rdm_hs_offset[8]}}} : rdm_hs_offset[7:0];

assign rdm_ls_o = (rdm_ls_offset[8] ^ rdm_ls_offset[7]) ?
                  {rdm_ls_offset[8], {7{~rdm_ls_offset[8]}}} : rdm_ls_offset[7:0];


//scd error
always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
//      scd_data_latch   <= #UDLY 0;
        ov_scd_hs_tmp    <= #UDLY 1'b0;
        ov_scd_ls_tmp    <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done) || comp_mode)
    begin
//      scd_data_latch   <= #UDLY 0;
        ov_scd_hs_tmp    <= #UDLY 1'b0;
        ov_scd_ls_tmp    <= #UDLY 1'b0;
    end
    else if(conv_end == 1'b1)
    begin
//      scd_data_latch   <= #UDLY adc_in[0];
        ov_scd_hs_tmp    <= #UDLY hs_scd_monitor ? ($signed(adc_in) > $signed(sc_hs)) : 1'b0;
        ov_scd_ls_tmp    <= #UDLY ls_scd_monitor ? ($signed(adc_in) > $signed(sc_ls)) : 1'b0;
    end
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        scd_data_latch  <= #UDLY 1'b0;
    else if(~(en_adc && init_done))
        scd_data_latch  <= #UDLY 1'b0;
    else if(conv_end == 1'b1)
        scd_data_latch  <= #UDLY adc_in[0];
    else
        ;
end


// dead time extension
assign gh_bl_rdm_done_flag = gh_bl_rdm_done_d[0] && ~gh_bl_rdm_done_d[1];
assign gl_bl_rdm_done_flag = gl_bl_rdm_done_d[0] && ~gl_bl_rdm_done_d[1];


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        gh_bl_rdm_done_d    <= #UDLY 2'b0;
        gl_bl_rdm_done_d    <= #UDLY 2'b0;
    end
    else if(~(en_adc && init_done))
    begin
        gh_bl_rdm_done_d    <= #UDLY 2'b0;
        gl_bl_rdm_done_d    <= #UDLY 2'b0;
    end
    else
    begin
        gh_bl_rdm_done_d    <= #UDLY {gh_bl_rdm_done_d[0], gh_bl_rdm_done};
        gl_bl_rdm_done_d    <= #UDLY {gl_bl_rdm_done_d[0], gl_bl_rdm_done};
    end
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        hs_extension    <= #UDLY 1'b0;
        ls_extension    <= #UDLY 1'b0;
    end
    else if(~(en_adc && init_done))
    begin
        hs_extension    <= #UDLY 1'b0;
        ls_extension    <= #UDLY 1'b0;
    end
    else
    begin
        hs_extension    <= #UDLY hs_rdm_measure ? gh_bl_rdm_done_flag : 1'b0;
        ls_extension    <= #UDLY ls_rdm_measure ? gh_bl_rdm_done_flag : 1'b0;
    end
end


//comp_mode
assign vth_rising  = comp_vth_reg + {5'd0, hys_value[3:1]};
assign vth_falling = comp_vth_reg - {5'd0, hys_value[3:1]};


always @(*)
begin
    case(comp_hys)
        2'b00   : hys_value = 4'd0;
        2'b01   : hys_value = 4'd4;
        2'b10   : hys_value = 4'd6;
        default : hys_value = 4'd8;
    endcase
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        comp_vth_norm   <= #UDLY 8'd0;
    else if(~(en_adc && init_done && comp_mode))
        comp_vth_norm   <= #UDLY 8'd0;
    else if(~adc_in[0] && conv_end)
        comp_vth_norm   <= #UDLY vth_rising[7] ? 8'h7f : vth_rising;
    else if(adc_in[0] && conv_end)
        comp_vth_norm   <= #UDLY (comp_vth_reg < hys_value[3:1]) ? 0 : vth_falling;
end


//bypass_ana
assign comp_vth    = bypass_ana ? {7'd0, bypass_ana_stream} : comp_vth_norm;
//assign stream_sel = bypass_ana ? comp_vth_reg[3:1] : 3'd0;


always @(posedge clkn or negedge rst_n)
begin
    if(rst_n == 1'b0)
        stream_sel      <= #UDLY 3'd0;
    else if(en_adc && init_done && bypass_ana)
        stream_sel      <= #UDLY 3'd0;
    else if(st_scd_hs || st_scd_ls)
        stream_sel      <= #UDLY 3'd7;  //TBD
    else if(en_conv && en_bypass_shift)
        stream_sel      <= #UDLY stream_sel + 3'd1;
    else
        ;
end


always @(*)
begin
    case(stream_sel)
        3'b000 : stream_check  = 10'b0001001011; //-100 -1173.077mv
        3'b001 : stream_check  = 10'b0100100101; //-50 -586.538mv
        3'b010 : stream_check  = 10'b0110001100; //-20 -234.615mv
        3'b011 : stream_check  = 10'b1001000110; //0 0mv
        3'b100 : stream_check  = 10'b1001010011; //5 58.654mv
        3'b101 : stream_check  = 10'b1011001011; //43 504.423mv
        3'b110 : stream_check  = 10'b1110011010; //90 1055.769mv
        3'b111 : stream_check  = 10'b1111110110; //127 1489.808mv
        default : stream_check = 10'b1001000110; //0 0mv
    endcase
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
        en_bypass_shift     <= #UDLY 1'b0;
    else if(~(en_adc && init_done && bypass_ana))
        en_bypass_shift     <= #UDLY 1'b0;
    else if(en_conv_mux == 1'b1)
        en_bypass_shift     <= #UDLY 1'b1;
    else if(conv_end == 1'b1)
        en_bypass_shift     <= #UDLY 1'b0;
    else
        ;
end


always @(posedge clk or negedge rst_n)
begin
    if(rst_n == 1'b0)
    begin
        bypass_ana_stream   <= #UDLY 1'b0;
        stream_check_shift  <= #UDLY 10'd0;
    end
    else if(~(en_adc && init_done && bypass_ana))
    begin
        bypass_ana_stream   <= #UDLY 1'b0;
        stream_check_shift  <= #UDLY 10'd0;
    end
    else if(en_conv_mux == 1'b1)
        stream_check_shift  <= #UDLY stream_check;
    else if(en_bypass_shift && !en_conv)
    begin
        bypass_ana_stream   <= #UDLY stream_check_shift[9];
        stream_check_shift  <= #UDLY {stream_check_shift[8:0], 1'b0};
    end
end


endmodule  //hv_adc_top
