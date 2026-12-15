/*=====================================================================
Project    : ILB_OTP
File       : otp_marco_fsm.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : OTP LOAD and bit/byte FIRE sequence
Description: Owns all macro phase transitions using binary state encoding.
             The macro CK phase is registered independently of the state decode.
=======================================================================*/
`timescale 1ns/10ps

module otp_marco_fsm #(
    parameter integer UDLY               = 1       ,
    parameter integer CLK_FREQ_HZ        = 28000000,
    parameter logic   PAGE_ALL           = 1'b0
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic                                 por_pending_i         ,// from otp_top operation inputs: pending initial LOAD
    output logic                                 por_accept_o          ,// to otp_marco_ctrl or otp_top: consume pending request
    input  logic                                 load_ready_i          ,// from otp_top operation inputs: POR LOAD qualified
    input  logic                                 load_uv_i             ,// from otp_vrruv_check: enabled synchronized undervoltage
    output logic                                 load_restart_o        ,// to otp_top: abort stale CRC and restart LOAD
    input  logic                                 manual_mode_i         ,// from otp_top operation inputs: manual mode
    input  logic [5:0]                           command_i             ,// from otp_top operation inputs: command pulses
    input  logic [7:0]                           cmd_addr_i            ,// from otp_top operation inputs: physical target address
    input  logic [7:0]                           cmd_data_i            ,// from otp_top operation inputs: desired byte
    input  logic [2:0]                           cmd_bit_i             ,// from otp_top operation inputs: desired bit
    input  logic [7:0]                           cmd_mr_i              ,// from otp_top operation inputs: automatic test mode
    input  logic [7:0]                           read_data_i           ,// from otp_top operation inputs: registered macro Q
    input  logic                                 phase_done_i          ,// from otp_top operation inputs: timer complete
    input  logic                                 crc_done_i            ,// from otp_top operation inputs: current page CRC finished
    input  logic                                 crc_pass_i            ,// from otp_top operation inputs: current page CRC result
    input  logic [2:0]                           ecc_corrected_i       ,// from otp_top operation inputs: current page correction
    input  logic                                 sw_update_i           ,// from otp_top operation inputs: raw software update
    output logic                                 phase_start_o         ,// to otp_marco_ctrl or otp_top: state entry for timer
    output logic [31:0]                          phase_cycles_o        ,// to otp_marco_ctrl or otp_top: required complete cycles
    output logic                                 read_phase_o          ,// to otp_marco_ctrl or otp_top: macro read phase
    output logic                                 write_phase_o         ,// to otp_marco_ctrl or otp_top: macro program phase
    output logic                                 ck_high_o             ,// to otp_marco_ctrl or otp_top: macro CK high state
    output logic                                 sample_phase_o        ,// to otp_marco_ctrl or otp_top: sample at read-low completion
    output logic [7:0]                           macro_addr_o          ,// to otp_marco_ctrl or otp_top: current macro address
    output logic [7:0]                           macro_data_o          ,// to otp_marco_ctrl or otp_top: program one-hot data
    output logic [7:0]                           macro_mr_o            ,// to otp_marco_ctrl or otp_top: macro read mode
    output logic [1:0]                           vrr_o                 ,// to otp_marco_ctrl or otp_top: selected read voltage
    output logic                                 vpp_o                 ,// to otp_marco_ctrl or otp_top: program voltage request
    output logic                                 load_we_o             ,// to otp_marco_ctrl or otp_top: write current byte to buffer
    output logic [7:0]                           load_addr_o           ,// to otp_marco_ctrl or otp_top: buffer address
    output logic [7:0]                           load_data_o           ,// to otp_marco_ctrl or otp_top: buffer data
    output logic                                 crc_start_o           ,// to otp_marco_ctrl or otp_top: start page CRC check
    output logic                                 crc_page_o            ,// to otp_marco_ctrl or otp_top: base or extension CRC source
    output logic                                 busy_o                ,// to otp_marco_ctrl or otp_top: operation busy
    output logic                                 fire_busy_o           ,// to otp_marco_ctrl or otp_top: FIRE in progress
    output logic                                 image_valid_o         ,// to otp_marco_ctrl or otp_top: all requested pages valid
    output logic                                 por_done_o            ,// to otp_marco_ctrl or otp_top: POR LOAD completed
    output logic                                 active_page_o         ,// to otp_marco_ctrl or otp_top: physical page in base buffer
    output logic                                 page_all_o            ,// to otp_marco_ctrl or otp_top: dual-page mode
    output logic                                 load_done_event_o     ,// to otp_marco_ctrl or otp_top: LOAD completion pulse
    output logic                                 fire_done_event_o     ,// to otp_marco_ctrl or otp_top: FIRE completion pulse
    output logic                                 op_error_event_o      ,// to otp_marco_ctrl or otp_top: operation error pulse
    output logic                                 crc_error_event_o     ,// to otp_marco_ctrl or otp_top: CRC failure pulse
    output logic                                 fire_pass_o           ,// to otp_marco_ctrl or otp_top: retained FIRE result
    output logic [7:0]                           error_code_o          ,// to otp_marco_ctrl or otp_top: operation result
    output logic [7:0]                           fail_addr_o           ,// to otp_marco_ctrl or otp_top: failure physical address
    output logic [7:0]                           fail_detail_o         ,// to otp_marco_ctrl or otp_top: failure bit and phase
    output logic [7:0]                           result_data_o         ,// to otp_marco_ctrl or otp_top: raw byte output
    output logic                                 result_data_we_o      ,// to otp_marco_ctrl or otp_top: raw result capture
    output logic [7:0]                           page_status_o         ,// to otp_marco_ctrl or otp_top: per-page CRC status
    output logic [7:0]                           page_ecc_o             // to otp_marco_ctrl or otp_top: per-page SEC status
);
    typedef enum logic [4:0] {
        S_IDLE         = 5'd0,
        S_L_START      = 5'd1,
        S_R_SETUP      = 5'd2,
        S_R_HIGH       = 5'd3,
        S_R_LOW        = 5'd4,
        S_R_PROCESS    = 5'd5,
        S_L_STORE      = 5'd6,
        S_L_CONFIG     = 5'd7,
        S_L_ECC        = 5'd8,
        S_L_CRC_START  = 5'd9,
        S_L_CRC_WAIT   = 5'd10,
        S_L_COMMIT     = 5'd11,
        S_L_NEXT       = 5'd12,
        S_F_START      = 5'd13,
        S_F_EVAL       = 5'd14,
        S_F_SELECT     = 5'd15,
        S_P_SETUP      = 5'd16,
        S_P_HIGH       = 5'd17,
        S_P_LOW        = 5'd18,
        S_VRR1         = 5'd19,
        S_VRR2         = 5'd20,
        S_F_CHECK1     = 5'd21,
        S_F_CHECK2     = 5'd22,
        S_F_BITDONE    = 5'd23,
        S_F_FINAL      = 5'd24,
        S_F_FINALCHECK = 5'd25,
        S_FAIL         = 5'd26,
        S_RECOVER      = 5'd27,
        S_FINISH       = 5'd28,
        S_VRR0         = 5'd29,
        S_L_WAIT       = 5'd30
    } state_t;
    localparam logic [2:0] R_INFO    = 0 ;
    localparam logic [2:0] R_PAGE    = 1 ;
    localparam logic [2:0] R_SINGLE  = 2 ;
    localparam logic [2:0] R_PRE     = 3 ;
    localparam logic [2:0] R_VERIFY1 = 4 ;
    localparam logic [2:0] R_VERIFY2 = 5 ;
    localparam logic [2:0] R_FINAL   = 6 ;
    localparam longint unsigned MAX_CLK     = (longint'(CLK_FREQ_HZ) * 11 + 9) / 10;
    localparam longint unsigned POR_MAX_CLK = (longint'(CLK_FREQ_HZ) * 3 + 1) / 2;
    localparam integer C_SHORT      = integer'((MAX_CLK * 100 + 999999) / 1000000)       ;
    localparam integer C_SOAK       = integer'((MAX_CLK * 400 + 999999) / 1000000)       ;
    localparam integer C_PROG_SETUP = integer'((MAX_CLK * 100 + 999999999) / 1000000000) ;
    localparam integer C_VRR_WAIT   = integer'((POR_MAX_CLK * 3 + 999999) / 1000000)     ;
    localparam integer C_VRR_FIRE   = integer'((MAX_CLK * 3 + 999999) / 1000000)         ;
    (* fsm_encoding = "none" *) state_t state_q;
    state_t            state_d          ;
    state_t            state_prev_q     ;
    logic              ck_high_q        ;
    logic              load_fault_q     ;
    wire               load_fault       ;
    logic [2:0]        read_purpose_q   ;
    logic [7:0]        addr_q           ;
    logic [7:0]        target_q         ;
    logic [7:0]        pending_q        ;
    logic [7:0]        info_q           ;
    logic [2:0]        bit_q            ;
    logic [6:0]        index_q          ;
    logic [3:0]        soak_count_q     ;
    logic              page_q           ;
    logic              base_page_q      ;
    logic              both_q           ;
    logic              por_operation_q  ;
    logic              fire_operation_q ;
    logic              byte_operation_q ;
    logic              soak_operation_q ;
    logic [7:0]        mr_q             ;
    logic [1:0]        vrr_q            ;
    logic              pass_first_q     ;
    logic              image_valid_q    ;
    logic              por_done_q       ;
    logic [1:0]        page_done_q      ;
    logic [1:0]        page_pass_q      ;
    logic [1:0]        page_corrected_q ;
    logic [2:0]        page0_ecc_q      ;
    logic [2:0]        page1_ecc_q      ;
    logic [7:0]        error_q          ;
    logic [7:0]        fail_addr_q      ;
    logic [7:0]        fail_detail_q    ;
    logic [7:0]        result_q         ;
    logic              fire_pass_q      ;
    logic [2:0]        selected_bit     ;
    wire  [7:0]        onehot_bit       ;
    wire  [7:0]        illegal_mask     ;
    wire  [7:0]        new_pending      ;
    wire               first_read       ;
    wire               final_page       ;

    always_comb begin
        selected_bit = 3'd0;
        for (int i = 0; i < 8; i = i + 1) begin
            if (pending_q[i]) selected_bit = 3'(i);
            else selected_bit = selected_bit;
        end
    end
    assign onehot_bit        = 8'b1 << bit_q             ;
    assign illegal_mask      = read_data_i & (~target_q) ;
    assign new_pending       = target_q & (~read_data_i) ;
    assign first_read        = (index_q == 0)            ;
    assign final_page        = (!both_q) || page_q       ;
    // Retain a sampled UV pulse while a macro CK high phase finishes.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            load_fault_q <= #UDLY 1'b0;
        end else if (load_restart_o) begin
            load_fault_q <= #UDLY 1'b0;
        end else if (load_uv_i && (!fire_operation_q) && (state_q != S_IDLE) && (state_q != S_L_WAIT)) begin
            load_fault_q <= #UDLY 1'b1;
        end
    end
    assign load_fault = load_uv_i || load_fault_q;

    // Finish an already-started CK high phase before deselecting the macro.
    assign load_restart_o = load_fault && (!fire_operation_q) &&
                            (state_q != S_IDLE) && (state_q != S_L_WAIT) &&
                            ((state_q != S_R_HIGH) || phase_done_i);
    assign phase_start_o     = (state_q != state_prev_q)                                                       ;
    assign read_phase_o      = (state_q == S_R_SETUP) || (state_q == S_R_HIGH) || (state_q == S_R_LOW)         ;
    assign write_phase_o     = (state_q == S_P_SETUP) || (state_q == S_P_HIGH) || (state_q == S_P_LOW)         ;
    assign ck_high_o         = ck_high_q                                                                       ;
    assign sample_phase_o    = (state_q == S_R_LOW)                                                            ;
    assign macro_addr_o      = addr_q                                                                          ;
    assign macro_data_o      = onehot_bit                                                                      ;
    assign macro_mr_o        = (read_purpose_q == R_SINGLE) ? mr_q : 8'h00                                     ;
    assign vrr_o             = vrr_q                                                                           ;
    assign vpp_o             = write_phase_o                                                                   ;
    assign load_we_o         = (state_q == S_L_STORE) && (!load_fault)                                         ;
    assign load_data_o       = read_data_i                                                                     ;
    assign load_addr_o       = (both_q && page_q && (!first_read)) ? (8'h80 + {1'b0,index_q}) : {1'b0,index_q} ;
    assign crc_start_o       = (state_q == S_L_CRC_START) && phase_start_o && (!load_fault)                    ;
    assign crc_page_o        = both_q && page_q                                                                ;
    assign por_accept_o      = (state_q == S_IDLE) && por_pending_i && load_ready_i && (!manual_mode_i)        ;
    assign busy_o            = (!(state_q == S_IDLE)) || por_pending_i                                         ;
    assign fire_busy_o       = fire_operation_q && (!(state_q == S_IDLE))                                      ;
    assign image_valid_o     = image_valid_q && (!(load_fault && (!fire_operation_q) && (state_q != S_IDLE)))  ;
    assign por_done_o        = por_done_q                                                                      ;
    assign active_page_o     = base_page_q                                                                     ;
    assign page_all_o        = both_q                                                                          ;
    assign load_done_event_o = (state_q == S_FINISH) && (!fire_operation_q) && (!load_fault)                   ;
    assign fire_done_event_o = (state_q == S_FINISH) && fire_operation_q                                       ;
    assign op_error_event_o  = (state_q == S_FINISH) && (error_q != 0) && (fire_operation_q || (!load_fault))  ;
    assign crc_error_event_o = (state_q == S_L_COMMIT) && (!crc_pass_i) && (!load_fault)                       ;
    assign fire_pass_o       = fire_pass_q                                                                     ;
    assign error_code_o      = error_q                                                                         ;
    assign fail_addr_o       = fail_addr_q                                                                     ;
    assign fail_detail_o     = fail_detail_q                                                                   ;
    assign result_data_o     = result_q                                                                        ;
    assign result_data_we_o  = (state_q == S_R_PROCESS) && (read_purpose_q == R_SINGLE) && (!load_fault)       ;
    assign page_status_o     = {1'b0,both_q,page_corrected_q,page_pass_q,page_done_q}                          ;
    assign page_ecc_o        = {2'b0,page1_ecc_q,page0_ecc_q}                                                  ;

    always_comb begin
        phase_cycles_o = 32'd1;
        if ((state_q == S_R_HIGH)) 
            phase_cycles_o = 32'd2;
        else if ((state_q == S_P_SETUP) || (state_q == S_P_LOW)) 
            phase_cycles_o = 32'(C_PROG_SETUP);
        else if ((state_q == S_P_HIGH) && soak_operation_q) 
            phase_cycles_o = 32'(C_SOAK);
        else if ((state_q == S_P_HIGH)) 
            phase_cycles_o = 32'(C_SHORT);
        else if ((state_q == S_F_START)) 
            phase_cycles_o = 32'(C_VRR_FIRE);
        else if ((state_q == S_L_START)) 
            phase_cycles_o = 32'(C_VRR_WAIT);
        else if ((state_q == S_VRR0) || (state_q == S_VRR1) || (state_q == S_VRR2) || (state_q == S_F_FINAL) || (state_q == S_RECOVER)) 
            phase_cycles_o = 32'(C_VRR_FIRE);
        else phase_cycles_o = 32'd1;
    end

    // Only this register owns macro sequencing state.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            state_q <= #UDLY S_IDLE;
        end else begin
            state_q <= #UDLY state_d;
        end
    end
    // Register the macro CK phase so binary state decoding cannot glitch CK.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            ck_high_q <= #UDLY 1'b0;
        end else begin
            ck_high_q <= #UDLY ((state_d == S_R_HIGH) || (state_d == S_P_HIGH));
        end
    end

    // Entry detection restarts the separate phase timer.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            state_prev_q <= #UDLY S_IDLE;
        end else begin
            state_prev_q <= #UDLY state_q;
        end
    end
    always_comb begin
        state_d = state_q;
        case (state_q)
            S_IDLE: begin
                if (por_pending_i && load_ready_i && !manual_mode_i) state_d = S_L_START;
                else if (!por_pending_i && (command_i[0] || command_i[1])) state_d = S_L_START;
                else if (!por_pending_i && (command_i[2] || command_i[4])) state_d = S_F_START;
                else state_d = state_q;
            end
            S_L_WAIT: begin
                if (load_ready_i) state_d = S_L_START;
                else state_d = state_q;
            end
            S_L_START: begin
                if (phase_done_i) state_d = S_R_SETUP;
                else state_d = state_q;
            end
            S_R_SETUP: begin
                if (phase_done_i) state_d = S_R_HIGH;
                else state_d = state_q;
            end
            S_R_HIGH: begin
                if (phase_done_i) state_d = S_R_LOW;
                else state_d = state_q;
            end
            S_R_LOW: begin
                if (phase_done_i) state_d = S_R_PROCESS;
                else state_d = state_q;
            end
            S_R_PROCESS: begin
                case (read_purpose_q)
                    R_INFO, R_PAGE: state_d = S_L_STORE;
                    R_SINGLE: state_d = S_FINISH;
                    R_PRE: state_d = S_F_EVAL;
                    R_VERIFY1: state_d = S_F_CHECK1;
                    R_VERIFY2: state_d = S_F_CHECK2;
                    R_FINAL: state_d = S_F_FINALCHECK;
                    default: state_d = S_FAIL;
                endcase
            end
            S_L_STORE: begin
                if (read_purpose_q == R_INFO) state_d = S_L_CONFIG;
                else if (index_q == 7'd127) state_d = S_L_ECC;
                else state_d = S_R_SETUP;
            end
            S_L_CONFIG: begin
                if (info_q[0] && !PAGE_ALL) state_d = S_FAIL;
                else state_d = S_R_SETUP;
            end
            S_L_ECC: state_d = S_L_CRC_START;
            S_L_CRC_START: state_d = S_L_CRC_WAIT;
            S_L_CRC_WAIT: begin
                if (crc_done_i) state_d = S_L_COMMIT;
                else state_d = state_q;
            end
            S_L_COMMIT: begin
                if (!final_page) state_d = S_L_NEXT;
                else state_d = S_FINISH;
            end
            S_L_NEXT: state_d = S_R_SETUP;
            S_F_START: begin
                if (phase_done_i) state_d = S_R_SETUP;
                else state_d = state_q;
            end
            S_F_EVAL: begin
                if (byte_operation_q && (illegal_mask != 0)) state_d = S_FAIL;
                else if (byte_operation_q) state_d = S_F_SELECT;
                else if (read_data_i[bit_q]) state_d = S_VRR1;
                else state_d = S_VRR0;
            end
            S_F_SELECT: begin
                if (pending_q != 0) state_d = S_VRR0;
                else state_d = S_F_FINAL;
            end
            S_VRR0: begin
                if (phase_done_i) state_d = S_P_SETUP;
                else state_d = state_q;
            end
            S_P_SETUP: begin
                if (phase_done_i) state_d = S_P_HIGH;
                else state_d = state_q;
            end
            S_P_HIGH: begin
                if (phase_done_i) state_d = S_P_LOW;
                else state_d = state_q;
            end
            S_P_LOW: begin
                if (phase_done_i && soak_operation_q) state_d = S_VRR2;
                else if (phase_done_i) state_d = S_VRR1;
                else state_d = state_q;
            end
            S_VRR1: begin
                if (phase_done_i) state_d = S_R_SETUP;
                else state_d = state_q;
            end
            S_VRR2: begin
                if (phase_done_i) state_d = S_R_SETUP;
                else state_d = state_q;
            end
            S_F_CHECK1: begin
                if (read_data_i[bit_q]) state_d = S_F_BITDONE;
                else if (soak_count_q >= 10) state_d = S_FAIL;
                else state_d = S_VRR0;
            end
            S_F_CHECK2: begin
                if (read_data_i[bit_q]) state_d = S_F_BITDONE;
                else if (soak_count_q >= 10) state_d = S_FAIL;
                else state_d = S_VRR1;
            end
            S_F_BITDONE: begin
                if (byte_operation_q) state_d = S_F_SELECT;
                else state_d = S_F_FINAL;
            end
            S_F_FINAL: begin
                if (phase_done_i) state_d = S_R_SETUP;
                else state_d = state_q;
            end
            S_F_FINALCHECK: begin
                if (read_data_i == target_q) state_d = S_FINISH;
                else state_d = S_FAIL;
            end
            S_FAIL: state_d = S_RECOVER;
            S_RECOVER: begin
                if (phase_done_i) state_d = S_FINISH;
                else state_d = state_q;
            end
            S_FINISH: state_d = S_IDLE;
            default: state_d = S_FAIL;
        endcase
        if (load_restart_o) state_d = S_L_WAIT;
        else if (load_fault && (!fire_operation_q) && (state_q == S_R_HIGH)) state_d = S_R_HIGH;
        else state_d = state_d;
    end
    // Classify the operation at acceptance; inputs are held in dedicated registers.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fire_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            fire_operation_q <= #UDLY (command_i[2] || command_i[4]) && !por_pending_i;
        end
    end
    // Remember whether the accepted FIRE command targets a byte.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            byte_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            byte_operation_q <= #UDLY command_i[2] && !por_pending_i;
        end
    end
    // Remember whether the current LOAD originated from POR.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            por_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            por_operation_q <= #UDLY por_pending_i;
        end
    end
    // Set the physical read purpose before each shared read sequence.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            read_purpose_q <= #UDLY R_INFO;
        end else if (load_restart_o && (read_purpose_q != R_SINGLE)) begin
            read_purpose_q <= #UDLY R_INFO;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            if (por_pending_i || command_i[0]) begin
                read_purpose_q <= #UDLY R_INFO;
            end else if (command_i[1]) begin
                read_purpose_q <= #UDLY R_SINGLE;
            end else begin
                read_purpose_q <= #UDLY R_PRE;
            end
        end else if ((state_q == S_L_CONFIG) && (state_d == S_R_SETUP)) begin
            read_purpose_q <= #UDLY R_PAGE;
        end else if ((state_q == S_L_NEXT)) begin
            read_purpose_q <= #UDLY R_PAGE;
        end else if ((state_q == S_VRR1) && phase_done_i) begin
            read_purpose_q <= #UDLY R_VERIFY1;
        end else if ((state_q == S_VRR2) && phase_done_i) begin
            read_purpose_q <= #UDLY R_VERIFY2;
        end else if ((state_q == S_F_FINAL) && phase_done_i) begin
            read_purpose_q <= #UDLY R_FINAL;
        end
    end
    // Current macro address advances through the selected page.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            addr_q <= #UDLY 8'h00;
        end else if (load_restart_o && (read_purpose_q != R_SINGLE)) begin
            addr_q <= #UDLY 8'h00;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            if (por_pending_i || command_i[0]) begin
                addr_q <= #UDLY 8'h00;
            end else begin
                addr_q <= #UDLY cmd_addr_i;
            end
        end else if ((state_q == S_L_CONFIG) && (state_d == S_R_SETUP)) begin
            if (info_q[0]) begin
                addr_q <= #UDLY 8'h01;
            end else if (info_q[1]) begin
                addr_q <= #UDLY 8'h80;
            end else begin
                addr_q <= #UDLY 8'h01;
            end
        end else if ((state_q == S_L_STORE) && (read_purpose_q == R_PAGE) && (index_q != 7'd127)) begin
            addr_q <= #UDLY addr_q + 1'b1;
        end else if ((state_q == S_L_NEXT)) begin
            addr_q <= #UDLY 8'h80;
        end
    end
    // Base byte index includes INFO at index zero.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            index_q <= #UDLY 7'd0;
        end else if (load_restart_o || ((state_q == S_IDLE) && (state_d != state_q))) begin
            index_q <= #UDLY 7'd0;
        end else if ((state_q == S_L_CONFIG) && (state_d == S_R_SETUP)) begin
            index_q <= #UDLY 7'd1;
        end else if ((state_q == S_L_NEXT)) begin
            index_q <= #UDLY 7'd1;
        end else if ((state_q == S_L_STORE) && (read_purpose_q == R_PAGE) && (index_q != 7'd127)) begin
            index_q <= #UDLY index_q + 1'b1;
        end
    end
    // Preserve INFO and freeze page and ECC format until the next full LOAD.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            info_q <= #UDLY 8'h00;
        end else if ((state_q == S_L_STORE) && (read_purpose_q == R_INFO)) begin
            info_q <= #UDLY read_data_i;
        end
    end
    // Latch INFO dual-page selection for the current image.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            both_q <= #UDLY 1'b0;
        end else if ((state_q == S_L_CONFIG)) begin
            both_q <= #UDLY info_q[0];
        end
    end
    // Track the physical page currently being loaded and checked.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_q <= #UDLY 1'b0;
        end else if ((state_q == S_L_CONFIG)) begin
            page_q <= #UDLY (!info_q[0]) && info_q[1];
        end else if ((state_q == S_L_NEXT)) begin
            page_q <= #UDLY 1'b1;
        end
    end
    // Retain the physical page represented by the base buffer.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            base_page_q <= #UDLY 1'b0;
        end else if ((state_q == S_L_CONFIG)) begin
            base_page_q <= #UDLY (!info_q[0]) && info_q[1];
        end
    end
    // Freeze requested data and derive the bit-program target after pre-read.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            target_q <= #UDLY 8'h00;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            target_q <= #UDLY cmd_data_i;
        end else if ((state_q == S_F_EVAL) && !byte_operation_q) begin
            target_q <= #UDLY (read_data_i | onehot_bit);
        end
    end
    // Retain the target bit until the next update.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            bit_q <= #UDLY 3'b000;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            bit_q <= #UDLY cmd_bit_i;
        end else if ((state_q == S_F_SELECT) && (pending_q != 0)) begin
            bit_q <= #UDLY selected_bit;
        end
    end
    // Track byte bits still requiring a successful FIRE.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            pending_q <= #UDLY 8'h00;
        end else if ((state_q == S_F_EVAL) && byte_operation_q) begin
            pending_q <= #UDLY new_pending;
        end else if ((state_q == S_F_BITDONE) && byte_operation_q) begin
            pending_q <= #UDLY (pending_q & (~onehot_bit));
        end
    end
    // Retain macro read/test mode until it is updated.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            mr_q <= #UDLY 8'h00;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            mr_q <= #UDLY cmd_mr_i;
        end
    end
    // Each byte bit receives a fresh soak allowance.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            soak_count_q <= #UDLY 4'd0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            soak_count_q <= #UDLY 4'd0;
        end else if ((state_q == S_F_SELECT) && (pending_q != 0)) begin
            soak_count_q <= #UDLY 4'd0;
        end else if ((state_q == S_P_LOW) && phase_done_i && soak_operation_q) begin
            soak_count_q <= #UDLY soak_count_q + 1'b1;
        end
    end
    // Select long programming pulses during retry.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            soak_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            soak_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_F_SELECT) && (pending_q != 0)) begin
            soak_operation_q <= #UDLY 1'b0;
        end else if ((state_q == S_F_CHECK1) && (!read_data_i[bit_q]) && (soak_count_q < 10)) begin
            soak_operation_q <= #UDLY 1'b1;
        end
    end
    // Change voltage at entry to the corresponding wait state.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            vrr_q <= #UDLY 2'b00;
        end else if ((state_d == S_VRR1) && !(state_q == S_VRR1)) begin
            vrr_q <= #UDLY 2'b01;
        end else if ((state_d == S_VRR2) && !(state_q == S_VRR2)) begin
            vrr_q <= #UDLY 2'b10;
        end else if (((state_d == S_VRR0) && !(state_q == S_VRR0)) ||
                 ((state_d == S_F_FINAL) && !(state_q == S_F_FINAL)) ||
                 ((state_d == S_RECOVER) && !(state_q == S_RECOVER)) || (state_q == S_IDLE)) vrr_q <= #UDLY 2'b00;
    end
    // Save the first CRC outcome so both pages must pass before publication.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            pass_first_q <= #UDLY 1'b0;
        end else if (load_restart_o || (state_q == S_L_CONFIG)) begin
            pass_first_q <= #UDLY 1'b0;
        end else if ((state_q == S_L_COMMIT) && !page_q) begin
            pass_first_q <= #UDLY crc_pass_i;
        end
    end
    // Record which physical pages have completed CRC checking.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_done_q <= #UDLY 2'b00;
        end else if (load_restart_o || (state_q == S_L_CONFIG)) begin
            page_done_q <= #UDLY 2'b00;
        end else if ((state_q == S_L_COMMIT)) begin
            page_done_q <= #UDLY (page_done_q | (2'b01 << page_q));
        end else if (sw_update_i || manual_mode_i) begin
            page_done_q <= #UDLY 2'b00;
        end
    end
    // Retain each physical page CRC result.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_pass_q <= #UDLY 2'b00;
        end else if (load_restart_o || (state_q == S_L_CONFIG)) begin
            page_pass_q <= #UDLY 2'b00;
        end else if ((state_q == S_L_COMMIT)) begin
            page_pass_q <= #UDLY ((page_pass_q & (~(2'b01 << page_q))) | ({1'b0,crc_pass_i} << page_q));
        end else if (sw_update_i || manual_mode_i) begin
            page_pass_q <= #UDLY 2'b00;
        end
    end
    // Retain whether each checked page required correction.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page_corrected_q <= #UDLY 2'b00;
        end else if (load_restart_o || (state_q == S_L_CONFIG)) begin
            page_corrected_q <= #UDLY 2'b00;
        end else if ((state_q == S_L_COMMIT)) begin
            page_corrected_q <= #UDLY ((page_corrected_q & (~(2'b01 << page_q))) | ({1'b0,(|ecc_corrected_i)} << page_q));
        end else if (sw_update_i || manual_mode_i) begin
            page_corrected_q <= #UDLY 2'b00;
        end
    end
    // Retain Page1 SEC correction flags until the next image.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page0_ecc_q <= #UDLY 3'b000;
        end else if (load_restart_o || (state_q == S_L_CONFIG) || sw_update_i || manual_mode_i) begin
            page0_ecc_q <= #UDLY 3'b000;
        end else if ((state_q == S_L_COMMIT) && !page_q) begin
            page0_ecc_q <= #UDLY ecc_corrected_i;
        end
    end
    // Retain Page2 SEC correction flags until the next image.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            page1_ecc_q <= #UDLY 3'b000;
        end else if (load_restart_o || (state_q == S_L_CONFIG) || sw_update_i || manual_mode_i) begin
            page1_ecc_q <= #UDLY 3'b000;
        end else if ((state_q == S_L_COMMIT) && page_q) begin
            page1_ecc_q <= #UDLY ecc_corrected_i;
        end
    end
    // Publish only a complete, CRC-valid image; later writes revoke it.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            image_valid_q <= #UDLY 1'b0;
        end else if (load_restart_o || sw_update_i || manual_mode_i || ((state_q == S_IDLE) && (state_d != state_q) && (por_pending_i || command_i[0] || command_i[2] || command_i[4]))) begin
            image_valid_q <= #UDLY 1'b0;
        end else if ((state_q == S_L_COMMIT) && final_page && (!load_fault)) begin
            image_valid_q <= #UDLY (crc_pass_i && ((!both_q) || pass_first_q));
        end
    end
    // Retain POR LOAD completion until the next reset.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            por_done_q <= #UDLY 1'b0;
        end else if ((state_q == S_FINISH) && por_operation_q && (!load_fault)) begin
            por_done_q <= #UDLY 1'b1;
        end
    end
    // Retain the FIRE outcome until a new operation.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fire_pass_q <= #UDLY 1'b0;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            fire_pass_q <= #UDLY 1'b0;
        end else if ((state_q == S_F_FINALCHECK) && (read_data_i == target_q)) begin
            fire_pass_q <= #UDLY 1'b1;
        end
    end
    // Latch a useful first failure until another operation is accepted.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            error_q <= #UDLY 8'h00;
        end else if ((state_q == S_IDLE) && (state_d != state_q)) begin
            error_q <= #UDLY 8'h00;
        end else if ((state_q == S_L_CONFIG) && info_q[0] && !PAGE_ALL) begin
            error_q <= #UDLY 8'd7;
        end else if ((state_q == S_L_COMMIT) && !crc_pass_i) begin
            error_q <= #UDLY 8'd5;
        end else if ((state_q == S_F_EVAL) && byte_operation_q && (illegal_mask != 0)) begin
            error_q <= #UDLY 8'd6;
        end else if (((state_q == S_F_CHECK1) || (state_q == S_F_CHECK2)) && (!read_data_i[bit_q]) && (soak_count_q >= 10)) begin
            error_q <= #UDLY 8'd3;
        end else if ((state_q == S_F_FINALCHECK) && (read_data_i != target_q)) begin
            error_q <= #UDLY 8'd4;
        end
    end
    // Record the physical address of the most recent failure.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fail_addr_q <= #UDLY 8'h00;
        end else if ((state_q == S_FAIL) || ((state_q == S_L_COMMIT) && !crc_pass_i)) begin
            fail_addr_q <= #UDLY addr_q;
        end
    end
    // Record the failing operation phase and target bit.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            fail_detail_q <= #UDLY 8'h00;
        end else if ((state_q == S_F_EVAL) && byte_operation_q && (illegal_mask != 0)) begin
            fail_detail_q <= #UDLY {1'b0,4'd1,bit_q};
        end else if ((state_q == S_F_CHECK1) && !read_data_i[bit_q] && (soak_count_q >= 10)) begin
            fail_detail_q <= #UDLY {1'b0,4'd3,bit_q};
        end else if ((state_q == S_F_CHECK2) && !read_data_i[bit_q] && (soak_count_q >= 10)) begin
            fail_detail_q <= #UDLY {1'b0,4'd5,bit_q};
        end else if ((state_q == S_F_FINALCHECK) && (read_data_i != target_q)) begin
            fail_detail_q <= #UDLY {1'b0,4'd6,bit_q};
        end else if ((state_q == S_L_CONFIG) && info_q[0] && !PAGE_ALL) begin
            fail_detail_q <= #UDLY {1'b0,4'd7,3'b000};
        end
    end
    assign result_q = read_data_i;
endmodule
