/*=====================================================================
Project    : ILB_OTP
File       : reg_bus_otp_buffer.sv
Author     : dfxiao
Date       : 2026-12-08
Function   : Raw OTP shadow buffer and register bus slave
Description: Stores the selected first page and an optional second page.
             Hardware LOAD and software accesses are mutually exclusive.
=======================================================================*/
`timescale 1ns/10ps

module reg_bus_otp_buffer #(
    parameter integer UDLY               = 1   ,
    parameter logic   PAGE_ALL           = 1'b0
)(
    input  logic                                 clk_i                 ,// from otp_top: system clock
    input  logic                                 por_ni                ,// from otp_top: active-low reset
    input  logic                                 load_busy_i           ,// from otp_marco_fsm or reg_bus_buffer_master: LOAD owns the buffer
    input  logic                                 load_we_i             ,// from otp_marco_fsm or reg_bus_buffer_master: accepted LOAD byte
    input  logic [7:0]                           load_addr_i           ,// from otp_marco_fsm or reg_bus_buffer_master: buffer index
    input  logic [7:0]                           load_data_i           ,// from otp_marco_fsm or reg_bus_buffer_master: LOAD data
    input  logic                                 page_all_i            ,// from otp_marco_fsm or reg_bus_buffer_master: current page configuration
    output logic                                 sw_update_o           ,// to otp_ecc_crc and otp_marco_fsm: successful software write event
    output logic [7:0]                           raw_o [0:(PAGE_ALL ? 256 : 128)-1] ,// to otp_ecc_crc: raw bytes by buffer address
    reg_bus_if.slave                             buf_bus                // independent 8-bit buffer bus
);
    localparam integer RAW_INDEX_W = PAGE_ALL ? 8 : 7;

    logic [7:0] base [0:127];
    logic       bus_active_q  ;
    logic [7:0] rdata_q       ;
    logic       address_valid ;
    logic       request       ;
    logic       write_commit  ;
    logic       read_commit   ;

    // Enable protocol responses after the first released clock edge.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            bus_active_q <= #UDLY 1'b0;
        end else begin
            bus_active_q <= #UDLY 1'b1;
        end
    end

    assign address_valid     = (buf_bus.reg_addr < 8'h80) || (PAGE_ALL && page_all_i && (buf_bus.reg_addr > 8'h80));
    assign request           =  buf_bus.reg_req && buf_bus.reg_sel && bus_active_q ;
    assign buf_bus.reg_ready =  request;
    assign buf_bus.reg_error =  request && ((!address_valid) || load_busy_i || load_we_i ||
                               (buf_bus.reg_write && (buf_bus.reg_addr == 8'h00)));
    assign write_commit      =  request && buf_bus.reg_ready && (!buf_bus.reg_error) && buf_bus.reg_write    ;
    assign read_commit       =  request && buf_bus.reg_ready && (!buf_bus.reg_error) && (!buf_bus.reg_write) ;
    assign sw_update_o       =  write_commit;
    assign buf_bus.reg_rdata =  rdata_q;

    // Register data on the successful read completion edge.
    always_ff @(posedge clk_i or negedge por_ni) begin
        if (!por_ni) begin
            rdata_q <= #UDLY 8'h00;
        end else if (read_commit) begin
            rdata_q <= #UDLY raw_o[buf_bus.reg_addr[RAW_INDEX_W-1:0]];
        end
    end

    generate
        for (genvar i = 0; i < 128; i = i + 1) begin : g_base
            wire hw_write = load_we_i && (load_addr_i == 8'(i));
            wire sw_write = write_commit && (buf_bus.reg_addr == 8'(i));
            // Each byte has one write owner; LOAD owns the buffer when busy.
            always_ff @(posedge clk_i or negedge por_ni) begin
                if (!por_ni) begin
                    base[i] <= #UDLY 8'h00;
                end else if (hw_write) begin
                    base[i] <= #UDLY load_data_i;
                end else if (sw_write) begin
                    base[i] <= #UDLY buf_bus.reg_wdata;
                end
            end
            assign raw_o[i] = base[i];
        end
        if (PAGE_ALL) begin : g_page2
            assign raw_o[128] = 8'h00;
            for (genvar i = 129; i < 256; i = i + 1) begin : g_byte
                logic [7:0] data_q ;
                wire hw_write = load_we_i && (load_addr_i == 8'(i));
                wire sw_write = write_commit && (buf_bus.reg_addr == 8'(i));
                // Optional second-page storage is eliminated when disabled.
                always_ff @(posedge clk_i or negedge por_ni) begin
                    if (!por_ni) begin
                        data_q <= #UDLY 8'h00;
                    end else if (hw_write) begin
                        data_q <= #UDLY load_data_i;
                    end else if (sw_write) begin
                        data_q <= #UDLY buf_bus.reg_wdata;
                    end
                end
                assign raw_o[i] = data_q;
            end
        end
    endgenerate
endmodule
