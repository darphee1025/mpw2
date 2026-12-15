/*=====================================================================
Project    : JWQ79803
File       : shoot_through_interlock.sv
Author     : dfxiao
Date       : 2026-07-15
Function   : Single half-bridge shoot-through interlock
Description: Decodes one active-low high-side input and one active-high
             low-side input. An illegal simultaneous turn-on request is
             blocked combinationally so protection does not depend on the
             28 MHz clock. The violation output feeds only the side-path
             diagnostic logic.
=======================================================================*/
`timescale 1ns/10ps

module shoot_through_interlock #(
    // Required project-wide timing parameter. This module is intentionally
    // pure combinational logic, so UDLY must not be used in the fast path.
    /* verilator lint_off UNUSEDPARAM */
    parameter integer UDLY = 1
    /* verilator lint_on UNUSEDPARAM */
) (
    input  logic                                 ih_n_i         ,// from half_bridge_path: active-low HS turn-on request
    input  logic                                 il_i           ,// from half_bridge_path: active-high LS turn-on request
    output logic                                 hs_req_o       ,// to half_bridge_path/monitor: decoded HS request level
    output logic                                 ls_req_o       ,// to half_bridge_path/monitor: decoded LS request level
    output logic                                 hs_safe_req_o  ,// to half_bridge_path fast path: interlocked HS request
    output logic                                 ls_safe_req_o  ,// to half_bridge_path fast path: interlocked LS request
    output logic                                 shoot_through_o // to half_bridge_path monitor: real-time violation level
);
    // External command polarity:
    //   IHx_N = 0 requests the high-side FET on.
    //   ILx   = 1 requests the low-side FET on.
    // These inputs are deliberately not registered. A 28 MHz register would
    // consume approximately 35.7 ns and would break the fast-path budget.
    assign hs_req_o = ~ih_n_i;
    assign ls_req_o = il_i   ;

    // Both requests active in one half bridge are illegal. This signal is a
    // real-time level for protection/diagnosis, not a sticky software flag.
    assign shoot_through_o = hs_req_o & ls_req_o;

    // Both safe requests become zero during shoot-through. Consequently the
    // downstream output equations force GH and GL off without a clock edge.
    assign hs_safe_req_o = hs_req_o & ~ls_req_o;
    assign ls_safe_req_o = ls_req_o & ~hs_req_o;

endmodule
