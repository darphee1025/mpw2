/*=====================================================================
Project    : JWQ79803
File       : ilb_reg_bank_79803.sv
Function   : Generated ILB register bank
Description: Register storage, field decode and zero-wait access.
=======================================================================*/
`timescale 1ns/10ps

module ilb_reg_bank_79803 #(
    parameter UDLY = 1
)(
    output logic            [2:0]  tl_ot_w         , // 0x01 : RMW : 3'b100
    output logic                   in_diag_act     , // 0x01 : RMW : 1'b0
    output logic                   spi_wwd_act     , // 0x01 : RMW : 1'b0
    output logic                   limp_act        , // 0x01 : RMW : 1'b0
    output logic                   vcc_sup_off     , // 0x01 : RMW : 1'b0
    output logic                   vcc_select      , // 0x01 : RMW : 1'b0
    output logic                   tl_oc_op        , // 0x02 : RMW : 1'b0
    output logic                   dis_ov_bh       , // 0x02 : RMW : 1'b0
    output logic                   dis_ov_ld_vdh   , // 0x02 : RMW : 1'b0
    output logic                   dis_sd_vdh      , // 0x02 : RMW : 1'b0
    output logic                   en_vdh3         , // 0x02 : RMW : 1'b0
    output logic                   en_op3          , // 0x02 : RMW : 1'b0
    output logic                   en_op2          , // 0x02 : RMW : 1'b1
    output logic                   en_op1          , // 0x02 : RMW : 1'b1
    output logic                   en_art          , // 0x03 : RMW : 1'b0
    output logic            [2:0]  apc_tact        , // 0x03 : RMW : 3'b011
    output logic            [1:0]  apc_conf        , // 0x03 : RMW : 2'b10
    output logic                   art_scd         , // 0x03 : RMW : 1'b0
    output logic            [2:0]  wwd_count       , // 0x04 : RMW : 3'b010
    output logic            [2:0]  wwd_ratio       , // 0x04 : RMW : 3'b101
    output logic            [1:0]  wwd_tp          , // 0x04 : RMW : 2'b10
    output logic            [3:0]  tl_ov_vs        , // 0x05 : RMW : 4'b0000
    output logic            [3:0]  tl_uv_vs        , // 0x05 : RMW : 4'b0111
    output logic            [3:0]  tl_ov_vdh       , // 0x06 : RMW : 4'b1010
    output logic            [3:0]  tl_uv_vdh       , // 0x06 : RMW : 4'b0000
    output logic            [3:0]  tl_uv_cb        , // 0x07 : RMW : 4'b1001
    output logic            [1:0]  tl_ov_vcc       , // 0x07 : RMW : 2'b01
    output logic            [1:0]  tl_uv_vcc       , // 0x07 : RMW : 2'b01
    output logic            [1:0]  fm_uv_cb        , // 0x08 : RMW : 2'b00
    output logic                   fm_cp2_off      , // 0x08 : RMW : 1'b1
    output logic            [1:0]  fm_uv_bs        , // 0x08 : RMW : 2'b00
    output logic            [1:0]  fm_act_apc      , // 0x09 : RMW : 2'b01
    output logic            [1:0]  fm_spi_wwd      , // 0x09 : RMW : 2'b11
    output logic            [1:0]  fm_ot_w         , // 0x09 : RMW : 2'b00
    output logic            [1:0]  fm_uv_vs        , // 0x0A : RMW : 2'b01
    output logic            [1:0]  fm_uv_vdh       , // 0x0A : RMW : 2'b00
    output logic            [1:0]  fm_uv_vcc       , // 0x0A : RMW : 2'b00
    output logic            [1:0]  fm_ov_vs        , // 0x0B : RMW : 2'b01
    output logic            [2:0]  fm_ov_vdh       , // 0x0B : RMW : 3'b000
    output logic            [1:0]  fm_ov_vcc       , // 0x0B : RMW : 2'b00
    output logic            [2:0]  fm_scd          , // 0x0C : RMW : 3'b011
    output logic                   fm_outp_ol      , // 0x0C : RMW : 1'b0
    output logic            [1:0]  fm_osfb         , // 0x0C : RMW : 2'b00
    output logic            [1:0]  fm_in_diag      , // 0x0C : RMW : 2'b00
    output logic            [7:0]  dths            , // 0x0D : RMW : 8'b00001110
    output logic            [7:0]  dtls            , // 0x0E : RMW : 8'b00001110
    output logic            [1:0]  f_uv_bs         , // 0x0F : RMW : 2'b10
    output logic            [1:0]  f_uv_cb         , // 0x0F : RMW : 2'b00
    output logic            [1:0]  f_uv_vdh        , // 0x0F : RMW : 2'b01
    output logic            [1:0]  f_uv_vs         , // 0x0F : RMW : 2'b01
    output logic            [1:0]  f_uv_vcc        , // 0x10 : RMW : 2'b01
    output logic            [1:0]  f_ov_vcc        , // 0x10 : RMW : 2'b01
    output logic            [1:0]  f_ov_vdh        , // 0x10 : RMW : 2'b00
    output logic            [1:0]  f_ov_vs         , // 0x10 : RMW : 2'b00
    output logic                   f_ot_sd         , // 0x11 : RMW : 1'b0
    output logic            [1:0]  f_ot_w          , // 0x11 : RMW : 2'b00
    output logic            [2:0]  f_bl_scd        , // 0x11 : RMW : 3'b011
    output logic            [1:0]  f_fi_scd        , // 0x11 : RMW : 2'b10
    output logic            [1:0]  f_oc_op         , // 0x12 : RMW : 2'b10
    output logic            [1:0]  fm_oc_op3       , // 0x13 : RMW : 2'b00
    output logic            [1:0]  fm_oc_op2       , // 0x13 : RMW : 2'b00
    output logic            [1:0]  fm_oc_op1       , // 0x13 : RMW : 2'b00
    output logic            [2:0]  op1_gain1       , // 0x20 : RW  : 3'b011
    output logic            [2:0]  op2_gain1       , // 0x20 : RW  : 3'b011
    output logic            [2:0]  op1_gain2       , // 0x21 : RW  : 3'b101
    output logic            [2:0]  op2_gain2       , // 0x21 : RW  : 3'b101
    output logic            [2:0]  op3_gain2       , // 0x22 : RW  : 3'b101
    output logic            [2:0]  op3_gain1       , // 0x22 : RW  : 3'b011
    output logic            [1:0]  zcl             , // 0x23 : RW  : 2'b01
    output logic            [5:0]  ofs             , // 0x23 : RW  : 6'b011111
    output logic                   op1_cal         , // 0x24 : RWC : 1'b0
    input  logic                   op1_cal_clr     , // 0x24 : RWC : 1'b0
    output logic                   op2_cal         , // 0x24 : RWC : 1'b0
    input  logic                   op2_cal_clr     , // 0x24 : RWC : 1'b0
    output logic                   op3_cal         , // 0x24 : RWC : 1'b0
    input  logic                   op3_cal_clr     , // 0x24 : RWC : 1'b0
    output logic                   op1_cal_n       , // 0x24 : RWC : 1'b1
    input  logic                   op1_cal_n_clr   , // 0x24 : RWC : 1'b1
    output logic                   op2_cal_n       , // 0x24 : RWC : 1'b1
    input  logic                   op2_cal_n_clr   , // 0x24 : RWC : 1'b1
    output logic                   op3_cal_n       , // 0x24 : RWC : 1'b1
    input  logic                   op3_cal_n_clr   , // 0x24 : RWC : 1'b1
    output logic            [7:0]  sc_ls_1         , // 0x25 : RW  : 8'b00011010
    output logic            [7:0]  sc_ls_2         , // 0x26 : RW  : 8'b00011010
    output logic            [7:0]  sc_ls_3         , // 0x27 : RW  : 8'b00011010
    output logic            [7:0]  sc_hs_1         , // 0x28 : RW  : 8'b00011010
    output logic            [7:0]  sc_hs_2         , // 0x29 : RW  : 8'b00011010
    output logic            [7:0]  sc_hs_3         , // 0x2A : RW  : 8'b00011010
    output logic                   en_hb3          , // 0x2B : RW  : 1'b1
    output logic                   en_hb2          , // 0x2B : RW  : 1'b1
    output logic                   en_hb1          , // 0x2B : RW  : 1'b1
    output logic                   en_limp         , // 0x2B : RW  : 1'b0
    output logic                   ex_limp         , // 0x2B : RW  : 1'b1
    output logic                   dis_hb3         , // 0x2B : RW  : 1'b0
    output logic                   dis_hb2         , // 0x2B : RW  : 1'b0
    output logic                   dis_hb1         , // 0x2B : RW  : 1'b0
    output logic                   sh_op_gain      , // 0x2C : RW  : 1'b0
    output logic            [1:0]  art             , // 0x2C : RW  : 2'b00
    output logic                   pfb             , // 0x2C : RW  : 1'b0
    output logic            [7:0]  tl_art_p        , // 0x2D : RW  : 8'b11111000
    output logic            [7:0]  tl_art_a        , // 0x2E : RW  : 8'b00000110
    output logic            [3:0]  fi_art_tlp      , // 0x2F : RW  : 4'b0101
    output logic            [3:0]  fi_art_tla      , // 0x2F : RW  : 4'b0011
    output logic            [2:0]  acc_art_tlp     , // 0x30 : RW  : 3'b001
    output logic            [2:0]  acc_art_tla     , // 0x30 : RW  : 3'b001
    output logic                   art_dis         , // 0x31 : RW  : 1'b1
    output logic                   art_en          , // 0x31 : RW  : 1'b0
    output logic            [7:0]  nop_field       , // 0x32 : RW  : 8'b00000000
    output logic            [1:0]  drev_acc        , // 0x33 : RW  : 2'b00
    output logic                   drev_hs3        , // 0x33 : RWC : 1'b0
    input  logic                   drev_hs3_clr    , // 0x33 : RWC : 1'b0
    output logic                   drev_hs2        , // 0x33 : RWC : 1'b0
    input  logic                   drev_hs2_clr    , // 0x33 : RWC : 1'b0
    output logic                   drev_hs1        , // 0x33 : RWC : 1'b0
    input  logic                   drev_hs1_clr    , // 0x33 : RWC : 1'b0
    output logic                   drev_ls3        , // 0x33 : RWC : 1'b0
    input  logic                   drev_ls3_clr    , // 0x33 : RWC : 1'b0
    output logic                   drev_ls2        , // 0x33 : RWC : 1'b0
    input  logic                   drev_ls2_clr    , // 0x33 : RWC : 1'b0
    output logic                   drev_ls1        , // 0x33 : RWC : 1'b0
    input  logic                   drev_ls1_clr    , // 0x33 : RWC : 1'b0
    output logic                   ds_hs3          , // 0x34 : RWC : 1'b0
    input  logic                   ds_hs3_clr      , // 0x34 : RWC : 1'b0
    output logic                   ds_hs2          , // 0x34 : RWC : 1'b0
    input  logic                   ds_hs2_clr      , // 0x34 : RWC : 1'b0
    output logic                   ds_hs1          , // 0x34 : RWC : 1'b0
    input  logic                   ds_hs1_clr      , // 0x34 : RWC : 1'b0
    output logic                   ds_ls3          , // 0x34 : RWC : 1'b0
    input  logic                   ds_ls3_clr      , // 0x34 : RWC : 1'b0
    output logic                   ds_ls2          , // 0x34 : RWC : 1'b0
    input  logic                   ds_ls2_clr      , // 0x34 : RWC : 1'b0
    output logic                   ds_ls1          , // 0x34 : RWC : 1'b0
    input  logic                   ds_ls1_clr      , // 0x34 : RWC : 1'b0
    output logic                   st_uv_vcc       , // 0x35 : RW  : 1'b0
    output logic                   st_scd_hs       , // 0x35 : RW  : 1'b0
    output logic                   st_scd_ls       , // 0x35 : RW  : 1'b0
    output logic                   st_uv_cb        , // 0x35 : RW  : 1'b0
    output logic                   st_hs           , // 0x35 : RWC : 1'b0
    input  logic                   st_hs_clr       , // 0x35 : RWC : 1'b0
    output logic                   st_ls           , // 0x35 : RWC : 1'b0
    input  logic                   st_ls_clr       , // 0x35 : RWC : 1'b0
    output logic                   en_op3_gt2      , // 0x36 : RW  : 1'b0
    output logic                   en_op3_gt1      , // 0x36 : RW  : 1'b0
    output logic                   en_op2_gt2      , // 0x36 : RW  : 1'b0
    output logic                   en_op2_gt1      , // 0x36 : RW  : 1'b0
    output logic                   en_op1_gt2      , // 0x36 : RW  : 1'b0
    output logic                   en_op1_gt1      , // 0x36 : RW  : 1'b0
    output logic                   en_vreg_op      , // 0x36 : RWC : 1'b0
    input  logic                   en_vreg_op_clr  , // 0x36 : RWC : 1'b0
    output logic                   dis_st          , // 0x37 : RW  : 1'b1
    output logic                   en_st           , // 0x37 : RW  : 1'b0
    input  logic                   norm_m          , // 0x40 : R   : 1'b0
    input  logic                   rect_m          , // 0x40 : R   : 1'b0
    input  logic                   err_m           , // 0x40 : R   : 1'b0
    input  logic                   soff_m          , // 0x40 : R   : 1'b0
    input  logic                   self_test_m     , // 0x40 : R   : 1'b0
    input  logic                   conf_lock       , // 0x40 : R   : 1'b0
    input  logic                   conf_m          , // 0x40 : R   : 1'b0
    input  logic                   idle_m          , // 0x40 : R   : 1'b0
    input  logic                   int12           , // 0x41 : RC  : 1'b0
    input  logic                   ext             , // 0x41 : RC  : 1'b0
    input  logic                   outp            , // 0x41 : RC  : 1'b0
    input  logic                   indiag          , // 0x41 : RC  : 1'b0
    input  logic                   sd              , // 0x41 : RC  : 1'b0
    input  logic                   scd             , // 0x41 : RC  : 1'b0
    input  logic                   op              , // 0x41 : RC  : 1'b0
    input  logic                   osf             , // 0x41 : RC  : 1'b0
    input  logic                   err_ot_w        , // 0x42 : RC  : 1'b0
    input  logic                   lfw             , // 0x42 : RC  : 1'b0
    input  logic                   ctrl_reg_invalid, // 0x42 : RC  : 1'b0
    input  logic                   gtm             , // 0x42 : R   : 1'b0
    input  logic                   apc_act         , // 0x42 : R   : 1'b0
    input  logic                   limp_on         , // 0x42 : R   : 1'b0
    input  logic                   rom             , // 0x42 : RC  : 1'b0
    input  logic                   err_uv_cb       , // 0x43 : RC  : 1'b0
    input  logic                   err_uv_reg5     , // 0x43 : RC  : 1'b0
    input  logic                   err_uv_reg6     , // 0x43 : RC  : 1'b0
    input  logic                   err_ov_reg6     , // 0x43 : RC  : 1'b0
    input  logic                   err_uv_reg4     , // 0x43 : RC  : 1'b0
    input  logic                   err_uv_vcc_rom  , // 0x43 : RC  : 1'b0
    input  logic                   err_ov_reg1     , // 0x43 : RC  : 1'b0
    input  logic                   err_ov_bs1      , // 0x44 : RC  : 1'b0
    input  logic                   err_ov_bs2      , // 0x44 : RC  : 1'b0
    input  logic                   err_ov_bs3      , // 0x44 : RC  : 1'b0
    input  logic                   err_cp1         , // 0x44 : RC  : 1'b0
    input  logic                   err_cp2         , // 0x44 : RC  : 1'b0
    input  logic                   err_uv_bs1      , // 0x44 : RC  : 1'b0
    input  logic                   err_uv_bs2      , // 0x44 : RC  : 1'b0
    input  logic                   err_uv_bs3      , // 0x44 : RC  : 1'b0
    input  logic                   err_ov_ld_vdh   , // 0x45 : RC  : 1'b0
    input  logic                   err_ov_vcc      , // 0x45 : RC  : 1'b0
    input  logic                   err_uv_vcc      , // 0x45 : RC  : 1'b0
    input  logic                   err_uv_vs       , // 0x45 : RC  : 1'b0
    input  logic                   err_ov_vs       , // 0x45 : RC  : 1'b0
    input  logic                   err_uv_vdh      , // 0x45 : RC  : 1'b0
    input  logic                   err_ov_vdh      , // 0x45 : RC  : 1'b0
    input  logic                   sd_ot           , // 0x46 : RC  : 1'b0
    input  logic                   sd_ov_vs        , // 0x46 : RC  : 1'b0
    input  logic                   sd_ov_vdh       , // 0x46 : RC  : 1'b0
    input  logic                   sd_uv_cb        , // 0x46 : RC  : 1'b0
    input  logic                   sd_clkfail      , // 0x46 : RC  : 1'b0
    input  logic                   sd_ov_cp        , // 0x46 : RC  : 1'b0
    input  logic                   sd_cp1          , // 0x46 : RC  : 1'b0
    input  logic                   sd_ddp_stuck    , // 0x46 : RC  : 1'b0
    input  logic                   err_scd_hs1     , // 0x47 : RC  : 1'b0
    input  logic                   err_scd_hs2     , // 0x47 : RC  : 1'b0
    input  logic                   err_scd_hs3     , // 0x47 : RC  : 1'b0
    input  logic                   err_scd_ls1     , // 0x47 : RC  : 1'b0
    input  logic                   err_scd_ls2     , // 0x47 : RC  : 1'b0
    input  logic                   err_scd_ls3     , // 0x47 : RC  : 1'b0
    input  logic                   err_ind_hs1     , // 0x48 : RC  : 1'b0
    input  logic                   err_ind_hs2     , // 0x48 : RC  : 1'b0
    input  logic                   err_ind_hs3     , // 0x48 : RC  : 1'b0
    input  logic                   err_ind_ls1     , // 0x48 : RC  : 1'b0
    input  logic                   err_ind_ls2     , // 0x48 : RC  : 1'b0
    input  logic                   err_ind_ls3     , // 0x48 : RC  : 1'b0
    input  logic                   err_osf_hs3     , // 0x49 : RC  : 1'b0
    input  logic                   err_osf_hs2     , // 0x49 : RC  : 1'b0
    input  logic                   err_osf_hs1     , // 0x49 : RC  : 1'b0
    input  logic                   err_osf_ls3     , // 0x49 : RC  : 1'b0
    input  logic                   err_osf_ls2     , // 0x49 : RC  : 1'b0
    input  logic                   err_osf_ls1     , // 0x49 : RC  : 1'b0
    input  logic                   conf_sig_invalid, // 0x4A : RC  : 1'b0
    input  logic                   conf_to         , // 0x4A : RC  : 1'b0
    input  logic                   spi_add_invalid , // 0x4A : RC  : 1'b0
    input  logic                   err_spi_crc     , // 0x4A : RC  : 1'b0
    input  logic                   err_spi_wd      , // 0x4A : RC  : 1'b0
    input  logic                   err_spi_to      , // 0x4A : RC  : 1'b0
    input  logic                   err_spi_frame   , // 0x4A : RC  : 1'b0
    input  logic                   err_op2_calib   , // 0x4B : RC  : 1'b0
    input  logic                   err_op2_ov      , // 0x4B : RC  : 1'b0
    input  logic                   err_op2_uv      , // 0x4B : RC  : 1'b0
    input  logic                   err_oc_op2      , // 0x4B : RC  : 1'b0
    input  logic                   err_op1_calib   , // 0x4B : RC  : 1'b0
    input  logic                   err_op1_ov      , // 0x4B : RC  : 1'b0
    input  logic                   err_op1_uv      , // 0x4B : RC  : 1'b0
    input  logic                   err_oc_op1      , // 0x4B : RC  : 1'b0
    input  logic                   err_op3_calib   , // 0x4C : RC  : 1'b0
    input  logic                   err_op3_ov      , // 0x4C : RC  : 1'b0
    input  logic                   err_op3_uv      , // 0x4C : RC  : 1'b0
    input  logic                   err_oc_op3      , // 0x4C : RC  : 1'b0
    input  logic                   err_outp_pfb3   , // 0x4D : RC  : 1'b0
    input  logic                   err_outp_pfb2   , // 0x4D : RC  : 1'b0
    input  logic                   err_outp_pfb1   , // 0x4D : RC  : 1'b0
    input  logic                   err_outp_miso   , // 0x4D : RC  : 1'b0
    input  logic                   err_outp_errn   , // 0x4D : RC  : 1'b0
    input  logic            [7:0]  dsm_ls1         , // 0x4E : R   : 8'b00000000
    input  logic            [7:0]  dsm_ls2         , // 0x4F : R   : 8'b00000000
    input  logic            [7:0]  dsm_ls3         , // 0x50 : R   : 8'b00000000
    input  logic            [7:0]  dsm_hs1         , // 0x51 : R   : 8'b00000000
    input  logic            [7:0]  dsm_hs2         , // 0x52 : R   : 8'b00000000
    input  logic            [7:0]  dsm_hs3         , // 0x53 : R   : 8'b00000000
    input  logic            [7:0]  rdm_ls1         , // 0x54 : R   : 8'b00000000
    input  logic            [7:0]  rdm_ls2         , // 0x55 : R   : 8'b00000000
    input  logic            [7:0]  rdm_ls3         , // 0x56 : R   : 8'b00000000
    input  logic            [7:0]  rdm_hs1         , // 0x57 : R   : 8'b00000000
    input  logic            [7:0]  rdm_hs2         , // 0x58 : R   : 8'b00000000
    input  logic            [7:0]  rdm_hs3         , // 0x59 : R   : 8'b00000000
    input  logic            [7:0]  temp_ls1        , // 0x5A : R   : 8'b00000000
    input  logic            [7:0]  temp_ls2        , // 0x5B : R   : 8'b00000000
    input  logic            [7:0]  temp_ls3        , // 0x5C : R   : 8'b00000000
    input  logic            [7:0]  temp_hs1        , // 0x5D : R   : 8'b00000000
    input  logic            [7:0]  temp_hs2        , // 0x5E : R   : 8'b00000000
    input  logic            [7:0]  temp_hs3        , // 0x5F : R   : 8'b00000000
    input  logic            [4:0]  wwlc            , // 0x60 : R   : 5'b00000
    input  logic            [7:0]  cc_lowb         , // 0x61 : R   : 8'b00000000
    input  logic            [7:0]  cc_medb         , // 0x62 : R   : 8'b00000000
    input  logic            [7:0]  cc_highb        , // 0x63 : R   : 8'b00000000
    input  logic            [7:0]  res_vcc         , // 0x64 : R   : 8'b00000000
    input  logic            [7:0]  res_cb          , // 0x65 : R   : 8'b00000000
    input  logic            [7:0]  res_vs          , // 0x66 : R   : 8'b00000000
    input  logic            [7:0]  res_vdh         , // 0x67 : R   : 8'b00000000
    output logic                   frame_addrbit7  , // 0x69 : RW  : 1'b0
    output logic            [1:0]  soft_addrbit7_en, // 0x69 : RW  : 2'b00
    input  logic                   page1_st_0x7f   , // 0x69 : R   : 1'b0
    input  logic                   page1_unlocked_i, // from spi_page_ctrl: enable write permission
    input  logic                   page0_set_i     , // from spi_page_ctrl: page-0 return event
    input  logic                   frame_addr_en_i , // planned from OTP decode: frame address mode write permission
    input  logic                   clk_i           ,
    input  logic                   rst_n_i         ,
           reg_bus_if.slave        reg_bus
);

// Internal field declarations
logic [7:0]      crc;
logic [1:0]      fm_6_rsc_7_6;
logic            int12_rc;
logic            ext_rc;
logic            outp_rc;
logic            indiag_rc;
logic            sd_rc;
logic            scd_rc;
logic            op_rc;
logic            osf_rc;
logic            err_ot_w_rc;
logic            lfw_rc;
logic            ctrl_reg_invalid_rc;
logic            rom_rc;
logic            err_uv_cb_rc;
logic            err_uv_reg5_rc;
logic            err_uv_reg6_rc;
logic            err_ov_reg6_rc;
logic            err_uv_reg4_rc;
logic            err_uv_vcc_rom_rc;
logic            err_ov_reg1_rc;
logic            err_ov_bs1_rc;
logic            err_ov_bs2_rc;
logic            err_ov_bs3_rc;
logic            err_cp1_rc;
logic            err_cp2_rc;
logic            err_uv_bs1_rc;
logic            err_uv_bs2_rc;
logic            err_uv_bs3_rc;
logic            err_ov_ld_vdh_rc;
logic            err_ov_vcc_rc;
logic            err_uv_vcc_rc;
logic            err_uv_vs_rc;
logic            err_ov_vs_rc;
logic            err_uv_vdh_rc;
logic            err_ov_vdh_rc;
logic            sd_ot_rc;
logic            sd_ov_vs_rc;
logic            sd_ov_vdh_rc;
logic            sd_uv_cb_rc;
logic            sd_clkfail_rc;
logic            sd_ov_cp_rc;
logic            sd_cp1_rc;
logic            sd_ddp_stuck_rc;
logic            err_scd_hs1_rc;
logic            err_scd_hs2_rc;
logic            err_scd_hs3_rc;
logic            err_scd_ls1_rc;
logic            err_scd_ls2_rc;
logic            err_scd_ls3_rc;
logic            err_ind_hs1_rc;
logic            err_ind_hs2_rc;
logic            err_ind_hs3_rc;
logic            err_ind_ls1_rc;
logic            err_ind_ls2_rc;
logic            err_ind_ls3_rc;
logic            err_osf_hs3_rc;
logic            err_osf_hs2_rc;
logic            err_osf_hs1_rc;
logic            err_osf_ls3_rc;
logic            err_osf_ls2_rc;
logic            err_osf_ls1_rc;
logic            conf_sig_invalid_rc;
logic            conf_to_rc;
logic            spi_add_invalid_rc;
logic            err_spi_crc_rc;
logic            err_spi_wd_rc;
logic            err_spi_to_rc;
logic            err_spi_frame_rc;
logic            err_op2_calib_rc;
logic            err_op2_ov_rc;
logic            err_op2_uv_rc;
logic            err_oc_op2_rc;
logic            err_op1_calib_rc;
logic            err_op1_ov_rc;
logic            err_op1_uv_rc;
logic            err_oc_op1_rc;
logic            err_op3_calib_rc;
logic            err_op3_ov_rc;
logic            err_op3_uv_rc;
logic            err_oc_op3_rc;
logic            err_outp_pfb3_rc;
logic            err_outp_pfb2_rc;
logic            err_outp_pfb1_rc;
logic            err_outp_miso_rc;
logic            err_outp_errn_rc;
logic [7:0]      user_reg;
logic [3:0]      soft_addrbit7_password;

// ILB request decode
logic       addr_hit;
logic [7:0] read_data;

wire [7:0]  wr_addr = reg_bus.reg_addr;
wire [7:0]  rd_addr = reg_bus.reg_addr;
wire [7:0]  wr_data = reg_bus.reg_wdata;
wire        wr_en   = reg_bus.reg_ready && !reg_bus.reg_error && reg_bus.reg_write;
wire        rd_en   = reg_bus.reg_ready && !reg_bus.reg_error && !reg_bus.reg_write;

assign reg_bus.reg_ready = reg_bus.reg_req   && reg_bus.reg_sel;
assign reg_bus.reg_error = reg_bus.reg_ready && !addr_hit;

// Register addresses
localparam logic [7:0] ADDR_CONF_SIG    = 8'h00;
localparam logic [7:0] ADDR_CONF_GEN_1  = 8'h01;
localparam logic [7:0] ADDR_CONF_GEN_2  = 8'h02;
localparam logic [7:0] ADDR_CONF_GEN_3  = 8'h03;
localparam logic [7:0] ADDR_CONF_WWD    = 8'h04;
localparam logic [7:0] ADDR_TL_VS       = 8'h05;
localparam logic [7:0] ADDR_TL_VDH      = 8'h06;
localparam logic [7:0] ADDR_TL_CBVCC    = 8'h07;
localparam logic [7:0] ADDR_FM_1        = 8'h08;
localparam logic [7:0] ADDR_FM_2        = 8'h09;
localparam logic [7:0] ADDR_FM_3        = 8'h0a;
localparam logic [7:0] ADDR_FM_4        = 8'h0b;
localparam logic [7:0] ADDR_FM_5        = 8'h0c;
localparam logic [7:0] ADDR_DT_HS       = 8'h0d;
localparam logic [7:0] ADDR_DT_LS       = 8'h0e;
localparam logic [7:0] ADDR_FT_1        = 8'h0f;
localparam logic [7:0] ADDR_FT_2        = 8'h10;
localparam logic [7:0] ADDR_FT_3        = 8'h11;
localparam logic [7:0] ADDR_FT_4        = 8'h12;
localparam logic [7:0] ADDR_FM_6        = 8'h13;
localparam logic [7:0] ADDR_OP_GAIN_1   = 8'h20;
localparam logic [7:0] ADDR_OP_GAIN_2   = 8'h21;
localparam logic [7:0] ADDR_OP_GAIN_3   = 8'h22;
localparam logic [7:0] ADDR_OP_0CL      = 8'h23;
localparam logic [7:0] ADDR_OP_CON      = 8'h24;
localparam logic [7:0] ADDR_SC_LS_1     = 8'h25;
localparam logic [7:0] ADDR_SC_LS_2     = 8'h26;
localparam logic [7:0] ADDR_SC_LS_3     = 8'h27;
localparam logic [7:0] ADDR_SC_HS_1     = 8'h28;
localparam logic [7:0] ADDR_SC_HS_2     = 8'h29;
localparam logic [7:0] ADDR_SC_HS_3     = 8'h2a;
localparam logic [7:0] ADDR_LI_CTR      = 8'h2b;
localparam logic [7:0] ADDR_MISC_CTR    = 8'h2c;
localparam logic [7:0] ADDR_ART_TLP     = 8'h2d;
localparam logic [7:0] ADDR_ART_TLA     = 8'h2e;
localparam logic [7:0] ADDR_ART_FI      = 8'h2f;
localparam logic [7:0] ADDR_ART_ACC     = 8'h30;
localparam logic [7:0] ADDR_ART_ENTRY   = 8'h31;
localparam logic [7:0] ADDR_NOP         = 8'h32;
localparam logic [7:0] ADDR_DREV_MARK   = 8'h33;
localparam logic [7:0] ADDR_DS_MARK     = 8'h34;
localparam logic [7:0] ADDR_SEL_ST_1    = 8'h35;
localparam logic [7:0] ADDR_SEL_ST_2    = 8'h36;
localparam logic [7:0] ADDR_EN_ST       = 8'h37;
localparam logic [7:0] ADDR_OM_OVER     = 8'h40;
localparam logic [7:0] ADDR_ERR_OVER    = 8'h41;
localparam logic [7:0] ADDR_SER         = 8'h42;
localparam logic [7:0] ADDR_ERR_I_1     = 8'h43;
localparam logic [7:0] ADDR_ERR_I_2     = 8'h44;
localparam logic [7:0] ADDR_ERR_E       = 8'h45;
localparam logic [7:0] ADDR_ERR_SD      = 8'h46;
localparam logic [7:0] ADDR_ERR_SCD     = 8'h47;
localparam logic [7:0] ADDR_ERR_INDIAG  = 8'h48;
localparam logic [7:0] ADDR_ERR_OSF     = 8'h49;
localparam logic [7:0] ADDR_ERR_SPICONF = 8'h4a;
localparam logic [7:0] ADDR_ERR_OP_12   = 8'h4b;
localparam logic [7:0] ADDR_ERR_OP_3    = 8'h4c;
localparam logic [7:0] ADDR_ERR_OUTP    = 8'h4d;
localparam logic [7:0] ADDR_DSM_LS1     = 8'h4e;
localparam logic [7:0] ADDR_DSM_LS2     = 8'h4f;
localparam logic [7:0] ADDR_DSM_LS3     = 8'h50;
localparam logic [7:0] ADDR_DSM_HS1     = 8'h51;
localparam logic [7:0] ADDR_DSM_HS2     = 8'h52;
localparam logic [7:0] ADDR_DSM_HS3     = 8'h53;
localparam logic [7:0] ADDR_RDM_LS1     = 8'h54;
localparam logic [7:0] ADDR_RDM_LS2     = 8'h55;
localparam logic [7:0] ADDR_RDM_LS3     = 8'h56;
localparam logic [7:0] ADDR_RDM_HS1     = 8'h57;
localparam logic [7:0] ADDR_RDM_HS2     = 8'h58;
localparam logic [7:0] ADDR_RDM_HS3     = 8'h59;
localparam logic [7:0] ADDR_TEMP_LS1    = 8'h5a;
localparam logic [7:0] ADDR_TEMP_LS2    = 8'h5b;
localparam logic [7:0] ADDR_TEMP_LS3    = 8'h5c;
localparam logic [7:0] ADDR_TEMP_HS1    = 8'h5d;
localparam logic [7:0] ADDR_TEMP_HS2    = 8'h5e;
localparam logic [7:0] ADDR_TEMP_HS3    = 8'h5f;
localparam logic [7:0] ADDR_WWLC        = 8'h60;
localparam logic [7:0] ADDR_RES_CC1     = 8'h61;
localparam logic [7:0] ADDR_RES_CC2     = 8'h62;
localparam logic [7:0] ADDR_RES_CC3     = 8'h63;
localparam logic [7:0] ADDR_RES_VCC     = 8'h64;
localparam logic [7:0] ADDR_RES_CB      = 8'h65;
localparam logic [7:0] ADDR_RES_VS      = 8'h66;
localparam logic [7:0] ADDR_RES_VDH     = 8'h67;
localparam logic [7:0] ADDR_USER_REG    = 8'h68;
localparam logic [7:0] ADDR_PAGE1_EN    = 8'h69;

// Register declarations
wire [7:0] conf_sig_reg   ; // 0x00
wire [7:0] conf_gen_1_reg ; // 0x01
wire [7:0] conf_gen_2_reg ; // 0x02
wire [7:0] conf_gen_3_reg ; // 0x03
wire [7:0] conf_wwd_reg   ; // 0x04
wire [7:0] tl_vs_reg      ; // 0x05
wire [7:0] tl_vdh_reg     ; // 0x06
wire [7:0] tl_cbvcc_reg   ; // 0x07
wire [7:0] fm_1_reg       ; // 0x08
wire [7:0] fm_2_reg       ; // 0x09
wire [7:0] fm_3_reg       ; // 0x0A
wire [7:0] fm_4_reg       ; // 0x0B
wire [7:0] fm_5_reg       ; // 0x0C
wire [7:0] dt_hs_reg      ; // 0x0D
wire [7:0] dt_ls_reg      ; // 0x0E
wire [7:0] ft_1_reg       ; // 0x0F
wire [7:0] ft_2_reg       ; // 0x10
wire [7:0] ft_3_reg       ; // 0x11
wire [7:0] ft_4_reg       ; // 0x12
wire [7:0] fm_6_reg       ; // 0x13
wire [7:0] op_gain_1_reg  ; // 0x20
wire [7:0] op_gain_2_reg  ; // 0x21
wire [7:0] op_gain_3_reg  ; // 0x22
wire [7:0] op_0cl_reg     ; // 0x23
wire [7:0] op_con_reg     ; // 0x24
wire [7:0] sc_ls_1_reg    ; // 0x25
wire [7:0] sc_ls_2_reg    ; // 0x26
wire [7:0] sc_ls_3_reg    ; // 0x27
wire [7:0] sc_hs_1_reg    ; // 0x28
wire [7:0] sc_hs_2_reg    ; // 0x29
wire [7:0] sc_hs_3_reg    ; // 0x2A
wire [7:0] li_ctr_reg     ; // 0x2B
wire [7:0] misc_ctr_reg   ; // 0x2C
wire [7:0] art_tlp_reg    ; // 0x2D
wire [7:0] art_tla_reg    ; // 0x2E
wire [7:0] art_fi_reg     ; // 0x2F
wire [7:0] art_acc_reg    ; // 0x30
wire [7:0] art_entry_reg  ; // 0x31
wire [7:0] nop_reg        ; // 0x32
wire [7:0] drev_mark_reg  ; // 0x33
wire [7:0] ds_mark_reg    ; // 0x34
wire [7:0] sel_st_1_reg   ; // 0x35
wire [7:0] sel_st_2_reg   ; // 0x36
wire [7:0] en_st_reg      ; // 0x37
wire [7:0] om_over_reg    ; // 0x40
wire [7:0] err_over_reg   ; // 0x41
wire [7:0] ser_reg        ; // 0x42
wire [7:0] err_i_1_reg    ; // 0x43
wire [7:0] err_i_2_reg    ; // 0x44
wire [7:0] err_e_reg      ; // 0x45
wire [7:0] err_sd_reg     ; // 0x46
wire [7:0] err_scd_reg    ; // 0x47
wire [7:0] err_indiag_reg ; // 0x48
wire [7:0] err_osf_reg    ; // 0x49
wire [7:0] err_spiconf_reg; // 0x4A
wire [7:0] err_op_12_reg  ; // 0x4B
wire [7:0] err_op_3_reg   ; // 0x4C
wire [7:0] err_outp_reg   ; // 0x4D
wire [7:0] dsm_ls1_reg    ; // 0x4E
wire [7:0] dsm_ls2_reg    ; // 0x4F
wire [7:0] dsm_ls3_reg    ; // 0x50
wire [7:0] dsm_hs1_reg    ; // 0x51
wire [7:0] dsm_hs2_reg    ; // 0x52
wire [7:0] dsm_hs3_reg    ; // 0x53
wire [7:0] rdm_ls1_reg    ; // 0x54
wire [7:0] rdm_ls2_reg    ; // 0x55
wire [7:0] rdm_ls3_reg    ; // 0x56
wire [7:0] rdm_hs1_reg    ; // 0x57
wire [7:0] rdm_hs2_reg    ; // 0x58
wire [7:0] rdm_hs3_reg    ; // 0x59
wire [7:0] temp_ls1_reg   ; // 0x5A
wire [7:0] temp_ls2_reg   ; // 0x5B
wire [7:0] temp_ls3_reg   ; // 0x5C
wire [7:0] temp_hs1_reg   ; // 0x5D
wire [7:0] temp_hs2_reg   ; // 0x5E
wire [7:0] temp_hs3_reg   ; // 0x5F
wire [7:0] wwlc_reg       ; // 0x60
wire [7:0] res_cc1_reg    ; // 0x61
wire [7:0] res_cc2_reg    ; // 0x62
wire [7:0] res_cc3_reg    ; // 0x63
wire [7:0] res_vcc_reg    ; // 0x64
wire [7:0] res_cb_reg     ; // 0x65
wire [7:0] res_vs_reg     ; // 0x66
wire [7:0] res_vdh_reg    ; // 0x67
wire [7:0] user_reg_reg   ; // 0x68
wire [7:0] page1_en_reg   ; // 0x69

// Register write/read enable logic
wire conf_sig_wr     = (wr_addr == ADDR_CONF_SIG   ) && wr_en;
wire conf_gen_1_wr   = (wr_addr == ADDR_CONF_GEN_1 ) && wr_en;
wire conf_gen_2_wr   = (wr_addr == ADDR_CONF_GEN_2 ) && wr_en;
wire conf_gen_3_wr   = (wr_addr == ADDR_CONF_GEN_3 ) && wr_en;
wire conf_wwd_wr     = (wr_addr == ADDR_CONF_WWD   ) && wr_en;
wire tl_vs_wr        = (wr_addr == ADDR_TL_VS      ) && wr_en;
wire tl_vdh_wr       = (wr_addr == ADDR_TL_VDH     ) && wr_en;
wire tl_cbvcc_wr     = (wr_addr == ADDR_TL_CBVCC   ) && wr_en;
wire fm_1_wr         = (wr_addr == ADDR_FM_1       ) && wr_en;
wire fm_2_wr         = (wr_addr == ADDR_FM_2       ) && wr_en;
wire fm_3_wr         = (wr_addr == ADDR_FM_3       ) && wr_en;
wire fm_4_wr         = (wr_addr == ADDR_FM_4       ) && wr_en;
wire fm_5_wr         = (wr_addr == ADDR_FM_5       ) && wr_en;
wire dt_hs_wr        = (wr_addr == ADDR_DT_HS      ) && wr_en;
wire dt_ls_wr        = (wr_addr == ADDR_DT_LS      ) && wr_en;
wire ft_1_wr         = (wr_addr == ADDR_FT_1       ) && wr_en;
wire ft_2_wr         = (wr_addr == ADDR_FT_2       ) && wr_en;
wire ft_3_wr         = (wr_addr == ADDR_FT_3       ) && wr_en;
wire ft_4_wr         = (wr_addr == ADDR_FT_4       ) && wr_en;
wire fm_6_wr         = (wr_addr == ADDR_FM_6       ) && wr_en;
wire op_gain_1_wr    = (wr_addr == ADDR_OP_GAIN_1  ) && wr_en;
wire op_gain_2_wr    = (wr_addr == ADDR_OP_GAIN_2  ) && wr_en;
wire op_gain_3_wr    = (wr_addr == ADDR_OP_GAIN_3  ) && wr_en;
wire op_0cl_wr       = (wr_addr == ADDR_OP_0CL     ) && wr_en;
wire op_con_wr       = (wr_addr == ADDR_OP_CON     ) && wr_en;
wire sc_ls_1_wr      = (wr_addr == ADDR_SC_LS_1    ) && wr_en;
wire sc_ls_2_wr      = (wr_addr == ADDR_SC_LS_2    ) && wr_en;
wire sc_ls_3_wr      = (wr_addr == ADDR_SC_LS_3    ) && wr_en;
wire sc_hs_1_wr      = (wr_addr == ADDR_SC_HS_1    ) && wr_en;
wire sc_hs_2_wr      = (wr_addr == ADDR_SC_HS_2    ) && wr_en;
wire sc_hs_3_wr      = (wr_addr == ADDR_SC_HS_3    ) && wr_en;
wire li_ctr_wr       = (wr_addr == ADDR_LI_CTR     ) && wr_en;
wire misc_ctr_wr     = (wr_addr == ADDR_MISC_CTR   ) && wr_en;
wire art_tlp_wr      = (wr_addr == ADDR_ART_TLP    ) && wr_en;
wire art_tla_wr      = (wr_addr == ADDR_ART_TLA    ) && wr_en;
wire art_fi_wr       = (wr_addr == ADDR_ART_FI     ) && wr_en;
wire art_acc_wr      = (wr_addr == ADDR_ART_ACC    ) && wr_en;
wire art_entry_wr    = (wr_addr == ADDR_ART_ENTRY  ) && wr_en;
wire nop_wr          = (wr_addr == ADDR_NOP        ) && wr_en;
wire drev_mark_wr    = (wr_addr == ADDR_DREV_MARK  ) && wr_en;
wire ds_mark_wr      = (wr_addr == ADDR_DS_MARK    ) && wr_en;
wire sel_st_1_wr     = (wr_addr == ADDR_SEL_ST_1   ) && wr_en;
wire sel_st_2_wr     = (wr_addr == ADDR_SEL_ST_2   ) && wr_en;
wire en_st_wr        = (wr_addr == ADDR_EN_ST      ) && wr_en;
wire err_over_rd     = (rd_addr == ADDR_ERR_OVER   ) && rd_en;
wire ser_rd          = (rd_addr == ADDR_SER        ) && rd_en;
wire err_i_1_rd      = (rd_addr == ADDR_ERR_I_1    ) && rd_en;
wire err_i_2_rd      = (rd_addr == ADDR_ERR_I_2    ) && rd_en;
wire err_e_rd        = (rd_addr == ADDR_ERR_E      ) && rd_en;
wire err_sd_rd       = (rd_addr == ADDR_ERR_SD     ) && rd_en;
wire err_scd_rd      = (rd_addr == ADDR_ERR_SCD    ) && rd_en;
wire err_indiag_rd   = (rd_addr == ADDR_ERR_INDIAG ) && rd_en;
wire err_osf_rd      = (rd_addr == ADDR_ERR_OSF    ) && rd_en;
wire err_spiconf_rd  = (rd_addr == ADDR_ERR_SPICONF) && rd_en;
wire err_op_12_rd    = (rd_addr == ADDR_ERR_OP_12  ) && rd_en;
wire err_op_3_rd     = (rd_addr == ADDR_ERR_OP_3   ) && rd_en;
wire err_outp_rd     = (rd_addr == ADDR_ERR_OUTP   ) && rd_en;
wire user_reg_wr     = (wr_addr == ADDR_USER_REG   ) && wr_en;
wire page1_en_wr     = (wr_addr == ADDR_PAGE1_EN   ) && wr_en;

////////////// conf_sig register block (0x00) ///////////////
/* type: RMW; addr: 0x00; bitposition: 0; size: 8
CRC8 Signature Byte:
10111010B , CRC8 for default configuration register values
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H00_CONF_SIGXCRC
    if (!rst_n_i)
        crc <= #UDLY 8'b10111010;
    else if (conf_sig_wr && conf_m)
        crc <= #UDLY wr_data[7:0];
end


////////////// conf_gen_1 register block (0x01) ///////////////
/* type: RMW; addr: 0x01; bitposition: 5; size: 3
Overtemperature Detection Threshold
111B , 125°C
110B , 130°C
101B , 135°C
100B , 140°C (default)
011B , 145°C
010B , 150°C
001B , 155°C
000B , 160°C
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XTL_OT_W
    if (!rst_n_i)
        tl_ot_w <= #UDLY 3'b100;
    else if (conf_gen_1_wr && conf_m)
        tl_ot_w <= #UDLY wr_data[7:5];
end

/* type: RMW; addr: 0x01; bitposition: 4; size: 1
Input Pattern Supervision
1B , Enabled
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XIN_DIAG_ACT
    if (!rst_n_i)
        in_diag_act <= #UDLY 1'b0;
    else if (conf_gen_1_wr && conf_m)
        in_diag_act <= #UDLY wr_data[4];
end

/* type: RMW; addr: 0x01; bitposition: 3; size: 1
SPI Window Watchdog
1B , Enabled
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XSPI_WWD_ACT
    if (!rst_n_i)
        spi_wwd_act <= #UDLY 1'b0;
    else if (conf_gen_1_wr && conf_m)
        spi_wwd_act <= #UDLY wr_data[3];
end

/* type: RMW; addr: 0x01; bitposition: 2; size: 1
Limp Home Mode Activation
1B , Enabled
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XLIMP_ACT
    if (!rst_n_i)
        limp_act <= #UDLY 1'b0;
    else if (conf_gen_1_wr && conf_m)
        limp_act <= #UDLY wr_data[2];
end

/* type: RMW; addr: 0x01; bitposition: 1; size: 1
VCC Supervision
1B , Disabled
0B , Enabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XVCC_SUP_OFF
    if (!rst_n_i)
        vcc_sup_off <= #UDLY 1'b0;
    else if (conf_gen_1_wr && conf_m)
        vcc_sup_off <= #UDLY wr_data[1];
end

/* type: RMW; addr: 0x01; bitposition: 0; size: 1
VCC Monitoring Threshold
1B , 5V selected as VCC supply voltage
0B , 3.3V selected as VCC supply voltage (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H01_CONF_GEN_1XVCC_SELECT
    if (!rst_n_i)
        vcc_select <= #UDLY 1'b0;
    else if (conf_gen_1_wr && conf_m)
        vcc_select <= #UDLY wr_data[0];
end


////////////// conf_gen_2 register block (0x02) ///////////////
/* type: RMW; addr: 0x02; bitposition: 7; size: 1
Threshold Level Overcurrent Detection Current Sense  Amplifiers
1B , 3.3V Overcurrent Detection Threshold
0B , 5V Overcurrent Detection Threshold (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XTL_OC_OP
    if (!rst_n_i)
        tl_oc_op <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        tl_oc_op <= #UDLY wr_data[7];
end

/* type: RMW; addr: 0x02; bitposition: 6; size: 1
Disable Overvoltage Detection of High-side Buffer Capacitors
1B , OV BSx disabled
0B , OV BSx enabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XDIS_OV_BH
    if (!rst_n_i)
        dis_ov_bh <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        dis_ov_bh <= #UDLY wr_data[6];
end

/* type: RMW; addr: 0x02; bitposition: 5; size: 1
Disable Load Dump Overvoltage Detection at pin VDHP
1B , OV LD disabled
0B , OV LD enabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XDIS_OV_LD_VDH
    if (!rst_n_i)
        dis_ov_ld_vdh <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        dis_ov_ld_vdh <= #UDLY wr_data[5];
end

/* type: RMW; addr: 0x02; bitposition: 4; size: 1
Disable Shutdown at VDHP
1B , OV SD VDHP disabled
0B , OV SD VDHP enabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XDIS_SD_VDH
    if (!rst_n_i)
        dis_sd_vdh <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        dis_sd_vdh <= #UDLY wr_data[4];
end

/* type: RMW; addr: 0x02; bitposition: 3; size: 1
Enable 3 VDHx sense pins
1B , 3 VDH sense pins and 1 VDHP power pin enabled
0B , 1 VDHP pin selected (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XEN_VDH3
    if (!rst_n_i)
        en_vdh3 <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        en_vdh3 <= #UDLY wr_data[3];
end

/* type: RMW; addr: 0x02; bitposition: 2; size: 1
Enable Current Sense Amplifier 3
1B , Current Sense Amplifier 3 enabled
0B , Current Sense Amplifier 3 deactivated (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XEN_OP3
    if (!rst_n_i)
        en_op3 <= #UDLY 1'b0;
    else if (conf_gen_2_wr && conf_m)
        en_op3 <= #UDLY wr_data[2];
end

/* type: RMW; addr: 0x02; bitposition: 1; size: 1
Enable Current Sense Amplifier 2
-1B , Current Sense Amplifier 2 enabled (default)
-0B , Current Sense Amplifier 2 deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XEN_OP2
    if (!rst_n_i)
        en_op2 <= #UDLY 1'b1;
    else if (conf_gen_2_wr && conf_m)
        en_op2 <= #UDLY wr_data[1];
end

/* type: RMW; addr: 0x02; bitposition: 0; size: 1
Enable Current Sense Amplifier 1 and Reference Output
-1B , Current Sense Amplifier 1 and Reference Output Buffer enabled (default)
-0B , Current Sense Amplifier 1 and Reference Output Buffer deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H02_CONF_GEN_2XEN_OP1
    if (!rst_n_i)
        en_op1 <= #UDLY 1'b1;
    else if (conf_gen_2_wr && conf_m)
        en_op1 <= #UDLY wr_data[0];
end


////////////// conf_gen_3 register block (0x03) ///////////////
// conf_gen_3 [7] reserved, reset 1'b0
/* type: RMW; addr: 0x03; bitposition: 6; size: 1
Enable ART pin
1B , ART pin enabled; APC disabled
0B , APC pin enabled; ART disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H03_CONF_GEN_3XEN_ART
    if (!rst_n_i)
        en_art <= #UDLY 1'b0;
    else if (conf_gen_3_wr && conf_m)
        en_art <= #UDLY wr_data[6];
end

/* type: RMW; addr: 0x03; bitposition: 3; size: 3
Timing Activation of Active Phase Cut Off (APC)
111B , 100 ms
110B , 75 ms
101B , 50 ms
100B , 30 ms
011B , 20 ms (default)
010B , 10 ms
001B , 5 ms
000B , 0 ms
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H03_CONF_GEN_3XAPC_TACT
    if (!rst_n_i)
        apc_tact <= #UDLY 3'b011;
    else if (conf_gen_3_wr && conf_m)
        apc_tact <= #UDLY wr_data[5:3];
end

/* type: RMW; addr: 0x03; bitposition: 1; size: 2
Active Phase Cut Off (APC) Output Signal Configuration
11B , Reserved
10B , Active stuck - oscillating in normal mode (default)
01B , Active high
00B , Active low
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H03_CONF_GEN_3XAPC_CONF
    if (!rst_n_i)
        apc_conf <= #UDLY 2'b10;
    else if (conf_gen_3_wr && conf_m)
        apc_conf <= #UDLY wr_data[2:1];
end

/* type: RMW; addr: 0x03; bitposition: 0; size: 1
Failure Behavior of Short Circuit Detection in ART Mode
1B , ARE - Short Circuit Detection and output stages deactivated
with auto restart
0B , ARE - Short Circuit Detection only (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H03_CONF_GEN_3XART_SCD
    if (!rst_n_i)
        art_scd <= #UDLY 1'b0;
    else if (conf_gen_3_wr && conf_m)
        art_scd <= #UDLY wr_data[0];
end


////////////// conf_wwd register block (0x04) ///////////////
/* type: RMW; addr: 0x04; bitposition: 5; size: 3
Loop Counter of Window Watchdog (increment 2; decrement
1)
111B , 16
110B , 14
101B , 12
100B , 10
011B , 8
010B , 6 (default)
001B , 4
000B , 2
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H04_CONF_WWDXWWD_COUNT
    if (!rst_n_i)
        wwd_count <= #UDLY 3'b010;
    else if (conf_wwd_wr && conf_m)
        wwd_count <= #UDLY wr_data[7:5];
end

/* type: RMW; addr: 0x04; bitposition: 2; size: 3
Ratio between Locked and Evaluation Window
111B , 95%
110B , 92%
101B , 90% (default)
100B , 80%
011B , 75%
010B , 70%
001B , 60%
000B , 50%
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H04_CONF_WWDXWWD_RATIO
    if (!rst_n_i)
        wwd_ratio <= #UDLY 3'b101;
    else if (conf_wwd_wr && conf_m)
        wwd_ratio <= #UDLY wr_data[4:2];
end

/* type: RMW; addr: 0x04; bitposition: 0; size: 2
Period of Window Watchdog
11B , 10 ms
10B , 5 ms (default)
01B , 2 ms
00B , 1 ms
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H04_CONF_WWDXWWD_TP
    if (!rst_n_i)
        wwd_tp <= #UDLY 2'b10;
    else if (conf_wwd_wr && conf_m)
        wwd_tp <= #UDLY wr_data[1:0];
end


////////////// tl_vs register block (0x05) ///////////////
/* type: RMW; addr: 0x05; bitposition: 4; size: 4
Vs Overvoltage Threshold
1111B , 59.77 V
1110B , 57.94 V
1101B , 56.11 V
1100B , 53.97 V
1011B , 52.14 V
1010B , 50.01 V
1001B , 48.18 V
1000B , 43.91 V
0111B , 39.95 V
0110B , 35.98 V
0101B , 34.15 V
0100B , 32.02 V
0011B , 28.05 V
0010B , 24.09 V
0001B , 20.13 V
0000B , 18.00 V (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H05_TL_VSXTL_OV_VS
    if (!rst_n_i)
        tl_ov_vs <= #UDLY 4'b0000;
    else if (tl_vs_wr && conf_m)
        tl_ov_vs <= #UDLY wr_data[7:4];
end

/* type: RMW; addr: 0x05; bitposition: 0; size: 4
Vs Undervoltage Threshold
1111B , 9.45 V
1110B , 9.15 V
1101B , 8.84 V
1100B , 8.54 V
1011B , 8.23 V
1010B , 7.93 V
1001B , 7.62 V
1000B , 7.32 V
0111B , 7.01 V (default)
0110B , 6.71 V
0101B , 6.40 V
0100B , 6.10 V
0011B , 5.79 V
0010B , 5.49 V
0001B , 5.18 V
0000B , 4.88 V
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H05_TL_VSXTL_UV_VS
    if (!rst_n_i)
        tl_uv_vs <= #UDLY 4'b0111;
    else if (tl_vs_wr && conf_m)
        tl_uv_vs <= #UDLY wr_data[3:0];
end


////////////// tl_vdh register block (0x06) ///////////////
/* type: RMW; addr: 0x06; bitposition: 4; size: 4
VDHP Overvoltage Threshold
1111B , 75.02 V
1110B , 70.14 V
1101B , 64.95 V
1100B , 60.07 V
1011B , 57.94 V
1010B , 56.11 V (default)
1001B , 53.97 V
1000B , 50.01 V
0111B , 48.18 V
0110B , 39.95 V
0101B , 35.98 V
0100B , 32.02 V
0011B , 28.05 V
0010B , 24.09 V
0001B , 20.13 V
0000B , 18.00 V
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H06_TL_VDHXTL_OV_VDH
    if (!rst_n_i)
        tl_ov_vdh <= #UDLY 4'b1010;
    else if (tl_vdh_wr && conf_m)
        tl_ov_vdh <= #UDLY wr_data[7:4];
end

/* type: RMW; addr: 0x06; bitposition: 0; size: 4
VDHP Undervoltage Threshold
1111B , 39.95 V
1110B , 35.07 V
1101B , 29.88 V
1100B , 21.96 V
1011B , 20.13 V
1010B , 17.99 V
1001B , 11.89 V
1000B , 10.98 V
0111B , 10.06 V
0110B , 9.15 V
0101B , 7.93 V
0100B , 7.01 V
0011B , 6.10 V
0010B , 5.49 V
0001B , 4.88 V
0000B , 3.96 V (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H06_TL_VDHXTL_UV_VDH
    if (!rst_n_i)
        tl_uv_vdh <= #UDLY 4'b0000;
    else if (tl_vdh_wr && conf_m)
        tl_uv_vdh <= #UDLY wr_data[3:0];
end


////////////// tl_cbvcc register block (0x07) ///////////////
/* type: RMW; addr: 0x07; bitposition: 4; size: 4
CB Undervoltage Threshold
1111B , 10.44 V
1110B , 10.22 V
1101B , 9.99 V
1100B , 9.76 V
1011B , 9.53 V
1010B , 9.30 V
1001B , 9.07 V (default)
1000B , 8.84 V
0111B , 8.61 V
0110B , 8.39 V
0101B , 8.16 V
0100B , 7.93 V
0011B , 7.70 V
0010B , 7.47 V
0001B , 7.24 V
0000B , 7.01 V
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H07_TL_CBVCCXTL_UV_CB
    if (!rst_n_i)
        tl_uv_cb <= #UDLY 4'b1001;
    else if (tl_cbvcc_wr && conf_m)
        tl_uv_cb <= #UDLY wr_data[7:4];
end

/* type: RMW; addr: 0x07; bitposition: 2; size: 2
VCC Overvoltage Threshold
11B , Reserved
10B , 10% of configured VCC supply voltage
01B , 4% of configured VCC supply voltage
00B , Reserved
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H07_TL_CBVCCXTL_OV_VCC
    if (!rst_n_i)
        tl_ov_vcc <= #UDLY 2'b01;
    else if (tl_cbvcc_wr && conf_m)
        tl_ov_vcc <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x07; bitposition: 0; size: 2
VCC Undervoltage Threshold
11B , Reserved
10B , 10% of configured VCC supply voltage
01B , 4% of configured VCC supply voltage
00B , Reserved
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H07_TL_CBVCCXTL_UV_VCC
    if (!rst_n_i)
        tl_uv_vcc <= #UDLY 2'b01;
    else if (tl_cbvcc_wr && conf_m)
        tl_uv_vcc <= #UDLY wr_data[1:0];
end


////////////// fm_1 register block (0x08) ///////////////
/* type: RMW; addr: 0x08; bitposition: 6; size: 2
CB Undervoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H08_FM_1XFM_UV_CB
    if (!rst_n_i)
        fm_uv_cb <= #UDLY 2'b00;
    else if (fm_1_wr && conf_m)
        fm_uv_cb <= #UDLY wr_data[7:6];
end

// fm_1 [5] reserved, reset 1'b1
/* type: RMW; addr: 0x08; bitposition: 4; size: 1
Overload Charge Pump 2 Failure Behavior
1B , Shutdown of output stages (default)
0B , No shutdown of output stages
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H08_FM_1XFM_CP2_OFF
    if (!rst_n_i)
        fm_cp2_off <= #UDLY 1'b1;
    else if (fm_1_wr && conf_m)
        fm_cp2_off <= #UDLY wr_data[4];
end

// fm_1 [3:2] reserved, reset 2'b00
/* type: RMW; addr: 0x08; bitposition: 0; size: 2
Undervoltage High-side Buffer Capacitor Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H08_FM_1XFM_UV_BS
    if (!rst_n_i)
        fm_uv_bs <= #UDLY 2'b00;
    else if (fm_1_wr && conf_m)
        fm_uv_bs <= #UDLY wr_data[1:0];
end


////////////// fm_2 register block (0x09) ///////////////
/* type: RMW; addr: 0x09; bitposition: 6; size: 2
APC activation
11B , Triggered by VCC out of range and SPI Window Watchdog
Time-out
10B , Triggered by VCC Overvoltage and SPI Window Watchdog
Time-out
01B , Triggered by SPI Window Watchdog Time-out (default)
00B , APC not triggered
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H09_FM_2XFM_ACT_APC
    if (!rst_n_i)
        fm_act_apc <= #UDLY 2'b01;
    else if (fm_2_wr && conf_m)
        fm_act_apc <= #UDLY wr_data[7:6];
end

/* type: RMW; addr: 0x09; bitposition: 4; size: 2
SPI Window Watchdog Time-out Failure Behavior
11B , LE - Latched Error (default)
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H09_FM_2XFM_SPI_WWD
    if (!rst_n_i)
        fm_spi_wwd <= #UDLY 2'b11;
    else if (fm_2_wr && conf_m)
        fm_spi_wwd <= #UDLY wr_data[5:4];
end

// fm_2 [3:2] reserved, reset 2'b00
/* type: RMW; addr: 0x09; bitposition: 0; size: 2
Overtemperature Detection Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H09_FM_2XFM_OT_W
    if (!rst_n_i)
        fm_ot_w <= #UDLY 2'b00;
    else if (fm_2_wr && conf_m)
        fm_ot_w <= #UDLY wr_data[1:0];
end


////////////// fm_3 register block (0x0A) ///////////////
// fm_3 [7:6] reserved, reset 2'b00
/* type: RMW; addr: 0x0A; bitposition: 4; size: 2
Vs Undervoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error (default)
00B , W - Warning
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0A_FM_3XFM_UV_VS
    if (!rst_n_i)
        fm_uv_vs <= #UDLY 2'b01;
    else if (fm_3_wr && conf_m)
        fm_uv_vs <= #UDLY wr_data[5:4];
end

/* type: RMW; addr: 0x0A; bitposition: 2; size: 2
VDHP Undervoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0A_FM_3XFM_UV_VDH
    if (!rst_n_i)
        fm_uv_vdh <= #UDLY 2'b00;
    else if (fm_3_wr && conf_m)
        fm_uv_vdh <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x0A; bitposition: 0; size: 2
VCC Undervoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0A_FM_3XFM_UV_VCC
    if (!rst_n_i)
        fm_uv_vcc <= #UDLY 2'b00;
    else if (fm_3_wr && conf_m)
        fm_uv_vcc <= #UDLY wr_data[1:0];
end


////////////// fm_4 register block (0x0B) ///////////////
// fm_4 [7] reserved, reset 1'b0
/* type: RMW; addr: 0x0B; bitposition: 5; size: 2
Vs Overvoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error (default)
00B , W - Warning
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0B_FM_4XFM_OV_VS
    if (!rst_n_i)
        fm_ov_vs <= #UDLY 2'b01;
    else if (fm_4_wr && conf_m)
        fm_ov_vs <= #UDLY wr_data[6:5];
end

/* type: RMW; addr: 0x0B; bitposition: 2; size: 3
VDHP Overvoltage Failure Behavior
111B , LE1 - Latched Error all HS FETs off only
110B , ARE1 - Auto Restart Error all HS FETs off only
101B , Reserved5
100B , Reserved4
011B , LE - Latched Error all FETs off
010B , ARE - Auto Restart Error
001B , ERR - Error
000B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0B_FM_4XFM_OV_VDH
    if (!rst_n_i)
        fm_ov_vdh <= #UDLY 3'b000;
    else if (fm_4_wr && conf_m)
        fm_ov_vdh <= #UDLY wr_data[4:2];
end

/* type: RMW; addr: 0x0B; bitposition: 0; size: 2
VCC Overvoltage Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0B_FM_4XFM_OV_VCC
    if (!rst_n_i)
        fm_ov_vcc <= #UDLY 2'b00;
    else if (fm_4_wr && conf_m)
        fm_ov_vcc <= #UDLY wr_data[1:0];
end


////////////// fm_5 register block (0x0C) ///////////////
/* type: RMW; addr: 0x0C; bitposition: 5; size: 3
Short Circuit Detection Failure Behavior
111B , LE2 - Latched Error, affected external FET off
110B , LE1 - Latched Error, affected half bridge off
101B , Reserved5
100B , Reserved4
011B , LE - Latched Error, all external FETs off (default)
010B , ARE - Auto Restart Error
001B , ERR - Error
000B , W - Warning
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0C_FM_5XFM_SCD
    if (!rst_n_i)
        fm_scd <= #UDLY 3'b011;
    else if (fm_5_wr && conf_m)
        fm_scd <= #UDLY wr_data[7:5];
end

/* type: RMW; addr: 0x0C; bitposition: 4; size: 1
Digital Output Pin Overload Failure Behavior
1B , Shutdown of output stages
0B , No shutdown of output stages (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0C_FM_5XFM_OUTP_OL
    if (!rst_n_i)
        fm_outp_ol <= #UDLY 1'b0;
    else if (fm_5_wr && conf_m)
        fm_outp_ol <= #UDLY wr_data[4];
end

/* type: RMW; addr: 0x0C; bitposition: 2; size: 2
Output Stage Feedback Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0C_FM_5XFM_OSFB
    if (!rst_n_i)
        fm_osfb <= #UDLY 2'b00;
    else if (fm_5_wr && conf_m)
        fm_osfb <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x0C; bitposition: 0; size: 2
Input Pattern Supervision Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0C_FM_5XFM_IN_DIAG
    if (!rst_n_i)
        fm_in_diag <= #UDLY 2'b00;
    else if (fm_5_wr && conf_m)
        fm_in_diag <= #UDLY wr_data[1:0];
end


////////////// dt_hs register block (0x0D) ///////////////
/* type: RMW; addr: 0x0D; bitposition: 0; size: 8
Dead time for high-side output stages
[formula: value*35.7+107; unit: ns]
10100101B , 6 µs - maximum dead time
00001110B , 600 ns (default)
00000000B , 107 ns - minimum dead time
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0D_DT_HSXDTHS
    if (!rst_n_i)
        dths <= #UDLY 8'b00001110;
    else if (dt_hs_wr && conf_m)
        dths <= #UDLY wr_data[7:0];
end


////////////// dt_ls register block (0x0E) ///////////////
/* type: RMW; addr: 0x0E; bitposition: 0; size: 8
Dead time for low-side output stages
[formula: value*35.7+107; unit: ns]
10100101B , 6 µs - maximum dead time
00001110B , 600 ns (default)
00000000B , 107 ns - minimum dead time
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0E_DT_LSXDTLS
    if (!rst_n_i)
        dtls <= #UDLY 8'b00001110;
    else if (dt_ls_wr && conf_m)
        dtls <= #UDLY wr_data[7:0];
end


////////////// ft_1 register block (0x0F) ///////////////
/* type: RMW; addr: 0x0F; bitposition: 6; size: 2
High-side Buffer Capacitor Undervoltage Filter Time
11B , 10 µs
10B , 5 µs (default)
01B , 3 µs
00B , 1 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0F_FT_1XF_UV_BS
    if (!rst_n_i)
        f_uv_bs <= #UDLY 2'b10;
    else if (ft_1_wr && conf_m)
        f_uv_bs <= #UDLY wr_data[7:6];
end

/* type: RMW; addr: 0x0F; bitposition: 4; size: 2
CB Undervoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs
00B , 10 µs (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0F_FT_1XF_UV_CB
    if (!rst_n_i)
        f_uv_cb <= #UDLY 2'b00;
    else if (ft_1_wr && conf_m)
        f_uv_cb <= #UDLY wr_data[5:4];
end

/* type: RMW; addr: 0x0F; bitposition: 2; size: 2
VDHP Undervoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs (default)
00B , 10 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0F_FT_1XF_UV_VDH
    if (!rst_n_i)
        f_uv_vdh <= #UDLY 2'b01;
    else if (ft_1_wr && conf_m)
        f_uv_vdh <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x0F; bitposition: 0; size: 2
Vs Undervoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs (default)
00B , 10 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H0F_FT_1XF_UV_VS
    if (!rst_n_i)
        f_uv_vs <= #UDLY 2'b01;
    else if (ft_1_wr && conf_m)
        f_uv_vs <= #UDLY wr_data[1:0];
end


////////////// ft_2 register block (0x10) ///////////////
/* type: RMW; addr: 0x10; bitposition: 6; size: 2
VCC Undervoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs (default)
00B , 10 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H10_FT_2XF_UV_VCC
    if (!rst_n_i)
        f_uv_vcc <= #UDLY 2'b01;
    else if (ft_2_wr && conf_m)
        f_uv_vcc <= #UDLY wr_data[7:6];
end

/* type: RMW; addr: 0x10; bitposition: 4; size: 2
VCC Overvoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs (default)
00B , 10 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H10_FT_2XF_OV_VCC
    if (!rst_n_i)
        f_ov_vcc <= #UDLY 2'b01;
    else if (ft_2_wr && conf_m)
        f_ov_vcc <= #UDLY wr_data[5:4];
end

/* type: RMW; addr: 0x10; bitposition: 2; size: 2
VDHP Overvoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs
00B , 10 µs (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H10_FT_2XF_OV_VDH
    if (!rst_n_i)
        f_ov_vdh <= #UDLY 2'b00;
    else if (ft_2_wr && conf_m)
        f_ov_vdh <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x10; bitposition: 0; size: 2
Vs Overvoltage Filter Time
11B , 100 µs
10B , 50 µs
01B , 25 µs
00B , 10 µs (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H10_FT_2XF_OV_VS
    if (!rst_n_i)
        f_ov_vs <= #UDLY 2'b00;
    else if (ft_2_wr && conf_m)
        f_ov_vs <= #UDLY wr_data[1:0];
end


////////////// ft_3 register block (0x11) ///////////////
/* type: RMW; addr: 0x11; bitposition: 7; size: 1
Overtemperature Shutdown Filter Time
1B , 50 µs
0B , 10 µs (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H11_FT_3XF_OT_SD
    if (!rst_n_i)
        f_ot_sd <= #UDLY 1'b0;
    else if (ft_3_wr && conf_m)
        f_ot_sd <= #UDLY wr_data[7];
end

/* type: RMW; addr: 0x11; bitposition: 5; size: 2
Overtemperature Detection Filter Time
11B , 500 µs
10B , 100 µs
01B , 50 µs
00B , 10 µs (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H11_FT_3XF_OT_W
    if (!rst_n_i)
        f_ot_w <= #UDLY 2'b00;
    else if (ft_3_wr && conf_m)
        f_ot_w <= #UDLY wr_data[6:5];
end

/* type: RMW; addr: 0x11; bitposition: 2; size: 3
Short Circuit Detection Blanking Time
111B , 15 µs
110B , 10 µs
101B , 5 µs
100B , 3.5 µs
011B , 2 µs (default)
010B , 1.5 µs
001B , 1.0 µs
000B , 0.7 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H11_FT_3XF_BL_SCD
    if (!rst_n_i)
        f_bl_scd <= #UDLY 3'b011;
    else if (ft_3_wr && conf_m)
        f_bl_scd <= #UDLY wr_data[4:2];
end

/* type: RMW; addr: 0x11; bitposition: 0; size: 2
Short Circuit Detection Filter Time
11B , 5.8 µs
10B , 3.8 µs (default)
01B , 2.0 µs
00B , 1.25 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H11_FT_3XF_FI_SCD
    if (!rst_n_i)
        f_fi_scd <= #UDLY 2'b10;
    else if (ft_3_wr && conf_m)
        f_fi_scd <= #UDLY wr_data[1:0];
end


////////////// ft_4 register block (0x12) ///////////////
// ft_4 [7:2] reserved, reset 6'b000000
/* type: RMW; addr: 0x12; bitposition: 0; size: 2
Current Sense Amplifier Overcurrent Filter Time
11B , 10 µs
10B , 5 µs (default)
01B , 3 µs
00B , 1.5 µs
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H12_FT_4XF_OC_OP
    if (!rst_n_i)
        f_oc_op <= #UDLY 2'b10;
    else if (ft_4_wr && conf_m)
        f_oc_op <= #UDLY wr_data[1:0];
end


////////////// fm_6 register block (0x13) ///////////////
/* type: RMW; addr: 0x13; bitposition: 6; size: 2
Reserved
00B , default value. do not change.
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_FM_6XFM_6_RSC_7_6
    if (!rst_n_i)
        fm_6_rsc_7_6 <= #UDLY 2'b00;
    else if (fm_6_wr && conf_m)
        fm_6_rsc_7_6 <= #UDLY wr_data[7:6];
end

/* type: RMW; addr: 0x13; bitposition: 4; size: 2
Current Sense Amplifier 3 Overcurrent Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_FM_6XFM_OC_OP3
    if (!rst_n_i)
        fm_oc_op3 <= #UDLY 2'b00;
    else if (fm_6_wr && conf_m)
        fm_oc_op3 <= #UDLY wr_data[5:4];
end

/* type: RMW; addr: 0x13; bitposition: 2; size: 2
Current Sense Amplifier 2 Overcurrent Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_FM_6XFM_OC_OP2
    if (!rst_n_i)
        fm_oc_op2 <= #UDLY 2'b00;
    else if (fm_6_wr && conf_m)
        fm_oc_op2 <= #UDLY wr_data[3:2];
end

/* type: RMW; addr: 0x13; bitposition: 0; size: 2
Current Sense Amplifier 1 Overcurrent Failure Behavior
11B , LE - Latched Error
10B , ARE - Auto Restart Error
01B , ERR - Error
00B , W - Warning (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H13_FM_6XFM_OC_OP1
    if (!rst_n_i)
        fm_oc_op1 <= #UDLY 2'b00;
    else if (fm_6_wr && conf_m)
        fm_oc_op1 <= #UDLY wr_data[1:0];
end


////////////// op_gain_1 register block (0x20) ///////////////
// op_gain_1 [7] reserved, reset 1'b0
/* type: RW; addr: 0x20; bitposition: 4; size: 3
Current Sense Amplifier 1 - Gain 1
111B , 83.19
110B , 38.13
101B , 34.45
100B , 30.81
011B , 26.90 (default)
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H20_OP_GAIN_1XOP1_GAIN1
    if (!rst_n_i)
        op1_gain1 <= #UDLY 3'b011;
    else if (op_gain_1_wr)
        op1_gain1 <= #UDLY wr_data[6:4];
end

// op_gain_1 [3] reserved, reset 1'b0
/* type: RW; addr: 0x20; bitposition: 0; size: 3
Current Sense Amplifier 2 - Gain 1
111B , 83.19
110B , 38.13
101B , 34.45
100B , 30.81
011B , 26.90 (default)
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H20_OP_GAIN_1XOP2_GAIN1
    if (!rst_n_i)
        op2_gain1 <= #UDLY 3'b011;
    else if (op_gain_1_wr)
        op2_gain1 <= #UDLY wr_data[2:0];
end


////////////// op_gain_2 register block (0x21) ///////////////
// op_gain_2 [7] reserved, reset 1'b0
/* type: RW; addr: 0x21; bitposition: 4; size: 3
Current Sense Amplifier 1 - Gain 2
111B , 83.19
110B , 38.13
101B , 34.45 (default)
100B , 30.81
011B , 26.90
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H21_OP_GAIN_2XOP1_GAIN2
    if (!rst_n_i)
        op1_gain2 <= #UDLY 3'b101;
    else if (op_gain_2_wr)
        op1_gain2 <= #UDLY wr_data[6:4];
end

// op_gain_2 [3] reserved, reset 1'b0
/* type: RW; addr: 0x21; bitposition: 0; size: 3
Current Sense Amplifier 2 - Gain 2
111B , 83.19
110B , 38.13
101B , 34.45 (default)
100B , 30.81
011B , 26.90
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H21_OP_GAIN_2XOP2_GAIN2
    if (!rst_n_i)
        op2_gain2 <= #UDLY 3'b101;
    else if (op_gain_2_wr)
        op2_gain2 <= #UDLY wr_data[2:0];
end


////////////// op_gain_3 register block (0x22) ///////////////
// op_gain_3 [7] reserved, reset 1'b0
/* type: RW; addr: 0x22; bitposition: 4; size: 3
Current Sense Amplifier 3 - Gain 2
111B , 83.19
110B , 38.13
101B , 34.45 (default)
100B , 30.81
011B , 26.90
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H22_OP_GAIN_3XOP3_GAIN2
    if (!rst_n_i)
        op3_gain2 <= #UDLY 3'b101;
    else if (op_gain_3_wr)
        op3_gain2 <= #UDLY wr_data[6:4];
end

// op_gain_3 [3] reserved, reset 1'b0
/* type: RW; addr: 0x22; bitposition: 0; size: 3
Current Sense Amplifier 3 - Gain 1
111B , 83.19
110B , 38.13
101B , 34.45
100B , 30.81
011B , 26.90 (default)
010B , 23.35
001B , 19.56
000B , 15.71
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H22_OP_GAIN_3XOP3_GAIN1
    if (!rst_n_i)
        op3_gain1 <= #UDLY 3'b011;
    else if (op_gain_3_wr)
        op3_gain1 <= #UDLY wr_data[2:0];
end


////////////// op_0cl register block (0x23) ///////////////
/* type: RW; addr: 0x23; bitposition: 6; size: 2
Zero Current Output Voltage Offset
11B , Reserved
10B , 2.5 V
01B , 1.65 V (default)
00B , Reserved
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H23_OP_0CLXZCL
    if (!rst_n_i)
        zcl <= #UDLY 2'b01;
    else if (op_0cl_wr)
        zcl <= #UDLY wr_data[7:6];
end

/* type: RW; addr: 0x23; bitposition: 0; size: 6
Zero Current Output Voltage Offset Fine Adjustment
111111B , Most positive offset adjustment
011111B , No adjustment (default)
000000B , Most negative offset adjustment
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H23_OP_0CLXOFS
    if (!rst_n_i)
        ofs <= #UDLY 6'b011111;
    else if (op_0cl_wr)
        ofs <= #UDLY wr_data[5:0];
end


////////////// op_con register block (0x24) ///////////////
/* type: RWC; addr: 0x24; bitposition: 7; size: 1
CSA 1 Calibration start
1B , Set calibration (self clearing if completed)
0B , No ongoing calibration (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP1_CAL
    if (!rst_n_i)
        op1_cal <= #UDLY 1'b0;
    else if (op_con_wr)
        op1_cal <= #UDLY wr_data[7];
    else if (|op1_cal_clr)
        op1_cal <= #UDLY '0;
end

/* type: RWC; addr: 0x24; bitposition: 6; size: 1
CSA 2 Calibration start
1B , Set calibration (self clearing if completed)
0B , No ongoing calibration (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP2_CAL
    if (!rst_n_i)
        op2_cal <= #UDLY 1'b0;
    else if (op_con_wr)
        op2_cal <= #UDLY wr_data[6];
    else if (|op2_cal_clr)
        op2_cal <= #UDLY '0;
end

/* type: RWC; addr: 0x24; bitposition: 5; size: 1
CSA 3 Calibration start
1B , Set calibration (self clearing if completed)
0B , No ongoing calibration (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP3_CAL
    if (!rst_n_i)
        op3_cal <= #UDLY 1'b0;
    else if (op_con_wr)
        op3_cal <= #UDLY wr_data[5];
    else if (|op3_cal_clr)
        op3_cal <= #UDLY '0;
end

// op_con [4:3] reserved, reset 2'b00
/* type: RWC; addr: 0x24; bitposition: 2; size: 1
No CSA 1 Calibration start
1B , No ongoing calibration (default)
0B , Set calibration (self clearing if completed)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP1_CAL_N
    if (!rst_n_i)
        op1_cal_n <= #UDLY 1'b1;
    else if (op_con_wr)
        op1_cal_n <= #UDLY wr_data[2];
    else if (|op1_cal_n_clr)
        op1_cal_n <= #UDLY '0;
end

/* type: RWC; addr: 0x24; bitposition: 1; size: 1
No CSA 2 Calibration start
1B , No ongoing calibration (default)
0B , Set calibration (self clearing if completed)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP2_CAL_N
    if (!rst_n_i)
        op2_cal_n <= #UDLY 1'b1;
    else if (op_con_wr)
        op2_cal_n <= #UDLY wr_data[1];
    else if (|op2_cal_n_clr)
        op2_cal_n <= #UDLY '0;
end

/* type: RWC; addr: 0x24; bitposition: 0; size: 1
No CSA 3 Calibration start
1B , No ongoing calibration (default)
0B , Set calibration (self clearing if completed)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H24_OP_CONXOP3_CAL_N
    if (!rst_n_i)
        op3_cal_n <= #UDLY 1'b1;
    else if (op_con_wr)
        op3_cal_n <= #UDLY wr_data[0];
    else if (|op3_cal_n_clr)
        op3_cal_n <= #UDLY '0;
end


////////////// sc_ls_1 register block (0x25) ///////////////
/* type: RW; addr: 0x25; bitposition: 0; size: 8
Low-side 1 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H25_SC_LS_1XSC_LS_1
    if (!rst_n_i)
        sc_ls_1 <= #UDLY 8'b00011010;
    else if (sc_ls_1_wr)
        sc_ls_1 <= #UDLY wr_data[7:0];
end


////////////// sc_ls_2 register block (0x26) ///////////////
/* type: RW; addr: 0x26; bitposition: 0; size: 8
Low-side 2 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H26_SC_LS_2XSC_LS_2
    if (!rst_n_i)
        sc_ls_2 <= #UDLY 8'b00011010;
    else if (sc_ls_2_wr)
        sc_ls_2 <= #UDLY wr_data[7:0];
end


////////////// sc_ls_3 register block (0x27) ///////////////
/* type: RW; addr: 0x27; bitposition: 0; size: 8
Low-side 3 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H27_SC_LS_3XSC_LS_3
    if (!rst_n_i)
        sc_ls_3 <= #UDLY 8'b00011010;
    else if (sc_ls_3_wr)
        sc_ls_3 <= #UDLY wr_data[7:0];
end


////////////// sc_hs_1 register block (0x28) ///////////////
/* type: RW; addr: 0x28; bitposition: 0; size: 8
High-side 1 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H28_SC_HS_1XSC_HS_1
    if (!rst_n_i)
        sc_hs_1 <= #UDLY 8'b00011010;
    else if (sc_hs_1_wr)
        sc_hs_1 <= #UDLY wr_data[7:0];
end


////////////// sc_hs_2 register block (0x29) ///////////////
/* type: RW; addr: 0x29; bitposition: 0; size: 8
High-side 2 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H29_SC_HS_2XSC_HS_2
    if (!rst_n_i)
        sc_hs_2 <= #UDLY 8'b00011010;
    else if (sc_hs_2_wr)
        sc_hs_2 <= #UDLY wr_data[7:0];
end


////////////// sc_hs_3 register block (0x2A) ///////////////
/* type: RW; addr: 0x2A; bitposition: 0; size: 8
High-side 3 SCD Threshold (positive Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , SCD deactivated
01111110B , 1.472 V - Maximum SCDL
00011010B , 304 mV (default)
00000001B , 11.7 mV - Minimum SCDL
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2A_SC_HS_3XSC_HS_3
    if (!rst_n_i)
        sc_hs_3 <= #UDLY 8'b00011010;
    else if (sc_hs_3_wr)
        sc_hs_3 <= #UDLY wr_data[7:0];
end


////////////// li_ctr register block (0x2B) ///////////////
/* type: RW; addr: 0x2B; bitposition: 7; size: 1
Enable Half Bridge 3
1B , Output stages of half bridge 3 active (default)
0B , Output stages of half bridge 3 external FET off, dedicated
protection functions deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXEN_HB3
    if (!rst_n_i)
        en_hb3 <= #UDLY 1'b1;
    else if (li_ctr_wr)
        en_hb3 <= #UDLY wr_data[7];
end

/* type: RW; addr: 0x2B; bitposition: 6; size: 1
Enable Half Bridge 2
1B , Output stages of half bridge 2 active (default)
0B , Output stages of half bridge 2 external FET off, dedicated
protection functions deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXEN_HB2
    if (!rst_n_i)
        en_hb2 <= #UDLY 1'b1;
    else if (li_ctr_wr)
        en_hb2 <= #UDLY wr_data[6];
end

/* type: RW; addr: 0x2B; bitposition: 5; size: 1
Enable Half Bridge 1
1B , Output stages of half bridge 1 active (default)
0B , Output stages of half bridge 1 external FET off, dedicated
protection functions deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXEN_HB1
    if (!rst_n_i)
        en_hb1 <= #UDLY 1'b1;
    else if (li_ctr_wr)
        en_hb1 <= #UDLY wr_data[5];
end

/* type: RW; addr: 0x2B; bitposition: 4; size: 1
Limp home Mode Entry
1B , Enter
0B , Exit (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXEN_LIMP
    if (!rst_n_i)
        en_limp <= #UDLY 1'b0;
    else if (li_ctr_wr)
        en_limp <= #UDLY wr_data[4];
end

/* type: RW; addr: 0x2B; bitposition: 3; size: 1
Limp home Mode Exit
1B , Exit (default)
0B , Enter
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXEX_LIMP
    if (!rst_n_i)
        ex_limp <= #UDLY 1'b1;
    else if (li_ctr_wr)
        ex_limp <= #UDLY wr_data[3];
end

/* type: RW; addr: 0x2B; bitposition: 2; size: 1
Disable Half Bridge 3
1B , Output stages of half bridge 3 external FET off, dedicated
protection functions deactivated
0B , Output stages of half bridge 3 active (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXDIS_HB3
    if (!rst_n_i)
        dis_hb3 <= #UDLY 1'b0;
    else if (li_ctr_wr)
        dis_hb3 <= #UDLY wr_data[2];
end

/* type: RW; addr: 0x2B; bitposition: 1; size: 1
Disable Half Bridge 2
1B , Output stages of half bridge 2 external FET off, dedicated
protection functions deactivated
0B , Output stages of half bridge 2 active (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXDIS_HB2
    if (!rst_n_i)
        dis_hb2 <= #UDLY 1'b0;
    else if (li_ctr_wr)
        dis_hb2 <= #UDLY wr_data[1];
end

/* type: RW; addr: 0x2B; bitposition: 0; size: 1
Disable Half Bridge 1
1B , Output stages of half bridge 1 external FET off, dedicated
protection functions deactivated
0B , Output stages of half bridge 1 active (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2B_LI_CTRXDIS_HB1
    if (!rst_n_i)
        dis_hb1 <= #UDLY 1'b0;
    else if (li_ctr_wr)
        dis_hb1 <= #UDLY wr_data[0];
end


////////////// misc_ctr register block (0x2C) ///////////////
/* type: RW; addr: 0x2C; bitposition: 7; size: 1
Shift between the gain registers of the Current Sense
Amplifier Gain
1B , Gain Setting opX_gain2 active
0B , Gain Setting opX_gain1 active (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2C_MISC_CTRXSH_OP_GAIN
    if (!rst_n_i)
        sh_op_gain <= #UDLY 1'b0;
    else if (misc_ctr_wr)
        sh_op_gain <= #UDLY wr_data[7];
end

// misc_ctr [6:4] reserved, reset 3'b000
/* type: RW; addr: 0x2C; bitposition: 2; size: 2
Phase Selection in Rectification Mode
11B , Reserved
10B , Phase 3 selected
01B , Phase 2 selected
00B , Phase 1 selected (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2C_MISC_CTRXART
    if (!rst_n_i)
        art <= #UDLY 2'b00;
    else if (misc_ctr_wr)
        art <= #UDLY wr_data[3:2];
end

// misc_ctr [1] reserved, reset 1'b0
/* type: RW; addr: 0x2C; bitposition: 0; size: 1
Digital Phase Feedback Thresholds
1B , 50/50%
0B , 80/25% (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2C_MISC_CTRXPFB
    if (!rst_n_i)
        pfb <= #UDLY 1'b0;
    else if (misc_ctr_wr)
        pfb <= #UDLY wr_data[0];
end


////////////// art_tlp register block (0x2D) ///////////////
/* type: RW; addr: 0x2D; bitposition: 0; size: 8
Passive Rectification Threshold (Two's Complement only)
[formula: (value-1)*1.215/104; unit: Volt]
00000001B , -0 V - Maximum value
00000000B , -0.0117 V
11111000B , -0.105 V (default)
10000001B , -1.495 V - Minimum value
10000000B , deactivated
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2D_ART_TLPXTL_ART_P
    if (!rst_n_i)
        tl_art_p <= #UDLY 8'b11111000;
    else if (art_tlp_wr)
        tl_art_p <= #UDLY wr_data[7:0];
end


////////////// art_tla register block (0x2E) ///////////////
/* type: RW; addr: 0x2E; bitposition: 0; size: 8
Active Rectification Threshold (Two's Complement only)
[formula: (value)*1.215/104; unit: Volt]
01111111B , deactivated
01111110B , 1.472 V - Maximum value
00000110B , 0.070 V (default)
00000001B , 0.0117 V
00000000B , 0 V - Minimum value
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2E_ART_TLAXTL_ART_A
    if (!rst_n_i)
        tl_art_a <= #UDLY 8'b00000110;
    else if (art_tla_wr)
        tl_art_a <= #UDLY wr_data[7:0];
end


////////////// art_fi register block (0x2F) ///////////////
/* type: RW; addr: 0x2F; bitposition: 4; size: 4
Passive Rectification Filter Time
1111B , Maximum Filter Time
0101B , Default Filter Time
0000B , Minimum Filter Time
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2F_ART_FIXFI_ART_TLP
    if (!rst_n_i)
        fi_art_tlp <= #UDLY 4'b0101;
    else if (art_fi_wr)
        fi_art_tlp <= #UDLY wr_data[7:4];
end

/* type: RW; addr: 0x2F; bitposition: 0; size: 4
Active Rectification Filter Time
1111B , Maximum Filter Time
0011B , Default Filter Time
0000B , Minimum Filter Time
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H2F_ART_FIXFI_ART_TLA
    if (!rst_n_i)
        fi_art_tla <= #UDLY 4'b0011;
    else if (art_fi_wr)
        fi_art_tla <= #UDLY wr_data[3:0];
end


////////////// art_acc register block (0x30) ///////////////
/* type: RW; addr: 0x30; bitposition: 5; size: 3
Passive Rectification Accuracy
111B , Reserved7
110B , Reserved6
101B , Reserved5
100B , High accuracy
011B , Reserved3
010B , Medium accuracy
001B , Low accuracy (default)
000B , Reserved0
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H30_ART_ACCXACC_ART_TLP
    if (!rst_n_i)
        acc_art_tlp <= #UDLY 3'b001;
    else if (art_acc_wr)
        acc_art_tlp <= #UDLY wr_data[7:5];
end

// art_acc [4:3] reserved, reset 2'b00
/* type: RW; addr: 0x30; bitposition: 0; size: 3
Active Rectification Accuracy
111B , Reserved7
110B , Reserved6
101B , Reserved5
100B , High accuracy
011B , Reserved3
010B , Medium accuracy
001B , Low accuracy (default)
000B , Reserved0
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H30_ART_ACCXACC_ART_TLA
    if (!rst_n_i)
        acc_art_tla <= #UDLY 3'b001;
    else if (art_acc_wr)
        acc_art_tla <= #UDLY wr_data[2:0];
end


////////////// art_entry register block (0x31) ///////////////
/* type: RW; addr: 0x31; bitposition: 7; size: 1
Rectification Mode Disable
1B , Exit rectification mode (default)
0B , Enter rectification mode
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H31_ART_ENTRYXART_DIS
    if (!rst_n_i)
        art_dis <= #UDLY 1'b1;
    else if (art_entry_wr)
        art_dis <= #UDLY wr_data[7];
end

// art_entry [6:1] reserved, reset 6'b000000
/* type: RW; addr: 0x31; bitposition: 0; size: 1
Rectification Mode Enable
1B , Enter rectification mode
0B , Exit rectification mode (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H31_ART_ENTRYXART_EN
    if (!rst_n_i)
        art_en <= #UDLY 1'b0;
    else if (art_entry_wr)
        art_en <= #UDLY wr_data[0];
end


////////////// nop register block (0x32) ///////////////
/* type: RW; addr: 0x32; bitposition: 0; size: 8
No Operation
00000000B , default
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H32_NOPXNOP_FIELD
    if (!rst_n_i)
        nop_field <= #UDLY 8'b00000000;
    else if (nop_wr)
        nop_field <= #UDLY wr_data[7:0];
end


////////////// drev_mark register block (0x33) ///////////////
/* type: RW; addr: 0x33; bitposition: 6; size: 2
Accuracy of Reverse Diode Measurement
11B , Reserved 3
10B , High Accuracy
01B , Medium Accuracy
00B , Low Accuracy (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_ACC
    if (!rst_n_i)
        drev_acc <= #UDLY 2'b00;
    else if (drev_mark_wr)
        drev_acc <= #UDLY wr_data[7:6];
end

/* type: RWC; addr: 0x33; bitposition: 5; size: 1
High-side 3 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_HS3
    if (!rst_n_i)
        drev_hs3 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_hs3 <= #UDLY wr_data[5];
    else if (|drev_hs3_clr)
        drev_hs3 <= #UDLY '0;
end

/* type: RWC; addr: 0x33; bitposition: 4; size: 1
High-side 2 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_HS2
    if (!rst_n_i)
        drev_hs2 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_hs2 <= #UDLY wr_data[4];
    else if (|drev_hs2_clr)
        drev_hs2 <= #UDLY '0;
end

/* type: RWC; addr: 0x33; bitposition: 3; size: 1
High-side 1 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_HS1
    if (!rst_n_i)
        drev_hs1 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_hs1 <= #UDLY wr_data[3];
    else if (|drev_hs1_clr)
        drev_hs1 <= #UDLY '0;
end

/* type: RWC; addr: 0x33; bitposition: 2; size: 1
Low-side 3 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_LS3
    if (!rst_n_i)
        drev_ls3 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_ls3 <= #UDLY wr_data[2];
    else if (|drev_ls3_clr)
        drev_ls3 <= #UDLY '0;
end

/* type: RWC; addr: 0x33; bitposition: 1; size: 1
Low-side 2 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_LS2
    if (!rst_n_i)
        drev_ls2 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_ls2 <= #UDLY wr_data[1];
    else if (|drev_ls2_clr)
        drev_ls2 <= #UDLY '0;
end

/* type: RWC; addr: 0x33; bitposition: 0; size: 1
Low-side 1 Reverse Diode Measurement
1B , Enabled (self clearing after measurement completed)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H33_DREV_MARKXDREV_LS1
    if (!rst_n_i)
        drev_ls1 <= #UDLY 1'b0;
    else if (drev_mark_wr)
        drev_ls1 <= #UDLY wr_data[0];
    else if (|drev_ls1_clr)
        drev_ls1 <= #UDLY '0;
end


////////////// ds_mark register block (0x34) ///////////////
// ds_mark [7:6] reserved, reset 2'b00
/* type: RWC; addr: 0x34; bitposition: 5; size: 1
High-side 3 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_HS3
    if (!rst_n_i)
        ds_hs3 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_hs3 <= #UDLY wr_data[5];
    else if (|ds_hs3_clr)
        ds_hs3 <= #UDLY '0;
end

/* type: RWC; addr: 0x34; bitposition: 4; size: 1
High-side 2 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_HS2
    if (!rst_n_i)
        ds_hs2 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_hs2 <= #UDLY wr_data[4];
    else if (|ds_hs2_clr)
        ds_hs2 <= #UDLY '0;
end

/* type: RWC; addr: 0x34; bitposition: 3; size: 1
High-side 1 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_HS1
    if (!rst_n_i)
        ds_hs1 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_hs1 <= #UDLY wr_data[3];
    else if (|ds_hs1_clr)
        ds_hs1 <= #UDLY '0;
end

/* type: RWC; addr: 0x34; bitposition: 2; size: 1
Low-side 3 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_LS3
    if (!rst_n_i)
        ds_ls3 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_ls3 <= #UDLY wr_data[2];
    else if (|ds_ls3_clr)
        ds_ls3 <= #UDLY '0;
end

/* type: RWC; addr: 0x34; bitposition: 1; size: 1
Low-side 2 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_LS2
    if (!rst_n_i)
        ds_ls2 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_ls2 <= #UDLY wr_data[1];
    else if (|ds_ls2_clr)
        ds_ls2 <= #UDLY '0;
end

/* type: RWC; addr: 0x34; bitposition: 0; size: 1
Low-side 1 Drain Source Measurement
1B , Enabled (self clearing after measurement deactivated)
0B , Disabled (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H34_DS_MARKXDS_LS1
    if (!rst_n_i)
        ds_ls1 <= #UDLY 1'b0;
    else if (ds_mark_wr)
        ds_ls1 <= #UDLY wr_data[0];
    else if (|ds_ls1_clr)
        ds_ls1 <= #UDLY '0;
end


////////////// sel_st_1 register block (0x35) ///////////////
/* type: RW; addr: 0x35; bitposition: 7; size: 1
VCC Undervoltage Self Test
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_UV_VCC
    if (!rst_n_i)
        st_uv_vcc <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_uv_vcc <= #UDLY wr_data[7];
end

/* type: RW; addr: 0x35; bitposition: 6; size: 1
Short Circuit Detection at High-side Self Test
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_SCD_HS
    if (!rst_n_i)
        st_scd_hs <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_scd_hs <= #UDLY wr_data[6];
end

/* type: RW; addr: 0x35; bitposition: 5; size: 1
Short Circuit Detection at Low-side Self Test
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_SCD_LS
    if (!rst_n_i)
        st_scd_ls <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_scd_ls <= #UDLY wr_data[5];
end

/* type: RW; addr: 0x35; bitposition: 4; size: 1
CB Undervoltage Self Test
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_UV_CB
    if (!rst_n_i)
        st_uv_cb <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_uv_cb <= #UDLY wr_data[4];
end

// sel_st_1 [3] reserved, reset 1'b0
/* type: RWC; addr: 0x35; bitposition: 2; size: 1
Drain Source Voltage Measurement High-side Self Test
1B , Enable (self clearing)
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_HS
    if (!rst_n_i)
        st_hs <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_hs <= #UDLY wr_data[2];
    else if (|st_hs_clr)
        st_hs <= #UDLY '0;
end

/* type: RWC; addr: 0x35; bitposition: 1; size: 1
Drain Source Voltage Measurement Low-side Self Test
1B , Enable (self clearing)
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H35_SEL_ST_1XST_LS
    if (!rst_n_i)
        st_ls <= #UDLY 1'b0;
    else if (sel_st_1_wr)
        st_ls <= #UDLY wr_data[1];
    else if (|st_ls_clr)
        st_ls <= #UDLY '0;
end

// sel_st_1 [0] reserved, reset 1'b0

////////////// sel_st_2 register block (0x36) ///////////////
// sel_st_2 [7] reserved, reset 1'b0
/* type: RW; addr: 0x36; bitposition: 6; size: 1
Current Sense Amplifier 3 - Self-test of CSA3 gain test high
voltage VSSC_GTIHV with gain register op3_gain2
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP3_GT2
    if (!rst_n_i)
        en_op3_gt2 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op3_gt2 <= #UDLY wr_data[6];
end

/* type: RW; addr: 0x36; bitposition: 5; size: 1
Current Sense Amplifier 3 - Self-test of CSA3 gain test low
voltage VSSC_GTILV with gain register op3_gain1
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP3_GT1
    if (!rst_n_i)
        en_op3_gt1 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op3_gt1 <= #UDLY wr_data[5];
end

/* type: RW; addr: 0x36; bitposition: 4; size: 1
Current Sense Amplifier 2 - Self-test of CSA2 gain test high
voltage VSSC_GTIHV with gain register op2_gain2
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP2_GT2
    if (!rst_n_i)
        en_op2_gt2 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op2_gt2 <= #UDLY wr_data[4];
end

/* type: RW; addr: 0x36; bitposition: 3; size: 1
Current Sense Amplifier 2 - Self-test of CSA2 gain test low
voltage VSSC_GTILV with gain register op2_gain1
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP2_GT1
    if (!rst_n_i)
        en_op2_gt1 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op2_gt1 <= #UDLY wr_data[3];
end

/* type: RW; addr: 0x36; bitposition: 2; size: 1
Current Sense Amplifier 1 - Self-test of CSA1 gain test high
voltage VSSC_GTIHV with gain register op1_gain2
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP1_GT2
    if (!rst_n_i)
        en_op1_gt2 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op1_gt2 <= #UDLY wr_data[2];
end

/* type: RW; addr: 0x36; bitposition: 1; size: 1
Current Sense Amplifier 1 - Self-test of CSA1 gain test low
voltage VSSC_GTILV with gain register op1_gain1
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_OP1_GT1
    if (!rst_n_i)
        en_op1_gt1 <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_op1_gt1 <= #UDLY wr_data[1];
end

/* type: RWC; addr: 0x36; bitposition: 0; size: 1
Supply Voltage Measurement of Current Sense Amplifiers and
Reference Buffer
1B , Enable
0B , Disable (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H36_SEL_ST_2XEN_VREG_OP
    if (!rst_n_i)
        en_vreg_op <= #UDLY 1'b0;
    else if (sel_st_2_wr)
        en_vreg_op <= #UDLY wr_data[0];
    else if (|en_vreg_op_clr)
        en_vreg_op <= #UDLY '0;
end


////////////// en_st register block (0x37) ///////////////
/* type: RW; addr: 0x37; bitposition: 7; size: 1
Self Test Mode Disable
1B , Exit self test mode (default)
0B , Enter self test mode
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H37_EN_STXDIS_ST
    if (!rst_n_i)
        dis_st <= #UDLY 1'b1;
    else if (en_st_wr)
        dis_st <= #UDLY wr_data[7];
end

// en_st [6:1] reserved, reset 6'b000000
/* type: RW; addr: 0x37; bitposition: 0; size: 1
Self Test Mode Enable
1B , Enter self test mode
0B , Exit self test mode (default)
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H37_EN_STXEN_ST
    if (!rst_n_i)
        en_st <= #UDLY 1'b0;
    else if (en_st_wr)
        en_st <= #UDLY wr_data[0];
end


////////////// om_over register block (0x40) ///////////////
/* type: R; addr: 0x40; bitposition: 7; size: 1
Normal Operation Mode (Motor Driving Mode) Active
1B , In Driving Mode
0B , Not in Driving Mode
*/
wire  norm_m_ro = norm_m;
/* type: R; addr: 0x40; bitposition: 6; size: 1
Normal Operation Mode (Rectification Mode) Active
1B , In Rectification Mode
0B , Not in Rectification Mode
*/
wire  rect_m_ro = rect_m;
/* type: R; addr: 0x40; bitposition: 5; size: 1
Error Mode Active
1B , in Error Mode
0B , Not in Error Mode
*/
wire  err_m_ro = err_m;
/* type: R; addr: 0x40; bitposition: 4; size: 1
SOFF Mode Active
1B , In SOFF Mode
0B , Not in SOFF Mode
*/
wire  soff_m_ro = soff_m;
/* type: R; addr: 0x40; bitposition: 3; size: 1
Self Test Mode Active
1B , in Self Test Mode
0B , Not in Self Test Mode
*/
wire  self_test_m_ro = self_test_m;
/* type: R; addr: 0x40; bitposition: 2; size: 1
Configuration Lock Mode Active
1B , In Configuration Lock Mode
0B , Not in Configuration Lock Mode
*/
wire  conf_lock_ro = conf_lock;
/* type: R; addr: 0x40; bitposition: 1; size: 1
Configuration Mode Active
1B , In Configuration Mode
0B , Not in Configuration Mode
*/
wire  conf_m_ro = conf_m;
/* type: R; addr: 0x40; bitposition: 0; size: 1
Idle Mode Active
1B , In Idle Mode
0B , Not in Idle Mode
*/
wire  idle_m_ro = idle_m;

////////////// err_over register block (0x41) ///////////////
/* type: RC; addr: 0x41; bitposition: 7; size: 1
Internal Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXINT12
    if (!rst_n_i)
        int12_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        int12_rc <= #UDLY int12;
    else
        int12_rc <= #UDLY int12_rc | int12;
end

/* type: RC; addr: 0x41; bitposition: 6; size: 1
External Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXEXT
    if (!rst_n_i)
        ext_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        ext_rc <= #UDLY ext;
    else
        ext_rc <= #UDLY ext_rc | ext;
end

/* type: RC; addr: 0x41; bitposition: 5; size: 1
Output Pin Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXOUTP
    if (!rst_n_i)
        outp_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        outp_rc <= #UDLY outp;
    else
        outp_rc <= #UDLY outp_rc | outp;
end

/* type: RC; addr: 0x41; bitposition: 4; size: 1
Input Pattern Violation Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXINDIAG
    if (!rst_n_i)
        indiag_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        indiag_rc <= #UDLY indiag;
    else
        indiag_rc <= #UDLY indiag_rc | indiag;
end

/* type: RC; addr: 0x41; bitposition: 3; size: 1
Shutdown Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXSD
    if (!rst_n_i)
        sd_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        sd_rc <= #UDLY sd;
    else
        sd_rc <= #UDLY sd_rc | sd;
end

/* type: RC; addr: 0x41; bitposition: 2; size: 1
Short Circuit Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXSCD
    if (!rst_n_i)
        scd_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        scd_rc <= #UDLY scd;
    else
        scd_rc <= #UDLY scd_rc | scd;
end

/* type: RC; addr: 0x41; bitposition: 1; size: 1
Current Sense Amplifier Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXOP
    if (!rst_n_i)
        op_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        op_rc <= #UDLY op;
    else
        op_rc <= #UDLY op_rc | op;
end

/* type: RC; addr: 0x41; bitposition: 0; size: 1
Output Stage Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H41_ERR_OVERXOSF
    if (!rst_n_i)
        osf_rc <= #UDLY 1'b0;
    else if (err_over_rd)
        osf_rc <= #UDLY osf;
    else
        osf_rc <= #UDLY osf_rc | osf;
end


////////////// ser register block (0x42) ///////////////
/* type: RC; addr: 0x42; bitposition: 7; size: 1
Overtemperature Detection
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H42_SERXERR_OT_W
    if (!rst_n_i)
        err_ot_w_rc <= #UDLY 1'b0;
    else if (ser_rd)
        err_ot_w_rc <= #UDLY err_ot_w;
    else
        err_ot_w_rc <= #UDLY err_ot_w_rc | err_ot_w;
end

/* type: RC; addr: 0x42; bitposition: 6; size: 1
Latent Fault Warning
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H42_SERXLFW
    if (!rst_n_i)
        lfw_rc <= #UDLY 1'b0;
    else if (ser_rd)
        lfw_rc <= #UDLY lfw;
    else
        lfw_rc <= #UDLY lfw_rc | lfw;
end

/* type: RC; addr: 0x42; bitposition: 5; size: 1
Error Correction of Control Register Failed
1B , Failed
0B , No fail
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H42_SERXCTRL_REG_INVALID
    if (!rst_n_i)
        ctrl_reg_invalid_rc <= #UDLY 1'b0;
    else if (ser_rd)
        ctrl_reg_invalid_rc <= #UDLY ctrl_reg_invalid;
    else
        ctrl_reg_invalid_rc <= #UDLY ctrl_reg_invalid_rc | ctrl_reg_invalid;
end

/* type: R; addr: 0x42; bitposition: 4; size: 1
global test mode
1B , Entered
0B , Not in global test mode
*/
wire  gtm_ro = gtm;
/* type: R; addr: 0x42; bitposition: 3; size: 1
Phase Cut off Activation
1B , Activated
0B , Deactivated
*/
wire  apc_act_ro = apc_act;
// ser [2] reserved, reset 1'b0
/* type: R; addr: 0x42; bitposition: 1; size: 1
Limp Home Mode
1B , In Limp Home Mode
0B , Not in Limp Home Mode (default)
*/
wire  limp_on_ro = limp_on;
/* type: RC; addr: 0x42; bitposition: 0; size: 1
Reduced Operation Mode has occurred
1B , ROM occurred
0B , No ROM occurred
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H42_SERXROM
    if (!rst_n_i)
        rom_rc <= #UDLY 1'b0;
    else if (ser_rd)
        rom_rc <= #UDLY rom;
    else
        rom_rc <= #UDLY rom_rc | rom;
end


////////////// err_i_1 register block (0x43) ///////////////
// err_i_1 [7] reserved, reset 1'b0
/* type: RC; addr: 0x43; bitposition: 6; size: 1
CB Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_UV_CB
    if (!rst_n_i)
        err_uv_cb_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_uv_cb_rc <= #UDLY err_uv_cb;
    else
        err_uv_cb_rc <= #UDLY err_uv_cb_rc | err_uv_cb;
end

/* type: RC; addr: 0x43; bitposition: 5; size: 1
Undervoltage Internal Regulator 5 Error for Reduced
Operation Mode
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_UV_REG5
    if (!rst_n_i)
        err_uv_reg5_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_uv_reg5_rc <= #UDLY err_uv_reg5;
    else
        err_uv_reg5_rc <= #UDLY err_uv_reg5_rc | err_uv_reg5;
end

/* type: RC; addr: 0x43; bitposition: 4; size: 1
Undervoltage Internal Regulator 6 Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_UV_REG6
    if (!rst_n_i)
        err_uv_reg6_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_uv_reg6_rc <= #UDLY err_uv_reg6;
    else
        err_uv_reg6_rc <= #UDLY err_uv_reg6_rc | err_uv_reg6;
end

/* type: RC; addr: 0x43; bitposition: 3; size: 1
Overvoltage Internal Regulator 6 Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_OV_REG6
    if (!rst_n_i)
        err_ov_reg6_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_ov_reg6_rc <= #UDLY err_ov_reg6;
    else
        err_ov_reg6_rc <= #UDLY err_ov_reg6_rc | err_ov_reg6;
end

/* type: RC; addr: 0x43; bitposition: 2; size: 1
Undervoltage Internal Regulator 4 Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_UV_REG4
    if (!rst_n_i)
        err_uv_reg4_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_uv_reg4_rc <= #UDLY err_uv_reg4;
    else
        err_uv_reg4_rc <= #UDLY err_uv_reg4_rc | err_uv_reg4;
end

/* type: RC; addr: 0x43; bitposition: 1; size: 1
Undervoltage External VCC for Reduced Operation Mode
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_UV_VCC_ROM
    if (!rst_n_i)
        err_uv_vcc_rom_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_uv_vcc_rom_rc <= #UDLY err_uv_vcc_rom;
    else
        err_uv_vcc_rom_rc <= #UDLY err_uv_vcc_rom_rc | err_uv_vcc_rom;
end

/* type: RC; addr: 0x43; bitposition: 0; size: 1
Overvoltage Internal Regulator 1 Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H43_ERR_I_1XERR_OV_REG1
    if (!rst_n_i)
        err_ov_reg1_rc <= #UDLY 1'b0;
    else if (err_i_1_rd)
        err_ov_reg1_rc <= #UDLY err_ov_reg1;
    else
        err_ov_reg1_rc <= #UDLY err_ov_reg1_rc | err_ov_reg1;
end


////////////// err_i_2 register block (0x44) ///////////////
/* type: RC; addr: 0x44; bitposition: 7; size: 1
High-side Buffer Capacitor 1 Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_OV_BS1
    if (!rst_n_i)
        err_ov_bs1_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_ov_bs1_rc <= #UDLY err_ov_bs1;
    else
        err_ov_bs1_rc <= #UDLY err_ov_bs1_rc | err_ov_bs1;
end

/* type: RC; addr: 0x44; bitposition: 6; size: 1
High-side Buffer Capacitor 2 Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_OV_BS2
    if (!rst_n_i)
        err_ov_bs2_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_ov_bs2_rc <= #UDLY err_ov_bs2;
    else
        err_ov_bs2_rc <= #UDLY err_ov_bs2_rc | err_ov_bs2;
end

/* type: RC; addr: 0x44; bitposition: 5; size: 1
High-side Buffer Capacitor 3 Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_OV_BS3
    if (!rst_n_i)
        err_ov_bs3_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_ov_bs3_rc <= #UDLY err_ov_bs3;
    else
        err_ov_bs3_rc <= #UDLY err_ov_bs3_rc | err_ov_bs3;
end

/* type: RC; addr: 0x44; bitposition: 4; size: 1
Charge Pump 1 Overload Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_CP1
    if (!rst_n_i)
        err_cp1_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_cp1_rc <= #UDLY err_cp1;
    else
        err_cp1_rc <= #UDLY err_cp1_rc | err_cp1;
end

/* type: RC; addr: 0x44; bitposition: 3; size: 1
Charge Pump 2 Overload Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_CP2
    if (!rst_n_i)
        err_cp2_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_cp2_rc <= #UDLY err_cp2;
    else
        err_cp2_rc <= #UDLY err_cp2_rc | err_cp2;
end

/* type: RC; addr: 0x44; bitposition: 2; size: 1
High-side Buffer Capacitor 1 Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_UV_BS1
    if (!rst_n_i)
        err_uv_bs1_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_uv_bs1_rc <= #UDLY err_uv_bs1;
    else
        err_uv_bs1_rc <= #UDLY err_uv_bs1_rc | err_uv_bs1;
end

/* type: RC; addr: 0x44; bitposition: 1; size: 1
High-side Buffer Capacitor 2 Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_UV_BS2
    if (!rst_n_i)
        err_uv_bs2_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_uv_bs2_rc <= #UDLY err_uv_bs2;
    else
        err_uv_bs2_rc <= #UDLY err_uv_bs2_rc | err_uv_bs2;
end

/* type: RC; addr: 0x44; bitposition: 0; size: 1
High-side Buffer Capacitor 3 Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H44_ERR_I_2XERR_UV_BS3
    if (!rst_n_i)
        err_uv_bs3_rc <= #UDLY 1'b0;
    else if (err_i_2_rd)
        err_uv_bs3_rc <= #UDLY err_uv_bs3;
    else
        err_uv_bs3_rc <= #UDLY err_uv_bs3_rc | err_uv_bs3;
end


////////////// err_e register block (0x45) ///////////////
// err_e [7] reserved, reset 1'b0
/* type: RC; addr: 0x45; bitposition: 6; size: 1
Load Dump Detection CH2 at Pin VDHP
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_OV_LD_VDH
    if (!rst_n_i)
        err_ov_ld_vdh_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_ov_ld_vdh_rc <= #UDLY err_ov_ld_vdh;
    else
        err_ov_ld_vdh_rc <= #UDLY err_ov_ld_vdh_rc | err_ov_ld_vdh;
end

/* type: RC; addr: 0x45; bitposition: 5; size: 1
VCC Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_OV_VCC
    if (!rst_n_i)
        err_ov_vcc_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_ov_vcc_rc <= #UDLY err_ov_vcc;
    else
        err_ov_vcc_rc <= #UDLY err_ov_vcc_rc | err_ov_vcc;
end

/* type: RC; addr: 0x45; bitposition: 4; size: 1
VCC Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_UV_VCC
    if (!rst_n_i)
        err_uv_vcc_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_uv_vcc_rc <= #UDLY err_uv_vcc;
    else
        err_uv_vcc_rc <= #UDLY err_uv_vcc_rc | err_uv_vcc;
end

/* type: RC; addr: 0x45; bitposition: 3; size: 1
Vs Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_UV_VS
    if (!rst_n_i)
        err_uv_vs_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_uv_vs_rc <= #UDLY err_uv_vs;
    else
        err_uv_vs_rc <= #UDLY err_uv_vs_rc | err_uv_vs;
end

/* type: RC; addr: 0x45; bitposition: 2; size: 1
Vs Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_OV_VS
    if (!rst_n_i)
        err_ov_vs_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_ov_vs_rc <= #UDLY err_ov_vs;
    else
        err_ov_vs_rc <= #UDLY err_ov_vs_rc | err_ov_vs;
end

/* type: RC; addr: 0x45; bitposition: 1; size: 1
VDHP Undervoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_UV_VDH
    if (!rst_n_i)
        err_uv_vdh_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_uv_vdh_rc <= #UDLY err_uv_vdh;
    else
        err_uv_vdh_rc <= #UDLY err_uv_vdh_rc | err_uv_vdh;
end

/* type: RC; addr: 0x45; bitposition: 0; size: 1
VDHP Overvoltage Detection Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H45_ERR_EXERR_OV_VDH
    if (!rst_n_i)
        err_ov_vdh_rc <= #UDLY 1'b0;
    else if (err_e_rd)
        err_ov_vdh_rc <= #UDLY err_ov_vdh;
    else
        err_ov_vdh_rc <= #UDLY err_ov_vdh_rc | err_ov_vdh;
end


////////////// err_sd register block (0x46) ///////////////
/* type: RC; addr: 0x46; bitposition: 7; size: 1
Overtemperature Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_OT
    if (!rst_n_i)
        sd_ot_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_ot_rc <= #UDLY sd_ot;
    else
        sd_ot_rc <= #UDLY sd_ot_rc | sd_ot;
end

/* type: RC; addr: 0x46; bitposition: 6; size: 1
Vs Overvoltage Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_OV_VS
    if (!rst_n_i)
        sd_ov_vs_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_ov_vs_rc <= #UDLY sd_ov_vs;
    else
        sd_ov_vs_rc <= #UDLY sd_ov_vs_rc | sd_ov_vs;
end

/* type: RC; addr: 0x46; bitposition: 5; size: 1
VDHP Overvoltage Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_OV_VDH
    if (!rst_n_i)
        sd_ov_vdh_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_ov_vdh_rc <= #UDLY sd_ov_vdh;
    else
        sd_ov_vdh_rc <= #UDLY sd_ov_vdh_rc | sd_ov_vdh;
end

/* type: RC; addr: 0x46; bitposition: 4; size: 1
CB Undervoltage Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_UV_CB
    if (!rst_n_i)
        sd_uv_cb_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_uv_cb_rc <= #UDLY sd_uv_cb;
    else
        sd_uv_cb_rc <= #UDLY sd_uv_cb_rc | sd_uv_cb;
end

/* type: RC; addr: 0x46; bitposition: 3; size: 1
Internal Clock Supervision Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_CLKFAIL
    if (!rst_n_i)
        sd_clkfail_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_clkfail_rc <= #UDLY sd_clkfail;
    else
        sd_clkfail_rc <= #UDLY sd_clkfail_rc | sd_clkfail;
end

/* type: RC; addr: 0x46; bitposition: 2; size: 1
Charge Pump Overvoltage Shutdown at Pin CB or Pin CH2-CL2
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_OV_CP
    if (!rst_n_i)
        sd_ov_cp_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_ov_cp_rc <= #UDLY sd_ov_cp;
    else
        sd_ov_cp_rc <= #UDLY sd_ov_cp_rc | sd_ov_cp;
end

/* type: RC; addr: 0x46; bitposition: 1; size: 1
Vs Path Charge Pump Input Overload
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_CP1
    if (!rst_n_i)
        sd_cp1_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_cp1_rc <= #UDLY sd_cp1;
    else
        sd_cp1_rc <= #UDLY sd_cp1_rc | sd_cp1;
end

/* type: RC; addr: 0x46; bitposition: 0; size: 1
Digital Driving Path Stucked Shutdown
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H46_ERR_SDXSD_DDP_STUCK
    if (!rst_n_i)
        sd_ddp_stuck_rc <= #UDLY 1'b0;
    else if (err_sd_rd)
        sd_ddp_stuck_rc <= #UDLY sd_ddp_stuck;
    else
        sd_ddp_stuck_rc <= #UDLY sd_ddp_stuck_rc | sd_ddp_stuck;
end


////////////// err_scd register block (0x47) ///////////////
/* type: RC; addr: 0x47; bitposition: 7; size: 1
Short Circuit Detection at High-side 1
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_HS1
    if (!rst_n_i)
        err_scd_hs1_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_hs1_rc <= #UDLY err_scd_hs1;
    else
        err_scd_hs1_rc <= #UDLY err_scd_hs1_rc | err_scd_hs1;
end

/* type: RC; addr: 0x47; bitposition: 6; size: 1
Short Circuit Detection at High-side 2
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_HS2
    if (!rst_n_i)
        err_scd_hs2_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_hs2_rc <= #UDLY err_scd_hs2;
    else
        err_scd_hs2_rc <= #UDLY err_scd_hs2_rc | err_scd_hs2;
end

/* type: RC; addr: 0x47; bitposition: 5; size: 1
Short Circuit Detection at High-side 3
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_HS3
    if (!rst_n_i)
        err_scd_hs3_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_hs3_rc <= #UDLY err_scd_hs3;
    else
        err_scd_hs3_rc <= #UDLY err_scd_hs3_rc | err_scd_hs3;
end

/* type: RC; addr: 0x47; bitposition: 4; size: 1
Short Circuit Detection at Low-side 1
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_LS1
    if (!rst_n_i)
        err_scd_ls1_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_ls1_rc <= #UDLY err_scd_ls1;
    else
        err_scd_ls1_rc <= #UDLY err_scd_ls1_rc | err_scd_ls1;
end

/* type: RC; addr: 0x47; bitposition: 3; size: 1
Short Circuit Detection at Low-side 2
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_LS2
    if (!rst_n_i)
        err_scd_ls2_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_ls2_rc <= #UDLY err_scd_ls2;
    else
        err_scd_ls2_rc <= #UDLY err_scd_ls2_rc | err_scd_ls2;
end

/* type: RC; addr: 0x47; bitposition: 2; size: 1
Short Circuit Detection at Low-side 3
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H47_ERR_SCDXERR_SCD_LS3
    if (!rst_n_i)
        err_scd_ls3_rc <= #UDLY 1'b0;
    else if (err_scd_rd)
        err_scd_ls3_rc <= #UDLY err_scd_ls3;
    else
        err_scd_ls3_rc <= #UDLY err_scd_ls3_rc | err_scd_ls3;
end

// err_scd [1:0] reserved, reset 2'b00

////////////// err_indiag register block (0x48) ///////////////
/* type: RC; addr: 0x48; bitposition: 7; size: 1
Input Pattern Violation at IH1_N
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_HS1
    if (!rst_n_i)
        err_ind_hs1_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_hs1_rc <= #UDLY err_ind_hs1;
    else
        err_ind_hs1_rc <= #UDLY err_ind_hs1_rc | err_ind_hs1;
end

/* type: RC; addr: 0x48; bitposition: 6; size: 1
Input Pattern Violation at IH2_N
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_HS2
    if (!rst_n_i)
        err_ind_hs2_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_hs2_rc <= #UDLY err_ind_hs2;
    else
        err_ind_hs2_rc <= #UDLY err_ind_hs2_rc | err_ind_hs2;
end

/* type: RC; addr: 0x48; bitposition: 5; size: 1
Input Pattern Violation at IH3_N
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_HS3
    if (!rst_n_i)
        err_ind_hs3_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_hs3_rc <= #UDLY err_ind_hs3;
    else
        err_ind_hs3_rc <= #UDLY err_ind_hs3_rc | err_ind_hs3;
end

/* type: RC; addr: 0x48; bitposition: 4; size: 1
Input Pattern Violation at IL1
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_LS1
    if (!rst_n_i)
        err_ind_ls1_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_ls1_rc <= #UDLY err_ind_ls1;
    else
        err_ind_ls1_rc <= #UDLY err_ind_ls1_rc | err_ind_ls1;
end

/* type: RC; addr: 0x48; bitposition: 3; size: 1
Input Pattern Violation at IL2
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_LS2
    if (!rst_n_i)
        err_ind_ls2_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_ls2_rc <= #UDLY err_ind_ls2;
    else
        err_ind_ls2_rc <= #UDLY err_ind_ls2_rc | err_ind_ls2;
end

/* type: RC; addr: 0x48; bitposition: 2; size: 1
Input Pattern Violation at IL3
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H48_ERR_INDIAGXERR_IND_LS3
    if (!rst_n_i)
        err_ind_ls3_rc <= #UDLY 1'b0;
    else if (err_indiag_rd)
        err_ind_ls3_rc <= #UDLY err_ind_ls3;
    else
        err_ind_ls3_rc <= #UDLY err_ind_ls3_rc | err_ind_ls3;
end

// err_indiag [1:0] reserved, reset 2'b00

////////////// err_osf register block (0x49) ///////////////
/* type: RC; addr: 0x49; bitposition: 7; size: 1
Output Stage High-side 3 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_HS3
    if (!rst_n_i)
        err_osf_hs3_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_hs3_rc <= #UDLY err_osf_hs3;
    else
        err_osf_hs3_rc <= #UDLY err_osf_hs3_rc | err_osf_hs3;
end

/* type: RC; addr: 0x49; bitposition: 6; size: 1
Output Stage High-side 2 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_HS2
    if (!rst_n_i)
        err_osf_hs2_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_hs2_rc <= #UDLY err_osf_hs2;
    else
        err_osf_hs2_rc <= #UDLY err_osf_hs2_rc | err_osf_hs2;
end

/* type: RC; addr: 0x49; bitposition: 5; size: 1
Output Stage High-side 1 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_HS1
    if (!rst_n_i)
        err_osf_hs1_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_hs1_rc <= #UDLY err_osf_hs1;
    else
        err_osf_hs1_rc <= #UDLY err_osf_hs1_rc | err_osf_hs1;
end

/* type: RC; addr: 0x49; bitposition: 4; size: 1
Output Stage Low-side 3 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_LS3
    if (!rst_n_i)
        err_osf_ls3_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_ls3_rc <= #UDLY err_osf_ls3;
    else
        err_osf_ls3_rc <= #UDLY err_osf_ls3_rc | err_osf_ls3;
end

/* type: RC; addr: 0x49; bitposition: 3; size: 1
Output Stage Low-side 2 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_LS2
    if (!rst_n_i)
        err_osf_ls2_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_ls2_rc <= #UDLY err_osf_ls2;
    else
        err_osf_ls2_rc <= #UDLY err_osf_ls2_rc | err_osf_ls2;
end

/* type: RC; addr: 0x49; bitposition: 2; size: 1
Output Stage Low-side 1 Feedback Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H49_ERR_OSFXERR_OSF_LS1
    if (!rst_n_i)
        err_osf_ls1_rc <= #UDLY 1'b0;
    else if (err_osf_rd)
        err_osf_ls1_rc <= #UDLY err_osf_ls1;
    else
        err_osf_ls1_rc <= #UDLY err_osf_ls1_rc | err_osf_ls1;
end

// err_osf [1:0] reserved, reset 2'b00

////////////// err_spiconf register block (0x4A) ///////////////
// err_spiconf [7] reserved, reset 1'b0
/* type: RC; addr: 0x4A; bitposition: 6; size: 1
Configuration Signature Invalid
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXCONF_SIG_INVALID
    if (!rst_n_i)
        conf_sig_invalid_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        conf_sig_invalid_rc <= #UDLY conf_sig_invalid;
    else
        conf_sig_invalid_rc <= #UDLY conf_sig_invalid_rc | conf_sig_invalid;
end

/* type: RC; addr: 0x4A; bitposition: 5; size: 1
Configuration Time-Out
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXCONF_TO
    if (!rst_n_i)
        conf_to_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        conf_to_rc <= #UDLY conf_to;
    else
        conf_to_rc <= #UDLY conf_to_rc | conf_to;
end

/* type: RC; addr: 0x4A; bitposition: 4; size: 1
Invalid Address Access
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXSPI_ADD_INVALID
    if (!rst_n_i)
        spi_add_invalid_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        spi_add_invalid_rc <= #UDLY spi_add_invalid;
    else
        spi_add_invalid_rc <= #UDLY spi_add_invalid_rc | spi_add_invalid;
end

/* type: RC; addr: 0x4A; bitposition: 3; size: 1
SPI CRC Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXERR_SPI_CRC
    if (!rst_n_i)
        err_spi_crc_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        err_spi_crc_rc <= #UDLY err_spi_crc;
    else
        err_spi_crc_rc <= #UDLY err_spi_crc_rc | err_spi_crc;
end

/* type: RC; addr: 0x4A; bitposition: 2; size: 1
SPI watchdog Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXERR_SPI_WD
    if (!rst_n_i)
        err_spi_wd_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        err_spi_wd_rc <= #UDLY err_spi_wd;
    else
        err_spi_wd_rc <= #UDLY err_spi_wd_rc | err_spi_wd;
end

/* type: RC; addr: 0x4A; bitposition: 1; size: 1
SPI Time-out
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXERR_SPI_TO
    if (!rst_n_i)
        err_spi_to_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        err_spi_to_rc <= #UDLY err_spi_to;
    else
        err_spi_to_rc <= #UDLY err_spi_to_rc | err_spi_to;
end

/* type: RC; addr: 0x4A; bitposition: 0; size: 1
SPI Frame Error
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4A_ERR_SPICONFXERR_SPI_FRAME
    if (!rst_n_i)
        err_spi_frame_rc <= #UDLY 1'b0;
    else if (err_spiconf_rd)
        err_spi_frame_rc <= #UDLY err_spi_frame;
    else
        err_spi_frame_rc <= #UDLY err_spi_frame_rc | err_spi_frame;
end


////////////// err_op_12 register block (0x4B) ///////////////
/* type: RC; addr: 0x4B; bitposition: 7; size: 1
Current Sense Amplifier 2 Calibration Failed
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP2_CALIB
    if (!rst_n_i)
        err_op2_calib_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op2_calib_rc <= #UDLY err_op2_calib;
    else
        err_op2_calib_rc <= #UDLY err_op2_calib_rc | err_op2_calib;
end

/* type: RC; addr: 0x4B; bitposition: 6; size: 1
Current Sense Amplifier 2 Supply Overvoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP2_OV
    if (!rst_n_i)
        err_op2_ov_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op2_ov_rc <= #UDLY err_op2_ov;
    else
        err_op2_ov_rc <= #UDLY err_op2_ov_rc | err_op2_ov;
end

/* type: RC; addr: 0x4B; bitposition: 5; size: 1
Current Sense Amplifier 2 Supply Undervoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP2_UV
    if (!rst_n_i)
        err_op2_uv_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op2_uv_rc <= #UDLY err_op2_uv;
    else
        err_op2_uv_rc <= #UDLY err_op2_uv_rc | err_op2_uv;
end

/* type: RC; addr: 0x4B; bitposition: 4; size: 1
Current Sense Amplifier 2 Overcurrent
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OC_OP2
    if (!rst_n_i)
        err_oc_op2_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_oc_op2_rc <= #UDLY err_oc_op2;
    else
        err_oc_op2_rc <= #UDLY err_oc_op2_rc | err_oc_op2;
end

/* type: RC; addr: 0x4B; bitposition: 3; size: 1
Current Sense Amplifier 1 Calibration Failed
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP1_CALIB
    if (!rst_n_i)
        err_op1_calib_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op1_calib_rc <= #UDLY err_op1_calib;
    else
        err_op1_calib_rc <= #UDLY err_op1_calib_rc | err_op1_calib;
end

/* type: RC; addr: 0x4B; bitposition: 2; size: 1
Current Sense Amplifier 1 and VRO Buffer Supply Overvoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP1_OV
    if (!rst_n_i)
        err_op1_ov_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op1_ov_rc <= #UDLY err_op1_ov;
    else
        err_op1_ov_rc <= #UDLY err_op1_ov_rc | err_op1_ov;
end

/* type: RC; addr: 0x4B; bitposition: 1; size: 1
Current Sense Amplifier 1 and VRO Buffer Supply
Undervoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OP1_UV
    if (!rst_n_i)
        err_op1_uv_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_op1_uv_rc <= #UDLY err_op1_uv;
    else
        err_op1_uv_rc <= #UDLY err_op1_uv_rc | err_op1_uv;
end

/* type: RC; addr: 0x4B; bitposition: 0; size: 1
Current Sense Amplifier 1 Overcurrent
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4B_ERR_OP_12XERR_OC_OP1
    if (!rst_n_i)
        err_oc_op1_rc <= #UDLY 1'b0;
    else if (err_op_12_rd)
        err_oc_op1_rc <= #UDLY err_oc_op1;
    else
        err_oc_op1_rc <= #UDLY err_oc_op1_rc | err_oc_op1;
end


////////////// err_op_3 register block (0x4C) ///////////////
// err_op_3 [7:4] reserved, reset 4'b0000
/* type: RC; addr: 0x4C; bitposition: 3; size: 1
Current Sense Amplifier 3 Calibration Failed
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4C_ERR_OP_3XERR_OP3_CALIB
    if (!rst_n_i)
        err_op3_calib_rc <= #UDLY 1'b0;
    else if (err_op_3_rd)
        err_op3_calib_rc <= #UDLY err_op3_calib;
    else
        err_op3_calib_rc <= #UDLY err_op3_calib_rc | err_op3_calib;
end

/* type: RC; addr: 0x4C; bitposition: 2; size: 1
Current Sense Amplifier 3 Supply Overvoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4C_ERR_OP_3XERR_OP3_OV
    if (!rst_n_i)
        err_op3_ov_rc <= #UDLY 1'b0;
    else if (err_op_3_rd)
        err_op3_ov_rc <= #UDLY err_op3_ov;
    else
        err_op3_ov_rc <= #UDLY err_op3_ov_rc | err_op3_ov;
end

/* type: RC; addr: 0x4C; bitposition: 1; size: 1
Current Sense Amplifier 3 Supply Undervoltage
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4C_ERR_OP_3XERR_OP3_UV
    if (!rst_n_i)
        err_op3_uv_rc <= #UDLY 1'b0;
    else if (err_op_3_rd)
        err_op3_uv_rc <= #UDLY err_op3_uv;
    else
        err_op3_uv_rc <= #UDLY err_op3_uv_rc | err_op3_uv;
end

/* type: RC; addr: 0x4C; bitposition: 0; size: 1
Current Sense Amplifier 3 Overcurrent
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4C_ERR_OP_3XERR_OC_OP3
    if (!rst_n_i)
        err_oc_op3_rc <= #UDLY 1'b0;
    else if (err_op_3_rd)
        err_oc_op3_rc <= #UDLY err_oc_op3;
    else
        err_oc_op3_rc <= #UDLY err_oc_op3_rc | err_oc_op3;
end


////////////// err_outp register block (0x4D) ///////////////
// err_outp [7:5] reserved, reset 3'b000
/* type: RC; addr: 0x4D; bitposition: 4; size: 1
PFB3 Pin Shorted
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4D_ERR_OUTPXERR_OUTP_PFB3
    if (!rst_n_i)
        err_outp_pfb3_rc <= #UDLY 1'b0;
    else if (err_outp_rd)
        err_outp_pfb3_rc <= #UDLY err_outp_pfb3;
    else
        err_outp_pfb3_rc <= #UDLY err_outp_pfb3_rc | err_outp_pfb3;
end

/* type: RC; addr: 0x4D; bitposition: 3; size: 1
PFB2 Pin Shorted
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4D_ERR_OUTPXERR_OUTP_PFB2
    if (!rst_n_i)
        err_outp_pfb2_rc <= #UDLY 1'b0;
    else if (err_outp_rd)
        err_outp_pfb2_rc <= #UDLY err_outp_pfb2;
    else
        err_outp_pfb2_rc <= #UDLY err_outp_pfb2_rc | err_outp_pfb2;
end

/* type: RC; addr: 0x4D; bitposition: 2; size: 1
PFB1 Pin Shorted
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4D_ERR_OUTPXERR_OUTP_PFB1
    if (!rst_n_i)
        err_outp_pfb1_rc <= #UDLY 1'b0;
    else if (err_outp_rd)
        err_outp_pfb1_rc <= #UDLY err_outp_pfb1;
    else
        err_outp_pfb1_rc <= #UDLY err_outp_pfb1_rc | err_outp_pfb1;
end

/* type: RC; addr: 0x4D; bitposition: 1; size: 1
MISO Pin Shorted
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4D_ERR_OUTPXERR_OUTP_MISO
    if (!rst_n_i)
        err_outp_miso_rc <= #UDLY 1'b0;
    else if (err_outp_rd)
        err_outp_miso_rc <= #UDLY err_outp_miso;
    else
        err_outp_miso_rc <= #UDLY err_outp_miso_rc | err_outp_miso;
end

/* type: RC; addr: 0x4D; bitposition: 0; size: 1
ERR_N Pin Shorted
1B , Error set
0B , No error
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H4D_ERR_OUTPXERR_OUTP_ERRN
    if (!rst_n_i)
        err_outp_errn_rc <= #UDLY 1'b0;
    else if (err_outp_rd)
        err_outp_errn_rc <= #UDLY err_outp_errn;
    else
        err_outp_errn_rc <= #UDLY err_outp_errn_rc | err_outp_errn;
end


////////////// dsm_ls1 register block (0x4E) ///////////////
/* type: R; addr: 0x4E; bitposition: 0; size: 8
Low-side 1 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_ls1_ro = dsm_ls1;

////////////// dsm_ls2 register block (0x4F) ///////////////
/* type: R; addr: 0x4F; bitposition: 0; size: 8
Low-side 2 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_ls2_ro = dsm_ls2;

////////////// dsm_ls3 register block (0x50) ///////////////
/* type: R; addr: 0x50; bitposition: 0; size: 8
Low-side 3 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_ls3_ro = dsm_ls3;

////////////// dsm_hs1 register block (0x51) ///////////////
/* type: R; addr: 0x51; bitposition: 0; size: 8
High-side 1 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_hs1_ro = dsm_hs1;

////////////// dsm_hs2 register block (0x52) ///////////////
/* type: R; addr: 0x52; bitposition: 0; size: 8
High-side 2 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_hs2_ro = dsm_hs2;

////////////// dsm_hs3 register block (0x53) ///////////////
/* type: R; addr: 0x53; bitposition: 0; size: 8
High-side 3 Drain Source Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] dsm_hs3_ro = dsm_hs3;

////////////// rdm_ls1 register block (0x54) ///////////////
/* type: R; addr: 0x54; bitposition: 0; size: 8
Low-side 1 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_ls1_ro = rdm_ls1;

////////////// rdm_ls2 register block (0x55) ///////////////
/* type: R; addr: 0x55; bitposition: 0; size: 8
Low-side 2 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_ls2_ro = rdm_ls2;

////////////// rdm_ls3 register block (0x56) ///////////////
/* type: R; addr: 0x56; bitposition: 0; size: 8
Low-side 3 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_ls3_ro = rdm_ls3;

////////////// rdm_hs1 register block (0x57) ///////////////
/* type: R; addr: 0x57; bitposition: 0; size: 8
High-side 1 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_hs1_ro = rdm_hs1;

////////////// rdm_hs2 register block (0x58) ///////////////
/* type: R; addr: 0x58; bitposition: 0; size: 8
High-side 2 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_hs2_ro = rdm_hs2;

////////////// rdm_hs3 register block (0x59) ///////////////
/* type: R; addr: 0x59; bitposition: 0; size: 8
High-side 3 Reverse Diode Measurement Result (Two's
Complement)
[formula: (value-1)*1.215/104; unit: Volt]
01111111B , 1.472 V - Maximum value
10000000B , -1.496 V - Minimum value
*/
wire [7:0] rdm_hs3_ro = rdm_hs3;

////////////// temp_ls1 register block (0x5A) ///////////////
/* type: R; addr: 0x5A; bitposition: 0; size: 8
Low-side 1 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_ls1_ro = temp_ls1;

////////////// temp_ls2 register block (0x5B) ///////////////
/* type: R; addr: 0x5B; bitposition: 0; size: 8
Low-side 2 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_ls2_ro = temp_ls2;

////////////// temp_ls3 register block (0x5C) ///////////////
/* type: R; addr: 0x5C; bitposition: 0; size: 8
Low-side 3 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_ls3_ro = temp_ls3;

////////////// temp_hs1 register block (0x5D) ///////////////
/* type: R; addr: 0x5D; bitposition: 0; size: 8
High-side 1 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_hs1_ro = temp_hs1;

////////////// temp_hs2 register block (0x5E) ///////////////
/* type: R; addr: 0x5E; bitposition: 0; size: 8
High-side 2 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_hs2_ro = temp_hs2;

////////////// temp_hs3 register block (0x5F) ///////////////
/* type: R; addr: 0x5F; bitposition: 0; size: 8
High-side 3 Output Stage Temperature
[formula: value*2.74*1.215/1.2/255; unit: Volt]
11111111B , 2.774 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] temp_hs3_ro = temp_hs3;

////////////// wwlc register block (0x60) ///////////////
// wwlc [7:5] reserved, reset 3'b000
/* type: R; addr: 0x60; bitposition: 0; size: 5
Window Watchdog Loop Counter
10000B , Maximum Value
00000B , Minimum Value (default)
*/
wire [4:0] wwlc_ro = wwlc;

////////////// res_cc1 register block (0x61) ///////////////
/* type: R; addr: 0x61; bitposition: 0; size: 8
clock counter window watchdog low byte
11111111B , Maximum Value
00000000B , Minimum Value
*/
wire [7:0] cc_lowb_ro = cc_lowb;

////////////// res_cc2 register block (0x62) ///////////////
/* type: R; addr: 0x62; bitposition: 0; size: 8
clock counter window watchdog medium byte
11111111B , Maximum Value
00000000B , Minimum Value
*/
wire [7:0] cc_medb_ro = cc_medb;

////////////// res_cc3 register block (0x63) ///////////////
/* type: R; addr: 0x63; bitposition: 0; size: 8
clock counter window watchdog high byte
11111111B , Maximum Value
00000000B , Minimum Value
*/
wire [7:0] cc_highb_ro = cc_highb;

////////////// res_vcc register block (0x64) ///////////////
/* type: R; addr: 0x64; bitposition: 0; size: 8
VCC Measurement Result
[formula: value*5.48*1.215/1.2/255; unit: Volt]
11111111B , 5.55 V - Maximum value
00000000B , 0 V - Minimum Value
*/
wire [7:0] res_vcc_ro = res_vcc;

////////////// res_cb register block (0x65) ///////////////
/* type: R; addr: 0x65; bitposition: 0; size: 8
CB Measurement Result
[formula: value*19.44/255; unit: Volt]
11111111B , 19.44 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] res_cb_ro = res_cb;

////////////// res_vs register block (0x66) ///////////////
/* type: R; addr: 0x66; bitposition: 0; size: 8
Vs Measurement Result
[formula: value*77.76/255; unit: Volt]
11111111B , 77.76 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] res_vs_ro = res_vs;

////////////// res_vdh register block (0x67) ///////////////
/* type: R; addr: 0x67; bitposition: 0; size: 8
VDHP Measurement Result
[formula: value*77.76/255; unit: Volt]
11111111B , 77.76 V - Maximum value
00000000B , 0 V - Minimum value
*/
wire [7:0] res_vdh_ro = res_vdh;

////////////// user_reg register block (0x68) ///////////////
/* type: RW; addr: 0x68; bitposition: 0; size: 8
user define register control 
when continu write 0x11 0x22 0x33 , user-define-register valid
write 0x6F any data must exit user-define-register invalid
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H68_USER_REGXUSER_REG
    if (!rst_n_i)
        user_reg <= #UDLY 8'b00000000;
    else if (user_reg_wr)
        user_reg <= #UDLY wr_data[7:0];
end


////////////// page1_en register block (0x69) ///////////////
/* type: RW; addr: 0x69; bitposition: 7; size: 1
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H69_PAGE1_ENXFRAME_ADDRBIT7
    if (!rst_n_i)
        frame_addrbit7 <= #UDLY 1'b0;
    else if (page1_en_wr && frame_addr_en_i)
        frame_addrbit7 <= #UDLY wr_data[7];
end

/* type: RW; addr: 0x69; bitposition: 5; size: 2
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H69_PAGE1_ENXSOFT_ADDRBIT7_EN
    if (!rst_n_i)
        soft_addrbit7_en <= #UDLY 2'b00;
    else if (page0_set_i)
        soft_addrbit7_en <= #UDLY 2'b00;
    else if (page1_en_wr && page1_unlocked_i)
        soft_addrbit7_en <= #UDLY wr_data[6:5];
end

/* type: R; addr: 0x69; bitposition: 4; size: 1
0: 0x7f page 0 status,
1: 0x7f page 1 status
*/
wire  page1_st_0x7f_ro = page1_st_0x7f;
/* type: RW; addr: 0x69; bitposition: 0; size: 4
*/
always_ff @(posedge clk_i or negedge rst_n_i) begin : H69_PAGE1_ENXSOFT_ADDRBIT7_PASSWORD
    if (!rst_n_i)
        soft_addrbit7_password <= #UDLY 4'b0000;
    else if (page1_en_wr)
        soft_addrbit7_password <= #UDLY wr_data[3:0];
end


// Register bit assign logic
assign conf_sig_reg[7:0]   = crc                      ; // 0x00
assign conf_gen_1_reg[7:5] = tl_ot_w                  ; // 0x01
assign conf_gen_1_reg[4]   = in_diag_act              ; // 0x01
assign conf_gen_1_reg[3]   = spi_wwd_act              ; // 0x01
assign conf_gen_1_reg[2]   = limp_act                 ; // 0x01
assign conf_gen_1_reg[1]   = vcc_sup_off              ; // 0x01
assign conf_gen_1_reg[0]   = vcc_select               ; // 0x01
assign conf_gen_2_reg[7]   = tl_oc_op                 ; // 0x02
assign conf_gen_2_reg[6]   = dis_ov_bh                ; // 0x02
assign conf_gen_2_reg[5]   = dis_ov_ld_vdh            ; // 0x02
assign conf_gen_2_reg[4]   = dis_sd_vdh               ; // 0x02
assign conf_gen_2_reg[3]   = en_vdh3                  ; // 0x02
assign conf_gen_2_reg[2]   = en_op3                   ; // 0x02
assign conf_gen_2_reg[1]   = en_op2                   ; // 0x02
assign conf_gen_2_reg[0]   = en_op1                   ; // 0x02
assign conf_gen_3_reg[7]   = 1'b0                     ; // 0x03
assign conf_gen_3_reg[6]   = en_art                   ; // 0x03
assign conf_gen_3_reg[5:3] = apc_tact                 ; // 0x03
assign conf_gen_3_reg[2:1] = apc_conf                 ; // 0x03
assign conf_gen_3_reg[0]   = art_scd                  ; // 0x03
assign conf_wwd_reg[7:5]   = wwd_count                ; // 0x04
assign conf_wwd_reg[4:2]   = wwd_ratio                ; // 0x04
assign conf_wwd_reg[1:0]   = wwd_tp                   ; // 0x04
assign tl_vs_reg[7:4]      = tl_ov_vs                 ; // 0x05
assign tl_vs_reg[3:0]      = tl_uv_vs                 ; // 0x05
assign tl_vdh_reg[7:4]     = tl_ov_vdh                ; // 0x06
assign tl_vdh_reg[3:0]     = tl_uv_vdh                ; // 0x06
assign tl_cbvcc_reg[7:4]   = tl_uv_cb                 ; // 0x07
assign tl_cbvcc_reg[3:2]   = tl_ov_vcc                ; // 0x07
assign tl_cbvcc_reg[1:0]   = tl_uv_vcc                ; // 0x07
assign fm_1_reg[7:6]       = fm_uv_cb                 ; // 0x08
assign fm_1_reg[5]         = 1'b1                     ; // 0x08
assign fm_1_reg[4]         = fm_cp2_off               ; // 0x08
assign fm_1_reg[3:2]       = 2'b00                    ; // 0x08
assign fm_1_reg[1:0]       = fm_uv_bs                 ; // 0x08
assign fm_2_reg[7:6]       = fm_act_apc               ; // 0x09
assign fm_2_reg[5:4]       = fm_spi_wwd               ; // 0x09
assign fm_2_reg[3:2]       = 2'b00                    ; // 0x09
assign fm_2_reg[1:0]       = fm_ot_w                  ; // 0x09
assign fm_3_reg[7:6]       = 2'b00                    ; // 0x0A
assign fm_3_reg[5:4]       = fm_uv_vs                 ; // 0x0A
assign fm_3_reg[3:2]       = fm_uv_vdh                ; // 0x0A
assign fm_3_reg[1:0]       = fm_uv_vcc                ; // 0x0A
assign fm_4_reg[7]         = 1'b0                     ; // 0x0B
assign fm_4_reg[6:5]       = fm_ov_vs                 ; // 0x0B
assign fm_4_reg[4:2]       = fm_ov_vdh                ; // 0x0B
assign fm_4_reg[1:0]       = fm_ov_vcc                ; // 0x0B
assign fm_5_reg[7:5]       = fm_scd                   ; // 0x0C
assign fm_5_reg[4]         = fm_outp_ol               ; // 0x0C
assign fm_5_reg[3:2]       = fm_osfb                  ; // 0x0C
assign fm_5_reg[1:0]       = fm_in_diag               ; // 0x0C
assign dt_hs_reg[7:0]      = dths                     ; // 0x0D
assign dt_ls_reg[7:0]      = dtls                     ; // 0x0E
assign ft_1_reg[7:6]       = f_uv_bs                  ; // 0x0F
assign ft_1_reg[5:4]       = f_uv_cb                  ; // 0x0F
assign ft_1_reg[3:2]       = f_uv_vdh                 ; // 0x0F
assign ft_1_reg[1:0]       = f_uv_vs                  ; // 0x0F
assign ft_2_reg[7:6]       = f_uv_vcc                 ; // 0x10
assign ft_2_reg[5:4]       = f_ov_vcc                 ; // 0x10
assign ft_2_reg[3:2]       = f_ov_vdh                 ; // 0x10
assign ft_2_reg[1:0]       = f_ov_vs                  ; // 0x10
assign ft_3_reg[7]         = f_ot_sd                  ; // 0x11
assign ft_3_reg[6:5]       = f_ot_w                   ; // 0x11
assign ft_3_reg[4:2]       = f_bl_scd                 ; // 0x11
assign ft_3_reg[1:0]       = f_fi_scd                 ; // 0x11
assign ft_4_reg[7:2]       = 6'b000000                ; // 0x12
assign ft_4_reg[1:0]       = f_oc_op                  ; // 0x12
assign fm_6_reg[7:6]       = fm_6_rsc_7_6             ; // 0x13
assign fm_6_reg[5:4]       = fm_oc_op3                ; // 0x13
assign fm_6_reg[3:2]       = fm_oc_op2                ; // 0x13
assign fm_6_reg[1:0]       = fm_oc_op1                ; // 0x13
assign op_gain_1_reg[7]    = 1'b0                     ; // 0x20
assign op_gain_1_reg[6:4]  = op1_gain1                ; // 0x20
assign op_gain_1_reg[3]    = 1'b0                     ; // 0x20
assign op_gain_1_reg[2:0]  = op2_gain1                ; // 0x20
assign op_gain_2_reg[7]    = 1'b0                     ; // 0x21
assign op_gain_2_reg[6:4]  = op1_gain2                ; // 0x21
assign op_gain_2_reg[3]    = 1'b0                     ; // 0x21
assign op_gain_2_reg[2:0]  = op2_gain2                ; // 0x21
assign op_gain_3_reg[7]    = 1'b0                     ; // 0x22
assign op_gain_3_reg[6:4]  = op3_gain2                ; // 0x22
assign op_gain_3_reg[3]    = 1'b0                     ; // 0x22
assign op_gain_3_reg[2:0]  = op3_gain1                ; // 0x22
assign op_0cl_reg[7:6]     = zcl                      ; // 0x23
assign op_0cl_reg[5:0]     = ofs                      ; // 0x23
assign op_con_reg[7]       = op1_cal                  ; // 0x24
assign op_con_reg[6]       = op2_cal                  ; // 0x24
assign op_con_reg[5]       = op3_cal                  ; // 0x24
assign op_con_reg[4:3]     = 2'b00                    ; // 0x24
assign op_con_reg[2]       = op1_cal_n                ; // 0x24
assign op_con_reg[1]       = op2_cal_n                ; // 0x24
assign op_con_reg[0]       = op3_cal_n                ; // 0x24
assign sc_ls_1_reg[7:0]    = sc_ls_1                  ; // 0x25
assign sc_ls_2_reg[7:0]    = sc_ls_2                  ; // 0x26
assign sc_ls_3_reg[7:0]    = sc_ls_3                  ; // 0x27
assign sc_hs_1_reg[7:0]    = sc_hs_1                  ; // 0x28
assign sc_hs_2_reg[7:0]    = sc_hs_2                  ; // 0x29
assign sc_hs_3_reg[7:0]    = sc_hs_3                  ; // 0x2A
assign li_ctr_reg[7]       = en_hb3                   ; // 0x2B
assign li_ctr_reg[6]       = en_hb2                   ; // 0x2B
assign li_ctr_reg[5]       = en_hb1                   ; // 0x2B
assign li_ctr_reg[4]       = en_limp                  ; // 0x2B
assign li_ctr_reg[3]       = ex_limp                  ; // 0x2B
assign li_ctr_reg[2]       = dis_hb3                  ; // 0x2B
assign li_ctr_reg[1]       = dis_hb2                  ; // 0x2B
assign li_ctr_reg[0]       = dis_hb1                  ; // 0x2B
assign misc_ctr_reg[7]     = sh_op_gain               ; // 0x2C
assign misc_ctr_reg[6:4]   = 3'b000                   ; // 0x2C
assign misc_ctr_reg[3:2]   = art                      ; // 0x2C
assign misc_ctr_reg[1]     = 1'b0                     ; // 0x2C
assign misc_ctr_reg[0]     = pfb                      ; // 0x2C
assign art_tlp_reg[7:0]    = tl_art_p                 ; // 0x2D
assign art_tla_reg[7:0]    = tl_art_a                 ; // 0x2E
assign art_fi_reg[7:4]     = fi_art_tlp               ; // 0x2F
assign art_fi_reg[3:0]     = fi_art_tla               ; // 0x2F
assign art_acc_reg[7:5]    = acc_art_tlp              ; // 0x30
assign art_acc_reg[4:3]    = 2'b00                    ; // 0x30
assign art_acc_reg[2:0]    = acc_art_tla              ; // 0x30
assign art_entry_reg[7]    = art_dis                  ; // 0x31
assign art_entry_reg[6:1]  = 6'b000000                ; // 0x31
assign art_entry_reg[0]    = art_en                   ; // 0x31
assign nop_reg[7:0]        = nop_field                ; // 0x32
assign drev_mark_reg[7:6]  = drev_acc                 ; // 0x33
assign drev_mark_reg[5]    = drev_hs3                 ; // 0x33
assign drev_mark_reg[4]    = drev_hs2                 ; // 0x33
assign drev_mark_reg[3]    = drev_hs1                 ; // 0x33
assign drev_mark_reg[2]    = drev_ls3                 ; // 0x33
assign drev_mark_reg[1]    = drev_ls2                 ; // 0x33
assign drev_mark_reg[0]    = drev_ls1                 ; // 0x33
assign ds_mark_reg[7:6]    = 2'b00                    ; // 0x34
assign ds_mark_reg[5]      = ds_hs3                   ; // 0x34
assign ds_mark_reg[4]      = ds_hs2                   ; // 0x34
assign ds_mark_reg[3]      = ds_hs1                   ; // 0x34
assign ds_mark_reg[2]      = ds_ls3                   ; // 0x34
assign ds_mark_reg[1]      = ds_ls2                   ; // 0x34
assign ds_mark_reg[0]      = ds_ls1                   ; // 0x34
assign sel_st_1_reg[7]     = st_uv_vcc                ; // 0x35
assign sel_st_1_reg[6]     = st_scd_hs                ; // 0x35
assign sel_st_1_reg[5]     = st_scd_ls                ; // 0x35
assign sel_st_1_reg[4]     = st_uv_cb                 ; // 0x35
assign sel_st_1_reg[3]     = 1'b0                     ; // 0x35
assign sel_st_1_reg[2]     = st_hs                    ; // 0x35
assign sel_st_1_reg[1]     = st_ls                    ; // 0x35
assign sel_st_1_reg[0]     = 1'b0                     ; // 0x35
assign sel_st_2_reg[7]     = 1'b0                     ; // 0x36
assign sel_st_2_reg[6]     = en_op3_gt2               ; // 0x36
assign sel_st_2_reg[5]     = en_op3_gt1               ; // 0x36
assign sel_st_2_reg[4]     = en_op2_gt2               ; // 0x36
assign sel_st_2_reg[3]     = en_op2_gt1               ; // 0x36
assign sel_st_2_reg[2]     = en_op1_gt2               ; // 0x36
assign sel_st_2_reg[1]     = en_op1_gt1               ; // 0x36
assign sel_st_2_reg[0]     = en_vreg_op               ; // 0x36
assign en_st_reg[7]        = dis_st                   ; // 0x37
assign en_st_reg[6:1]      = 6'b000000                ; // 0x37
assign en_st_reg[0]        = en_st                    ; // 0x37
assign om_over_reg[7]      = norm_m_ro                ; // 0x40
assign om_over_reg[6]      = rect_m_ro                ; // 0x40
assign om_over_reg[5]      = err_m_ro                 ; // 0x40
assign om_over_reg[4]      = soff_m_ro                ; // 0x40
assign om_over_reg[3]      = self_test_m_ro           ; // 0x40
assign om_over_reg[2]      = conf_lock_ro             ; // 0x40
assign om_over_reg[1]      = conf_m_ro                ; // 0x40
assign om_over_reg[0]      = idle_m_ro                ; // 0x40
assign err_over_reg[7]     = int12_rc                 ; // 0x41
assign err_over_reg[6]     = ext_rc                   ; // 0x41
assign err_over_reg[5]     = outp_rc                  ; // 0x41
assign err_over_reg[4]     = indiag_rc                ; // 0x41
assign err_over_reg[3]     = sd_rc                    ; // 0x41
assign err_over_reg[2]     = scd_rc                   ; // 0x41
assign err_over_reg[1]     = op_rc                    ; // 0x41
assign err_over_reg[0]     = osf_rc                   ; // 0x41
assign ser_reg[7]          = err_ot_w_rc              ; // 0x42
assign ser_reg[6]          = lfw_rc                   ; // 0x42
assign ser_reg[5]          = ctrl_reg_invalid_rc      ; // 0x42
assign ser_reg[4]          = gtm_ro                   ; // 0x42
assign ser_reg[3]          = apc_act_ro               ; // 0x42
assign ser_reg[2]          = 1'b0                     ; // 0x42
assign ser_reg[1]          = limp_on_ro               ; // 0x42
assign ser_reg[0]          = rom_rc                   ; // 0x42
assign err_i_1_reg[7]      = 1'b0                     ; // 0x43
assign err_i_1_reg[6]      = err_uv_cb_rc             ; // 0x43
assign err_i_1_reg[5]      = err_uv_reg5_rc           ; // 0x43
assign err_i_1_reg[4]      = err_uv_reg6_rc           ; // 0x43
assign err_i_1_reg[3]      = err_ov_reg6_rc           ; // 0x43
assign err_i_1_reg[2]      = err_uv_reg4_rc           ; // 0x43
assign err_i_1_reg[1]      = err_uv_vcc_rom_rc        ; // 0x43
assign err_i_1_reg[0]      = err_ov_reg1_rc           ; // 0x43
assign err_i_2_reg[7]      = err_ov_bs1_rc            ; // 0x44
assign err_i_2_reg[6]      = err_ov_bs2_rc            ; // 0x44
assign err_i_2_reg[5]      = err_ov_bs3_rc            ; // 0x44
assign err_i_2_reg[4]      = err_cp1_rc               ; // 0x44
assign err_i_2_reg[3]      = err_cp2_rc               ; // 0x44
assign err_i_2_reg[2]      = err_uv_bs1_rc            ; // 0x44
assign err_i_2_reg[1]      = err_uv_bs2_rc            ; // 0x44
assign err_i_2_reg[0]      = err_uv_bs3_rc            ; // 0x44
assign err_e_reg[7]        = 1'b0                     ; // 0x45
assign err_e_reg[6]        = err_ov_ld_vdh_rc         ; // 0x45
assign err_e_reg[5]        = err_ov_vcc_rc            ; // 0x45
assign err_e_reg[4]        = err_uv_vcc_rc            ; // 0x45
assign err_e_reg[3]        = err_uv_vs_rc             ; // 0x45
assign err_e_reg[2]        = err_ov_vs_rc             ; // 0x45
assign err_e_reg[1]        = err_uv_vdh_rc            ; // 0x45
assign err_e_reg[0]        = err_ov_vdh_rc            ; // 0x45
assign err_sd_reg[7]       = sd_ot_rc                 ; // 0x46
assign err_sd_reg[6]       = sd_ov_vs_rc              ; // 0x46
assign err_sd_reg[5]       = sd_ov_vdh_rc             ; // 0x46
assign err_sd_reg[4]       = sd_uv_cb_rc              ; // 0x46
assign err_sd_reg[3]       = sd_clkfail_rc            ; // 0x46
assign err_sd_reg[2]       = sd_ov_cp_rc              ; // 0x46
assign err_sd_reg[1]       = sd_cp1_rc                ; // 0x46
assign err_sd_reg[0]       = sd_ddp_stuck_rc          ; // 0x46
assign err_scd_reg[7]      = err_scd_hs1_rc           ; // 0x47
assign err_scd_reg[6]      = err_scd_hs2_rc           ; // 0x47
assign err_scd_reg[5]      = err_scd_hs3_rc           ; // 0x47
assign err_scd_reg[4]      = err_scd_ls1_rc           ; // 0x47
assign err_scd_reg[3]      = err_scd_ls2_rc           ; // 0x47
assign err_scd_reg[2]      = err_scd_ls3_rc           ; // 0x47
assign err_scd_reg[1:0]    = 2'b00                    ; // 0x47
assign err_indiag_reg[7]   = err_ind_hs1_rc           ; // 0x48
assign err_indiag_reg[6]   = err_ind_hs2_rc           ; // 0x48
assign err_indiag_reg[5]   = err_ind_hs3_rc           ; // 0x48
assign err_indiag_reg[4]   = err_ind_ls1_rc           ; // 0x48
assign err_indiag_reg[3]   = err_ind_ls2_rc           ; // 0x48
assign err_indiag_reg[2]   = err_ind_ls3_rc           ; // 0x48
assign err_indiag_reg[1:0] = 2'b00                    ; // 0x48
assign err_osf_reg[7]      = err_osf_hs3_rc           ; // 0x49
assign err_osf_reg[6]      = err_osf_hs2_rc           ; // 0x49
assign err_osf_reg[5]      = err_osf_hs1_rc           ; // 0x49
assign err_osf_reg[4]      = err_osf_ls3_rc           ; // 0x49
assign err_osf_reg[3]      = err_osf_ls2_rc           ; // 0x49
assign err_osf_reg[2]      = err_osf_ls1_rc           ; // 0x49
assign err_osf_reg[1:0]    = 2'b00                    ; // 0x49
assign err_spiconf_reg[7]  = 1'b0                     ; // 0x4A
assign err_spiconf_reg[6]  = conf_sig_invalid_rc      ; // 0x4A
assign err_spiconf_reg[5]  = conf_to_rc               ; // 0x4A
assign err_spiconf_reg[4]  = spi_add_invalid_rc       ; // 0x4A
assign err_spiconf_reg[3]  = err_spi_crc_rc           ; // 0x4A
assign err_spiconf_reg[2]  = err_spi_wd_rc            ; // 0x4A
assign err_spiconf_reg[1]  = err_spi_to_rc            ; // 0x4A
assign err_spiconf_reg[0]  = err_spi_frame_rc         ; // 0x4A
assign err_op_12_reg[7]    = err_op2_calib_rc         ; // 0x4B
assign err_op_12_reg[6]    = err_op2_ov_rc            ; // 0x4B
assign err_op_12_reg[5]    = err_op2_uv_rc            ; // 0x4B
assign err_op_12_reg[4]    = err_oc_op2_rc            ; // 0x4B
assign err_op_12_reg[3]    = err_op1_calib_rc         ; // 0x4B
assign err_op_12_reg[2]    = err_op1_ov_rc            ; // 0x4B
assign err_op_12_reg[1]    = err_op1_uv_rc            ; // 0x4B
assign err_op_12_reg[0]    = err_oc_op1_rc            ; // 0x4B
assign err_op_3_reg[7:4]   = 4'b0000                  ; // 0x4C
assign err_op_3_reg[3]     = err_op3_calib_rc         ; // 0x4C
assign err_op_3_reg[2]     = err_op3_ov_rc            ; // 0x4C
assign err_op_3_reg[1]     = err_op3_uv_rc            ; // 0x4C
assign err_op_3_reg[0]     = err_oc_op3_rc            ; // 0x4C
assign err_outp_reg[7:5]   = 3'b000                   ; // 0x4D
assign err_outp_reg[4]     = err_outp_pfb3_rc         ; // 0x4D
assign err_outp_reg[3]     = err_outp_pfb2_rc         ; // 0x4D
assign err_outp_reg[2]     = err_outp_pfb1_rc         ; // 0x4D
assign err_outp_reg[1]     = err_outp_miso_rc         ; // 0x4D
assign err_outp_reg[0]     = err_outp_errn_rc         ; // 0x4D
assign dsm_ls1_reg[7:0]    = dsm_ls1_ro               ; // 0x4E
assign dsm_ls2_reg[7:0]    = dsm_ls2_ro               ; // 0x4F
assign dsm_ls3_reg[7:0]    = dsm_ls3_ro               ; // 0x50
assign dsm_hs1_reg[7:0]    = dsm_hs1_ro               ; // 0x51
assign dsm_hs2_reg[7:0]    = dsm_hs2_ro               ; // 0x52
assign dsm_hs3_reg[7:0]    = dsm_hs3_ro               ; // 0x53
assign rdm_ls1_reg[7:0]    = rdm_ls1_ro               ; // 0x54
assign rdm_ls2_reg[7:0]    = rdm_ls2_ro               ; // 0x55
assign rdm_ls3_reg[7:0]    = rdm_ls3_ro               ; // 0x56
assign rdm_hs1_reg[7:0]    = rdm_hs1_ro               ; // 0x57
assign rdm_hs2_reg[7:0]    = rdm_hs2_ro               ; // 0x58
assign rdm_hs3_reg[7:0]    = rdm_hs3_ro               ; // 0x59
assign temp_ls1_reg[7:0]   = temp_ls1_ro              ; // 0x5A
assign temp_ls2_reg[7:0]   = temp_ls2_ro              ; // 0x5B
assign temp_ls3_reg[7:0]   = temp_ls3_ro              ; // 0x5C
assign temp_hs1_reg[7:0]   = temp_hs1_ro              ; // 0x5D
assign temp_hs2_reg[7:0]   = temp_hs2_ro              ; // 0x5E
assign temp_hs3_reg[7:0]   = temp_hs3_ro              ; // 0x5F
assign wwlc_reg[7:5]       = 3'b000                   ; // 0x60
assign wwlc_reg[4:0]       = wwlc_ro                  ; // 0x60
assign res_cc1_reg[7:0]    = cc_lowb_ro               ; // 0x61
assign res_cc2_reg[7:0]    = cc_medb_ro               ; // 0x62
assign res_cc3_reg[7:0]    = cc_highb_ro              ; // 0x63
assign res_vcc_reg[7:0]    = res_vcc_ro               ; // 0x64
assign res_cb_reg[7:0]     = res_cb_ro                ; // 0x65
assign res_vs_reg[7:0]     = res_vs_ro                ; // 0x66
assign res_vdh_reg[7:0]    = res_vdh_ro               ; // 0x67
assign user_reg_reg[7:0]   = user_reg                 ; // 0x68
assign page1_en_reg[7]     = frame_addrbit7           ; // 0x69
assign page1_en_reg[6:5]   = soft_addrbit7_en         ; // 0x69
assign page1_en_reg[4]     = page1_st_0x7f_ro         ; // 0x69
assign page1_en_reg[3:0]   = soft_addrbit7_password   ; // 0x69

// Address hit and read mux
always_comb begin
    addr_hit = 1'b1;
    case (rd_addr)
        ADDR_CONF_SIG    : read_data = conf_sig_reg;
        ADDR_CONF_GEN_1  : read_data = conf_gen_1_reg;
        ADDR_CONF_GEN_2  : read_data = conf_gen_2_reg;
        ADDR_CONF_GEN_3  : read_data = conf_gen_3_reg;
        ADDR_CONF_WWD    : read_data = conf_wwd_reg;
        ADDR_TL_VS       : read_data = tl_vs_reg;
        ADDR_TL_VDH      : read_data = tl_vdh_reg;
        ADDR_TL_CBVCC    : read_data = tl_cbvcc_reg;
        ADDR_FM_1        : read_data = fm_1_reg;
        ADDR_FM_2        : read_data = fm_2_reg;
        ADDR_FM_3        : read_data = fm_3_reg;
        ADDR_FM_4        : read_data = fm_4_reg;
        ADDR_FM_5        : read_data = fm_5_reg;
        ADDR_DT_HS       : read_data = dt_hs_reg;
        ADDR_DT_LS       : read_data = dt_ls_reg;
        ADDR_FT_1        : read_data = ft_1_reg;
        ADDR_FT_2        : read_data = ft_2_reg;
        ADDR_FT_3        : read_data = ft_3_reg;
        ADDR_FT_4        : read_data = ft_4_reg;
        ADDR_FM_6        : read_data = fm_6_reg;
        ADDR_OP_GAIN_1   : read_data = op_gain_1_reg;
        ADDR_OP_GAIN_2   : read_data = op_gain_2_reg;
        ADDR_OP_GAIN_3   : read_data = op_gain_3_reg;
        ADDR_OP_0CL      : read_data = op_0cl_reg;
        ADDR_OP_CON      : read_data = op_con_reg;
        ADDR_SC_LS_1     : read_data = sc_ls_1_reg;
        ADDR_SC_LS_2     : read_data = sc_ls_2_reg;
        ADDR_SC_LS_3     : read_data = sc_ls_3_reg;
        ADDR_SC_HS_1     : read_data = sc_hs_1_reg;
        ADDR_SC_HS_2     : read_data = sc_hs_2_reg;
        ADDR_SC_HS_3     : read_data = sc_hs_3_reg;
        ADDR_LI_CTR      : read_data = li_ctr_reg;
        ADDR_MISC_CTR    : read_data = misc_ctr_reg;
        ADDR_ART_TLP     : read_data = art_tlp_reg;
        ADDR_ART_TLA     : read_data = art_tla_reg;
        ADDR_ART_FI      : read_data = art_fi_reg;
        ADDR_ART_ACC     : read_data = art_acc_reg;
        ADDR_ART_ENTRY   : read_data = art_entry_reg;
        ADDR_NOP         : read_data = nop_reg;
        ADDR_DREV_MARK   : read_data = drev_mark_reg;
        ADDR_DS_MARK     : read_data = ds_mark_reg;
        ADDR_SEL_ST_1    : read_data = sel_st_1_reg;
        ADDR_SEL_ST_2    : read_data = sel_st_2_reg;
        ADDR_EN_ST       : read_data = en_st_reg;
        ADDR_OM_OVER     : read_data = om_over_reg;
        ADDR_ERR_OVER    : read_data = err_over_reg;
        ADDR_SER         : read_data = ser_reg;
        ADDR_ERR_I_1     : read_data = err_i_1_reg;
        ADDR_ERR_I_2     : read_data = err_i_2_reg;
        ADDR_ERR_E       : read_data = err_e_reg;
        ADDR_ERR_SD      : read_data = err_sd_reg;
        ADDR_ERR_SCD     : read_data = err_scd_reg;
        ADDR_ERR_INDIAG  : read_data = err_indiag_reg;
        ADDR_ERR_OSF     : read_data = err_osf_reg;
        ADDR_ERR_SPICONF : read_data = err_spiconf_reg;
        ADDR_ERR_OP_12   : read_data = err_op_12_reg;
        ADDR_ERR_OP_3    : read_data = err_op_3_reg;
        ADDR_ERR_OUTP    : read_data = err_outp_reg;
        ADDR_DSM_LS1     : read_data = dsm_ls1_reg;
        ADDR_DSM_LS2     : read_data = dsm_ls2_reg;
        ADDR_DSM_LS3     : read_data = dsm_ls3_reg;
        ADDR_DSM_HS1     : read_data = dsm_hs1_reg;
        ADDR_DSM_HS2     : read_data = dsm_hs2_reg;
        ADDR_DSM_HS3     : read_data = dsm_hs3_reg;
        ADDR_RDM_LS1     : read_data = rdm_ls1_reg;
        ADDR_RDM_LS2     : read_data = rdm_ls2_reg;
        ADDR_RDM_LS3     : read_data = rdm_ls3_reg;
        ADDR_RDM_HS1     : read_data = rdm_hs1_reg;
        ADDR_RDM_HS2     : read_data = rdm_hs2_reg;
        ADDR_RDM_HS3     : read_data = rdm_hs3_reg;
        ADDR_TEMP_LS1    : read_data = temp_ls1_reg;
        ADDR_TEMP_LS2    : read_data = temp_ls2_reg;
        ADDR_TEMP_LS3    : read_data = temp_ls3_reg;
        ADDR_TEMP_HS1    : read_data = temp_hs1_reg;
        ADDR_TEMP_HS2    : read_data = temp_hs2_reg;
        ADDR_TEMP_HS3    : read_data = temp_hs3_reg;
        ADDR_WWLC        : read_data = wwlc_reg;
        ADDR_RES_CC1     : read_data = res_cc1_reg;
        ADDR_RES_CC2     : read_data = res_cc2_reg;
        ADDR_RES_CC3     : read_data = res_cc3_reg;
        ADDR_RES_VCC     : read_data = res_vcc_reg;
        ADDR_RES_CB      : read_data = res_cb_reg;
        ADDR_RES_VS      : read_data = res_vs_reg;
        ADDR_RES_VDH     : read_data = res_vdh_reg;
        ADDR_USER_REG    : read_data = user_reg_reg;
        ADDR_PAGE1_EN    : read_data = page1_en_reg;
        default: begin
            addr_hit  = 1'b0;
            read_data = '0;
        end
    endcase
end

// Registered ILB read response
always_ff @(posedge clk_i or negedge rst_n_i) begin : BLOCK_READ
    if (!rst_n_i)
        reg_bus.reg_rdata <= '0;
    else if (rd_en)
        reg_bus.reg_rdata <= read_data;
end
endmodule : ilb_reg_bank_79803
