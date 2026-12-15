`timescale 1ns/10ps
module tb_startup_integration;
    logic clk = 1'b0;
    logic por_n = 1'b0;
    integer crc_fail;
    integer cycles;
    always #17.86 clk = ~clk;

    dig_core u_dut (
        .i_clk28m               ( clk      ),
        .i_rst_n                ( por_n    ),
        .i_mosi                 ( '0       ),
        .i_sck                  ( '0       ),
        .i_csn                  ( 1'b1     ),
        .o_miso                 (          ),
        .i_ih1_n                ( 1'b1     ),
        .i_ih2_n                ( 1'b1     ),
        .i_ih3_n                ( 1'b1     ),
        .i_il1                  ( '0       ),
        .i_il2                  ( '0       ),
        .i_il3                  ( '0       ),
        .o_gh1                  (          ),
        .o_gh2                  (          ),
        .o_gh3                  (          ),
        .o_gl1                  (          ),
        .o_gl2                  (          ),
        .o_gl3                  (          ),
        .i_dadc_init_done       ( '0       ),
        .i_dadc_conv_end        ( '0       ),
        .i_dadc_data_out1       ( '0       ),
        .i_dadc_data_out2       ( '0       ),
        .i_dadc_data_out3       ( '0       ),
        .o_dadc_en              (          ),
        .o_dadc_clk             (          ),
        .o_dadc_en_conv         (          ),
        .o_dadc_reset_n         (          ),
        .o_dadc_sar_steps       (          ),
        .o_dadc_hsvds           (          ),
        .o_dadc_sense_en        (          ),
        .o_dadc_sel_vdhx        (          ),
        .o_dadc_comp_mode       (          ),
        .o_dadc_comp_vth1       (          ),
        .o_dadc_comp_vth2       (          ),
        .o_dadc_comp_vth3       (          ),
        .o_bypass_adc_ana       (          ),
        .o_reg                  (          ),
        .i_reg                  ( '0       ),
        .i_otp_ehv              ( '0       ),
        .i_otp_vrruv            ( 1'b0     ),
        .i_otp_ck               ( '0       ),
        .i_otp_sel              ( '0       ),
        .i_otp_we               ( '0       ),
        .o_otp_ck               (          ),
        .o_otp_sel              (          ),
        .o_otp_we               (          ),
        .o_otp_vpp_en           (          ),
        .o_otp_vrr_ctrl         (          ),
        .OTP_VREF               (          ),
        .OTP_VDD                (          ),
        .OTP_VSS                (          ),
        .OTP_VPP                (          ),
        .OTP_VRR                (          ),
        .i_scan_mode            ( '0       ),
        .i_scan_clk             ( '0       ),
        .i_scan_rst_n           ( 1'b1     ),
        .i_scan_en              ( '0       ),
        .i_scan_fast            ( '0       ),
        .i_scan_di0             ( '0       ),
        .o_scan_do0             (          ),
        .i_factory_test_mode    ( '0       ),
        .o_scan_mode_out        (          ),
        .o_scan_fast_out        (          ),
        .o_en_iddq              (          ),
        .i_pll_bypass           ( '0       ),
        .o_pll_bypass           (          ),
        .i_pll_reset_n          ( '0       ),
        .i_ate_clk              ( '0       )
    );

    initial begin
        if (!$value$plusargs("CRC_FAIL=%d", crc_fail)) $fatal(1, "CRC_FAIL required");
        if (crc_fail != 0) force u_dut.u_otp_top.crc_pass = 1'b0;
        else force u_dut.u_otp_top.crc_pass = 1'b1;
        repeat (4) @(negedge clk);
        por_n = 1'b1;
        cycles = 0;
        while (!u_dut.otp_por_done && cycles < 200000) begin
            @(negedge clk);
            if (u_dut.core_rst_n) $fatal(1, "core released before OTP load completed");
            cycles = cycles + 1;
        end
        if (!u_dut.otp_por_done) $fatal(1, "OTP load failed to complete");
        if (u_dut.otp_crc_err !== (crc_fail != 0))
            $fatal(1, "unexpected CRC status %d expected %d", u_dut.otp_crc_err, crc_fail);
        repeat (8) @(negedge clk);
        if (!u_dut.core_rst_n) $fatal(1, "core failed to release after OTP load");
        if (u_dut.lbist_start) $fatal(1, "LBIST should be skipped for unconfigured startup");
        $display("PASS OTP CRC_FAIL=%0d load_clocks=%0d core_rst_n=%0b crc_err=%0b", crc_fail, cycles, u_dut.core_rst_n, u_dut.otp_crc_err);
        $finish;
    end
endmodule
