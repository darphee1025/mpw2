/*=====================================================================
Project    : JWQ79803
File       : clock_check.sv
Author     : dfxiao
Date       : 2026-07-13
Function   : 28 MHz oscillator frequency and stuck-at BIST
Description: A register start request launches one automatic 5 ms measurement.
             A Gray counter transfers oscillator activity into the independent
             100 kHz reference domain so a stopped oscillator is still detected.
=======================================================================*/
`timescale 1ns/10ps

module clock_check #(
    parameter int unsigned UDLY              = 1      ,
    parameter int unsigned COUNTER_WIDTH     = 19     ,
    parameter int unsigned REF_WINDOW_CYCLES = 500    ,
    parameter int unsigned EXPECTED_COUNT    = 140_000,
    parameter int unsigned LOWER_COUNT       = 126_000,
    parameter int unsigned UPPER_COUNT       = 154_000
) (
    input  logic                                 clk_i               ,
    input  logic                                 rst_n_i             ,
    input  logic                                 ref_clk_i           ,
    input  logic                                 ref_rst_n_i         ,
    input  logic                                 osc_check_start_i   ,
    output logic                                 osc_check_en_clr_o  ,
    output logic                                 osc_check_busy_o    ,
    output logic                                 osc_check_done_o    ,
    output logic                                 osc_check_pass_o    ,
    output logic                                 osc_freq_fail_o     ,
    output logic                                 osc_stuck_fail_o    ,
    output logic                                 clkfail_o           ,
    output logic [COUNTER_WIDTH-1:0]             measured_count_o    ,
    output logic                                 osc_check_busy_28m_o,
    output logic                                 osc_check_done_28m_o,
    output logic                                 osc_check_pass_28m_o,
    output logic                                 osc_freq_fail_28m_o ,
    output logic                                 osc_stuck_fail_28m_o,
    output logic                                 clkfail_28m_o       ,
    output logic [COUNTER_WIDTH-1:0]             measured_count_28m_o
);

    localparam int unsigned                REF_COUNT_WIDTH   = (REF_WINDOW_CYCLES <= 1) ? 1 : $clog2(REF_WINDOW_CYCLES);
    localparam logic [REF_COUNT_WIDTH-1:0] REF_LAST_COUNT    = REF_COUNT_WIDTH'(REF_WINDOW_CYCLES - 1)                 ;
    localparam logic [COUNTER_WIDTH-1:0]   LOWER_COUNT_VALUE = COUNTER_WIDTH'(LOWER_COUNT)                             ;
    localparam logic [COUNTER_WIDTH-1:0]   UPPER_COUNT_VALUE = COUNTER_WIDTH'(UPPER_COUNT)                             ;

    typedef enum logic [1:0] {
        CHECK_IDLE,
        CHECK_MEASURE,
        CHECK_RESULT
    } check_state_t;

    logic [  COUNTER_WIDTH-1:0] osc_count        ;
    logic [  COUNTER_WIDTH-1:0] osc_count_next   ;
    logic [  COUNTER_WIDTH-1:0] osc_count_gray   ;
    logic [  COUNTER_WIDTH-1:0] osc_gray_next    ;
    logic [  COUNTER_WIDTH-1:0] osc_gray_sync    ;
    logic [  COUNTER_WIDTH-1:0] osc_count_ref    ;
    logic [  COUNTER_WIDTH-1:0] start_count      ;
    logic [  COUNTER_WIDTH-1:0] count_delta      ;
    logic [REF_COUNT_WIDTH-1:0] ref_count        ;
    logic                       start_sync       ;
    logic                       start_pulse      ;
    logic                       start_fall_unused;
    logic                       start_edge_unused;
    logic                       busy_sync_28m    ;
    logic                       busy_rise_unused ;
    logic                       busy_edge_unused ;
    logic                       done_sync_28m    ;
    logic                       done_fall_unused ;
    logic                       done_edge_unused ;
    check_state_t               check_state      ;

    assign osc_count_next = osc_count + 1'b1;

    // Convert the next binary count through the common cell, then register the
    // Gray result in the source domain. Registering removes combinational XOR
    // glitches before the bus enters the asynchronous CDC path.
    bin_to_gray #(
        .WIDTH ( COUNTER_WIDTH )
    ) u_bin_to_gray (
        .bin_i  ( osc_count_next ),
        .gray_o ( osc_gray_next  )
    );

    // Free-running activity counter. No checker decision depends on clk_i, so
    // stuck-at-0 and stuck-at-1 remain observable from the reference domain.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            osc_count      <= #UDLY '0;
            osc_count_gray <= #UDLY '0;
        end else begin
            osc_count      <= #UDLY osc_count_next;
            osc_count_gray <= #UDLY osc_gray_next;
        end
    end

    // Gray coding makes the multi-bit CDC safe because only one source bit
    // changes for each oscillator count transition. Each Gray bit uses the
    // common two-stage synchronizer so CDC intent is visible to synthesis.
    generate
        for (genvar bit_index = 0; bit_index < COUNTER_WIDTH; bit_index++) begin : g_gray_sync
            bit_sync #(
                .SYNC_STAGES ( 2 )
            ) u_bit_sync (
                .clk_i   ( ref_clk_i                    ),
                .rst_ni  ( ref_rst_n_i                  ),
                .async_i ( osc_count_gray   [bit_index] ),
                .sync_o  ( osc_gray_sync    [bit_index] )
            );
        end
    endgenerate

    gray_to_bin #(
        .WIDTH ( COUNTER_WIDTH )
    ) u_gray_to_bin (
        .gray_i ( osc_gray_sync ),
        .bin_o  ( osc_count_ref )
    );

    // The register bit may be written in another clock domain. Only a rising
    // edge starts a test; software must write it low before requesting another.
    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_start_sync (
        .clk_i   ( ref_clk_i         ),
        .rst_ni  ( ref_rst_n_i       ),
        .async_i ( osc_check_start_i ),
        .sync_o  ( start_sync        )
    );

    assign osc_check_busy_28m_o = busy_sync_28m;

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_pass_sync (
        .clk_i   ( clk_i                ),
        .rst_ni  ( rst_n_i              ),
        .async_i ( osc_check_pass_o     ),
        .sync_o  ( osc_check_pass_28m_o )
    );

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_freq_fail_sync (
        .clk_i   ( clk_i               ),
        .rst_ni  ( rst_n_i             ),
        .async_i ( osc_freq_fail_o     ),
        .sync_o  ( osc_freq_fail_28m_o )
    );

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_stuck_fail_sync (
        .clk_i   ( clk_i                ),
        .rst_ni  ( rst_n_i              ),
        .async_i ( osc_stuck_fail_o     ),
        .sync_o  ( osc_stuck_fail_28m_o )
    );

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_clkfail_sync (
        .clk_i   ( clk_i         ),
        .rst_ni  ( rst_n_i       ),
        .async_i ( clkfail_o     ),
        .sync_o  ( clkfail_28m_o )
    );

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_done_sync (
        .clk_i   ( clk_i            ),
        .rst_ni  ( rst_n_i          ),
        .async_i ( osc_check_done_o ),
        .sync_o  ( done_sync_28m    )
    );

    edge_detect u_done_edge (
        .clk_i  ( clk_i                ),
        .rst_ni ( rst_n_i              ),
        .sig_i  ( done_sync_28m        ),
        .rise_o ( osc_check_done_28m_o ),
        .fall_o ( done_fall_unused     ),
        .edge_o ( done_edge_unused     )
    );

    // measured_count_o is held until the next completed check. By the time
    // the synchronized done event arrives, the complete bus has been stable
    // for multiple 28 MHz cycles and can be captured coherently.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) measured_count_28m_o <= #UDLY '0;
        else if (osc_check_done_28m_o) measured_count_28m_o <= #UDLY measured_count_o;
    end

    edge_detect u_start_edge (
        .clk_i  ( ref_clk_i         ),
        .rst_ni ( ref_rst_n_i       ),
        .sig_i  ( start_sync        ),
        .rise_o ( start_pulse       ),
        .fall_o ( start_fall_unused ),
        .edge_o ( start_edge_unused )
    );

    // Return a hardware-clear pulse to the 28 MHz register domain after the
    // complete measurement transaction. busy is held for 5 ms, so both its
    // assertion and deassertion are safely observable through this level CDC.
    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_busy_sync (
        .clk_i   ( clk_i            ),
        .rst_ni  ( rst_n_i          ),
        .async_i ( osc_check_busy_o ),
        .sync_o  ( busy_sync_28m    )
    );

    edge_detect u_busy_edge (
        .clk_i  ( clk_i              ),
        .rst_ni ( rst_n_i            ),
        .sig_i  ( busy_sync_28m      ),
        .rise_o ( busy_rise_unused   ),
        .fall_o ( osc_check_en_clr_o ),
        .edge_o ( busy_edge_unused   )
    );
    assign count_delta = osc_count_ref - start_count;

    // Automatic sequence: snapshot -> 5 ms measurement -> compare/result.
    always_ff @(posedge ref_clk_i or negedge ref_rst_n_i) begin
        if (!ref_rst_n_i) begin
            check_state      <= #UDLY CHECK_IDLE;
            ref_count        <= #UDLY '0;
            start_count      <= #UDLY '0;
            measured_count_o <= #UDLY '0;
            osc_check_busy_o <= #UDLY 1'b0;
            osc_check_done_o <= #UDLY 1'b0;
            osc_check_pass_o <= #UDLY 1'b0;
            osc_freq_fail_o  <= #UDLY 1'b0;
            osc_stuck_fail_o <= #UDLY 1'b0;
            clkfail_o        <= #UDLY 1'b0;
        end else begin
            osc_check_done_o <= #UDLY 1'b0;

            case (check_state)
                CHECK_IDLE: begin
                    if (start_pulse) begin
                        check_state      <= #UDLY CHECK_MEASURE;
                        ref_count        <= #UDLY '0;
                        start_count      <= #UDLY osc_count_ref;
                        osc_check_busy_o <= #UDLY 1'b1;
                        osc_check_pass_o <= #UDLY 1'b0;
                        osc_freq_fail_o  <= #UDLY 1'b0;
                        osc_stuck_fail_o <= #UDLY 1'b0;
                        clkfail_o        <= #UDLY 1'b0;
                    end
                end

                CHECK_MEASURE: begin
                    if (ref_count == REF_LAST_COUNT) begin
                        check_state      <= #UDLY CHECK_RESULT;
                        measured_count_o <= #UDLY count_delta;
                        ref_count        <= #UDLY ref_count;
                    end else begin
                        ref_count <= #UDLY ref_count + 1'b1;
                    end
                end

                CHECK_RESULT: begin
                    osc_check_busy_o <= #UDLY 1'b0;
                    osc_check_done_o <= #UDLY 1'b1;

                    if (measured_count_o == '0) begin
                        osc_check_pass_o <= #UDLY 1'b0;
                        osc_freq_fail_o  <= #UDLY 1'b0;
                        osc_stuck_fail_o <= #UDLY 1'b1;
                        clkfail_o        <= #UDLY 1'b1;
                    end else if ((measured_count_o < LOWER_COUNT_VALUE) || (measured_count_o > UPPER_COUNT_VALUE)) begin
                        osc_check_pass_o <= #UDLY 1'b0;
                        osc_freq_fail_o  <= #UDLY 1'b1;
                        osc_stuck_fail_o <= #UDLY 1'b0;
                        clkfail_o        <= #UDLY 1'b1;
                    end else begin
                        osc_check_pass_o <= #UDLY 1'b1;
                        osc_freq_fail_o  <= #UDLY 1'b0;
                        osc_stuck_fail_o <= #UDLY 1'b0;
                        clkfail_o        <= #UDLY 1'b0;
                    end

                    check_state <= #UDLY CHECK_IDLE;
                end

                default: begin
                    check_state      <= #UDLY CHECK_IDLE;
                    osc_check_busy_o <= #UDLY 1'b0;
                end
            endcase
        end
    end

    // synopsys translate_off
    initial begin
        assert (REF_WINDOW_CYCLES >= 2)
        else $error("REF_WINDOW_CYCLES must be at least 2");
        assert (LOWER_COUNT < EXPECTED_COUNT)
        else $error("LOWER_COUNT must be less than EXPECTED_COUNT");
        assert (UPPER_COUNT > EXPECTED_COUNT)
        else $error("UPPER_COUNT must be greater than EXPECTED_COUNT");
        assert (UPPER_COUNT < (1 << COUNTER_WIDTH))
        else $error("COUNTER_WIDTH is too small for UPPER_COUNT");
    end
    // synopsys translate_on

endmodule
