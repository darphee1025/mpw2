// Verification only. Instantiate one master per ILB bus.
// Requires reg_bus_pkg, reg_bus_if, ilb_bfm_pkg, and ilb_task_bfm.
// RO/RC helpers check the first read. Reading an RC byte consumes its status.
// For mixed side-effect bytes, other_wdata supplies the writable sibling bits.
`timescale 1ns/10ps
module ilb_reg_bank_79803_task (
    input logic clk_i,
    input logic rst_n_i,
    reg_bus_if.master bus
);
    import reg_bus_pkg::*;
    import ilb_bfm_pkg::*;

    ilb_task_bfm u_bfm (.clk_i(clk_i), .rst_ni(rst_n_i), .bus(bus));

    task automatic ilb_read(input reg_addr_t address, output reg_data_t data);
        ilb_bfm_status_t status;
        u_bfm.ilb_read(address, data, status);
        if (status != ILB_BFM_OK)
            $fatal(1, "%m ILB read failed addr=%h status=%0d", address, status);
    endtask

    task automatic ilb_write(input reg_addr_t address, input reg_data_t data);
        ilb_bfm_status_t status;
        u_bfm.ilb_write(address, data, status);
        if (status != ILB_BFM_OK)
            $fatal(1, "%m ILB write failed addr=%h status=%0d", address, status);
    endtask

    task automatic H00_conf_sig_crc_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h00, value);
        ilb_read(8'h00, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h00, data, value[7:0]);
    endtask

    task automatic H01_conf_gen_1_tl_ot_w_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'h1F;
        value[7:5] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[7:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[7:5]);
    endtask

    task automatic H01_conf_gen_1_in_diag_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[4]);
    endtask

    task automatic H01_conf_gen_1_spi_wwd_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hF7;
        value[3] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[3]);
    endtask

    task automatic H01_conf_gen_1_limp_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[2]);
    endtask

    task automatic H01_conf_gen_1_vcc_sup_off_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[1]);
    endtask

    task automatic H01_conf_gen_1_vcc_select_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[0]);
    endtask

    task automatic H02_conf_gen_2_tl_oc_op_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[7]);
    endtask

    task automatic H02_conf_gen_2_dis_ov_bh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hBF;
        value[6] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[6]);
    endtask

    task automatic H02_conf_gen_2_dis_ov_ld_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[5]);
    endtask

    task automatic H02_conf_gen_2_dis_sd_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[4]);
    endtask

    task automatic H02_conf_gen_2_en_vdh3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hF7;
        value[3] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[3]);
    endtask

    task automatic H02_conf_gen_2_en_op3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[2]);
    endtask

    task automatic H02_conf_gen_2_en_op2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[1]);
    endtask

    task automatic H02_conf_gen_2_en_op1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h02, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[0]);
    endtask

    task automatic H03_conf_gen_3_en_art_task(input logic data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h3F;
        value[6] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[6]);
    endtask

    task automatic H03_conf_gen_3_apc_tact_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h47;
        value[5:3] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[5:3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[5:3]);
    endtask

    task automatic H03_conf_gen_3_apc_conf_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h79;
        value[2:1] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[2:1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[2:1]);
    endtask

    task automatic H03_conf_gen_3_art_scd_task(input logic data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h7E;
        value[0] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[0]);
    endtask

    task automatic H04_conf_wwd_wwd_count_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h04, value);
        value &= 8'h1F;
        value[7:5] = data;
        ilb_write(8'h04, value);
        ilb_read(8'h04, value);
        if (value[7:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h04, data, value[7:5]);
    endtask

    task automatic H04_conf_wwd_wwd_ratio_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h04, value);
        value &= 8'hE3;
        value[4:2] = data;
        ilb_write(8'h04, value);
        ilb_read(8'h04, value);
        if (value[4:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h04, data, value[4:2]);
    endtask

    task automatic H04_conf_wwd_wwd_tp_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h04, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h04, value);
        ilb_read(8'h04, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h04, data, value[1:0]);
    endtask

    task automatic H05_tl_vs_tl_ov_vs_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h05, value);
        value &= 8'h0F;
        value[7:4] = data;
        ilb_write(8'h05, value);
        ilb_read(8'h05, value);
        if (value[7:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h05, data, value[7:4]);
    endtask

    task automatic H05_tl_vs_tl_uv_vs_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h05, value);
        value &= 8'hF0;
        value[3:0] = data;
        ilb_write(8'h05, value);
        ilb_read(8'h05, value);
        if (value[3:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h05, data, value[3:0]);
    endtask

    task automatic H06_tl_vdh_tl_ov_vdh_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h06, value);
        value &= 8'h0F;
        value[7:4] = data;
        ilb_write(8'h06, value);
        ilb_read(8'h06, value);
        if (value[7:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h06, data, value[7:4]);
    endtask

    task automatic H06_tl_vdh_tl_uv_vdh_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h06, value);
        value &= 8'hF0;
        value[3:0] = data;
        ilb_write(8'h06, value);
        ilb_read(8'h06, value);
        if (value[3:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h06, data, value[3:0]);
    endtask

    task automatic H07_tl_cbvcc_tl_uv_cb_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h07, value);
        value &= 8'h0F;
        value[7:4] = data;
        ilb_write(8'h07, value);
        ilb_read(8'h07, value);
        if (value[7:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h07, data, value[7:4]);
    endtask

    task automatic H07_tl_cbvcc_tl_ov_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h07, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h07, value);
        ilb_read(8'h07, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h07, data, value[3:2]);
    endtask

    task automatic H07_tl_cbvcc_tl_uv_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h07, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h07, value);
        ilb_read(8'h07, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h07, data, value[1:0]);
    endtask

    task automatic H08_fm_1_fm_uv_cb_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h08, value);
        value &= 8'h13;
        value |= 8'h20;
        value[7:6] = data;
        ilb_write(8'h08, value);
        ilb_read(8'h08, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[7:6]);
    endtask

    task automatic H08_fm_1_fm_cp2_off_task(input logic data);
        reg_data_t value;
        ilb_read(8'h08, value);
        value &= 8'hC3;
        value |= 8'h20;
        value[4] = data;
        ilb_write(8'h08, value);
        ilb_read(8'h08, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[4]);
    endtask

    task automatic H08_fm_1_fm_uv_bs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h08, value);
        value &= 8'hD0;
        value |= 8'h20;
        value[1:0] = data;
        ilb_write(8'h08, value);
        ilb_read(8'h08, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[1:0]);
    endtask

    task automatic H09_fm_2_fm_act_apc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h09, value);
        value &= 8'h33;
        value[7:6] = data;
        ilb_write(8'h09, value);
        ilb_read(8'h09, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h09, data, value[7:6]);
    endtask

    task automatic H09_fm_2_fm_spi_wwd_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h09, value);
        value &= 8'hC3;
        value[5:4] = data;
        ilb_write(8'h09, value);
        ilb_read(8'h09, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h09, data, value[5:4]);
    endtask

    task automatic H09_fm_2_fm_ot_w_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h09, value);
        value &= 8'hF0;
        value[1:0] = data;
        ilb_write(8'h09, value);
        ilb_read(8'h09, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h09, data, value[1:0]);
    endtask

    task automatic H0A_fm_3_fm_uv_vs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0A, value);
        value &= 8'h0F;
        value[5:4] = data;
        ilb_write(8'h0A, value);
        ilb_read(8'h0A, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0A, data, value[5:4]);
    endtask

    task automatic H0A_fm_3_fm_uv_vdh_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0A, value);
        value &= 8'h33;
        value[3:2] = data;
        ilb_write(8'h0A, value);
        ilb_read(8'h0A, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0A, data, value[3:2]);
    endtask

    task automatic H0A_fm_3_fm_uv_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0A, value);
        value &= 8'h3C;
        value[1:0] = data;
        ilb_write(8'h0A, value);
        ilb_read(8'h0A, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0A, data, value[1:0]);
    endtask

    task automatic H0B_fm_4_fm_ov_vs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0B, value);
        value &= 8'h1F;
        value[6:5] = data;
        ilb_write(8'h0B, value);
        ilb_read(8'h0B, value);
        if (value[6:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0B, data, value[6:5]);
    endtask

    task automatic H0B_fm_4_fm_ov_vdh_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h0B, value);
        value &= 8'h63;
        value[4:2] = data;
        ilb_write(8'h0B, value);
        ilb_read(8'h0B, value);
        if (value[4:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0B, data, value[4:2]);
    endtask

    task automatic H0B_fm_4_fm_ov_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0B, value);
        value &= 8'h7C;
        value[1:0] = data;
        ilb_write(8'h0B, value);
        ilb_read(8'h0B, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0B, data, value[1:0]);
    endtask

    task automatic H0C_fm_5_fm_scd_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h0C, value);
        value &= 8'h1F;
        value[7:5] = data;
        ilb_write(8'h0C, value);
        ilb_read(8'h0C, value);
        if (value[7:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0C, data, value[7:5]);
    endtask

    task automatic H0C_fm_5_fm_outp_ol_task(input logic data);
        reg_data_t value;
        ilb_read(8'h0C, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h0C, value);
        ilb_read(8'h0C, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0C, data, value[4]);
    endtask

    task automatic H0C_fm_5_fm_osfb_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0C, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h0C, value);
        ilb_read(8'h0C, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0C, data, value[3:2]);
    endtask

    task automatic H0C_fm_5_fm_in_diag_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0C, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h0C, value);
        ilb_read(8'h0C, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0C, data, value[1:0]);
    endtask

    task automatic H0D_dt_hs_dths_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h0D, value);
        ilb_read(8'h0D, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0D, data, value[7:0]);
    endtask

    task automatic H0E_dt_ls_dtls_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h0E, value);
        ilb_read(8'h0E, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0E, data, value[7:0]);
    endtask

    task automatic H0F_ft_1_f_uv_bs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0F, value);
        value &= 8'h3F;
        value[7:6] = data;
        ilb_write(8'h0F, value);
        ilb_read(8'h0F, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0F, data, value[7:6]);
    endtask

    task automatic H0F_ft_1_f_uv_cb_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0F, value);
        value &= 8'hCF;
        value[5:4] = data;
        ilb_write(8'h0F, value);
        ilb_read(8'h0F, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0F, data, value[5:4]);
    endtask

    task automatic H0F_ft_1_f_uv_vdh_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0F, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h0F, value);
        ilb_read(8'h0F, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0F, data, value[3:2]);
    endtask

    task automatic H0F_ft_1_f_uv_vs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h0F, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h0F, value);
        ilb_read(8'h0F, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h0F, data, value[1:0]);
    endtask

    task automatic H10_ft_2_f_uv_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h10, value);
        value &= 8'h3F;
        value[7:6] = data;
        ilb_write(8'h10, value);
        ilb_read(8'h10, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h10, data, value[7:6]);
    endtask

    task automatic H10_ft_2_f_ov_vcc_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h10, value);
        value &= 8'hCF;
        value[5:4] = data;
        ilb_write(8'h10, value);
        ilb_read(8'h10, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h10, data, value[5:4]);
    endtask

    task automatic H10_ft_2_f_ov_vdh_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h10, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h10, value);
        ilb_read(8'h10, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h10, data, value[3:2]);
    endtask

    task automatic H10_ft_2_f_ov_vs_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h10, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h10, value);
        ilb_read(8'h10, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h10, data, value[1:0]);
    endtask

    task automatic H11_ft_3_f_ot_sd_task(input logic data);
        reg_data_t value;
        ilb_read(8'h11, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h11, value);
        ilb_read(8'h11, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h11, data, value[7]);
    endtask

    task automatic H11_ft_3_f_ot_w_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h11, value);
        value &= 8'h9F;
        value[6:5] = data;
        ilb_write(8'h11, value);
        ilb_read(8'h11, value);
        if (value[6:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h11, data, value[6:5]);
    endtask

    task automatic H11_ft_3_f_bl_scd_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h11, value);
        value &= 8'hE3;
        value[4:2] = data;
        ilb_write(8'h11, value);
        ilb_read(8'h11, value);
        if (value[4:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h11, data, value[4:2]);
    endtask

    task automatic H11_ft_3_f_fi_scd_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h11, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h11, value);
        ilb_read(8'h11, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h11, data, value[1:0]);
    endtask

    task automatic H12_ft_4_f_oc_op_task(input logic [1:0] data);
        reg_data_t value;
        value = '0;
        value[1:0] = data;
        ilb_write(8'h12, value);
        ilb_read(8'h12, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h12, data, value[1:0]);
    endtask

    task automatic H13_fm_6_fm_6_rsc_7_6_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h13, value);
        value &= 8'h3F;
        value[7:6] = data;
        ilb_write(8'h13, value);
        ilb_read(8'h13, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h13, data, value[7:6]);
    endtask

    task automatic H13_fm_6_fm_oc_op3_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h13, value);
        value &= 8'hCF;
        value[5:4] = data;
        ilb_write(8'h13, value);
        ilb_read(8'h13, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h13, data, value[5:4]);
    endtask

    task automatic H13_fm_6_fm_oc_op2_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h13, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h13, value);
        ilb_read(8'h13, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h13, data, value[3:2]);
    endtask

    task automatic H13_fm_6_fm_oc_op1_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h13, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h13, value);
        ilb_read(8'h13, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h13, data, value[1:0]);
    endtask

    task automatic H20_op_gain_1_op1_gain1_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h20, value);
        value &= 8'h07;
        value[6:4] = data;
        ilb_write(8'h20, value);
        ilb_read(8'h20, value);
        if (value[6:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h20, data, value[6:4]);
    endtask

    task automatic H20_op_gain_1_op2_gain1_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h20, value);
        value &= 8'h70;
        value[2:0] = data;
        ilb_write(8'h20, value);
        ilb_read(8'h20, value);
        if (value[2:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h20, data, value[2:0]);
    endtask

    task automatic H21_op_gain_2_op1_gain2_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h21, value);
        value &= 8'h07;
        value[6:4] = data;
        ilb_write(8'h21, value);
        ilb_read(8'h21, value);
        if (value[6:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h21, data, value[6:4]);
    endtask

    task automatic H21_op_gain_2_op2_gain2_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h21, value);
        value &= 8'h70;
        value[2:0] = data;
        ilb_write(8'h21, value);
        ilb_read(8'h21, value);
        if (value[2:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h21, data, value[2:0]);
    endtask

    task automatic H22_op_gain_3_op3_gain2_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h22, value);
        value &= 8'h07;
        value[6:4] = data;
        ilb_write(8'h22, value);
        ilb_read(8'h22, value);
        if (value[6:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h22, data, value[6:4]);
    endtask

    task automatic H22_op_gain_3_op3_gain1_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h22, value);
        value &= 8'h70;
        value[2:0] = data;
        ilb_write(8'h22, value);
        ilb_read(8'h22, value);
        if (value[2:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h22, data, value[2:0]);
    endtask

    task automatic H23_op_0cl_zcl_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h23, value);
        value &= 8'h3F;
        value[7:6] = data;
        ilb_write(8'h23, value);
        ilb_read(8'h23, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h23, data, value[7:6]);
    endtask

    task automatic H23_op_0cl_ofs_task(input logic [5:0] data);
        reg_data_t value;
        ilb_read(8'h23, value);
        value &= 8'hC0;
        value[5:0] = data;
        ilb_write(8'h23, value);
        ilb_read(8'h23, value);
        if (value[5:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h23, data, value[5:0]);
    endtask

    task automatic H24_op_con_op1_cal_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h67;
        value[7] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H24_op_con_op2_cal_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hA7;
        value[6] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H24_op_con_op3_cal_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hC7;
        value[5] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H24_op_con_op1_cal_n_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hE3;
        value[2] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H24_op_con_op2_cal_n_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hE5;
        value[1] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H24_op_con_op3_cal_n_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hE6;
        value[0] = data;
        ilb_write(8'h24, value);
    endtask

    task automatic H25_sc_ls_1_sc_ls_1_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h25, value);
        ilb_read(8'h25, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h25, data, value[7:0]);
    endtask

    task automatic H26_sc_ls_2_sc_ls_2_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h26, value);
        ilb_read(8'h26, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h26, data, value[7:0]);
    endtask

    task automatic H27_sc_ls_3_sc_ls_3_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h27, value);
        ilb_read(8'h27, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h27, data, value[7:0]);
    endtask

    task automatic H28_sc_hs_1_sc_hs_1_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h28, value);
        ilb_read(8'h28, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h28, data, value[7:0]);
    endtask

    task automatic H29_sc_hs_2_sc_hs_2_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h29, value);
        ilb_read(8'h29, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h29, data, value[7:0]);
    endtask

    task automatic H2A_sc_hs_3_sc_hs_3_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h2A, value);
        ilb_read(8'h2A, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2A, data, value[7:0]);
    endtask

    task automatic H2B_li_ctr_en_hb3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[7]);
    endtask

    task automatic H2B_li_ctr_en_hb2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hBF;
        value[6] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[6]);
    endtask

    task automatic H2B_li_ctr_en_hb1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[5]);
    endtask

    task automatic H2B_li_ctr_en_limp_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[4]);
    endtask

    task automatic H2B_li_ctr_ex_limp_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hF7;
        value[3] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[3]);
    endtask

    task automatic H2B_li_ctr_dis_hb3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[2]);
    endtask

    task automatic H2B_li_ctr_dis_hb2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[1]);
    endtask

    task automatic H2B_li_ctr_dis_hb1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2B, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h2B, value);
        ilb_read(8'h2B, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2B, data, value[0]);
    endtask

    task automatic H2C_misc_ctr_sh_op_gain_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2C, value);
        value &= 8'h0D;
        value[7] = data;
        ilb_write(8'h2C, value);
        ilb_read(8'h2C, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2C, data, value[7]);
    endtask

    task automatic H2C_misc_ctr_art_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h2C, value);
        value &= 8'h81;
        value[3:2] = data;
        ilb_write(8'h2C, value);
        ilb_read(8'h2C, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2C, data, value[3:2]);
    endtask

    task automatic H2C_misc_ctr_pfb_task(input logic data);
        reg_data_t value;
        ilb_read(8'h2C, value);
        value &= 8'h8C;
        value[0] = data;
        ilb_write(8'h2C, value);
        ilb_read(8'h2C, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2C, data, value[0]);
    endtask

    task automatic H2D_art_tlp_tl_art_p_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h2D, value);
        ilb_read(8'h2D, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2D, data, value[7:0]);
    endtask

    task automatic H2E_art_tla_tl_art_a_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h2E, value);
        ilb_read(8'h2E, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2E, data, value[7:0]);
    endtask

    task automatic H2F_art_fi_fi_art_tlp_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h2F, value);
        value &= 8'h0F;
        value[7:4] = data;
        ilb_write(8'h2F, value);
        ilb_read(8'h2F, value);
        if (value[7:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2F, data, value[7:4]);
    endtask

    task automatic H2F_art_fi_fi_art_tla_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h2F, value);
        value &= 8'hF0;
        value[3:0] = data;
        ilb_write(8'h2F, value);
        ilb_read(8'h2F, value);
        if (value[3:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h2F, data, value[3:0]);
    endtask

    task automatic H30_art_acc_acc_art_tlp_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h30, value);
        value &= 8'h07;
        value[7:5] = data;
        ilb_write(8'h30, value);
        ilb_read(8'h30, value);
        if (value[7:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h30, data, value[7:5]);
    endtask

    task automatic H30_art_acc_acc_art_tla_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h30, value);
        value &= 8'hE0;
        value[2:0] = data;
        ilb_write(8'h30, value);
        ilb_read(8'h30, value);
        if (value[2:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h30, data, value[2:0]);
    endtask

    task automatic H31_art_entry_art_dis_task(input logic data);
        reg_data_t value;
        ilb_read(8'h31, value);
        value &= 8'h01;
        value[7] = data;
        ilb_write(8'h31, value);
        ilb_read(8'h31, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h31, data, value[7]);
    endtask

    task automatic H31_art_entry_art_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h31, value);
        value &= 8'h80;
        value[0] = data;
        ilb_write(8'h31, value);
        ilb_read(8'h31, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h31, data, value[0]);
    endtask

    task automatic H32_nop_nop_field_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h32, value);
        ilb_read(8'h32, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h32, data, value[7:0]);
    endtask

    task automatic H33_drev_mark_drev_acc_task(input logic [1:0] data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3F;
        value[7:6] = data;
        ilb_write(8'h33, value);
        ilb_read(8'h33, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h33, data, value[7:6]);
    endtask

    task automatic H33_drev_mark_drev_hs3_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hDF;
        value[5] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H33_drev_mark_drev_hs2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hEF;
        value[4] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H33_drev_mark_drev_hs1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hF7;
        value[3] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H33_drev_mark_drev_ls3_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFB;
        value[2] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H33_drev_mark_drev_ls2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFD;
        value[1] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H33_drev_mark_drev_ls1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFE;
        value[0] = data;
        ilb_write(8'h33, value);
    endtask

    task automatic H34_ds_mark_ds_hs3_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h1F;
        value[5] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H34_ds_mark_ds_hs2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h2F;
        value[4] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H34_ds_mark_ds_hs1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h37;
        value[3] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H34_ds_mark_ds_ls3_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3B;
        value[2] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H34_ds_mark_ds_ls2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3D;
        value[1] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H34_ds_mark_ds_ls1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3E;
        value[0] = data;
        ilb_write(8'h34, value);
    endtask

    task automatic H35_sel_st_1_st_uv_vcc_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h76;
        value[7] = data;
        ilb_write(8'h35, value);
        ilb_read(8'h35, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h35, data, value[7]);
    endtask

    task automatic H35_sel_st_1_st_scd_hs_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hB6;
        value[6] = data;
        ilb_write(8'h35, value);
        ilb_read(8'h35, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h35, data, value[6]);
    endtask

    task automatic H35_sel_st_1_st_scd_ls_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hD6;
        value[5] = data;
        ilb_write(8'h35, value);
        ilb_read(8'h35, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h35, data, value[5]);
    endtask

    task automatic H35_sel_st_1_st_uv_cb_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hE6;
        value[4] = data;
        ilb_write(8'h35, value);
        ilb_read(8'h35, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h35, data, value[4]);
    endtask

    task automatic H35_sel_st_1_st_hs_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hF2;
        value[2] = data;
        ilb_write(8'h35, value);
    endtask

    task automatic H35_sel_st_1_st_ls_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hF4;
        value[1] = data;
        ilb_write(8'h35, value);
    endtask

    task automatic H36_sel_st_2_en_op3_gt2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3F;
        value[6] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[6]);
    endtask

    task automatic H36_sel_st_2_en_op3_gt1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h5F;
        value[5] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[5]);
    endtask

    task automatic H36_sel_st_2_en_op2_gt2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h6F;
        value[4] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[4]);
    endtask

    task automatic H36_sel_st_2_en_op2_gt1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h77;
        value[3] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[3]);
    endtask

    task automatic H36_sel_st_2_en_op1_gt2_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h7B;
        value[2] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[2]);
    endtask

    task automatic H36_sel_st_2_en_op1_gt1_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h7D;
        value[1] = data;
        ilb_write(8'h36, value);
        ilb_read(8'h36, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h36, data, value[1]);
    endtask

    task automatic H36_sel_st_2_en_vreg_op_task(input logic data);
        reg_data_t value;
        ilb_read(8'h36, value);
        value &= 8'h7E;
        value[0] = data;
        ilb_write(8'h36, value);
    endtask

    task automatic H37_en_st_dis_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h37, value);
        value &= 8'h01;
        value[7] = data;
        ilb_write(8'h37, value);
        ilb_read(8'h37, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h37, data, value[7]);
    endtask

    task automatic H37_en_st_en_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h37, value);
        value &= 8'h80;
        value[0] = data;
        ilb_write(8'h37, value);
        ilb_read(8'h37, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h37, data, value[0]);
    endtask

    task automatic H40_om_over_norm_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[7]);
    endtask

    task automatic H40_om_over_rect_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[6]);
    endtask

    task automatic H40_om_over_err_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[5]);
    endtask

    task automatic H40_om_over_soff_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[4]);
    endtask

    task automatic H40_om_over_self_test_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[3]);
    endtask

    task automatic H40_om_over_conf_lock_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[2]);
    endtask

    task automatic H40_om_over_conf_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[1]);
    endtask

    task automatic H40_om_over_idle_m_task(input logic data);
        reg_data_t value;
        ilb_read(8'h40, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h40, data, value[0]);
    endtask

    task automatic H41_err_over_int12_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[7]);
    endtask

    task automatic H41_err_over_ext_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[6]);
    endtask

    task automatic H41_err_over_outp_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[5]);
    endtask

    task automatic H41_err_over_indiag_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[4]);
    endtask

    task automatic H41_err_over_sd_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[3]);
    endtask

    task automatic H41_err_over_scd_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[2]);
    endtask

    task automatic H41_err_over_op_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[1]);
    endtask

    task automatic H41_err_over_osf_task(input logic data);
        reg_data_t value;
        ilb_read(8'h41, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h41, data, value[0]);
    endtask

    task automatic H42_ser_err_ot_w_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[7]);
    endtask

    task automatic H42_ser_lfw_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[6]);
    endtask

    task automatic H42_ser_ctrl_reg_invalid_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[5]);
    endtask

    task automatic H42_ser_gtm_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[4]);
    endtask

    task automatic H42_ser_apc_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[3]);
    endtask

    task automatic H42_ser_limp_on_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[1]);
    endtask

    task automatic H42_ser_rom_task(input logic data);
        reg_data_t value;
        ilb_read(8'h42, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h42, data, value[0]);
    endtask

    task automatic H43_err_i_1_err_uv_cb_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[6]);
    endtask

    task automatic H43_err_i_1_err_uv_reg5_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[5]);
    endtask

    task automatic H43_err_i_1_err_uv_reg6_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[4]);
    endtask

    task automatic H43_err_i_1_err_ov_reg6_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[3]);
    endtask

    task automatic H43_err_i_1_err_uv_reg4_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[2]);
    endtask

    task automatic H43_err_i_1_err_uv_vcc_rom_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[1]);
    endtask

    task automatic H43_err_i_1_err_ov_reg1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h43, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h43, data, value[0]);
    endtask

    task automatic H44_err_i_2_err_ov_bs1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[7]);
    endtask

    task automatic H44_err_i_2_err_ov_bs2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[6]);
    endtask

    task automatic H44_err_i_2_err_ov_bs3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[5]);
    endtask

    task automatic H44_err_i_2_err_cp1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[4]);
    endtask

    task automatic H44_err_i_2_err_cp2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[3]);
    endtask

    task automatic H44_err_i_2_err_uv_bs1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[2]);
    endtask

    task automatic H44_err_i_2_err_uv_bs2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[1]);
    endtask

    task automatic H44_err_i_2_err_uv_bs3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h44, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h44, data, value[0]);
    endtask

    task automatic H45_err_e_err_ov_ld_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[6]);
    endtask

    task automatic H45_err_e_err_ov_vcc_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[5]);
    endtask

    task automatic H45_err_e_err_uv_vcc_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[4]);
    endtask

    task automatic H45_err_e_err_uv_vs_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[3]);
    endtask

    task automatic H45_err_e_err_ov_vs_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[2]);
    endtask

    task automatic H45_err_e_err_uv_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[1]);
    endtask

    task automatic H45_err_e_err_ov_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h45, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h45, data, value[0]);
    endtask

    task automatic H46_err_sd_sd_ot_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[7]);
    endtask

    task automatic H46_err_sd_sd_ov_vs_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[6]);
    endtask

    task automatic H46_err_sd_sd_ov_vdh_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[5]);
    endtask

    task automatic H46_err_sd_sd_uv_cb_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[4]);
    endtask

    task automatic H46_err_sd_sd_clkfail_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[3]);
    endtask

    task automatic H46_err_sd_sd_ov_cp_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[2]);
    endtask

    task automatic H46_err_sd_sd_cp1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[1]);
    endtask

    task automatic H46_err_sd_sd_ddp_stuck_task(input logic data);
        reg_data_t value;
        ilb_read(8'h46, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h46, data, value[0]);
    endtask

    task automatic H47_err_scd_err_scd_hs1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[7]);
    endtask

    task automatic H47_err_scd_err_scd_hs2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[6]);
    endtask

    task automatic H47_err_scd_err_scd_hs3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[5]);
    endtask

    task automatic H47_err_scd_err_scd_ls1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[4]);
    endtask

    task automatic H47_err_scd_err_scd_ls2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[3]);
    endtask

    task automatic H47_err_scd_err_scd_ls3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h47, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h47, data, value[2]);
    endtask

    task automatic H48_err_indiag_err_ind_hs1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[7]);
    endtask

    task automatic H48_err_indiag_err_ind_hs2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[6]);
    endtask

    task automatic H48_err_indiag_err_ind_hs3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[5]);
    endtask

    task automatic H48_err_indiag_err_ind_ls1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[4]);
    endtask

    task automatic H48_err_indiag_err_ind_ls2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[3]);
    endtask

    task automatic H48_err_indiag_err_ind_ls3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h48, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h48, data, value[2]);
    endtask

    task automatic H49_err_osf_err_osf_hs3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[7]);
    endtask

    task automatic H49_err_osf_err_osf_hs2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[6]);
    endtask

    task automatic H49_err_osf_err_osf_hs1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[5]);
    endtask

    task automatic H49_err_osf_err_osf_ls3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[4]);
    endtask

    task automatic H49_err_osf_err_osf_ls2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[3]);
    endtask

    task automatic H49_err_osf_err_osf_ls1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h49, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h49, data, value[2]);
    endtask

    task automatic H4A_err_spiconf_conf_sig_invalid_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[6]);
    endtask

    task automatic H4A_err_spiconf_conf_to_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[5]);
    endtask

    task automatic H4A_err_spiconf_spi_add_invalid_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[4]);
    endtask

    task automatic H4A_err_spiconf_err_spi_crc_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[3]);
    endtask

    task automatic H4A_err_spiconf_err_spi_wd_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[2]);
    endtask

    task automatic H4A_err_spiconf_err_spi_to_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[1]);
    endtask

    task automatic H4A_err_spiconf_err_spi_frame_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4A, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4A, data, value[0]);
    endtask

    task automatic H4B_err_op_12_err_op2_calib_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[7]);
    endtask

    task automatic H4B_err_op_12_err_op2_ov_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[6]);
    endtask

    task automatic H4B_err_op_12_err_op2_uv_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[5]);
    endtask

    task automatic H4B_err_op_12_err_oc_op2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[4]);
    endtask

    task automatic H4B_err_op_12_err_op1_calib_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[3]);
    endtask

    task automatic H4B_err_op_12_err_op1_ov_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[2]);
    endtask

    task automatic H4B_err_op_12_err_op1_uv_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[1]);
    endtask

    task automatic H4B_err_op_12_err_oc_op1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4B, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4B, data, value[0]);
    endtask

    task automatic H4C_err_op_3_err_op3_calib_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4C, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4C, data, value[3]);
    endtask

    task automatic H4C_err_op_3_err_op3_ov_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4C, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4C, data, value[2]);
    endtask

    task automatic H4C_err_op_3_err_op3_uv_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4C, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4C, data, value[1]);
    endtask

    task automatic H4C_err_op_3_err_oc_op3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4C, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4C, data, value[0]);
    endtask

    task automatic H4D_err_outp_err_outp_pfb3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4D, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4D, data, value[4]);
    endtask

    task automatic H4D_err_outp_err_outp_pfb2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4D, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4D, data, value[3]);
    endtask

    task automatic H4D_err_outp_err_outp_pfb1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4D, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4D, data, value[2]);
    endtask

    task automatic H4D_err_outp_err_outp_miso_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4D, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4D, data, value[1]);
    endtask

    task automatic H4D_err_outp_err_outp_errn_task(input logic data);
        reg_data_t value;
        ilb_read(8'h4D, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4D, data, value[0]);
    endtask

    task automatic H4E_dsm_ls1_dsm_ls1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h4E, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4E, data, value[7:0]);
    endtask

    task automatic H4F_dsm_ls2_dsm_ls2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h4F, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h4F, data, value[7:0]);
    endtask

    task automatic H50_dsm_ls3_dsm_ls3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h50, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h50, data, value[7:0]);
    endtask

    task automatic H51_dsm_hs1_dsm_hs1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h51, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h51, data, value[7:0]);
    endtask

    task automatic H52_dsm_hs2_dsm_hs2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h52, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h52, data, value[7:0]);
    endtask

    task automatic H53_dsm_hs3_dsm_hs3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h53, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h53, data, value[7:0]);
    endtask

    task automatic H54_rdm_ls1_rdm_ls1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h54, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h54, data, value[7:0]);
    endtask

    task automatic H55_rdm_ls2_rdm_ls2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h55, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h55, data, value[7:0]);
    endtask

    task automatic H56_rdm_ls3_rdm_ls3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h56, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h56, data, value[7:0]);
    endtask

    task automatic H57_rdm_hs1_rdm_hs1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h57, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h57, data, value[7:0]);
    endtask

    task automatic H58_rdm_hs2_rdm_hs2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h58, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h58, data, value[7:0]);
    endtask

    task automatic H59_rdm_hs3_rdm_hs3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h59, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h59, data, value[7:0]);
    endtask

    task automatic H5A_temp_ls1_temp_ls1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5A, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5A, data, value[7:0]);
    endtask

    task automatic H5B_temp_ls2_temp_ls2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5B, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5B, data, value[7:0]);
    endtask

    task automatic H5C_temp_ls3_temp_ls3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5C, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5C, data, value[7:0]);
    endtask

    task automatic H5D_temp_hs1_temp_hs1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5D, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5D, data, value[7:0]);
    endtask

    task automatic H5E_temp_hs2_temp_hs2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5E, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5E, data, value[7:0]);
    endtask

    task automatic H5F_temp_hs3_temp_hs3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h5F, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h5F, data, value[7:0]);
    endtask

    task automatic H60_wwlc_wwlc_task(input logic [4:0] data);
        reg_data_t value;
        ilb_read(8'h60, value);
        if (value[4:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h60, data, value[4:0]);
    endtask

    task automatic H61_res_cc1_cc_lowb_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h61, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h61, data, value[7:0]);
    endtask

    task automatic H62_res_cc2_cc_medb_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h62, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h62, data, value[7:0]);
    endtask

    task automatic H63_res_cc3_cc_highb_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h63, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h63, data, value[7:0]);
    endtask

    task automatic H64_res_vcc_res_vcc_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h64, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h64, data, value[7:0]);
    endtask

    task automatic H65_res_cb_res_cb_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h65, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h65, data, value[7:0]);
    endtask

    task automatic H66_res_vs_res_vs_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h66, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h66, data, value[7:0]);
    endtask

    task automatic H67_res_vdh_res_vdh_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h67, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h67, data, value[7:0]);
    endtask

    task automatic H6F_user_reg_user_reg_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h6F, value);
        ilb_read(8'h6F, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6F, data, value[7:0]);
    endtask

endmodule
