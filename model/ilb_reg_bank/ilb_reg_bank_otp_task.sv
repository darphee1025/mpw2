// Verification only. Instantiate one master per ILB bus.
// Requires reg_bus_pkg, reg_bus_if, ilb_bfm_pkg, and ilb_task_bfm.
// RO/RC helpers check the first read. Reading an RC byte consumes its status.
// For mixed side-effect bytes, other_wdata supplies the writable sibling bits.
`timescale 1ns/10ps
module ilb_reg_bank_otp_task (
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

    task automatic H00_otp_mode_deepsleep_mode_task(input logic data);
        reg_data_t value;
        ilb_read(8'h00, value);
        value &= 8'h01;
        value[1] = data;
        ilb_write(8'h00, value);
        ilb_read(8'h00, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h00, data, value[1]);
    endtask

    task automatic H00_otp_mode_manual_mode_task(input logic data);
        reg_data_t value;
        ilb_read(8'h00, value);
        value &= 8'h02;
        value[0] = data;
        ilb_write(8'h00, value);
        ilb_read(8'h00, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h00, data, value[0]);
    endtask

    task automatic H01_otp_ctrl_reg_vrr_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'h3F;
        value[7:6] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[7:6] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[7:6]);
    endtask

    task automatic H01_otp_ctrl_reg_oe_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hDF;
        value[5] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[5] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[5]);
    endtask

    task automatic H01_otp_ctrl_reg_ck_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hEF;
        value[4] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[4]);
    endtask

    task automatic H01_otp_ctrl_reg_sel_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hF7;
        value[3] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[3]);
    endtask

    task automatic H01_otp_ctrl_reg_we_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFB;
        value[2] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[2]);
    endtask

    task automatic H01_otp_ctrl_reg_ehv_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFD;
        value[1] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[1] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[1]);
    endtask

    task automatic H01_otp_ctrl_reg_vpp_task(input logic data);
        reg_data_t value;
        ilb_read(8'h01, value);
        value &= 8'hFE;
        value[0] = data;
        ilb_write(8'h01, value);
        ilb_read(8'h01, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h01, data, value[0]);
    endtask

    task automatic H02_otp_mr_mode_mr_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h02, value);
        ilb_read(8'h02, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h02, data, value[7:0]);
    endtask

    task automatic H03_otp_vrr_transition_time_tspp_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h03;
        value[3:2] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[3:2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[3:2]);
    endtask

    task automatic H03_otp_vrr_transition_time_vrr_vpp_sw_time_task(input logic [1:0] data);
        reg_data_t value;
        ilb_read(8'h03, value);
        value &= 8'h0C;
        value[1:0] = data;
        ilb_write(8'h03, value);
        ilb_read(8'h03, value);
        if (value[1:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h03, data, value[1:0]);
    endtask

    task automatic H04_otp_addr_addr_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h04, value);
        ilb_read(8'h04, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h04, data, value[7:0]);
    endtask

    task automatic H05_otp_wdata_wdata_task(input logic [7:0] data);
        reg_data_t value;
        value = '0;
        value[7:0] = data;
        ilb_write(8'h05, value);
        ilb_read(8'h05, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h05, data, value[7:0]);
    endtask

    task automatic H06_otp_rdata_rdata_task(input logic [7:0] data);
        reg_data_t value;
        ilb_read(8'h06, value);
        if (value[7:0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h06, data, value[7:0]);
    endtask

    task automatic H07_otp_command_firecheck1byte_task(input logic data);
        reg_data_t value;
        value = '0;
        value[3] = data;
        ilb_write(8'h07, value);
    endtask

    task automatic H07_otp_command_fire1byte_task(input logic data);
        reg_data_t value;
        value = '0;
        value[2] = data;
        ilb_write(8'h07, value);
    endtask

    task automatic H07_otp_command_load1byte_task(input logic data);
        reg_data_t value;
        value = '0;
        value[1] = data;
        ilb_write(8'h07, value);
    endtask

    task automatic H07_otp_command_load_all_task(input logic data);
        reg_data_t value;
        value = '0;
        value[0] = data;
        ilb_write(8'h07, value);
    endtask

    task automatic H08_otp_state_fire_check_pass_task(input logic data);
        reg_data_t value;
        ilb_read(8'h08, value);
        if (value[4] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[4]);
    endtask

    task automatic H08_otp_state_fire_check_done_task(input logic data);
        reg_data_t value;
        ilb_read(8'h08, value);
        if (value[3] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[3]);
    endtask

    task automatic H08_otp_state_fire1byte_doing_task(input logic data);
        reg_data_t value;
        ilb_read(8'h08, value);
        if (value[2] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[2]);
    endtask

    task automatic H08_otp_state_load_all_done_task(input logic data);
        reg_data_t value;
        ilb_read(8'h08, value);
        if (value[0] !== data)
            $error("%m readback addr=%h expected=%h actual=%h", 8'h08, data, value[0]);
    endtask

endmodule
