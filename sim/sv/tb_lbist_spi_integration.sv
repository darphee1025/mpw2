`timescale 1ns/10ps
module tb_lbist_spi_integration;
    logic clk = 0;
    wire clkn = ~clk;
    logic rst_n = 0;
    logic csn = 1;
    logic sck = 0;
    logic mosi = 0;
    logic factory_test_mode = 0;
    wire miso;
    logic [7:0] otp_read_q = 0;
    logic [2:0] ih_n = 3'b111;
    logic [2:0] il = 3'b000;
    wire [2:0] gh, gl;
    wire adc_clk;
    wire scan_mode_request, scan_fast_request, iddq_request, pll_bypass_request;
    wire [2:0] adc_en, adc_conv, adc_reset_n;
    reg_bus_if otp_bus();
    always #17.86 clk = ~clk;
    lbist_top #(.UDLY(1)) dut (
        .otp_busy_i ( '0 ),
        .otp_por_done_i ( '0 ),
        .otp_image_valid_i ( '0 ),
        .otp_crc_err_i ( '0 ),
        .otp_active_page_i ( '0 ),
        .otp_stream_start_o (  ),
        .otp_stream_data_i ( '0 ),
        .otp_stream_valid_i ( '0 ),
        .otp_stream_done_i ( '0 ),
        .lbist_clk_i ( '0 ),
        .lbist_rst_n_i ( 1'b1 ),
        .user_misr_signature ( '0 ),
        .user_prpg_seed ( '0 ),
        .user_pattern_count_data ( '0 ),
        .lbist_en_i ( '0 ),
        .lbist_start_i ( '0 ),
        .lbist_state_i ( '0 ),
        .lbist_result_i ( '0 ),
        .lbist_done_i ( '0 ),
        .lbist_status_i ( '0 ),
        .lbist_recover_i ( '0 ),
        .lbist_st_parity_ok_i ( '0 ),
        .lbist_st_onehot_ok_i ( '0 ),
        .lbist_st_err_i ( '0 ),
        .otp_lbist_en_o (  ),
        .en_lbist_sel_o (  ),
        .fsm_lbist_en_o (  ),
        .otp_factory_write_en_o (  ),
        .lbist_status0_o (  ),
        .lbist_status1_o (  ),
        .lbist_st_err_clr_o (  ),
        .sadc_clk_i ( clk ),
        .sadc_clkn_i ( clkn ),
        .sadc_rst_n_i ( rst_n ),
        .dadc_clk_i ( clk ),
        .dadc_clkn_i ( clkn ),
        .dadc_rst_n_i ( rst_n ),
        .i_clk28m ( clk ),
        .i_rst_n ( rst_n ),
        .i_mosi ( mosi ),
        .i_sck ( sck ),
        .spi_csn_clk_i ( csn ),
        .spi_frame_rst_n_i ( rst_n && !csn ),
        .spi_csn_idle_i ( csn ),
        .i_csn ( csn ),
        .o_miso ( miso ),
        .i_ih1_n ( ih_n[0] ),
        .i_ih2_n ( ih_n[1] ),
        .i_ih3_n ( ih_n[2] ),
        .i_il1 ( il[0] ),
        .i_il2 ( il[1] ),
        .i_il3 ( il[2] ),
        .o_gh1 ( gh[0] ),
        .o_gh2 ( gh[1] ),
        .o_gh3 ( gh[2] ),
        .o_gl1 ( gl[0] ),
        .o_gl2 ( gl[1] ),
        .o_gl3 ( gl[2] ),
        .i_dadc_init_done ( 3'b111 ),
        .i_dadc_conv_end ( 3'b111 ),
        .i_dadc_data_out1 ( 8'h11 ),
        .i_dadc_data_out2 ( 8'h22 ),
        .i_dadc_data_out3 ( 8'h33 ),
        .o_dadc_en ( adc_en ),
        .o_dadc_clk ( adc_clk ),
        .o_dadc_en_conv ( adc_conv ),
        .o_dadc_reset_n ( adc_reset_n ),
        .o_dadc_sar_steps (  ),
        .o_dadc_hsvds (  ),
        .o_dadc_sense_en (  ),
        .o_dadc_sel_vdhx (  ),
        .o_dadc_comp_mode (  ),
        .o_dadc_comp_vth1 (  ),
        .o_dadc_comp_vth2 (  ),
        .o_dadc_comp_vth3 (  ),
        .o_bypass_adc_ana (  ),
        .o_reg (  ),
        .i_reg ( '0 ),
        .i_scan_mode ( '0 ),
        .i_scan_clk ( '0 ),
        .i_scan_rst_n ( '0 ),
        .i_scan_en ( '0 ),
        .i_scan_fast ( '0 ),
        .i_scan_di0 ( '0 ),
        .o_scan_do0 (  ),
        .i_factory_test_mode ( factory_test_mode ),
        .o_scan_mode_out ( scan_mode_request ),
        .o_scan_fast_out ( scan_fast_request ),
        .o_en_iddq ( iddq_request ),
        .i_pll_bypass ( '0 ),
        .o_pll_bypass ( pll_bypass_request ),
        .i_pll_reset_n ( '0 ),
        .i_ate_clk ( '0 ),
        .otp_bus ( otp_bus )
    );
    assign otp_bus.reg_ready = otp_bus.reg_req && otp_bus.reg_sel;
    assign otp_bus.reg_error = 1'b0;
    assign otp_bus.reg_rdata = otp_read_q;
    always @(posedge clk) begin
        if (otp_bus.reg_req && otp_bus.reg_sel) begin
            if (otp_bus.reg_write) $fatal(1, "OTP guard allowed write");
            otp_read_q <= 8'ha6;
        end
    end
    function automatic [2:0] crc3(input logic [20:0] bits);
        logic [2:0] state;
        logic fb;
        state = 3'b100;
        for (int i = 20; i >= 0; i--) begin
            fb = bits[i] ^ state[2];
            state = {state[1:0],1'b0};
            if (fb) state = state ^ 3'b011;
        end
        return state;
    endfunction
    function automatic [23:0] frame(input logic wr, input logic [6:0] addr, input logic [7:0] data);
        logic [23:0] f;
        f = {wr,addr,data,8'h00};
        f[2:0] = crc3(f[23:3]);
        return f;
    endfunction
    task automatic transfer(input logic [23:0] tx, output logic [23:0] rx);
        csn = 0; #40;
        for (int i=23; i>=0; i--) begin
            mosi = tx[i]; #50; sck = 1; #1; rx[i] = miso; #49; sck = 0;
        end
        csn = 1; #500;
    endtask
    logic [23:0] reply;
    string mode_case;
    logic [6:0] mode_addr;
    logic [7:0] mode_password;
    logic [3:0] expected_request;
    logic protected_mode;
    initial begin
        #32; rst_n = 1; #300;
        // Invalid page entry must not switch the address high bit.
        transfer(frame(1,7'h69,8'h20),reply);
        if (dut.spi_page_sel !== 0) $fatal(1,"unlocked page entry accepted");
        transfer(frame(1,7'h69,8'h01),reply);
        transfer(frame(1,7'h69,8'h02) ^ 24'h1,reply);
        transfer(frame(1,7'h69,8'h03),reply);
        transfer(frame(1,7'h69,8'h20),reply);
        if (dut.spi_page_sel !== 0) $fatal(1,"bad CRC advanced unlock");
        // Actual spec bank write/read through serial pins and ILB.
        transfer(frame(1,7'h2d,8'h3c),reply);
        transfer(frame(0,7'h2d,8'h00),reply);
        transfer(frame(0,7'h01,8'h00),reply);
        if (reply[11:4] !== 8'h3c) $fatal(1,"spec bank read got %h",reply[11:4]);
        // Temporarily drive the unimplemented mode/config integration to
        // verify WWD service connection without enabling the physical gate.
        force dut.cfg_spi_wwd_act = 1'b1;
        force dut.cfg_wwd_always_open = 1'b0;
        #100;
        transfer(frame(0,7'h00,8'h00),reply);
        if (dut.wwd_service_error !== 1'b1 || dut.wwd_loop_count !== 5'd2)
            $fatal(1,"locked-window SPI service was not reported");
        force dut.cfg_wwd_always_open = 1'b1;
        transfer(frame(0,7'h00,8'h00),reply);
        #300;
        if (dut.wwd_service_error !== 1'b0 || dut.wwd_loop_count !== 5'd1)
            $fatal(1,"successful SPI service failed to recover WWD");
        if ({dut.wwd_count_high,dut.wwd_count_mid,dut.wwd_count_low} == 0)
            $fatal(1,"SPI read 0x00 failed to service WWD");
        // The read-clear diagnostic retains the earlier event independently of
        // the live WWD error. Responses are returned by the following frame.
        transfer(frame(0,7'h4a,8'h00),reply);
        transfer(frame(0,7'h01,8'h00),reply);
        if (reply[6] !== 1'b1) $fatal(1,"WWD diagnostic event not latched");
        transfer(frame(0,7'h4a,8'h00),reply);
        transfer(frame(0,7'h01,8'h00),reply);
        if (reply[6] !== 1'b0) $fatal(1,"WWD diagnostic did not clear on read");
        release dut.cfg_spi_wwd_act;
        release dut.cfg_wwd_always_open;
        // OTP reads are allowed; OTP writes are rejected without hitting slave.
        transfer(frame(0,7'h6a,8'h00),reply);
        transfer(frame(0,7'h01,8'h00),reply);
        if (reply[11:4] !== 8'ha6) $fatal(1,"OTP read got %h",reply[11:4]);
        transfer(frame(1,7'h71,8'h10),reply);
        transfer(frame(0,7'h01,8'h00),reply);
        if (!reply[22]) $fatal(1,"OTP write did not report bus error, reply=%h",reply);
        // Enter page 1 via 1,2,3 then enable bit field = 01.
        transfer(frame(1,7'h69,8'h01),reply);
        transfer(frame(1,7'h69,8'h02),reply);
        transfer(frame(1,7'h69,8'h03),reply);
        transfer(frame(1,7'h69,8'h20),reply);
        if (dut.spi_page_sel !== 1) $fatal(1,"page entry failed");
        // Optional independent DFT entry case: real SPI and user bank, with
        // the analog feedback inputs held inactive. No mode signal is forced.
        if ($value$plusargs("DFT_MODE=%s", mode_case)) begin
            case (mode_case)
                "scan_mode":  begin mode_addr=7'h22; mode_password=8'h33; expected_request=4'b1000; protected_mode=1; end
                "scan_fast":  begin mode_addr=7'h20; mode_password=8'h11; expected_request=4'b0100; protected_mode=0; end
                "iddq_en":    begin mode_addr=7'h23; mode_password=8'h44; expected_request=4'b0010; protected_mode=1; end
                "pll_bypass": begin mode_addr=7'h21; mode_password=8'h22; expected_request=4'b0001; protected_mode=0; end
                default: $fatal(1, "unknown DFT_MODE=%s", mode_case);
            endcase
            if (protected_mode) begin
                $display("STEP %s: factory low blocks correct password", mode_case);
                transfer(frame(1,mode_addr,mode_password),reply);
                transfer(frame(0,mode_addr,8'h00),reply);
                transfer(frame(0,7'h15,8'h00),reply);
                if (reply[11:4] !== 8'h00)
                    $fatal(1,"%s: unauthorized write changed register to %02h", mode_case, reply[11:4]);
                if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== 4'b0000)
                    $fatal(1,"%s: unauthorized write asserted a request", mode_case);
                factory_test_mode = 1;
                #200;
            end
            $display("STEP %s: user local 0x%02h invalid password 0x%02h", mode_case, mode_addr, mode_password ^ 8'h01);
            transfer(frame(1,mode_addr,mode_password ^ 8'h01),reply);
            if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== 4'b0000)
                $fatal(1,"%s: invalid password asserted a DFT request", mode_case);
            $display("STEP %s: write password 0x%02h and read back", mode_case, mode_password);
            transfer(frame(1,mode_addr,mode_password),reply);
            transfer(frame(0,mode_addr,8'h00),reply);
            transfer(frame(0,7'h15,8'h00),reply);
            if (reply[11:4] !== mode_password)
                $fatal(1,"%s: password readback expected %02h got %02h", mode_case, mode_password, reply[11:4]);
            $display("STEP %s: request expected %b actual %b", mode_case, expected_request,
                     {scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request});
            if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== expected_request)
                $fatal(1,"%s: mode request did not match", mode_case);
            if (protected_mode) begin
                factory_test_mode = 0;
                #1;
                if (dut.factory_write_en !== 1'b0)
                    $fatal(1,"%s: factory low did not immediately revoke write permission", mode_case);
                #199;
                if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== expected_request)
                    $fatal(1,"%s: factory falling cleared request", mode_case);
                $display("STEP %s: factory low preserves request and rejects clear", mode_case);
                transfer(frame(1,mode_addr,8'h00),reply);
                transfer(frame(0,mode_addr,8'h00),reply);
                transfer(frame(0,7'h15,8'h00),reply);
                if (reply[11:4] !== mode_password ||
                    {scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== expected_request)
                    $fatal(1,"%s: unauthorized clear changed mode", mode_case);
                factory_test_mode = 1;
                #200;
            end
            $display("STEP %s: permitted non-password write clears request", mode_case);
            transfer(frame(1,mode_addr,8'h00),reply);
            if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== 4'b0000)
                $fatal(1,"%s: permitted clear failed", mode_case);
            transfer(frame(1,mode_addr,mode_password),reply);
            if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== expected_request)
                $fatal(1,"%s: re-entry failed", mode_case);
            rst_n = 0; #100;
            if ({scan_mode_request,scan_fast_request,iddq_request,pll_bypass_request} !== 4'b0000)
                $fatal(1,"%s: reset did not clear request", mode_case);
            $display("PASS: %s request asserted after SPI password", mode_case);
            $finish;
        end
        transfer(frame(1,7'h12,8'ha6),reply);
        transfer(frame(0,7'h12,8'h00),reply);
        transfer(frame(0,7'h15,8'h00),reply);
        if (reply[11:4] !== 8'ha6) $fatal(1,"user 0x92 read got %h",reply[11:4]);
        transfer(frame(0,7'h50,8'h00),reply);
        if (dut.user_bus.reg_addr !== 8'h50) $fatal(1,"0xd0 translated to %h",dut.user_bus.reg_addr);
        // Exit page 1 using offset 0x7f = system address 0xff.
        transfer(frame(1,7'h7f,8'h01),reply);
        transfer(frame(1,7'h7f,8'h02),reply);
        transfer(frame(1,7'h7f,8'h03),reply);
        if (dut.spi_page_sel !== 0) $fatal(1,"page exit failed");
        ih_n=0; il=7; #100;
        if ((gh !== 0) || (gl !== 0)) $fatal(1,"gate enabled before mode integration");
        $display("PASS: actual SPI/spec/user banks, page unlock, WWD service, OTP guard and safe gate");
        $finish;
    end
endmodule
