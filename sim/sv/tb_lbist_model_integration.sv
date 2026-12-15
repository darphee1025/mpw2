`timescale 1ns/10ps
module tb_lbist_model_integration;
    logic clk = 1'b0;
    logic por_n = 1'b0;
    tri1 otp_vrr;
    tri1 otp_vref;
    integer cycles;
    integer run_cycles;
    realtime por_release_ns;
    bit seen_otp_done, seen_start, seen_model_done, seen_recover, seen_core_release;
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
        .i_otp_ehv              ( 1'b1     ),
        .i_otp_vrruv            ( 1'b0     ),
        .i_otp_ck               ( '0       ),
        .i_otp_sel              ( '0       ),
        .i_otp_we               ( '0       ),
        .o_otp_ck               (          ),
        .o_otp_sel              (          ),
        .o_otp_we               (          ),
        .o_otp_vpp_en           (          ),
        .o_otp_vrr_ctrl         (          ),
        .OTP_VREF               ( otp_vref ),
        .OTP_VDD                (          ),
        .OTP_VSS                (          ),
        .OTP_VPP                (          ),
        .OTP_VRR                ( otp_vrr  ),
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


    task automatic check_run(input integer run_id);
        begin
            cycles = 0;
            while (!u_dut.lbist_start && cycles < 200000) begin
                @(negedge clk);
                if (run_id == 1 && u_dut.core_rst_n) $fatal(1, "core released before startup LBIST");
                cycles = cycles + 1;
            end
            if (!u_dut.lbist_start) $fatal(1, "run %0d: LBIST did not start", run_id);
            if (u_dut.u_lbist_top.u_lbist_model.user_misr_signature !== 30'h1ef09c55 ||
                u_dut.u_lbist_top.u_lbist_model.user_prpg_seed !== 31'h12d4f169 ||
                u_dut.u_lbist_top.u_lbist_model.user_pattern_count_data !== 16'h1a88)
                $fatal(1, "run %0d: incorrect OTP LBIST configuration at model boundary", run_id);
            $display("LBIST_CONFIG signature=%08h seed=%08h pattern_count=%04h",
                     u_dut.u_lbist_top.u_lbist_model.user_misr_signature,
                     u_dut.u_lbist_top.u_lbist_model.user_prpg_seed,
                     u_dut.u_lbist_top.u_lbist_model.user_pattern_count_data);
            run_cycles = 0;
            while (!u_dut.lbist_status0 && run_cycles < 10) begin
                @(negedge clk);
                run_cycles = run_cycles + 1;
            end
            if (!u_dut.lbist_status0 || u_dut.lbist_status1)
                $fatal(1, "run %0d: missing running state", run_id);
            run_cycles = 0;
            while (!u_dut.lbist_status1 && run_cycles < 71000) begin
                @(negedge clk);
                if (u_dut.lbist_done) $fatal(1, "run %0d: premature completion", run_id);
                if (run_id == 1 && u_dut.core_rst_n) $fatal(1, "core released during startup LBIST");
                run_cycles = run_cycles + 1;
            end
            if (!u_dut.lbist_status1 || u_dut.lbist_status0)
                $fatal(1, "run %0d: no pass state", run_id);
            if (run_cycles < 69990 || run_cycles > 70000)
                $fatal(1, "run %0d: unexpected model latency %0d", run_id, run_cycles);
            cycles = 0;
            while (!u_dut.lbist_recover && cycles < 200) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            if (!u_dut.lbist_recover || !u_dut.lbist_done || u_dut.lbist_result)
                $fatal(1, "run %0d: missing recovery/pass", run_id);
            if (u_dut.lbist_status !== 2'b10)
                $fatal(1, "run %0d: controller status=%b", run_id, u_dut.lbist_status);
            repeat (10) @(negedge clk);
            if (!u_dut.core_rst_n) $fatal(1, "run %0d: core reset not released", run_id);
            $display("PASS run=%0d model_cycles=%0d controller_status=%b", run_id, run_cycles, u_dut.lbist_status);
        end
    endtask

    // Sample startup milestones on the reference clock; report time from POR release.
    always @(negedge clk) begin
        if ($test$plusargs("STARTUP_ONLY") && por_n) begin
            if (u_dut.otp_por_done && !seen_otp_done) begin
                seen_otp_done = 1'b1;
                $display("OTP_DONE elapsed_us=%0.3f valid=%0b crc_err=%0b payload0=%02h", ($realtime - por_release_ns)/1000.0, u_dut.otp_image_valid, u_dut.otp_crc_err, u_dut.otp_payload[0]);
            end
            if (u_dut.lbist_start && !seen_start) begin
                seen_start = 1'b1;
                $display("LBIST_START elapsed_us=%0.3f enable=%0b", ($realtime - por_release_ns)/1000.0, u_dut.otp_lbist_en);
            end
            if (u_dut.lbist_status1 && !seen_model_done) begin
                seen_model_done = 1'b1;
                $display("LBIST_MODEL_DONE elapsed_us=%0.3f status0=%0b status1=%0b", ($realtime - por_release_ns)/1000.0, u_dut.lbist_status0, u_dut.lbist_status1);
            end
            if (u_dut.lbist_recover && !seen_recover) begin
                seen_recover = 1'b1;
                $display("LBIST_RECOVER elapsed_us=%0.3f result=%0b", ($realtime - por_release_ns)/1000.0, u_dut.lbist_result);
            end
            if (u_dut.core_rst_n && !seen_core_release) begin
                seen_core_release = 1'b1;
                $display("CORE_RELEASE elapsed_us=%0.3f", ($realtime - por_release_ns)/1000.0);
            end
        end
    end

    initial begin
        if ($test$plusargs("CORRUPT_OTP")) begin
            #1;
            // Corrupt the stored CRC, without forcing controller status.
            u_dut.u_otp_top.u_otp_marco_wrapper.u_otp_model256x8.core.rom[127] ^= 8'h01;
        end
        repeat (4) @(negedge clk);
        por_release_ns = $realtime;
        por_n = 1'b1;
        if ($test$plusargs("CORRUPT_OTP")) begin
            cycles = 0;
            while (!u_dut.core_rst_n && cycles < 200000) begin
                @(negedge clk);
                if (u_dut.lbist_start) $fatal(1, "invalid OTP image started LBIST");
                cycles = cycles + 1;
            end
            if (!u_dut.core_rst_n || !u_dut.otp_por_done || u_dut.otp_image_valid || !u_dut.otp_crc_err)
                $fatal(1, "corrupt OTP image was not rejected");
            $display("PASS invalid OTP image: CRC error, LBIST skipped, core released");
        end else begin
            check_run(1);
            if (!u_dut.otp_image_valid || u_dut.otp_crc_err || !u_dut.otp_payload[0][0])
                $fatal(1, "OTP init image was not accepted or LBIST enable is clear");
            if (!$test$plusargs("STARTUP_ONLY")) begin
                // Software request is still a placeholder; trigger only the second run.
                force u_dut.en_lbist_sel = 1'b1;
                repeat (4) @(negedge clk);
                release u_dut.en_lbist_sel;
                check_run(2);
            end
        end
        $finish;
    end
endmodule
