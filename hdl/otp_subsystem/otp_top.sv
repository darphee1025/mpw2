/*=====================================================================
Project    : ILB_OTP
File       : otp_top.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : OTP controller, shadow buffer and checked payload
Description: Integrates register access, macro sequencing, power qualification
             and ECC/CRC checked output without generating clock or reset.
=======================================================================*/
`timescale 1ns/10ps
module otp_top #(
    parameter integer UDLY               = 1                               ,
    parameter integer CLK_FREQ_HZ        = 28000000                        ,//28MHz
    parameter logic   PAGE_ALL           = 1'b0                            ,//default load page1,not page2
    parameter integer DATA_WIDTH         = PAGE_ALL ? 2000 : 1000
)(
    input  logic                                 clk_i                   ,// from system: OTP working clock
    input  logic                                 por_ni                  ,// from system: asynchronous active-low POR
    input  logic                                 scan_mode_i             ,// from DFT: scan clamp mode
    input  logic                                 otp_ehv_i               ,// from analog: automatic macro EHV
    input  logic                                 otp_vrruv_i             ,// from analog: active-high VRR undervoltage
    input  logic                                 otp_vrruv_wait_en_i     ,// from system: enable VRRUV qualification
    input  logic                                 man_ck_i                ,// from ATE: manual macro clock
    input  logic                                 man_sel_i               ,// from ATE: manual macro select
    input  logic                                 man_we_i                ,// from ATE: manual macro write enable
    output logic                                 otp_auto_ck_o           ,// to debug: automatic macro CK before wrapper selection
    output logic                                 otp_auto_sel_o          ,// to debug: automatic macro SEL before wrapper selection
    output logic                                 otp_auto_we_o           ,// to debug: automatic macro WE before wrapper selection
    output logic                                 otp_vpp_en_o            ,// to analog: program voltage request
    output logic [1:0]                           otp_vrr_ctrl_o          ,// to analog: read voltage selection
    output logic                                 otp_busy_o              ,// to system: automatic operation active
    output logic                                 por_load_done_o         ,// to system: POR load attempt complete
    output logic                                 otp_image_valid_o       ,// to system: checked payload is valid
    output logic                                 otp_crc_err_o           ,// to system: checked page CRC failure
    output logic                                 active_page_o           ,// to system: physical page in base buffer
    output logic [7:0]                           otp_data_out [0:(DATA_WIDTH+7)/8-1],// to system: checked payload, byte 0 is lowest
    input  logic                                 otp_buf_req_start_i     ,// from system: one-clock stream request
    output logic [7:0]                           otp_buf_data_o          ,// to system: checked payload byte
    output logic                                 otp_buf_data_vld_o      ,// to system: byte available for sampling
    output logic                                 otp_buf_data_done_o     ,// to system: last valid byte
    inout  wire                                  OTP_VREF                ,// to macro: reference supply
    inout  wire                                  OTP_VDD                 ,// to macro: digital supply
    inout  wire                                  OTP_VSS                 ,// to macro: ground
    inout  wire                                  OTP_VPP                 ,// to macro: program supply
    inout  wire                                  OTP_VRR                 ,// to macro: read supply
    reg_bus_if.slave                             otp_bus                  // from system: CSR and indexed buffer access
);
    reg_bus_if u_reg_bus_if();
    logic                      por_pending_q   ;
    wire                       load_ready      ;
    wire                       por_accept      ;
    wire                       load_uv         ;
    wire                       load_restart    ;
    wire                       buffer_busy     ;
    wire                       manual_mode     ;
    wire                       deepsleep       ;
    wire                       reg_ehv         ;
    wire                       reg_vpp         ;
    wire  [1:0]                reg_vrr         ;
    wire  [7:0]                reg_mr          ;
    wire  [7:0]                reg_addr        ;
    wire  [7:0]                reg_wdata       ;
    wire  [2:0]                reg_bit         ;
    wire  [5:0]                command         ;
    wire                       phase_start     ;
    wire                       phase_done      ;
    wire                       read_phase      ;
    wire                       write_phase     ;
    wire                       ck_high         ;
    wire                       sample_phase    ;
    wire  [31:0]               phase_cycles    ;
    wire  [7:0]                seq_addr        ;
    wire  [7:0]                seq_data        ;
    wire  [7:0]                seq_mr          ;
    wire  [7:0]                macro_q         ;
    wire  [7:0]                read_data       ;
    wire  [1:0]                seq_vrr         ;
    wire  [1:0]                auto_vrr        ;
    wire                       seq_vpp         ;
    wire                       auto_vpp        ;
    wire                       auto_ck         ;
    wire                       auto_sel        ;
    wire                       auto_we         ;
    wire  [7:0]                auto_addr       ;
    wire  [7:0]                auto_data       ;
    wire  [7:0]                auto_mr         ;
    wire                       load_we         ;
    wire                       sw_update       ;
    wire                       crc_start       ;
    wire                       crc_page        ;
    wire                       crc_busy        ;
    wire                       crc_done        ;
    wire                       crc_pass        ;
    wire  [7:0]                load_addr       ;
    wire  [7:0]                load_data       ;
    wire  [7:0]                raw [0:(PAGE_ALL ? 256 : 128)-1] ;
    wire  [2:0]                ecc_corrected   ;
    wire  [DATA_WIDTH-1:0]     checked_data    ;
    wire  [((DATA_WIDTH+7)/8)*8-1:0] checked_data_padded;
    wire                       busy            ;
    wire                       fire_busy       ;
    wire                       image_valid     ;
    wire                       por_done        ;
    wire                       active_page     ;
    wire                       page_all        ;
    wire                       load_done_event ;
    wire                       fire_done_event ;
    wire                       op_error_event  ;
    wire                       crc_error_event ;
    wire                       fire_pass       ;
    wire  [7:0]                error_code      ;
    wire  [7:0]                fail_addr       ;
    wire  [7:0]                fail_detail     ;
    wire  [7:0]                result_data     ;
    wire  [7:0]                page_status     ;
    wire  [7:0]                page_ecc        ;
    wire                       result_data_we  ;
    wire                       crc_error       ;
    wire  [7:0]                image_status    ;
    wire  [7:0]                ecc_status      ;

    // Observation outputs share the automatic sources connected to the wrapper.
    assign otp_auto_ck_o  = auto_ck  ;
    assign otp_auto_sel_o = auto_sel ;
    assign otp_auto_we_o  = auto_we  ;

    otp_vrruv_check #(
        .UDLY        ( UDLY        ),
        .CLK_FREQ_HZ ( CLK_FREQ_HZ )
    ) u_otp_vrruv_check (
        .clk_i        ( clk_i               ),
        .por_ni       ( por_ni              ),
        .vrruv_i      ( otp_vrruv_i         ),
        .wait_en_i    ( otp_vrruv_wait_en_i ),
        .load_ready_o ( load_ready          ),
        .load_uv_o    ( load_uv             )
    );

    // Compose operation control before connecting submodule ports.
    wire [7:0] result_data_mux;
    wire       result_data_capture;
    wire       raw_update;
    wire       fsm_load_ready;
    wire       fsm_manual_mode;
    wire       stream_invalidate;

    assign result_data_mux     = manual_mode ? macro_q : result_data;
    assign result_data_capture = result_data_we || (manual_mode && command[5]);
    assign raw_update          = load_we || sw_update || load_restart;
    assign fsm_load_ready      = load_ready && !buffer_busy;
    assign fsm_manual_mode     = manual_mode || deepsleep;
    assign stream_invalidate   = sw_update || load_restart || manual_mode || deepsleep || (|command);

    // Retain the initial LOAD request until the sequencer accepts it.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            por_pending_q <= #UDLY 1'b1;
        end else if (por_accept) begin
            por_pending_q <= #UDLY 1'b0;
        end
    end
    assign crc_error         = |(page_status[1:0] & ~page_status[3:2]);
    // Image status bit mapping supplied to the register readback.
    assign image_status[0] = active_page       ;
    assign image_status[1] = image_valid       ;
    assign image_status[2] = 1'b0              ;
    assign image_status[3] = crc_error         ;
    assign image_status[4] = |page_status[1:0] ;
    assign image_status[5] = !raw[0][2]        ;
    assign image_status[6] = |page_status[5:4] ;
    assign image_status[7] = 1'b0              ;
    assign ecc_status        = {5'b0,ecc_corrected};
    assign otp_busy_o        = busy;
    assign por_load_done_o   = por_done;
    assign otp_image_valid_o = image_valid;
    assign otp_crc_err_o     = crc_error;
    assign active_page_o     = active_page;

    // Preserve every configured payload bit, padding the final byte with zeros.
    assign checked_data_padded = {{((8-(DATA_WIDTH%8))%8){1'b0}}, checked_data};
    for (genvar byte_index = 0; byte_index < (DATA_WIDTH+7)/8; byte_index++) begin : gen_output_bytes
        assign otp_data_out[byte_index] = checked_data_padded[8*byte_index +: 8];
    end

    otp_buffer_stream #(
        .UDLY          ( UDLY                    ),
        .DATA_WIDTH    ( DATA_WIDTH              )
    ) u_otp_buffer_stream (
        .clk_i         ( clk_i                   ),
        .por_ni        ( por_ni                  ),
        .start_i       ( otp_buf_req_start_i     ),
        .image_valid_i ( image_valid             ),
        .otp_busy_i    ( busy                    ),
        .invalidate_i  ( stream_invalidate       ),
        .page_all_i    ( page_all                ),
        .payload_i     ( checked_data            ),
        .data_o        ( otp_buf_data_o          ),
        .data_vld_o    ( otp_buf_data_vld_o      ),
        .data_done_o   ( otp_buf_data_done_o     )
    );

    reg_bus_reg_ctrl #(
        .UDLY ( UDLY )
    ) u_reg_bus_reg_ctrl (
        .clk_i             ( clk_i                                         ),
        .por_ni            ( por_ni                                        ),
        .busy_i            ( busy                                          ),
        .load_ready_i      ( load_ready                                    ),
        .por_done_i        ( por_done                                      ),
        .image_valid_i     ( image_valid                                   ),
        .crc_error_i       ( crc_error                                     ),
        .active_page_i     ( active_page                                   ),
        .load_done_event_i ( load_done_event                               ),
        .fire_done_event_i ( fire_done_event                               ),
        .op_error_event_i  ( op_error_event                                ),
        .crc_error_event_i ( crc_error_event                               ),
        .fire_pass_i       ( fire_pass                                     ),
        .fire_busy_i       ( fire_busy                                     ),
        .result_data_i     ( result_data_mux                               ),
        .result_data_we_i  ( result_data_capture                           ),
        .error_code_i      ( error_code                                    ),
        .fail_addr_i       ( fail_addr                                     ),
        .fail_detail_i     ( fail_detail                                   ),
        .image_status_i    ( image_status                                  ),
        .ecc_status_i      ( ecc_status                                    ),
        .page_status_i     ( page_status                                   ),
        .page_ecc_i        ( page_ecc                                      ),
        .buffer_busy_o     ( buffer_busy                                   ),
        .manual_mode_o     ( manual_mode                                   ),
        .deepsleep_o       ( deepsleep                                     ),
        .reg_vrr_o         ( reg_vrr                                       ),
        .reg_ehv_o         ( reg_ehv                                       ),
        .reg_vpp_o         ( reg_vpp                                       ),
        .reg_mr_o          ( reg_mr                                        ),
        .reg_addr_o        ( reg_addr                                      ),
        .reg_wdata_o       ( reg_wdata                                     ),
        .reg_bit_o         ( reg_bit                                       ),
        .command_o         ( command                                       ),
        .otp_bus           ( otp_bus                                       ),
        .buf_bus           ( u_reg_bus_if                                  )
    );
    reg_bus_otp_buffer #(
        .UDLY               ( UDLY               ),
        .PAGE_ALL           ( PAGE_ALL           )
    ) u_reg_bus_otp_buffer (
        .clk_i       ( clk_i        ),
        .por_ni      ( por_ni       ),
        .load_busy_i ( busy         ),
        .load_we_i   ( load_we      ),
        .load_addr_i ( load_addr    ),
        .load_data_i ( load_data    ),
        .page_all_i  ( page_all     ),
        .sw_update_o ( sw_update    ),
        .raw_o       ( raw          ),
        .buf_bus     ( u_reg_bus_if )
    );
    otp_ecc_crc #(
        .UDLY               ( UDLY               ),
        .PAGE_ALL           ( PAGE_ALL           ),
        .OTP_DATA_WIDTH     ( DATA_WIDTH         )
    ) u_otp_ecc_crc (
        .clk_i           ( clk_i                ),
        .por_ni          ( por_ni               ),
        .raw_i           ( raw                  ),
        .raw_update_i    ( raw_update           ),
        .image_valid_i   ( image_valid          ),
        .page_all_i      ( page_all             ),
        .page_sel_i      ( crc_page             ),
        .crc_start_i     ( crc_start            ),
        .crc_busy_o      ( crc_busy             ),
        .crc_done_o      ( crc_done             ),
        .crc_pass_o      ( crc_pass             ),
        .ecc_corrected_o ( ecc_corrected        ),
        .otp_data_out    ( checked_data         )
    );
    otp_marco_fsm #(
        .UDLY               ( UDLY               ),
        .CLK_FREQ_HZ        ( CLK_FREQ_HZ        ),
        .PAGE_ALL           ( PAGE_ALL           )
    ) u_otp_marco_fsm (
        .clk_i             ( clk_i                                      ),
        .por_ni            ( por_ni                                     ),
        .por_pending_i     ( por_pending_q                              ),
        .por_accept_o      ( por_accept                                 ),
        .load_ready_i      ( fsm_load_ready                             ),
        .load_uv_i         ( load_uv                                    ),
        .load_restart_o    ( load_restart                               ),
        .manual_mode_i     ( fsm_manual_mode                            ),
        .command_i         ( command                                    ),
        .cmd_addr_i        ( reg_addr                                   ),
        .cmd_data_i        ( reg_wdata                                  ),
        .cmd_bit_i         ( reg_bit                                    ),
        .cmd_mr_i          ( reg_mr                                     ),
        .read_data_i       ( read_data                                  ),
        .phase_done_i      ( phase_done                                 ),
        .crc_done_i        ( crc_done                                   ),
        .crc_pass_i        ( crc_pass                                   ),
        .ecc_corrected_i   ( ecc_corrected                              ),
        .sw_update_i       ( sw_update                                  ),
        .phase_start_o     ( phase_start                                ),
        .phase_cycles_o    ( phase_cycles                               ),
        .read_phase_o      ( read_phase                                 ),
        .write_phase_o     ( write_phase                                ),
        .ck_high_o         ( ck_high                                    ),
        .sample_phase_o    ( sample_phase                               ),
        .macro_addr_o      ( seq_addr                                   ),
        .macro_data_o      ( seq_data                                   ),
        .macro_mr_o        ( seq_mr                                     ),
        .vrr_o             ( seq_vrr                                    ),
        .vpp_o             ( seq_vpp                                    ),
        .load_we_o         ( load_we                                    ),
        .load_addr_o       ( load_addr                                  ),
        .load_data_o       ( load_data                                  ),
        .crc_start_o       ( crc_start                                  ),
        .crc_page_o        ( crc_page                                   ),
        .busy_o            ( busy                                       ),
        .fire_busy_o       ( fire_busy                                  ),
        .image_valid_o     ( image_valid                                ),
        .por_done_o        ( por_done                                   ),
        .active_page_o     ( active_page                                ),
        .page_all_o        ( page_all                                   ),
        .load_done_event_o ( load_done_event                            ),
        .fire_done_event_o ( fire_done_event                            ),
        .op_error_event_o  ( op_error_event                             ),
        .crc_error_event_o ( crc_error_event                            ),
        .fire_pass_o       ( fire_pass                                  ),
        .error_code_o      ( error_code                                 ),
        .fail_addr_o       ( fail_addr                                  ),
        .fail_detail_o     ( fail_detail                                ),
        .result_data_o     ( result_data                                ),
        .result_data_we_o  ( result_data_we                             ),
        .page_status_o     ( page_status                                ),
        .page_ecc_o        ( page_ecc                                   )
    );
    otp_marco_ctrl #(
        .UDLY ( UDLY )
    ) u_otp_marco_ctrl (
        .clk_i          ( clk_i        ),
        .por_ni         ( por_ni       ),
        .phase_start_i  ( phase_start  ),
        .phase_cycles_i ( phase_cycles ),
        .read_phase_i   ( read_phase   ),
        .write_phase_i  ( write_phase  ),
        .ck_high_i      ( ck_high      ),
        .sample_phase_i ( sample_phase ),
        .addr_i         ( seq_addr     ),
        .data_i         ( seq_data     ),
        .mr_i           ( seq_mr       ),
        .vrr_i          ( seq_vrr      ),
        .vpp_i          ( seq_vpp      ),
        .macro_q_i      ( macro_q      ),
        .phase_done_o   ( phase_done   ),
        .read_data_o    ( read_data    ),
        .auto_ck_o      ( auto_ck      ),
        .auto_sel_o     ( auto_sel     ),
        .auto_we_o      ( auto_we      ),
        .auto_addr_o    ( auto_addr    ),
        .auto_data_o    ( auto_data    ),
        .auto_mr_o      ( auto_mr      ),
        .auto_vrr_o     ( auto_vrr     ),
        .auto_vpp_o     ( auto_vpp     )
    );
    otp_marco_wrapper #(
        .UDLY ( UDLY )
    ) u_otp_marco_wrapper (
        .scan_mode_i     ( scan_mode_i    ),
        .manual_mode_i   ( manual_mode    ),
        .auto_ck_i       ( auto_ck        ),
        .auto_sel_i      ( auto_sel       ),
        .auto_we_i       ( auto_we        ),
        .auto_addr_i     ( auto_addr      ),
        .auto_data_i     ( auto_data      ),
        .auto_mr_i       ( auto_mr        ),
        .man_ck_i        ( man_ck_i       ),
        .man_sel_i       ( man_sel_i      ),
        .man_we_i        ( man_we_i       ),
        .reg_addr_i      ( reg_addr       ),
        .reg_data_i      ( reg_wdata      ),
        .reg_mr_i        ( reg_mr         ),
        .otp_ehv_i       ( otp_ehv_i      ),
        .reg_ehv_i       ( reg_ehv        ),
        .auto_vpp_en_i   ( auto_vpp       ),
        .reg_vpp_en_i    ( reg_vpp        ),
        .auto_vrr_ctrl_i ( auto_vrr       ),
        .reg_vrr_ctrl_i  ( reg_vrr        ),
        .otp_vpp_en_o    ( otp_vpp_en_o   ),
        .otp_vrr_ctrl_o  ( otp_vrr_ctrl_o ),
        .macro_q_o       ( macro_q        ),
        .OTP_VREF        ( OTP_VREF       ),
        .OTP_VDD         ( OTP_VDD        ),
        .OTP_VSS         ( OTP_VSS        ),
        .OTP_VPP         ( OTP_VPP        ),
        .OTP_VRR         ( OTP_VRR        )
    );
endmodule
