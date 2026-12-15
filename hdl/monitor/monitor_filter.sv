/*=====================================================================
Project    : JWQ79803
File       : monitor_filter.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Configurable persistent-level monitor filter
Description: Confirms a synchronous fault after a programmable number of
             valid samples and emits one event on each confirmed assertion.
             This diagnostic side path never enters the gate command path.
=======================================================================*/
`timescale 1ns/10ps

module monitor_filter #(
    parameter integer UDLY          = 1 ,
    parameter integer COUNTER_WIDTH = 16
) (
    input  logic                                 clk_i          ,// from cru: monitor clock
    input  logic                                 rst_n_i        ,// from rst_gen: active-low reset
    input  logic                                 enable_i       ,// from owning monitor: qualified enable
    input  logic                                 sample_valid_i ,// from owning monitor: sample updates fault state
    input  logic                                 fault_i        ,// from owning monitor: synchronous raw fault level
    input  logic [COUNTER_WIDTH-1:0]             filter_cycles_i,// from configuration decode: minimum bad samples
    output logic                                 fault_live_o   ,// to owning monitor: confirmed live level
    output logic                                 fault_event_o   // to owning monitor: one-clock assertion event
);

    logic [COUNTER_WIDTH-1:0] fault_cnt  ;
    logic                     confirm_now;
    logic                     clear_now  ;

    assign confirm_now = enable_i & sample_valid_i & fault_i & ((filter_cycles_i <= {{(COUNTER_WIDTH - 1) {1'b0}}, 1'b1}) | (fault_cnt >= (filter_cycles_i - 1'b1)));
    assign clear_now   = ~enable_i | (sample_valid_i & ~fault_i)                                                                                                    ;

    // Counts consecutive valid bad samples and saturates at the threshold.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            fault_cnt <= #UDLY '0;
        end else if (clear_now) begin
            fault_cnt <= #UDLY '0;
        end else if (confirm_now) begin
            fault_cnt <= #UDLY fault_cnt;
        end else if (sample_valid_i & fault_i) begin
            fault_cnt <= #UDLY fault_cnt + 1'b1;
        end else begin
            fault_cnt <= #UDLY fault_cnt;
        end
    end

    // Live status follows the confirmed condition and clears on a valid good sample.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            fault_live_o <= #UDLY 1'b0;
        end else if (clear_now) begin
            fault_live_o <= #UDLY 1'b0;
        end else if (confirm_now) begin
            fault_live_o <= #UDLY 1'b1;
        end else begin
            fault_live_o <= #UDLY fault_live_o;
        end
    end

    // Event is emitted only on the first cycle that raises confirmed live state.
    always @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            fault_event_o <= #UDLY 1'b0;
        end else begin
            fault_event_o <= #UDLY confirm_now & ~fault_live_o;
        end
    end

endmodule
