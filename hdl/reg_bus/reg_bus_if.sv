/*=====================================================================
Project    : ILB
File       : reg_bus_if.sv
Author     : dfxiao
Date       : 2026-10-25
Function   : ILB register bus interface
Description: REGBUS-SPEC-001 v1.3 Appendix B: request/response signals
             and master/slave/monitor modports. Directions are defined
             exclusively by the modport declarations.
=======================================================================*/
`timescale 1ns/10ps

interface reg_bus_if;

    import reg_bus_pkg::*;

    logic      reg_req;
    logic      reg_sel;
    logic      reg_write;
    reg_addr_t reg_addr;
    reg_data_t reg_wdata;
    reg_data_t reg_rdata;
    logic      reg_ready;
    logic      reg_error;

    modport master( output reg_req, output reg_sel, output reg_write, output reg_addr, output reg_wdata, input  reg_rdata, input  reg_ready, input  reg_error);
    modport slave(  input  reg_req, input  reg_sel, input  reg_write, input  reg_addr, input  reg_wdata, output reg_rdata, output reg_ready, output reg_error);
    modport monitor(input  reg_req, input  reg_sel, input  reg_write, input  reg_addr, input  reg_wdata, input  reg_rdata, input  reg_ready, input  reg_error);

endinterface : reg_bus_if
