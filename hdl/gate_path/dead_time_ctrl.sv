/*=====================================================================
Project    : JWQ79803
File       : dead_time_ctrl.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : One-direction dead-time qualification
Description: Blocks target-side turn-on until the complementary gate has
             remained off for register_value plus three 28 MHz cycles.
             Turn-off remains combinational in half_bridge_path; this
             counter qualifies turn-on only.
=======================================================================*/
`timescale 1ns/10ps

module dead_time_ctrl #(
    parameter integer       UDLY          = 1    ,
    parameter logic   [7:0] MAX_REG_VALUE = 8'ha5
) (
    input  logic                                 clk_i        ,// from half_bridge_path: 28 MHz dead-time clock
    input  logic                                 rst_n_i      ,// from half_bridge_path: active-low digital reset
    input  logic                                 enable_i     ,// from half_bridge_path: target-side functional allow
    input  logic                                 opposite_on_i,// from half_bridge_path: complementary turn-on candidate
    input  logic [7:0]                           dead_time_i  ,// from registers 0x0d/0x0e: programmed dead-time value
    output logic                                 timed_o      ,// to half_bridge_path: registered timer permission
    output logic                                 ready_o       // to half_bridge_path fast path: target turn-on ready
);

    localparam integer     CNT_WIDTH   = 9   ;
    localparam logic [8:0] BASE_CYCLES = 9'd3;

    logic [          7:0] dead_time_clip;
    logic [CNT_WIDTH-1:0] target_cycles ;
    logic [CNT_WIDTH-1:0] wait_cnt      ;
    logic                 wait_done     ;
    logic                 opposite_off  ;
    logic                 off_qualified ;

    // Capture even a turn-on entirely between clock edges. The candidate
    // drives only the asynchronous clear of this two-stage history. Neither
    // the counter nor its comparator uses the asynchronous gate directly.
    assign opposite_off = ~opposite_on_i;

    bit_sync #(
        .SYNC_STAGES ( 2 )
    ) u_off_history (
        .clk_i   ( clk_i         ),
        .rst_ni  ( opposite_off  ),
        .async_i ( 1'b1          ),
        .sync_o  ( off_qualified )
    );

    // Invalidate stale permission immediately. Release requires both the
    // synchronized off history and a newly completed interval.
    assign ready_o = off_qualified & timed_o;

    // The competitor register range ends at 0xa5. Saturating here prevents
    // an invalid software value from creating an unexpectedly long delay.
    assign dead_time_clip = (dead_time_i > MAX_REG_VALUE) ? MAX_REG_VALUE : dead_time_i;

    // Datasheet timing formula:
    //   dead_time = (register value + 3) * 35.7 ns at 28 MHz.
    // Examples: 0x00 -> 3 clocks ~= 107 ns; 0x0e -> 17 clocks ~= 607 ns.
    assign target_cycles = {1'b0, dead_time_clip} + BASE_CYCLES;
    // The first sample after opposite-off may arrive in less than one cycle.
    // Count target_cycles complete intervals after that sample, not N edges.
    assign wait_done     = (wait_cnt >= target_cycles);

    // The first two off samples are already spent filling u_off_history.
    // While it is clear, clamp the count at two. Advance from zero by one
    // on enable so a late enable still starts its own full interval.
    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            wait_cnt <= #UDLY '0;
        end else if (!enable_i) begin
            wait_cnt <= #UDLY '0;
        end else if (!off_qualified) begin
            wait_cnt <= #UDLY (wait_cnt == '0) ? 9'd1 : 9'd2;
        end else if (!timed_o && !wait_done) begin
            wait_cnt <= #UDLY wait_cnt + 1'b1;
        end else begin
            wait_cnt <= #UDLY wait_cnt;
        end
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            timed_o <= #UDLY 1'b0;
        end else if (!enable_i || !off_qualified) begin
            timed_o <= #UDLY 1'b0;
        end else begin
            timed_o <= #UDLY timed_o | wait_done;
        end
    end

endmodule
