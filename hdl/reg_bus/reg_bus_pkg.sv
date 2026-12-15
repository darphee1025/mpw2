/*=====================================================================
Project    : ILB
File       : reg_bus_pkg.sv
Author     : dfxiao
Date       : 2026-10-25
Function   : ILB register bus shared package
Description: REGBUS-SPEC-001 v1.3 Appendix A: address/data widths, shared
             types, and idle snapshot constants. The constants carry no
             transaction protocol semantics.
=======================================================================*/
`timescale 1ns/10ps

package reg_bus_pkg;

    parameter int unsigned REG_ADDR_WIDTH = 8;
    parameter int unsigned REG_DATA_WIDTH = 8;

    typedef logic [REG_ADDR_WIDTH-1:0] reg_addr_t;
    typedef logic [REG_DATA_WIDTH-1:0] reg_data_t;

    typedef struct packed {
        logic      reg_req  ;
        logic      reg_sel  ;
        logic      reg_write;
        reg_addr_t reg_addr ;
        reg_data_t reg_wdata;
    } reg_bus_req_t;

    typedef struct packed {
        reg_data_t reg_rdata;
        logic      reg_ready;
        logic      reg_error;
    } reg_bus_rsp_t;

    localparam reg_bus_req_t REG_BUS_REQ_IDLE = '{reg_req: 1'b0, reg_sel: 1'b0, reg_write: 1'b0, reg_addr: '0, reg_wdata: '0};
    localparam reg_bus_rsp_t REG_BUS_RSP_IDLE = '{reg_rdata: '0, reg_ready: 1'b0, reg_error: 1'b0};

endpackage : reg_bus_pkg
