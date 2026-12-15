`ifdef FSDB_DUMP
module cocotb_fsdb_dump;
    initial begin
        $fsdbDumpfile("dump.fsdb");
        $fsdbDumpvars(0, `FSDB_TOP);
        $fsdbDumpMDA(0, `FSDB_TOP);
        $fsdbDumpSVA(0, `FSDB_TOP);
    end
endmodule
bind `FSDB_TOP cocotb_fsdb_dump u_cocotb_fsdb_dump();
`endif
