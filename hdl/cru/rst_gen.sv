/*=====================================================================
Project    : JWQ79803
File       : rst_gen.sv
Author     : dfxiao
Date       : 2026-07-13 09:13:15
Function   : Clock-domain reset generation
Description: Sequences register/system reset release after POR stability and
             synchronously releases resets in each generated clock domain.
=======================================================================*/
`timescale 1ns/10ps

module rst_gen #(
    parameter UDLY = 1
) (
    input  logic                                 osc_clk28_i  ,
    input  logic                                 osc_100k_i   ,
    input  logic                                 csa_clk_i    ,
    input  logic                                 sadc_clk_i   ,
    input  logic                                 dadc_clk_i   ,
    input  logic                                 por_n_i      ,
    input  logic                                 run_dig_i    ,
    input  logic                                 soft_reset_i ,
    input  logic                                 en_auto_cal_i,
    //reset output
    output logic                                 efuse_load   ,
    output logic                                 ref_rst_n_o  ,
    output logic                                 sys_rst_n_o  ,
    output logic                                 reg_rst_n_o  ,
    output logic                                 csa_rst_n_o  ,
    output logic                                 sadc_rst_n_o ,
    output logic                                 dadc_rst_n_o
);
    // ====================================================================
    // LOCALPARMA DESCRIPTION
    // ====================================================================
    typedef enum logic [2:0] {
        RST_IDLE = 3'b001,
        RST_HOLD = 3'b010,
        RST_NORM = 3'b100
    } state;
    // The state bits intentionally feed asynchronous assertion inputs of the
    // per-domain reset synchronizers; their deassertion remains clock-synchronous.
    /* verilator lint_off SYNCASYNCNET */
    state rst_cut_st, rst_nxt_st;
    /* verilator lint_on SYNCASYNCNET */

    localparam int unsigned          STAB_NUM   = 30                      ;
    localparam int unsigned          CNT_WIDTH  = $clog2(STAB_NUM)        ;
    localparam logic [CNT_WIDTH-1:0] STAB_COUNT = CNT_WIDTH'(STAB_NUM - 1);
    // ====================================================================
    // LOGIC DESCRIPTION
    // ====================================================================
    logic [CNT_WIDTH - 1 : 0] por_cnt     ;
    logic                     por_cnt_meet;

    // ====================================================================
    // FUNCTION LOGIC
    // ====================================================================
    assign por_cnt_meet = (por_cnt == STAB_COUNT);  //wait POR and clock stable
    always_ff @(posedge osc_clk28_i, negedge por_n_i) begin
        if (!por_n_i) por_cnt <= #UDLY '0;
        else if (por_cnt_meet) por_cnt <= #UDLY por_cnt;
        else por_cnt <= #UDLY por_cnt + 1'b1;
    end

    always_ff @(posedge osc_clk28_i, negedge por_n_i) begin : RST_FSM
        if (!por_n_i) rst_cut_st <= #UDLY RST_IDLE;
        else rst_cut_st <= #UDLY rst_nxt_st;
    end

    always_comb begin
        if (!run_dig_i || soft_reset_i) rst_nxt_st = RST_IDLE;  //cause run_dig_i == 1, should reset all
        else
            case (rst_cut_st)
                RST_IDLE: rst_nxt_st = por_cnt_meet ? RST_HOLD : RST_IDLE;
                RST_HOLD: rst_nxt_st = RST_NORM;
                RST_NORM: rst_nxt_st = RST_NORM;
                default:  rst_nxt_st = RST_IDLE;
            endcase
    end

    assign efuse_load = rst_cut_st == RST_HOLD;

    assign reg_rst_n_o = (rst_cut_st == RST_HOLD) || (rst_cut_st == RST_NORM);
    assign sys_rst_n_o = (rst_cut_st == RST_NORM)                            ;

    logic csa_rst_n_async;
    assign csa_rst_n_async = sys_rst_n_o && en_auto_cal_i;

    areset_srelease u_ref_rst_n (
        .clk_i        ( osc_100k_i  ),
        .rst_async_ni ( sys_rst_n_o ),
        .rst_sync_no  ( ref_rst_n_o )
    );

    areset_srelease u_csa_rst_n (
        .clk_i        ( csa_clk_i       ),
        .rst_async_ni ( csa_rst_n_async ),
        .rst_sync_no  ( csa_rst_n_o     )
    );

    areset_srelease u_sadc_rst_n (
        .clk_i        ( sadc_clk_i   ),
        .rst_async_ni ( sys_rst_n_o  ),
        .rst_sync_no  ( sadc_rst_n_o )
    );

    areset_srelease u_dadc_rst_n (
        .clk_i        ( dadc_clk_i   ),
        .rst_async_ni ( sys_rst_n_o  ),
        .rst_sync_no  ( dadc_rst_n_o )
    );

endmodule
