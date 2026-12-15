`timescale 1ns/1ps
module tb_otp_init_model;
    wire [7:0] q;
    wire vref, vpp, vrr;

    otp_model256x8 u_otp (
        .A    ( 8'h00 ),
        .CK   ( 1'b0  ),
        .D    ( 8'h00 ),
        .MR   ( 8'h00 ),
        .OE   ( 1'b1  ),
        .Q    ( q     ),
        .SEL  ( 1'b0  ),
        .WE   ( 1'b0  ),
        .VREF ( vref  ),
        .EHV  ( 1'b0  ),
        .VPP  ( vpp   ),
        .VRR  ( vrr   )
    );

    initial begin
        #1;
        if (u_otp.core.readMem(8'h00) !== 8'h00 ||
            u_otp.core.readMem(8'h01) !== 8'h01 ||
            u_otp.core.readMem(8'h70) !== 8'h88 ||
            u_otp.core.readMem(8'h71) !== 8'h1a ||
            u_otp.core.readMem(8'h72) !== 8'h69 ||
            u_otp.core.readMem(8'h79) !== 8'h1e ||
            u_otp.core.readMem(8'h7a) !== 8'h03 ||
            u_otp.core.readMem(8'h7c) !== 8'h62 ||
            u_otp.core.readMem(8'h7e) !== 8'h3d ||
            u_otp.core.readMem(8'h7f) !== 8'hea)
            $fatal(1, "OTP file contents were not loaded into the effective memory");
        u_otp.stuckAtZero(8'h01, 8'h01);
        if (u_otp.core.readMem(8'h01) !== 8'h00)
            $fatal(1, "error override was not applied");
        u_otp.cleanErr;
        if (u_otp.core.readMem(8'h01) !== 8'h01)
            $fatal(1, "clearing error override did not restore ROM value");
        u_otp.cleanRom;
        if (u_otp.core.readMem(8'h01) !== 8'h00)
            $fatal(1, "clearing ROM did not expose the clean OTP array");
        $display("PASS OTP addressed init file and overlay behavior");
        $finish;
    end
endmodule
