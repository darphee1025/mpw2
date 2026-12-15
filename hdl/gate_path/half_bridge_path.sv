/*=====================================================================
Project    : JWQ79803
File       : half_bridge_path.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : Single half-bridge digital gate path
Description: Combines immediate shoot-through protection, asynchronous
             command turn-off, shutdown masks and clocked dead-time
             qualification. Diagnostic observations are exported without
             adding logic to the GH/GL command path.
=======================================================================*/
`timescale 1ns/10ps

module half_bridge_path #(
    parameter integer UDLY = 1
) (
    input  logic                                 clk_i            ,// from gate_path: 28 MHz dead-time clock
    input  logic                                 rst_n_i          ,// from gate_path: active-low digital reset
    input  logic                                 ih_n_i           ,// from gate_path: one phase active-low HS command
    input  logic                                 il_i             ,// from gate_path: one phase active-high LS command
    input  logic                                 path_enable_i    ,// from gate_path: mode/ENA/INH/SOFF/HB combined allow
    input  logic                                 shutdown_hb_i    ,// planned from fault_manager: half-bridge shutdown
    input  logic                                 shutdown_hs_i    ,// planned from fault_manager: high-side shutdown
    input  logic                                 shutdown_ls_i    ,// planned from fault_manager: low-side shutdown
    input  logic                                 brake_hs_off_i   ,// from brake_ctrl: selected high side forced off
    input  logic                                 brake_ls_on_i    ,// from brake_ctrl: selected low side turn-on request
    input  logic [7:0]                           dt_hs_i          ,// from registers 0x0d[7:0] dths: LS-off to HS-on
    input  logic [7:0]                           dt_ls_i          ,// from registers 0x0e[7:0] dtls: HS-off to LS-on
    output logic                                 gh_o             ,// to gate_path: final protected high-side command
    output logic                                 gl_o             ,// to gate_path: final protected low-side command
    output logic                                 hs_req_o         ,// to gate_path monitor: decoded HS request level
    output logic                                 ls_req_o         ,// to gate_path monitor: decoded LS request level
    output logic                                 hs_dt_ready_o    ,// to gate_path monitor: HS dead-time ready level
    output logic                                 ls_dt_ready_o    ,// to gate_path monitor: LS dead-time ready level
    output logic                                 shoot_through_o  ,// to gate_path monitor: real-time double-on level
    output logic                                 hs_dt_violation_o,// to gate_path monitor: early HS request level
    output logic                                 ls_dt_violation_o // to gate_path monitor: early LS request level
);

    logic hs_safe_req ;
    logic ls_safe_req ;
    logic hs_allow    ;
    logic ls_allow    ;
    logic ih_n_request;
    logic il_request  ;

    // Per-side shutdown is kept separate so fault_manager can disable only
    // HS, only LS, or the complete half bridge. A low allow closes the gate
    // combinationally and also restarts that side's dead-time controller.
    assign hs_allow = path_enable_i & ~shutdown_hb_i & ~shutdown_hs_i;
    assign ls_allow = path_enable_i & ~shutdown_hb_i & ~shutdown_ls_i;
    // Brake has priority over normal commands but remains below every fault
    // inhibit because the final hs_allow/ls_allow terms cannot be overridden.
    assign ih_n_request = brake_hs_off_i ? 1'b1 : ih_n_i;
    assign il_request   = brake_ls_on_i ? 1'b1 : il_i   ;

    // The interlock is before dead-time qualification. Illegal simultaneous
    // requests therefore become both-off immediately and deterministically.
    shoot_through_interlock #(
        .UDLY ( UDLY )
    ) u_shoot_through_interlock (
        .ih_n_i          ( ih_n_request    ),
        .il_i            ( il_request      ),
        .hs_req_o        ( hs_req_o        ),
        .ls_req_o        ( ls_req_o        ),
        .hs_safe_req_o   ( hs_safe_req     ),
        .ls_safe_req_o   ( ls_safe_req     ),
        .shoot_through_o ( shoot_through_o )
    );

    // Dt_hs applies to LS-off -> HS-on. The controller observes final GL,
    // rather than raw IL, so shutdown and interlock behavior are included.
    dead_time_ctrl #(
        .UDLY ( UDLY )
    ) u_dead_time_ctrl_hs (
        .clk_i         ( clk_i         ),
        .rst_n_i       ( rst_n_i       ),
        .enable_i      ( hs_allow      ),
        .opposite_on_i ( gl_o          ),
        .dead_time_i   ( dt_hs_i       ),
        .ready_o       ( hs_dt_ready_o )
    );

    // Dt_ls applies to HS-off -> LS-on. Observing final GH guarantees that
    // the low side waits after every real digital high-side turn-off.
    dead_time_ctrl #(
        .UDLY ( UDLY )
    ) u_dead_time_ctrl_ls (
        .clk_i         ( clk_i         ),
        .rst_n_i       ( rst_n_i       ),
        .enable_i      ( ls_allow      ),
        .opposite_on_i ( gh_o          ),
        .dead_time_i   ( dt_ls_i       ),
        .ready_o       ( ls_dt_ready_o )
    );

    // Final fast-path priority is encoded by the AND terms:
    // reset/disable/shutdown -> shoot-through both-off -> dead-time -> on.
    // Removing any request or allow term turns the output off immediately;
    // only a turn-on depends on the clocked dead-time ready signal.
    assign gh_o = rst_n_i & hs_allow & hs_safe_req & hs_dt_ready_o;
    assign gl_o = rst_n_i & ls_allow & ls_safe_req & ls_dt_ready_o;

    // These are diagnostic levels only. They state that a valid one-sided
    // command arrived before its dead-time completed. Hardware has already
    // blocked the unsafe turn-on through hs_dt_ready_o/ls_dt_ready_o.
    assign hs_dt_violation_o = hs_allow & hs_safe_req & ~hs_dt_ready_o;
    assign ls_dt_violation_o = ls_allow & ls_safe_req & ~ls_dt_ready_o;

endmodule
