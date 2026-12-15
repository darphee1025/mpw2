/*=====================================================================
Project    : ILB_OTP
File       : reg_bus_buffer_master.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : Internal buffer register bus master
Description: Holds one request until completion and retains its response.
             Samples read data after the slave's registered completion.
=======================================================================*/
`timescale 1ns/10ps

module reg_bus_buffer_master #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic                                 req_i                 ,// from reg_bus_reg_ctrl: request valid
    output logic                                 req_ready_o           ,// to reg_bus_reg_ctrl: request can be accepted
    input  logic                                 write_i               ,// from reg_bus_reg_ctrl: request direction
    input  logic [7:0]                           addr_i                ,// from reg_bus_reg_ctrl: buffer address
    input  logic [7:0]                           wdata_i               ,// from reg_bus_reg_ctrl: write data
    output logic                                 done_o                ,// to reg_bus_reg_ctrl: response valid
    input  logic                                 rsp_ready_i           ,// from reg_bus_reg_ctrl: response acceptance
    output logic                                 error_o               ,// to reg_bus_reg_ctrl: retained error
    output logic [7:0]                           rdata_o               ,// to reg_bus_reg_ctrl: retained read data
    reg_bus_if.master                            buf_bus                // internal buffer bus
);
    typedef enum logic [1:0] {IDLE, REQUEST, READ_CAPTURE, RESPONSE} state_t;
    state_t state_q, state_d;
    logic       write_q ;
    logic [7:0] addr_q  ;
    logic [7:0] wdata_q ;
    logic       error_q ;
    logic [7:0] rdata_q ;

    assign req_ready_o       = (state_q == IDLE)     ;
    assign done_o            = (state_q == RESPONSE) ;
    assign error_o           = error_q               ;
    assign rdata_o           = rdata_q               ;
    assign buf_bus.reg_req   = (state_q == REQUEST)  ;
    assign buf_bus.reg_sel   = (state_q == REQUEST)  ;
    assign buf_bus.reg_write = write_q               ;
    assign buf_bus.reg_addr  = addr_q                ;
    assign buf_bus.reg_wdata = wdata_q               ;

    // Track the transport handshake independently from OTP operation control.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            state_q <= #UDLY IDLE;
        end else begin
            state_q <= #UDLY state_d;
        end
    end
    always_comb begin
        state_d = state_q;
        case (state_q)
            IDLE: begin
                if (req_i) 
                    state_d = REQUEST;
                else 
                    state_d = IDLE;
            end
            REQUEST: begin
                if (buf_bus.reg_ready) begin
                    if ((!write_q) && (!buf_bus.reg_error)) 
                        state_d = READ_CAPTURE;
                    else 
                        state_d = RESPONSE;
                end else 
                    state_d = REQUEST;
            end
            READ_CAPTURE: state_d = RESPONSE;
            RESPONSE: begin
                if (rsp_ready_i) 
                    state_d = IDLE;
                else 
                    state_d = RESPONSE;
            end
            default: state_d = IDLE;
        endcase
    end
    // Retain each request field until the transaction has completed.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            write_q <= #UDLY 1'b0;
        end else if (req_i && req_ready_o) begin
            write_q <= #UDLY write_i;
        end
    end
    // Retain the address associated with the current access.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            addr_q <= #UDLY '0;
        end else if (req_i && req_ready_o) begin
            addr_q <= #UDLY addr_i;
        end
    end
    // Retain the requested data for the current access.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            wdata_q <= #UDLY '0;
        end else if (req_i && req_ready_o) begin
            wdata_q <= #UDLY wdata_i;
        end
    end
    // Preserve response status until the next transaction completes.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            error_q <= #UDLY 1'b0;
        end else if ((state_q == REQUEST) && buf_bus.reg_ready) begin
            error_q <= #UDLY buf_bus.reg_error;
        end
    end
    // The slave changes rdata at its completion edge; capture one cycle later.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            rdata_q <= #UDLY '0;
        end else if (state_q == READ_CAPTURE) begin
            rdata_q <= #UDLY buf_bus.reg_rdata;
        end
    end
endmodule
