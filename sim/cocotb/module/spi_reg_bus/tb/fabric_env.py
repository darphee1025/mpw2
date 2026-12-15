"""Reusable module verification fixtures, drivers and monitors."""
from cocotb.triggers import RisingEdge


async def monitor(dut, seen, violations):
    while True:
        await RisingEdge(dut.clk_i)
        if int(dut.req_o.value):
            assert int(dut.master_sel_o.value) == 1, "ILB master must drive reg_sel high"
            addr = int(dut.addr_o.value)
            selected = int(dut.selected_o.value)
            expected = 1 if addr <= 0x69 else 2 if addr <= 0x7f else 4
            translated = (int(dut.spec_addr_o.value) if expected == 1 else
                          int(dut.otp_addr_o.value) if expected == 2 else
                          int(dut.user_addr_o.value))
            expected_addr = addr - 0x6a if expected == 2 else addr - 0x80 if expected == 4 else addr
            if selected != expected or translated != expected_addr:
                violations.append((addr, selected, expected, translated, expected_addr))
            seen.add(addr)
