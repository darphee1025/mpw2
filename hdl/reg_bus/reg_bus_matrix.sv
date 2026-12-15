/*=====================================================================
Project    : ILB
File       : reg_bus_matrix.sv
Author     : dfxiao
Date       : 2026-11-10
Function   : Three-slave register bus address decoder
Description: Routes 00-69 to spec, 6a-7f to OTP, and 80-ff to user.
             OTP and user addresses are translated to bank-local offsets.
             Successful reads retain the response source.
=======================================================================*/
`timescale 1ns/10ps

module reg_bus_matrix #(
    parameter integer UDLY = 1
)(
    input  logic                                 clk_i    ,// from integration: register bus clock
    input  logic                                 rst_ni   ,// from integration: active-low reset
    reg_bus_if.slave                             upstream ,// from SPI: register bus master
    reg_bus_if.master                            spec_bus ,// to general register bank: local address
    reg_bus_if.master                            user_bus ,// to user bank: local offset
    reg_bus_if.master                            otp_bus  // to OTP bank: local offset
);


    localparam logic [7:0] REG_ADDR_BASE  = 8'h00;
    localparam logic [7:0] REG_ADDR_END   = 8'h69;
    localparam logic [7:0] OTP_ADDR_BASE  = 8'h6A;
    localparam logic [7:0] OTP_ADDR_END   = 8'h7f;
    localparam logic [7:0] USER_ADDR_BASE = 8'h80;
    localparam logic [7:0] USER_ADDR_END  = 8'hff;

    localparam logic [1:0] TARGET_NONE       = 2'd0;
    localparam logic [1:0] TARGET_REG_BANK   = 2'd1;
    localparam logic [1:0] TARGET_USER_BANK  = 2'd2;
    localparam logic [1:0] TARGET_OTP_BANK = 2'd3;

    logic [1:0] target;
    logic [1:0] response_target_q;
    logic       read_complete;

    always_comb begin
        if ((upstream.reg_addr >= REG_ADDR_BASE) && (upstream.reg_addr <= REG_ADDR_END )) begin
            target = TARGET_REG_BANK;
        end else if ((upstream.reg_addr >= USER_ADDR_BASE) && (upstream.reg_addr <= USER_ADDR_END )) begin
            target = TARGET_USER_BANK;
        end else if ((upstream.reg_addr >= OTP_ADDR_BASE) && (upstream.reg_addr <= OTP_ADDR_END )) begin
            target = TARGET_OTP_BANK;
        end else begin
            target = TARGET_NONE;
        end
    end

    assign spec_bus.reg_req   = upstream.reg_req;
    assign user_bus.reg_req   = upstream.reg_req;
    assign otp_bus.reg_req    = upstream.reg_req;
    assign spec_bus.reg_sel   = upstream.reg_sel && (target == TARGET_REG_BANK);
    assign user_bus.reg_sel   = upstream.reg_sel && (target == TARGET_USER_BANK);
    assign otp_bus.reg_sel    = upstream.reg_sel && (target == TARGET_OTP_BANK);
    assign spec_bus.reg_write = upstream.reg_write;
    assign user_bus.reg_write = upstream.reg_write;
    assign otp_bus.reg_write  = upstream.reg_write;
    assign spec_bus.reg_addr  = upstream.reg_addr;
    assign user_bus.reg_addr  = upstream.reg_addr - USER_ADDR_BASE;
    assign otp_bus.reg_addr   = upstream.reg_addr - OTP_ADDR_BASE;
    assign spec_bus.reg_wdata = upstream.reg_wdata;
    assign user_bus.reg_wdata = upstream.reg_wdata;
    assign otp_bus.reg_wdata  = upstream.reg_wdata;

    always_comb begin
        upstream.reg_ready = 1'b0;
        upstream.reg_error = 1'b0;
        if (upstream.reg_req && upstream.reg_sel) begin
            case (target)
                TARGET_REG_BANK: begin
                    upstream.reg_ready = spec_bus.reg_ready;
                    upstream.reg_error = spec_bus.reg_error;
                end
                TARGET_USER_BANK: begin
                    upstream.reg_ready = user_bus.reg_ready;
                    upstream.reg_error = user_bus.reg_error;
                end
                TARGET_OTP_BANK: begin
                    upstream.reg_ready = otp_bus.reg_ready;
                    upstream.reg_error = otp_bus.reg_error;
                end
                default: begin
                    upstream.reg_ready = 1'b1;
                    upstream.reg_error = 1'b1;
                end
            endcase
        end else begin
            upstream.reg_ready = 1'b0;
            upstream.reg_error = 1'b0;
        end
    end

    assign read_complete = upstream.reg_req && 
                           upstream.reg_sel && 
                           upstream.reg_ready && 
                          !upstream.reg_error && 
                          !upstream.reg_write;

    // Retain the last successful read's target through writes and errors.
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            response_target_q <= #UDLY TARGET_NONE;
        end else if (read_complete) begin
            response_target_q <= #UDLY target;
        end else begin
            response_target_q <= #UDLY response_target_q;
        end
    end

    always_comb begin
        case (response_target_q)
            TARGET_REG_BANK:   upstream.reg_rdata = spec_bus.reg_rdata;
            TARGET_USER_BANK:  upstream.reg_rdata = user_bus.reg_rdata;
            TARGET_OTP_BANK:   upstream.reg_rdata = otp_bus.reg_rdata;
            default:           upstream.reg_rdata = 8'h00;
        endcase
    end

`ifdef RTL_SIM
    initial begin
        if (( REG_ADDR_BASE  > REG_ADDR_END ) ||
            ( USER_ADDR_BASE > USER_ADDR_END ) ||
            ( OTP_ADDR_BASE > OTP_ADDR_END ) ||
            ((REG_ADDR_BASE <= USER_ADDR_END ) && (USER_ADDR_BASE <= REG_ADDR_END )) ||
            ((REG_ADDR_BASE <= OTP_ADDR_END ) && (OTP_ADDR_BASE <= REG_ADDR_END )) ||
            ((USER_ADDR_BASE <= OTP_ADDR_END ) && (OTP_ADDR_BASE <= USER_ADDR_END ))) begin
            $fatal(1, "reg_bus_matrix: invalid or overlapping address windows");
        end
    end
`endif
endmodule
