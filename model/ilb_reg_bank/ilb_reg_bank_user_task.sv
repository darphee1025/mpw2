// Verification only. Instantiate one master per ILB bus.
// Requires reg_bus_pkg, reg_bus_if, ilb_bfm_pkg, and ilb_task_bfm.
// RO/RC helpers check the first read. Reading an RC byte consumes its status.
// For mixed side-effect bytes, other_wdata supplies the writable sibling bits.
`timescale 1ns/10ps
module ilb_reg_bank_user_task (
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

    task automatic H68_csa_ctrl0_en_gain_decimal1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h1F;
        value[5] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[5]);
    endtask

    task automatic H68_csa_ctrl0_en_gain_decimal2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h2F;
        value[4] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[4]);
    endtask

    task automatic H68_csa_ctrl0_en_gain_decimal3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h37;
        value[3] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[3]);
    endtask

    task automatic H68_csa_ctrl0_en_input_to_gnd1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h3B;
        value[2] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[2]);
    endtask

    task automatic H68_csa_ctrl0_en_input_to_gnd2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h3D;
        value[1] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[1]);
    endtask

    task automatic H68_csa_ctrl0_en_input_to_gnd3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h68, value);
        value &= 8'h3E;
        value[0] = data;
        ilb_write(8'h68, value);
        ilb_read(8'h68, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h68, data, value[0]);
    endtask

    task automatic H69_csa_ctrl1_en_self_test1_mpw_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h1F;
        value[5] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[5]);
    endtask

    task automatic H69_csa_ctrl1_en_self_test2_mpw_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h2F;
        value[4] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[4]);
    endtask

    task automatic H69_csa_ctrl1_en_self_test3_mpw_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h37;
        value[3] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[3]);
    endtask

    task automatic H69_csa_ctrl1_en_test_mode_ex1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h3B;
        value[2] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[2]);
    endtask

    task automatic H69_csa_ctrl1_en_test_mode_ex2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h3D;
        value[1] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[1]);
    endtask

    task automatic H69_csa_ctrl1_en_test_mode_ex3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h69, value);
        value &= 8'h3E;
        value[0] = data;
        ilb_write(8'h69, value);
        ilb_read(8'h69, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h69, data, value[0]);
    endtask

    task automatic H6A_csa_ctrl2_blank_csa1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h1F;
        value[5] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[5]);
    endtask

    task automatic H6A_csa_ctrl2_blank_csa2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h2F;
        value[4] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[4]);
    endtask

    task automatic H6A_csa_ctrl2_blank_csa3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h37;
        value[3] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[3]);
    endtask

    task automatic H6A_csa_ctrl2_en_shift_gain1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h3B;
        value[2] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[2]);
    endtask

    task automatic H6A_csa_ctrl2_en_shift_gain2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h3D;
        value[1] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[1]);
    endtask

    task automatic H6A_csa_ctrl2_en_shift_gain3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6A, value);
        value &= 8'h3E;
        value[0] = data;
        ilb_write(8'h6A, value);
        ilb_read(8'h6A, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6A, data, value[0]);
    endtask

    task automatic H6B_csa_ctrl3_en_gain6_2nd1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6B, value);
        value &= 8'h03;
        value[2] = data;
        ilb_write(8'h6B, value);
        ilb_read(8'h6B, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6B, data, value[2]);
    endtask

    task automatic H6B_csa_ctrl3_en_gain6_2nd2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6B, value);
        value &= 8'h05;
        value[1] = data;
        ilb_write(8'h6B, value);
        ilb_read(8'h6B, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6B, data, value[1]);
    endtask

    task automatic H6B_csa_ctrl3_en_gain6_2nd3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h6B, value);
        value &= 8'h06;
        value[0] = data;
        ilb_write(8'h6B, value);
        ilb_read(8'h6B, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6B, data, value[0]);
    endtask

    task automatic H6C_csa_data0_reg_auto_cal1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h6C, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6C, data, value[7:0]);
    endtask

    task automatic H6D_csa_data1_reg_auto_cal2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h6D, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6D, data, value[7:0]);
    endtask

    task automatic H6E_csa_data2_reg_auto_cal3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h6E, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h6E, data, value[7:0]);
    endtask

    task automatic H70_sadc_ctrl0_sadc_sar_step_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h70, value);
        value &= 8'h0F;
        value[7:4] = data;
        ilb_write(8'h70, value);
        ilb_read(8'h70, value);
        if (value[7:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h70, data, value[7:4]);
    endtask

    task automatic H70_sadc_ctrl0_sadc_build_in_vos_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h70, value);
        value &= 8'hF3;
        value[3:2] = data;
        ilb_write(8'h70, value);
        ilb_read(8'h70, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h70, data, value[3:2]);
    endtask

    task automatic H70_sadc_ctrl0_sadc_dither_ctrl_clk_sample_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h70, value);
        value &= 8'hFC;
        value[1:0] = data;
        ilb_write(8'h70, value);
        ilb_read(8'h70, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h70, data, value[1:0]);
    endtask

    task automatic H71_sadc_ctrl1_sadc_disable_all_inputs_task(input logic data);
        reg_data_t value;
        ilb_read(8'h71, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h71, value);
        ilb_read(8'h71, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h71, data, value[7]);
    endtask

    task automatic H71_sadc_ctrl1_sadc_en_ex_adc_vref_task(input logic data);
        reg_data_t value;
        ilb_read(8'h71, value);
        value &= 8'hBF;
        value[6] = data;
        ilb_write(8'h71, value);
        ilb_read(8'h71, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h71, data, value[6]);
    endtask

    task automatic H71_sadc_ctrl1_sadc_flip_msb_task(input logic data);
        reg_data_t value;
        ilb_read(8'h71, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h71, value);
        ilb_read(8'h71, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h71, data, value[5]);
    endtask

    task automatic H71_sadc_ctrl1_sadc_channel_task(input logic [4:0] data);
        reg_data_t value;
        ilb_read(8'h71, value);
        value &= 8'hE0;
        value[4:0] = data;
        ilb_write(8'h71, value);
        ilb_read(8'h71, value);
        if (value[4:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h71, data, value[4:0]);
    endtask

    task automatic H72_sadc_ctrl2_sadc_sample_time_task(input logic [1:0] data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3F;
        value[7:6] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[7:6]);
    endtask

    task automatic H72_sadc_ctrl2_sadc_trig_task(input logic data);
        reg_data_t value;
        ilb_read(8'h72, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h72, value);
    endtask

    task automatic H72_sadc_ctrl2_sadc_reset_z_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hEF;
        value[4] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[4]);
    endtask

    task automatic H72_sadc_ctrl2_sac_stop_conv_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hF7;
        value[3] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[3]);
    endtask

    task automatic H72_sadc_ctrl2_sadc_en_sample_clk_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFB;
        value[2] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[2]);
    endtask

    task automatic H72_sadc_ctrl2_sadc_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFD;
        value[1] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[1]);
    endtask

    task automatic H72_sadc_ctrl2_sadc_mannual_mode_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFE;
        value[0] = data;
        ilb_write(8'h72, value);
        ilb_read(8'h72, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h72, data, value[0]);
    endtask

    task automatic H73_sadc_data_sadc_data_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h73, value);
        ilb_read(8'h73, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h73, data, value[7:0]);
    endtask

    task automatic H74_brake_ctrl0_braking_fct_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[7]);
    endtask

    task automatic H74_brake_ctrl0_braking_timing_cfg_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'h9F;
        value[6:5] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[6:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[6:5]);
    endtask

    task automatic H74_brake_ctrl0_braking_ls_cfg_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'hE7;
        value[4:3] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[4:3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[4:3]);
    endtask

    task automatic H74_brake_ctrl0_en_pin_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[2]);
    endtask

    task automatic H74_brake_ctrl0_inh_pin_act_task(input logic data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[1]);
    endtask

    task automatic H74_brake_ctrl0_brake_time_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h74, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h74, value);
        ilb_read(8'h74, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h74, data, value[0]);
    endtask

    task automatic H75_brake_ctrl1_braking_en_task(input logic data);
        reg_data_t value;
        value = '0;
        value[7] = data;
        ilb_write(8'h75, value);
        ilb_read(8'h75, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h75, data, value[7]);
    endtask

    task automatic H76_brake_status_braking_failure_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h76, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h76, data, value[7]);
    endtask

    task automatic H76_brake_status_braking_mode_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h76, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h76, data, value[6]);
    endtask

    task automatic H76_brake_status_braking_event_task(input logic data);
        reg_data_t value;
        ilb_read(8'h76, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h76, data, value[5]);
    endtask

    task automatic H77_openload_ctrl0_off_diag_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h77, value);
        value &= 8'h70;
        value[7] = data;
        ilb_write(8'h77, value);
        ilb_read(8'h77, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h77, data, value[7]);
    endtask

    task automatic H77_openload_ctrl0_hbdiag1_task(input logic data);
        reg_data_t value;
        ilb_read(8'h77, value);
        value &= 8'hB0;
        value[6] = data;
        ilb_write(8'h77, value);
        ilb_read(8'h77, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h77, data, value[6]);
    endtask

    task automatic H77_openload_ctrl0_hbdiag2_task(input logic data);
        reg_data_t value;
        ilb_read(8'h77, value);
        value &= 8'hD0;
        value[5] = data;
        ilb_write(8'h77, value);
        ilb_read(8'h77, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h77, data, value[5]);
    endtask

    task automatic H77_openload_ctrl0_hbdiag3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h77, value);
        value &= 8'hE0;
        value[4] = data;
        ilb_write(8'h77, value);
        ilb_read(8'h77, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h77, data, value[4]);
    endtask

    task automatic H78_openload_ctrl1_vshl_set_task(input logic [1:0] data);
        reg_data_t value;
        value = '0;
        value[7:6] = data;
        ilb_write(8'h78, value);
        ilb_read(8'h78, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h78, data, value[7:6]);
    endtask

    task automatic H79_openload_status_vshl1_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h79, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h79, data, value[7]);
    endtask

    task automatic H79_openload_status_vshl2_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h79, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h79, data, value[5]);
    endtask

    task automatic H79_openload_status_vshl3_st_task(input logic data);
        reg_data_t value;
        ilb_read(8'h79, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h79, data, value[3]);
    endtask

    task automatic H7A_jitter_reg_cp_jitter_sel_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7A, value);
        value &= 8'h47;
        value[7] = data;
        ilb_write(8'h7A, value);
        ilb_read(8'h7A, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7A, data, value[7]);
    endtask

    task automatic H7A_jitter_reg_cp_jitter_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7A, value);
        value &= 8'h87;
        value[6] = data;
        ilb_write(8'h7A, value);
        ilb_read(8'h7A, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7A, data, value[6]);
    endtask

    task automatic H7A_jitter_reg_jitter_range_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7A, value);
        value &= 8'hC3;
        value[2] = data;
        ilb_write(8'h7A, value);
        ilb_read(8'h7A, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7A, data, value[2]);
    endtask

    task automatic H7A_jitter_reg_jitter_sel_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7A, value);
        value &= 8'hC5;
        value[1] = data;
        ilb_write(8'h7A, value);
        ilb_read(8'h7A, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7A, data, value[1]);
    endtask

    task automatic H7A_jitter_reg_en_jitter_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7A, value);
        value &= 8'hC6;
        value[0] = data;
        ilb_write(8'h7A, value);
        ilb_read(8'h7A, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7A, data, value[0]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'h7F;
        value[7] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[7]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_reset_z_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hBF;
        value[6] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[6]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_sense_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[5]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_hsvds_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[4]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_ctrl0_rsv_3_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hF7;
        value[3] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[3]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_sel_vdhx_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[2]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_trigger_mode_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[1]);
    endtask

    task automatic H7B_dadc_ctrl0_dadc_hadc_trig_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7B, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h7B, value);
        ilb_read(8'h7B, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7B, data, value[0]);
    endtask

    task automatic H7D_dadc_ctrl2_dadc_sample_time_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h7D, value);
        value &= 8'h03;
        value[3:2] = data;
        ilb_write(8'h7D, value);
        ilb_read(8'h7D, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7D, data, value[3:2]);
    endtask

    task automatic H7D_dadc_ctrl2_f_bl_rdm_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h7D, value);
        value &= 8'h0C;
        value[1:0] = data;
        ilb_write(8'h7D, value);
        ilb_read(8'h7D, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7D, data, value[1:0]);
    endtask

    task automatic H7E_dadc_ctrl3_dadc_sra_steps_task(input logic [4:0] data);
        reg_data_t value;
        ilb_read(8'h7E, value);
        value &= 8'h07;
        value[7:3] = data;
        ilb_write(8'h7E, value);
        ilb_read(8'h7E, value);
        if (value[7:3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7E, data, value[7:3]);
    endtask

    task automatic H7E_dadc_ctrl3_dadc_comp_mode_task(input logic [2:0] data);
        reg_data_t value;
        ilb_read(8'h7E, value);
        value &= 8'hF8;
        value[2:0] = data;
        ilb_write(8'h7E, value);
        ilb_read(8'h7E, value);
        if (value[2:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7E, data, value[2:0]);
    endtask

    task automatic H7F_page1_en_frame_addrbit7_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7F, value);
        value &= 8'h6F;
        value[7] = data;
        ilb_write(8'h7F, value);
        ilb_read(8'h7F, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7F, data, value[7]);
    endtask

    task automatic H7F_page1_en_soft_addrbit7_en_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h7F, value);
        value &= 8'h8F;
        value[6:5] = data;
        ilb_write(8'h7F, value);
        ilb_read(8'h7F, value);
        if (value[6:5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7F, data, value[6:5]);
    endtask

    task automatic H7F_page1_en_page1_st_0x7f_task(input logic data);
        reg_data_t value;
        ilb_read(8'h7F, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7F, data, value[4]);
    endtask

    task automatic H7F_page1_en_soft_addrbit7_password_task(input logic [3:0] data);
        reg_data_t value;
        ilb_read(8'h7F, value);
        value &= 8'hE0;
        value[3:0] = data;
        ilb_write(8'h7F, value);
        ilb_read(8'h7F, value);
        if (value[3:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h7F, data, value[3:0]);
    endtask

    task automatic H80_efuse_password_efuse_password_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h80, value);
        ilb_read(8'h80, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h80, data, value[7:0]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_wr_rd_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h3F;
        value[7] = data;
        ilb_write(8'h81, value);
        ilb_read(8'h81, value);
        if (value[7] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[7]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_lock_bit_task(input logic data);
        reg_data_t value;
        ilb_read(8'h81, value);
        if (value[6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[6]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_fuse_check_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h9F;
        value[5] = data;
        ilb_write(8'h81, value);
        ilb_read(8'h81, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[5]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_test_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hAF;
        value[4] = data;
        ilb_write(8'h81, value);
        ilb_read(8'h81, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[4]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_rd_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hB7;
        value[3] = data;
        ilb_write(8'h81, value);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_fire_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hBB;
        value[2] = data;
        ilb_write(8'h81, value);
        ilb_read(8'h81, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[2]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_power_switch_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hBD;
        value[1] = data;
        ilb_write(8'h81, value);
        ilb_read(8'h81, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h81, data, value[1]);
    endtask

    task automatic H81_efuse_reg_ctrl_efuse_reg_wr_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hBE;
        value[0] = data;
        ilb_write(8'h81, value);
    endtask

    task automatic H82_efuse_addr_efuse_reg_add_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h82, value);
        ilb_read(8'h82, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h82, data, value[7:0]);
    endtask

    task automatic H83_efuse_wdata_efuse_reg_wdata_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h83, value);
        ilb_read(8'h83, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h83, data, value[7:0]);
    endtask

    task automatic H84_efuse_rdata_efuse_reg_rdata_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h84, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h84, data, value[7:0]);
    endtask

    task automatic H85_scan_mode_scan_mode_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h85, value);
        ilb_read(8'h85, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h85, data, value[7:0]);
    endtask

    task automatic H86_scan_fast_scan_fast_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h86, value);
        ilb_read(8'h86, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h86, data, value[7:0]);
    endtask

    task automatic H87_pll_bypass_pll_bypass_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h87, value);
        ilb_read(8'h87, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h87, data, value[7:0]);
    endtask

    task automatic H88_ana_test0_ana_test0_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h88, value);
        ilb_read(8'h88, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h88, data, value[7:0]);
    endtask

    task automatic H89_ana_test1_ana_test1_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h89, value);
        ilb_read(8'h89, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h89, data, value[7:0]);
    endtask

    task automatic H8A_ana_test2_ana_test2_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h8A, value);
        ilb_read(8'h8A, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h8A, data, value[7:0]);
    endtask

    task automatic H8B_ana_test3_ana_test3_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h8B, value);
        ilb_read(8'h8B, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h8B, data, value[7:0]);
    endtask

    task automatic H90_user_sys_ctrl0_goto_idle_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h7F;
        value[7] = data;
        ilb_write(8'h90, value);
    endtask

    task automatic H90_user_sys_ctrl0_goto_init_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hBF;
        value[6] = data;
        ilb_write(8'h90, value);
    endtask

    task automatic H90_user_sys_ctrl0_csa_clk_sel_task(input logic [1:0] data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hCF;
        value[5:4] = data;
        ilb_write(8'h90, value);
        ilb_read(8'h90, value);
        if (value[5:4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h90, data, value[5:4]);
    endtask

    task automatic H90_user_sys_ctrl0_sadc_clk_sel_task(input logic [1:0] data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hF3;
        value[3:2] = data;
        ilb_write(8'h90, value);
        ilb_read(8'h90, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h90, data, value[3:2]);
    endtask

    task automatic H90_user_sys_ctrl0_dadc_clk_sel_task(input logic [1:0] data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'hFC;
        value[1:0] = data;
        ilb_write(8'h90, value);
        ilb_read(8'h90, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h90, data, value[1:0]);
    endtask

    task automatic H91_user_sys_ctrl1_currupt_en_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h03;
        value[2] = data;
        ilb_write(8'h91, value);
        ilb_read(8'h91, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h91, data, value[2]);
    endtask

    task automatic H91_user_sys_ctrl1_wwd_always_open_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h05;
        value[1] = data;
        ilb_write(8'h91, value);
        ilb_read(8'h91, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h91, data, value[1]);
    endtask

    task automatic H91_user_sys_ctrl1_osc_check_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'h91, value);
        value &= 8'h06;
        value[0] = data;
        ilb_write(8'h91, value);
    endtask

    task automatic HA0_ecc_bist_ctrl_reg0_ecc_bist_en_task(input logic data);
        reg_data_t value;
        ilb_read(8'hA0, value);
        value &= 8'h03;
        value[2] = data;
        ilb_write(8'hA0, value);
        ilb_read(8'hA0, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA0, data, value[2]);
    endtask

    task automatic HA0_ecc_bist_ctrl_reg0_ecc_bist_single_task(input logic data);
        reg_data_t value;
        ilb_read(8'hA0, value);
        value &= 8'h05;
        value[1] = data;
        ilb_write(8'hA0, value);
        ilb_read(8'hA0, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA0, data, value[1]);
    endtask

    task automatic HA0_ecc_bist_ctrl_reg0_ecc_clr_err_task(input logic data);
        reg_data_t value;
        ilb_read(8'hA0, value);
        value &= 8'h06;
        value[0] = data;
        ilb_write(8'hA0, value);
        ilb_read(8'hA0, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA0, data, value[0]);
    endtask

    task automatic HA1_ecc_bist_ctrl_reg1_ecc_bist_op_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hA1, value);
        ilb_read(8'hA1, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA1, data, value[7:0]);
    endtask

    task automatic HA2_ecc_bist_ctrl_reg2_ecc_bist_da_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hA2, value);
        ilb_read(8'hA2, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA2, data, value[7:0]);
    endtask

    task automatic HA3_ecc_bist_ctrl_reg3_ecc_bist_sel_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hA3, value);
        ilb_read(8'hA3, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hA3, data, value[7:0]);
    endtask

    task automatic HA4_fsm_err_clean_reg_lbist_st_err_clr_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h07;
        value |= 8'h80;
        value[3] = data;
        ilb_write(8'hA4, value);
    endtask

    task automatic HA4_fsm_err_clean_reg_self_st_err_clt_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h0B;
        value |= 8'h80;
        value[2] = data;
        ilb_write(8'hA4, value);
    endtask

    task automatic HA4_fsm_err_clean_reg_crc8_err_cnt_clr_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h0D;
        value |= 8'h80;
        value[1] = data;
        ilb_write(8'hA4, value);
    endtask

    task automatic HA4_fsm_err_clean_reg_main_st_err_clr_task(input logic data, input reg_data_t other_wdata);
        reg_data_t value;
        value = other_wdata & 8'h0E;
        value |= 8'h80;
        value[0] = data;
        ilb_write(8'hA4, value);
    endtask

    task automatic HB0_ana_efuse_byte0_ana_efuse_byte0_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB0, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB0, data, value[7:0]);
    endtask

    task automatic HB1_ana_efuse_byte1_ana_efuse_byte1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB1, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB1, data, value[7:0]);
    endtask

    task automatic HB2_ana_efuse_byte2_ana_efuse_byte2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB2, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB2, data, value[7:0]);
    endtask

    task automatic HB3_ana_efuse_byte3_ana_efuse_byte3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB3, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB3, data, value[7:0]);
    endtask

    task automatic HB4_ana_efuse_byte4_ana_efuse_byte4_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB4, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB4, data, value[7:0]);
    endtask

    task automatic HB5_ana_efuse_byte5_ana_efuse_byte5_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB5, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB5, data, value[7:0]);
    endtask

    task automatic HB6_ana_efuse_byte6_ana_efuse_byte6_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB6, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB6, data, value[7:0]);
    endtask

    task automatic HB7_ana_efuse_byte7_ana_efuse_byte7_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB7, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB7, data, value[7:0]);
    endtask

    task automatic HB8_ana_efuse_byte8_ana_efuse_byte8_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB8, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB8, data, value[7:0]);
    endtask

    task automatic HB9_ana_efuse_byte9_ana_efuse_byte9_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hB9, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hB9, data, value[7:0]);
    endtask

    task automatic HBA_ana_efuse_byte10_ana_efuse_byte10_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBA, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBA, data, value[7:0]);
    endtask

    task automatic HBB_ana_efuse_byte11_ana_efuse_byte11_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBB, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBB, data, value[7:0]);
    endtask

    task automatic HBC_ana_efuse_byte12_ana_efuse_byte12_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBC, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBC, data, value[7:0]);
    endtask

    task automatic HBD_ana_efuse_byte13_ana_efuse_byte13_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBD, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBD, data, value[7:0]);
    endtask

    task automatic HBE_ana_efuse_byte14_ana_efuse_byte14_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBE, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBE, data, value[7:0]);
    endtask

    task automatic HBF_ana_efuse_byte15_ana_efuse_byte15_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hBF, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hBF, data, value[7:0]);
    endtask

    task automatic HC0_dig_efuse_byte0_dig_efuse_byte0_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC0, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC0, data, value[7:0]);
    endtask

    task automatic HC1_dig_efuse_byte1_dig_efuse_byte1_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC1, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC1, data, value[7:0]);
    endtask

    task automatic HC2_dig_efuse_byte2_dig_efuse_byte2_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC2, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC2, data, value[7:0]);
    endtask

    task automatic HC3_dig_efuse_byte3_dig_efuse_byte3_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC3, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC3, data, value[7:0]);
    endtask

    task automatic HC4_dig_efuse_byte4_dig_efuse_byte4_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC4, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC4, data, value[7:0]);
    endtask

    task automatic HC5_dig_efuse_byte5_dig_efuse_byte5_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC5, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC5, data, value[7:0]);
    endtask

    task automatic HC6_dig_efuse_byte6_dig_efuse_byte6_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC6, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC6, data, value[7:0]);
    endtask

    task automatic HC7_dig_efuse_byte7_dig_efuse_byte7_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC7, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC7, data, value[7:0]);
    endtask

    task automatic HC8_dig_efuse_byte8_dig_efuse_byte8_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC8, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC8, data, value[7:0]);
    endtask

    task automatic HC9_dig_efuse_byte9_dig_efuse_byte9_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hC9, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hC9, data, value[7:0]);
    endtask

    task automatic HCA_dig_efuse_byte10_dig_efuse_byte10_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCA, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCA, data, value[7:0]);
    endtask

    task automatic HCB_dig_efuse_byte11_dig_efuse_byte11_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCB, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCB, data, value[7:0]);
    endtask

    task automatic HCC_dig_efuse_byte12_dig_efuse_byte12_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCC, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCC, data, value[7:0]);
    endtask

    task automatic HCD_dig_efuse_byte13_dig_efuse_byte13_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCD, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCD, data, value[7:0]);
    endtask

    task automatic HCE_dig_efuse_byte14_dig_efuse_byte14_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCE, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCE, data, value[7:0]);
    endtask

    task automatic HCF_dig_efuse_byte15_dig_efuse_byte15_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hCF, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hCF, data, value[7:0]);
    endtask

    task automatic HD0_vs_adc_out_vs_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD0, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD0, data, value[7:0]);
    endtask

    task automatic HD1_vdhp_adc_out_vdhp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD1, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD1, data, value[7:0]);
    endtask

    task automatic HD2_cb_adc_out_cb_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD2, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD2, data, value[7:0]);
    endtask

    task automatic HD3_vcc_adc_out_vcc_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD3, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD3, data, value[7:0]);
    endtask

    task automatic HD4_hs1_temp_adc_out_hs1_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD4, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD4, data, value[7:0]);
    endtask

    task automatic HD5_hs2_temp_adc_out_hs2_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD5, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD5, data, value[7:0]);
    endtask

    task automatic HD6_hs3_temp_adc_out_hs3_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD6, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD6, data, value[7:0]);
    endtask

    task automatic HD7_ls1_temp_adc_out_ls1_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD7, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD7, data, value[7:0]);
    endtask

    task automatic HD8_ls2_temp_adc_out_ls2_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD8, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD8, data, value[7:0]);
    endtask

    task automatic HD9_ls3_temp_adc_out_ls3_temp_adc_out_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hD9, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hD9, data, value[7:0]);
    endtask

    task automatic HDA_res_dvdd_res_dvdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDA, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDA, data, value[7:0]);
    endtask

    task automatic HDB_res_avdd_res_avdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDB, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDB, data, value[7:0]);
    endtask

    task automatic HDC_res_pvdd_res_pvdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDC, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDC, data, value[7:0]);
    endtask

    task automatic HDD_res_csa1_vdd_res_csa1_vdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDD, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDD, data, value[7:0]);
    endtask

    task automatic HDE_res_csa2_vdd_res_csa2_vdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDE, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDE, data, value[7:0]);
    endtask

    task automatic HDF_res_csa3_vdd_res_csa3_vdd_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'hDF, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hDF, data, value[7:0]);
    endtask

    task automatic HE0_dadc_comp_vth_reg0_dadc_comp_vth_reg0_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hE0, value);
        ilb_read(8'hE0, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hE0, data, value[7:0]);
    endtask

    task automatic HE1_dadc_comp_vth_reg1_dadc_comp_vth_reg1_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hE1, value);
        ilb_read(8'hE1, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hE1, data, value[7:0]);
    endtask

    task automatic HE2_dadc_comp_vth_reg2_dadc_comp_vth_reg2_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'hE2, value);
        ilb_read(8'hE2, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hE2, data, value[7:0]);
    endtask

    task automatic HFF_page0_en_page1_st_0xff_task(input logic data);
        reg_data_t value;
        ilb_read(8'hFF, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hFF, data, value[4]);
    endtask

    task automatic HFF_page0_en_soft_addrbit7_dis_task(input logic [3:0] data);
        reg_data_t value;
        value = '0;
        value[3:0] = data;
        ilb_write(8'hFF, value);
        ilb_read(8'hFF, value);
        if (value[3:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'hFF, data, value[3:0]);
    endtask

endmodule
