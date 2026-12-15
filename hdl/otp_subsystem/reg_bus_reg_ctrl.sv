/*=====================================================================
Project    : ILB_OTP
File       : reg_bus_reg_ctrl.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : OTP control registers and buffer bus proxy
Description: Owns the external ILB slave and translates indexed buffer
             transactions to the independent internal ILB master.
=======================================================================*/
`timescale 1ns/10ps

module reg_bus_reg_ctrl #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic                                 busy_i                ,// from otp_top operation inputs: macro operation busy
    input  logic                                 load_ready_i          ,// from otp_top operation inputs: LOAD qualification
    input  logic                                 por_done_i            ,// from otp_top operation inputs: POR LOAD complete
    input  logic                                 image_valid_i         ,// from otp_top operation inputs: checked image valid
    input  logic                                 crc_error_i           ,// from otp_top operation inputs: CRC result
    input  logic                                 active_page_i         ,// from otp_top operation inputs: selected physical page
    input  logic                                 load_done_event_i     ,// from otp_top operation inputs: LOAD completion event
    input  logic                                 fire_done_event_i     ,// from otp_top operation inputs: FIRE completion event
    input  logic                                 op_error_event_i      ,// from otp_top operation inputs: operation error event
    input  logic                                 crc_error_event_i     ,// from otp_top operation inputs: CRC error event
    input  logic                                 fire_pass_i           ,// from otp_top operation inputs: FIRE result
    input  logic                                 fire_busy_i           ,// from otp_top operation inputs: FIRE busy
    input  logic [7:0]                           result_data_i         ,// from otp_top operation inputs: raw read result
    input  logic                                 result_data_we_i      ,// from otp_top operation inputs: capture raw result
    input  logic [7:0]                           error_code_i          ,// from otp_top operation inputs: operation error code
    input  logic [7:0]                           fail_addr_i           ,// from otp_top operation inputs: operation error address
    input  logic [7:0]                           fail_detail_i         ,// from otp_top operation inputs: failure details
    input  logic [7:0]                           image_status_i        ,// from otp_top operation inputs: image status
    input  logic [7:0]                           ecc_status_i          ,// from otp_top operation inputs: last-page ECC status
    input  logic [7:0]                           page_status_i         ,// from otp_top operation inputs: page completion status
    input  logic [7:0]                           page_ecc_i            ,// from otp_top operation inputs: page correction status
    output logic                                 buffer_busy_o         ,// to otp_top operation controls: proxy transaction outstanding
    output logic                                 manual_mode_o         ,// to otp_top operation controls: manual control mode
    output logic                                 deepsleep_o           ,// to otp_top operation controls: sleep request
    output logic [1:0]                           reg_vrr_o             ,// to otp_top operation controls: manual VRR setting
    output logic                                 reg_ehv_o             ,// to otp_top operation controls: manual EHV setting
    output logic                                 reg_vpp_o             ,// to otp_top operation controls: manual VPP setting
    output logic [7:0]                           reg_mr_o              ,// to otp_top operation controls: manual test mode
    output logic [7:0]                           reg_addr_o            ,// to otp_top operation controls: physical address
    output logic [7:0]                           reg_wdata_o           ,// to otp_top operation controls: byte write target
    output logic [2:0]                           reg_bit_o             ,// to otp_top operation controls: bit selection
    output logic [5:0]                           command_o             ,// to otp_top operation controls: W1P command events
    reg_bus_if.slave                             otp_bus               ,// external register bus
    reg_bus_if.master                            buf_bus                // internal buffer bus
);
    // Local register offsets; the integration base is supplied externally.
    localparam logic [7:0] ADDR_OTP_MODE           = 8'h00 ;
    localparam logic [7:0] ADDR_OTP_CTRL           = 8'h01 ;
    localparam logic [7:0] ADDR_OTP_MR             = 8'h02 ;
    localparam logic [7:0] ADDR_OTP_TIMING         = 8'h03 ;
    localparam logic [7:0] ADDR_OTP_ADDR           = 8'h04 ;
    localparam logic [7:0] ADDR_OTP_WDATA          = 8'h05 ;
    localparam logic [7:0] ADDR_OTP_RDATA          = 8'h06 ;
    localparam logic [7:0] ADDR_OTP_COMMAND        = 8'h07 ;
    localparam logic [7:0] ADDR_OTP_STATE          = 8'h08 ;
    localparam logic [7:0] ADDR_OTP_BIT_SEL        = 8'h09 ;
    localparam logic [7:0] ADDR_OTP_BUF_IDX        = 8'h0a ;
    localparam logic [7:0] ADDR_OTP_BUF_DATA       = 8'h0b ;
    localparam logic [7:0] ADDR_OTP_EVENT          = 8'h0c ;
    localparam logic [7:0] ADDR_OTP_ERR_CODE       = 8'h0d ;
    localparam logic [7:0] ADDR_OTP_FAIL_ADDR      = 8'h0e ;
    localparam logic [7:0] ADDR_OTP_FAIL_DETAIL    = 8'h0f ;
    localparam logic [7:0] ADDR_OTP_IMAGE_STATUS   = 8'h10 ;
    localparam logic [7:0] ADDR_OTP_ECC_STATUS     = 8'h11 ;
    localparam logic [7:0] ADDR_OTP_PAGE_STATUS    = 8'h12 ;
    localparam logic [7:0] ADDR_OTP_PAGE_ECC       = 8'h13 ;

    //------------------------------------------------------
    // REGBUS transport and buffer proxy
    //------------------------------------------------------
    logic       bus_active_q   ;
    logic [7:0] mode_q         ;
    logic [7:0] ctrl_q         ;
    logic [7:0] mr_q           ;
    logic [7:0] timing_q       ;
    logic [7:0] addr_q         ;
    logic [7:0] wdata_q        ;
    logic [7:0] bit_q          ;
    logic [7:0] index_q        ;
    logic [7:0] rdata_q        ;
    logic [7:0] bus_rdata_q    ;
    logic [3:0] events_q       ;
    logic       load_done_q    ;
    logic       fire_done_q    ;
    logic       fire_pass_q    ;
    logic [5:0] command_q      ;
    logic       proxy_issued_q ;
    wire        proxy_ready    ;
    wire        proxy_done     ;
    wire        proxy_error    ;
    wire  [7:0] proxy_rdata    ;
    wire        request        ;
    wire        is_buffer      ;
    wire        direct_hit     ;
    wire        write_ok       ;
    wire        command_ok     ;
    wire        direct_error   ;
    wire        ready_int      ;
    wire        error_int      ;
    wire        write_commit   ;
    wire        read_commit    ;
    wire        proxy_request  ;
    wire        proxy_ack      ;
    logic [7:0] read_data      ;

    // One write strobe per software-visible register.
    wire otp_mode_wr_en        ;
    wire otp_ctrl_wr_en        ;
    wire otp_mr_wr_en          ;
    wire otp_timing_wr_en      ;
    wire otp_addr_wr_en        ;
    wire otp_wdata_wr_en       ;
    wire otp_bit_sel_wr_en     ;
    wire otp_buf_idx_wr_en     ;
    wire otp_command_wr_en     ;
    wire otp_event_wr_en       ;

    reg_bus_buffer_master #(
        .UDLY ( UDLY )
    ) u_reg_bus_buffer_master (
        .clk_i       ( clk_i             ),
        .por_ni      ( por_ni            ),
        .req_i       ( proxy_request     ),
        .req_ready_o ( proxy_ready       ),
        .write_i     ( otp_bus.reg_write ),
        .addr_i      ( index_q           ),
        .wdata_i     ( otp_bus.reg_wdata ),
        .done_o      ( proxy_done        ),
        .rsp_ready_i ( proxy_ack         ),
        .error_o     ( proxy_error       ),
        .rdata_o     ( proxy_rdata       ),
        .buf_bus     ( buf_bus           )
    );

    assign request    =  otp_bus.reg_req && otp_bus.reg_sel && bus_active_q ;
    assign is_buffer  = (otp_bus.reg_addr == ADDR_OTP_BUF_DATA)                                          ;
    assign direct_hit = (otp_bus.reg_addr <= ADDR_OTP_PAGE_ECC) && (!is_buffer)                          ;
    assign write_ok   = (otp_bus.reg_addr <= ADDR_OTP_WDATA) || (otp_bus.reg_addr == ADDR_OTP_COMMAND) ||
                        (otp_bus.reg_addr == ADDR_OTP_BIT_SEL) || (otp_bus.reg_addr == ADDR_OTP_BUF_IDX) ||
                        (otp_bus.reg_addr == ADDR_OTP_EVENT);
    // Accept no command or exactly one supported command bit.
    assign command_ok =  (otp_bus.reg_wdata[7:6] == 2'b00) && (!otp_bus.reg_wdata[3]) &&
                        ((otp_bus.reg_wdata[5:0] == 6'h00) ||
                         (otp_bus.reg_wdata[5:0] == 6'h01) ||
                         (otp_bus.reg_wdata[5:0] == 6'h02) ||
                         (otp_bus.reg_wdata[5:0] == 6'h04) ||
                         (otp_bus.reg_wdata[5:0] == 6'h10) ||
                         (otp_bus.reg_wdata[5:0] == 6'h20));
    assign direct_error = (!direct_hit) || (otp_bus.reg_write && (!write_ok)) ||
                          (otp_bus.reg_write && (otp_bus.reg_addr == ADDR_OTP_COMMAND) &&
                           ((!command_ok) || busy_i ||
                           ((otp_bus.reg_wdata[1:0] != 0) && (!load_ready_i)) ||
                           ((addr_q == 8'hff) && (|(otp_bus.reg_wdata & 8'h16))) ||
                           (mode_q[0] && (|(otp_bus.reg_wdata & 8'h17))) ||
                           ((!mode_q[0]) && otp_bus.reg_wdata[5]) ||
                           (mode_q[1] && (|(otp_bus.reg_wdata & 8'h17))))) ||
                          (otp_bus.reg_write && (otp_bus.reg_addr == ADDR_OTP_MODE) &&
                           (busy_i || (otp_bus.reg_wdata[1:0] == 2'b11))) ||
                          (otp_bus.reg_write && (otp_bus.reg_addr == ADDR_OTP_CTRL) && (otp_bus.reg_wdata[7:6] == 2'b11)) ||
                          (otp_bus.reg_write && (otp_bus.reg_addr == ADDR_OTP_TIMING) && (otp_bus.reg_wdata[3:0] != 0));
    assign proxy_request     = request && is_buffer && (!proxy_issued_q) && proxy_ready     ;
    assign ready_int         = is_buffer ? (proxy_issued_q && proxy_done) : 1'b1            ;
    assign error_int         = is_buffer ? proxy_error : direct_error                       ;
    assign otp_bus.reg_ready = request && ready_int                                         ;
    assign otp_bus.reg_error = request && ready_int && error_int                            ;
    assign otp_bus.reg_rdata = bus_rdata_q                            ;
    assign write_commit      = request && ready_int && (!error_int) && otp_bus.reg_write    ;
    assign read_commit       = request && ready_int && (!error_int) && (!otp_bus.reg_write) ;
    assign proxy_ack         = request && is_buffer && proxy_issued_q && proxy_done         ;

    // Register writes commit only after a successful REGBUS response.
    assign otp_mode_wr_en        = write_commit && (otp_bus.reg_addr == ADDR_OTP_MODE);
    assign otp_ctrl_wr_en        = write_commit && (otp_bus.reg_addr == ADDR_OTP_CTRL);
    assign otp_mr_wr_en          = write_commit && (otp_bus.reg_addr == ADDR_OTP_MR);
    assign otp_timing_wr_en      = write_commit && (otp_bus.reg_addr == ADDR_OTP_TIMING);
    assign otp_addr_wr_en        = write_commit && (otp_bus.reg_addr == ADDR_OTP_ADDR);
    assign otp_wdata_wr_en       = write_commit && (otp_bus.reg_addr == ADDR_OTP_WDATA);
    assign otp_bit_sel_wr_en     = write_commit && (otp_bus.reg_addr == ADDR_OTP_BIT_SEL);
    assign otp_buf_idx_wr_en     = write_commit && (otp_bus.reg_addr == ADDR_OTP_BUF_IDX);
    assign otp_command_wr_en     = write_commit && (otp_bus.reg_addr == ADDR_OTP_COMMAND);
    assign otp_event_wr_en       = write_commit && (otp_bus.reg_addr == ADDR_OTP_EVENT);

    assign buffer_busy_o = proxy_issued_q || proxy_request ;
    assign manual_mode_o = mode_q[0]                       ;
    assign deepsleep_o   = mode_q[1]                       ;
    assign reg_vrr_o     = ctrl_q[7:6]                     ;
    assign reg_ehv_o     = ctrl_q[1]                       ;
    assign reg_vpp_o     = ctrl_q[0]                       ;
    assign reg_mr_o      = mr_q                            ;
    assign reg_addr_o    = addr_q                          ;
    assign reg_wdata_o   = wdata_q                         ;
    assign reg_bit_o     = bit_q[2:0]                      ;
    assign command_o     = command_q                       ;

    // Qualify bus acceptance after reset release.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            bus_active_q <= #UDLY 1'b0;
        end else begin
            bus_active_q <= #UDLY 1'b1;
        end
    end
    // Keep the proxy transaction in flight until its response commits upstream.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            proxy_issued_q <= #UDLY 1'b0;
        end else if (proxy_ack) begin
            proxy_issued_q <= #UDLY 1'b0;
        end else if (proxy_request) begin
            proxy_issued_q <= #UDLY 1'b1;
        end
    end
    // Configuration registers retain their value until a successful bus write.
    //------------------------------------------------------
    // otp_mode: offset 0x00, reset 0x00, RW
    // [1] deep sleep, [0] manual mode
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            mode_q <= #UDLY '0;
        end else if (otp_mode_wr_en) begin
            mode_q <= #UDLY (otp_bus.reg_wdata & 8'h03);
        end
    end
    // Retain software-configured macro voltage and EHV control.
    //------------------------------------------------------
    // otp_ctrl: offset 0x01, reset 0x00, RW
    // [7:6] VRR selection, [1] EHV, [0] VPP
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            ctrl_q <= #UDLY '0;
        end else if (otp_ctrl_wr_en) begin
            ctrl_q <= #UDLY (otp_bus.reg_wdata & 8'hc3);
        end
    end
    // Retain macro read/test mode until it is updated.
    //------------------------------------------------------
    // otp_mr: offset 0x02, reset 0x00, RW
    // macro read and test mode
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            mr_q <= #UDLY '0;
        end else if (otp_mr_wr_en) begin
            mr_q <= #UDLY otp_bus.reg_wdata;
        end
    end
    // Retain the software timing configuration.
    //------------------------------------------------------
    // otp_timing: offset 0x03, reset 0x00, RW
    // timing selection
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            timing_q <= #UDLY '0;
        end else if (otp_timing_wr_en) begin
            timing_q <= #UDLY (otp_bus.reg_wdata & 8'h0f);
        end
    end
    // Retain the address associated with the current access.
    //------------------------------------------------------
    // otp_addr: offset 0x04, reset 0x00, RW
    // physical macro address
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            addr_q <= #UDLY '0;
        end else if (otp_addr_wr_en) begin
            addr_q <= #UDLY otp_bus.reg_wdata;
        end
    end
    // Retain the requested data for the current access.
    //------------------------------------------------------
    // otp_wdata: offset 0x05, reset 0x00, RW
    // program target data
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            wdata_q <= #UDLY '0;
        end else if (otp_wdata_wr_en) begin
            wdata_q <= #UDLY otp_bus.reg_wdata;
        end
    end
    // Retain the target bit until the next update.
    //------------------------------------------------------
    // otp_bit_sel: offset 0x09, reset 0x00, RW
    // program bit selection
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            bit_q <= #UDLY '0;
        end else if (otp_bit_sel_wr_en) begin
            bit_q <= #UDLY (otp_bus.reg_wdata & 8'h07);
        end
    end
    // Retain the buffer index selected by software.
    //------------------------------------------------------
    // otp_buf_idx: offset 0x0A, reset 0x00, RW
    // indirect buffer index
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            index_q <= #UDLY '0;
        end else if (otp_buf_idx_wr_en) begin
            index_q <= #UDLY otp_bus.reg_wdata;
        end
    end
    // Retain sampled Q until the next successful sample.
    //------------------------------------------------------
    // otp_rdata: offset 0x06, reset 0x00, RO
    // sampled macro read data
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            rdata_q <= #UDLY '0;
        end else if (result_data_we_i) begin
            rdata_q <= #UDLY result_data_i;
        end
    end
    // W1P commands last exactly one clock.
    //------------------------------------------------------
    // otp_command: offset 0x07, reset 0x00, W1P
    // [5] sample, [4] bit FIRE, [2] byte FIRE, [1:0] LOAD
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            command_q <= #UDLY '0;
        end else if (otp_command_wr_en) begin
            command_q <= #UDLY otp_bus.reg_wdata[5:0];
        end else begin
            command_q <= #UDLY '0;
        end
    end
    // Sticky events are set-dominant when a clear and hardware event coincide.
    //------------------------------------------------------
    // otp_event: offset 0x0C, reset 0x00, W1C
    // [3:0] CRC error, operation error, FIRE done, LOAD done
    //------------------------------------------------------
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            events_q <= #UDLY '0;
        end else begin
            events_q <= #UDLY ((events_q & ~((otp_event_wr_en) ? otp_bus.reg_wdata[3:0] : 4'b0)) |
                                {crc_error_event_i,op_error_event_i,fire_done_event_i,load_done_event_i});
        end
    end
    // Retain LOAD completion for software until the next LOAD.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            load_done_q <= #UDLY 1'b0;
        end else if (load_done_event_i) begin
            load_done_q <= #UDLY 1'b1;
        end else if (command_q[0] || command_q[1]) begin
            load_done_q <= #UDLY 1'b0;
        end
    end
    // Retain FIRE completion for software until the next FIRE.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fire_done_q <= #UDLY 1'b0;
        end else if (fire_done_event_i) begin
            fire_done_q <= #UDLY 1'b1;
        end else if (command_q[4] || command_q[2]) begin
            fire_done_q <= #UDLY 1'b0;
        end
    end
    // Retain the FIRE outcome until a new operation.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fire_pass_q <= #UDLY 1'b0;
        end else if (fire_done_event_i) begin
            fire_pass_q <= #UDLY fire_pass_i;
        end else if (command_q[4] || command_q[2]) begin
            fire_pass_q <= #UDLY 1'b0;
        end
    end
    //------------------------------------------------------
    // Register readback fields
    //------------------------------------------------------
    wire [7:0] otp_state_read;
    wire [7:0] otp_event_read;
    wire [7:0] otp_image_status_read;

    // otp_state, offset 0x08: current operation and retained results.
    assign otp_state_read[0] = load_done_q  ;
    assign otp_state_read[1] = busy_i       ;
    assign otp_state_read[2] = fire_busy_i  ;
    assign otp_state_read[3] = fire_done_q  ;
    assign otp_state_read[4] = fire_pass_q  ;
    assign otp_state_read[5] = por_done_i   ;
    assign otp_state_read[6] = load_ready_i ;
    assign otp_state_read[7] = 1'b0         ;

    // otp_event, offset 0x0c: sticky W1C hardware events.
    assign otp_event_read[0] = events_q[0] ; // LOAD done
    assign otp_event_read[1] = events_q[1] ; // FIRE done
    assign otp_event_read[2] = events_q[2] ; // operation error
    assign otp_event_read[3] = events_q[3] ; // CRC error
    assign otp_event_read[4] = 1'b0        ;
    assign otp_event_read[5] = 1'b0        ;
    assign otp_event_read[6] = 1'b0        ;
    assign otp_event_read[7] = 1'b0        ;

    // otp_image_status, offset 0x10: retain the existing OR-combined status.
    assign otp_image_status_read[0] = image_status_i[0] | active_page_i ;
    assign otp_image_status_read[1] = image_status_i[1] | image_valid_i ;
    assign otp_image_status_read[2] = image_status_i[2]                 ;
    assign otp_image_status_read[3] = image_status_i[3] | crc_error_i   ;
    assign otp_image_status_read[4] = image_status_i[4]                 ;
    assign otp_image_status_read[5] = image_status_i[5]                 ;
    assign otp_image_status_read[6] = image_status_i[6]                 ;
    assign otp_image_status_read[7] = image_status_i[7]                 ;

    //------------------------------------------------------
    // Register readback mux
    //------------------------------------------------------
    always_comb begin
        case (otp_bus.reg_addr)
            ADDR_OTP_MODE         : read_data = mode_q;
            ADDR_OTP_CTRL         : read_data = ctrl_q;
            ADDR_OTP_MR           : read_data = mr_q;
            ADDR_OTP_TIMING       : read_data = timing_q;
            ADDR_OTP_ADDR         : read_data = addr_q;
            ADDR_OTP_WDATA        : read_data = wdata_q;
            ADDR_OTP_RDATA        : read_data = rdata_q;
            ADDR_OTP_COMMAND      : read_data = 8'h00;
            ADDR_OTP_STATE        : read_data = otp_state_read;
            ADDR_OTP_BIT_SEL      : read_data = bit_q;
            ADDR_OTP_BUF_IDX      : read_data = index_q;
            ADDR_OTP_BUF_DATA     : read_data = proxy_rdata;
            ADDR_OTP_EVENT        : read_data = otp_event_read;
            ADDR_OTP_ERR_CODE     : read_data = error_code_i;
            ADDR_OTP_FAIL_ADDR    : read_data = fail_addr_i;
            ADDR_OTP_FAIL_DETAIL  : read_data = fail_detail_i;
            ADDR_OTP_IMAGE_STATUS : read_data = otp_image_status_read;
            ADDR_OTP_ECC_STATUS   : read_data = ecc_status_i;
            ADDR_OTP_PAGE_STATUS  : read_data = page_status_i;
            ADDR_OTP_PAGE_ECC     : read_data = page_ecc_i;
            default               : read_data = 8'h00;
        endcase
    end
    // ILB read data changes only on a successful read completion edge.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            bus_rdata_q <= #UDLY 8'h00;
        end else if (read_commit) begin
            bus_rdata_q <= #UDLY read_data;
        end
    end
endmodule
