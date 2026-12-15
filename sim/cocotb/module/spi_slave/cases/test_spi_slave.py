import json
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


from common.spi_module_bfm import (command, transfer, response_data, response_status,
    response_addr_low7, response_addr_crc3, response_crc_ok)


from tb.spi_env import pulse_monitor, clock_spi_bits, reset_dut






@cocotb.test()
async def test_spi_protocol_and_reg_bus(dut):
    dut._log.info("SPI VERIFY START: protocol, CRC, addressing, register bus, and timeout")
    dut._log.info("TEST STEP 1: reset DUT and initialize SPI/register-bus inputs")
    clock_task = cocotb.start_soon(Clock(dut.clk_i, 35.72, unit="ns").start())
    dut.rst_n_i.value = 0
    dut.csn_i.value = 1
    dut.sck_i.value = 0
    dut.mosi_i.value = 0
    dut.spi_crc4_sel_i.value = 0
    dut.frame_bit7_en_i.value = 0
    dut.page_sel_i.value = 0
    dut.device_status_i.value = 0
    dut.reg_error_i.value = 0
    dut.reg_ready_enable_i.value = 1
    await Timer(200, unit="ns")
    dut.rst_n_i.value = 1
    await Timer(150, unit="ns")

    pulse_names = [
        "frame_event_o", "frame_valid_o", "protocol_error_o",
        "err_spi_frame_set_o", "err_spi_crc_set_o", "err_spi_to_set_o",
        "spi_add_invalid_set_o", "rd_0x00_en_o",
    ]
    counts = {name: 0 for name in pulse_names}
    max_widths = {name: 0 for name in pulse_names}
    running = [True]
    monitor = cocotb.start_soon(pulse_monitor(dut, counts, running, max_widths))
    bins = {}

    # Single-address write/read behavior:
    #   Frame N   writes 0xA5 to address 0x12.
    #   Frame N+1 reads address 0x12; MISO still carries response N.
    #   Frame N+2 flushes the pipeline; MISO now carries read response N+1.
    dut._log.info("TEST STEP 2: single address write/read 0x12=0xA5 with N-1 response")
    await transfer(dut, command(1, 0x12, 0xA5))
    write_response = await transfer(dut, command(0, 0x12, 0))
    read_response = await transfer(dut, command(0, 0x01, 0))
    assert int(dut.memory[0x12].value) == 0xA5
    assert response_data(write_response) == 0xA5
    assert response_data(read_response) == 0xA5
    assert response_crc_ok(read_response, False)
    bins["crc3_pipelined_rw"] = True
    dut._log.info("RESULT: memory=0x%02X write_rsp=0x%02X read_rsp=0x%02X expected=0xA5", int(dut.memory[0x12].value), response_data(write_response), response_data(read_response))

    # Consecutive-address write/read behavior:
    #   - Each address is transferred in one complete 24-clock SPI frame.
    #   - CSN returns high between frames; there is no idle command frame.
    #   - Writes target 0x20..0x27 in ascending order with distinct data.
    #   - Reads target the same ascending addresses in consecutive frames.
    #   - Because responses are N-1 pipelined, the first read primes the
    #     pipeline, each following read returns the preceding address, and one
    #     final command flushes the last address response.
    sequential_addresses = list(range(0x20, 0x28))
    sequential_values = [0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88]
    dut._log.info(
        "TEST STEP 3: consecutive write/read: "
        + ", ".join(
            f"0x{address:02X}=0x{value:02X}"
            for address, value in zip(sequential_addresses, sequential_values)
        )
    )
    for address, value in zip(sequential_addresses, sequential_values):
        await transfer(dut, command(1, address, value))

    for address, expected in zip(sequential_addresses, sequential_values):
        assert int(dut.memory[address].value) == expected

    dut._log.info("Consecutive read: 0x20 through 0x27 with N-1 checking")
    await transfer(dut, command(0, sequential_addresses[0], 0))
    for index in range(1, len(sequential_addresses)):
        response = await transfer(
            dut,
            command(0, sequential_addresses[index], 0),
        )
        assert response_data(response) == sequential_values[index - 1]
        assert response_crc_ok(response, False)

    final_response = await transfer(dut, command(0, 0x01, 0))
    assert response_data(final_response) == sequential_values[-1]
    assert response_crc_ok(final_response, False)
    bins["consecutive_address_write_read"] = True
    dut._log.info("RESULT: consecutive addresses 0x20..0x27 matched expected values")

    # Direct address bit7 is independent of CRC selection.
    dut._log.info("TEST STEP 4: CRC3 direct address bit7 targets address 0x82")
    dut.frame_bit7_en_i.value = 1
    await transfer(dut, command(1, 0x02, 0xCC, direct_bit7=1))
    direct_response = await transfer(dut, command(0, 0x02, 0, direct_bit7=1))
    assert int(dut.memory[0x82].value) == 0xCC
    assert ((direct_response >> 3) & 1) == 1
    bins["crc3_direct_address"] = True
    dut._log.info("RESULT: memory[0x82]=0x%02X expected=0xCC", int(dut.memory[0x82].value))

    # CRC4 supports the same full address, while response bit3 belongs to CRC.
    dut._log.info("TEST STEP 5: CRC4 direct addressing targets address 0xA1")
    dut.spi_crc4_sel_i.value = 1
    await transfer(dut, command(1, 0x21, 0x3C, crc4_mode=True, direct_bit7=1))
    crc4_response = await transfer(
        dut, command(0, 0x21, 0, crc4_mode=True, direct_bit7=1)
    )
    assert int(dut.memory[0xA1].value) == 0x3C
    assert response_data(crc4_response) == 0x3C
    assert response_crc_ok(crc4_response, True)
    bins["crc4_direct_address"] = True
    dut._log.info("RESULT: memory[0xA1]=0x%02X response=0x%02X expected=0x3C", int(dut.memory[0xA1].value), response_data(crc4_response))

    # Software Page supplies addr[7] when direct mode is disabled.
    dut._log.info("TEST STEP 6: software page supplies address bit7, target=0x90")
    dut.frame_bit7_en_i.value = 0
    dut.page_sel_i.value = 1
    await transfer(dut, command(1, 0x10, 0x5A, crc4_mode=True))
    assert int(dut.memory[0x90].value) == 0x5A
    bins["software_page_address"] = True
    dut._log.info("RESULT: memory[0x90]=0x%02X expected=0x5A", int(dut.memory[0x90].value))

    # Mode inputs are snapshots; changing them mid-frame does not reinterpret it.
    dut._log.info("TEST STEP 7: mode inputs sampled at frame start")
    dut.page_sel_i.value = 0
    dut.spi_crc4_sel_i.value = 0
    dut.frame_bit7_en_i.value = 0
    await transfer(
        dut,
        command(1, 0x23, 0x6D),
        change_mode_at=8,
    )
    assert int(dut.memory[0x23].value) == 0x6D
    bins["mode_snapshot"] = True
    dut._log.info("RESULT: memory[0x23]=0x%02X expected=0x6D", int(dut.memory[0x23].value))

    # CRC and reserved errors never create register side effects.
    dut._log.info("TEST STEP 8: CRC error must pulse error and block register write")
    dut.spi_crc4_sel_i.value = 0
    dut.frame_bit7_en_i.value = 0
    before_crc_errors = counts["err_spi_crc_set_o"]
    await transfer(dut, command(1, 0x30, 0x77) ^ 1)
    assert int(dut.memory[0x30].value) == 0
    assert counts["err_spi_crc_set_o"] == before_crc_errors + 1
    bins["crc_error_isolation"] = True
    dut._log.info("RESULT: crc_error_count=%d memory[0x30]=0x%02X expected_increment=1,data=0", counts["err_spi_crc_set_o"], int(dut.memory[0x30].value))

    dut._log.info("TEST STEP 9: reserved-bit error must block register write")
    before_frame_errors = counts["err_spi_frame_set_o"]
    await transfer(dut, command(1, 0x31, 0x88, reserved=1))
    assert int(dut.memory[0x31].value) == 0
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 1
    bins["reserved_error_isolation"] = True

    # Short and long frames are rejected before entering the command FIFO.
    dut._log.info("TEST STEP 10: reject short (8-clock) and long (25-clock) frames")
    before_frame_errors = counts["err_spi_frame_set_o"]
    await transfer(dut, command(1, 0x32, 0x99), clocks=8)
    await transfer(dut, command(1, 0x33, 0xAA), clocks=25)
    assert int(dut.memory[0x32].value) == 0
    assert int(dut.memory[0x33].value) == 0
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 2
    bins["exact_24_clock_frame"] = True
    dut._log.info("RESULT: frame_error_delta=%d expected=2", counts["err_spi_frame_set_o"] - before_frame_errors)

    # req/write/addr/wdata remain stable until ready is asserted.
    dut._log.info("TEST STEP 11: register request remains stable through wait states")
    dut.reg_ready_enable_i.value = 0
    await transfer(dut, command(1, 0x34, 0xB4))
    assert int(dut.reg_req_o.value) == 1
    held = (
        int(dut.reg_write_o.value),
        int(dut.reg_addr_o.value),
        int(dut.reg_wdata_o.value),
    )
    for _ in range(5):
        await RisingEdge(dut.clk_i)
        assert int(dut.reg_req_o.value) == 1
        assert held == (
            int(dut.reg_write_o.value),
            int(dut.reg_addr_o.value),
            int(dut.reg_wdata_o.value),
        )
    dut.reg_ready_enable_i.value = 1
    await Timer(200, unit="ns")
    assert int(dut.memory[0x34].value) == 0xB4
    bins["reg_bus_wait_state"] = True
    dut._log.info("RESULT: held request addr=0x%02X data=0x%02X, memory=0x%02X", held[1], held[2], int(dut.memory[0x34].value))

    # A completed bus error is reported and cannot write memory.
    dut._log.info("TEST STEP 12: register bus error must block memory update")
    before_bus_errors = counts["spi_add_invalid_set_o"]
    dut.reg_error_i.value = 1
    await transfer(dut, command(1, 0x35, 0xC5))
    dut.reg_error_i.value = 0
    assert int(dut.memory[0x35].value) == 0
    assert counts["spi_add_invalid_set_o"] == before_bus_errors + 1
    bins["reg_bus_error"] = True
    dut._log.info("RESULT: bus_error_delta=%d memory[0x35]=0x%02X expected=1,0", counts["spi_add_invalid_set_o"] - before_bus_errors, int(dut.memory[0x35].value))

    # Only a successful address-zero read services the WWD.
    dut._log.info("TEST STEP 13: successful address-zero read emits WWD service pulse")
    before_service = counts["rd_0x00_en_o"]
    await transfer(dut, command(0, 0x00, 0))
    assert counts["rd_0x00_en_o"] == before_service + 1
    bins["wwd_service_qualification"] = True
    dut._log.info("RESULT: WWD service pulse delta=%d expected=1", counts["rd_0x00_en_o"] - before_service)

    # Timeout produces one set pulse during one overlong CSN-low interval.
    dut._log.info("TEST STEP 14: overlong CSN-low interval emits one timeout pulse")
    before_timeout = counts["err_spi_to_set_o"]
    dut.csn_i.value = 0
    await Timer(4200, unit="ns")
    assert counts["err_spi_to_set_o"] == before_timeout + 1
    dut.csn_i.value = 1
    await Timer(500, unit="ns")
    bins["timeout_single_pulse"] = True
    dut._log.info("RESULT: timeout pulse delta=%d expected=1", counts["err_spi_to_set_o"] - before_timeout)

    # Even an exactly 24-clock frame is poisoned when its duration times out.
    dut._log.info("TEST STEP 15: timed-out 24-clock frame must not access bus")
    before_timeout = counts["err_spi_to_set_o"]
    await transfer(
        dut,
        command(1, 0x36, 0xD6),
        half_period_ns=100,
    )
    assert counts["err_spi_to_set_o"] == before_timeout + 1
    assert int(dut.memory[0x36].value) == 0
    bins["timeout_blocks_bus"] = True
    dut._log.info("RESULT: timeout delta=%d memory[0x36]=0x%02X expected=1,0", counts["err_spi_to_set_o"] - before_timeout, int(dut.memory[0x36].value))

    # CRC4 has independent CRC width and reserved-bit ownership.
    dut._log.info("TEST STEP 16: CRC4 CRC/reserved errors block bus and set the correct events")
    dut.spi_crc4_sel_i.value = 1
    dut.frame_bit7_en_i.value = 1
    before_crc_errors = counts["err_spi_crc_set_o"]
    before_frame_errors = counts["err_spi_frame_set_o"]
    await transfer(dut, command(1, 0x37, 0xE7, crc4_mode=True) ^ 1)
    await transfer(dut, command(1, 0x38, 0xE8, crc4_mode=True, reserved=1))
    assert int(dut.memory[0x37].value) == 0
    assert int(dut.memory[0x38].value) == 0
    assert counts["err_spi_crc_set_o"] == before_crc_errors + 1
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 1
    bins["crc4_error_isolation"] = True
    bins["crc4_reserved_isolation"] = True

    # Status, address and data must be frozen into one internally consistent response.
    dut._log.info("TEST STEP 17: response status/address/data fields and CRC3 address bit7")
    dut.spi_crc4_sel_i.value = 0
    dut.frame_bit7_en_i.value = 1
    dut.device_status_i.value = 0b10101
    dut.memory[0x80].value = 0x5C
    await transfer(dut, command(0, 0x00, 0, direct_bit7=1))
    status_response = await transfer(dut, command(0, 0x01, 0))
    assert response_status(status_response) == 0b10101
    assert response_addr_crc3(status_response) == 0x80
    assert response_data(status_response) == 0x5C
    assert response_crc_ok(status_response, False)
    bins["response_status_snapshot"] = True
    bins["response_crc3_full_address"] = True
    dut.device_status_i.value = 0

    # Bus-error response must carry error status, zero data and a valid response CRC.
    dut._log.info("TEST STEP 18: bus-error response content is error-status + address + zero data")
    dut.reg_error_i.value = 1
    await transfer(dut, command(0, 0x39, 0))
    dut.reg_error_i.value = 0
    error_response = await transfer(dut, command(0, 0x01, 0))
    assert response_status(error_response) & 0b01000
    assert response_addr_low7(error_response) == 0x39
    assert response_data(error_response) == 0
    assert response_crc_ok(error_response, False)
    bins["bus_error_response_fields"] = True

    # WWD service is a strict successful-read-only qualification.
    dut._log.info("TEST STEP 19: WWD negative qualification cases")
    service_base = counts["rd_0x00_en_o"]
    await transfer(dut, command(1, 0x00, 0x12))
    await transfer(dut, command(0, 0x01, 0))
    await transfer(dut, command(0, 0x00, 0) ^ 1)
    dut.reg_error_i.value = 1
    await transfer(dut, command(0, 0x00, 0))
    dut.reg_error_i.value = 0
    assert counts["rd_0x00_en_o"] == service_base
    bins["wwd_service_negative_cases"] = True

    # Read data may change while ready is low; sampling occurs only at completion.
    dut._log.info("TEST STEP 20: read wait-state holds request and samples rdata at ready")
    dut.memory[0x3A].value = 0x11
    dut.reg_ready_enable_i.value = 0
    await transfer(dut, command(0, 0x3A, 0))
    assert int(dut.reg_req_o.value) == 1
    held_read = (int(dut.reg_write_o.value), int(dut.reg_addr_o.value))
    assert held_read == (0, 0x3A)
    dut.memory[0x3A].value = 0xA6
    await RisingEdge(dut.clk_i)
    assert int(dut.reg_req_o.value) == 1
    dut.reg_ready_enable_i.value = 1
    await Timer(150, unit="ns")
    read_wait_response = await transfer(dut, command(0, 0x01, 0))
    assert response_data(read_wait_response) == 0xA6
    bins["reg_bus_read_wait_and_sample"] = True

    # error without ready must not complete; ready+error completes exactly once.
    dut._log.info("TEST STEP 21: reg_bus.error is sampled only with ready")
    before_bus_errors = counts["spi_add_invalid_set_o"]
    dut.reg_ready_enable_i.value = 0
    dut.reg_error_i.value = 1
    await transfer(dut, command(1, 0x3B, 0xB7))
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    assert int(dut.reg_req_o.value) == 1
    assert counts["spi_add_invalid_set_o"] == before_bus_errors
    dut.reg_ready_enable_i.value = 1
    await Timer(150, unit="ns")
    assert counts["spi_add_invalid_set_o"] == before_bus_errors + 1
    assert int(dut.memory[0x3B].value) == 0
    dut.reg_error_i.value = 0
    bins["reg_bus_error_requires_ready"] = True

    # A partial frame interrupted by reset must not survive or create side effects.
    dut._log.info("TEST STEP 22: asynchronous reset during an active frame")
    await reset_dut(dut)
    frame_errors_before_reset = counts["err_spi_frame_set_o"]
    partial = command(1, 0x3C, 0xC8)
    dut.csn_i.value = 0
    await Timer(40, unit="ns")
    await clock_spi_bits(dut, partial, 8)
    assert int(dut.rx_bit_count_o.value) == 8
    dut.rst_n_i.value = 0
    await Timer(40, unit="ns")
    assert int(dut.rx_bit_count_o.value) == 0
    assert int(dut.reg_req_o.value) == 0
    dut.csn_i.value = 1
    await Timer(20, unit="ns")
    dut.rst_n_i.value = 1
    await Timer(200, unit="ns")
    assert int(dut.memory[0x3C].value) == 0
    assert counts["err_spi_frame_set_o"] == frame_errors_before_reset
    bins["reset_aborts_partial_frame"] = True

    # Reset must also terminate a held register-bus request.
    dut._log.info("TEST STEP 23: reset terminates BUS_ACCESS wait state")
    dut.reg_ready_enable_i.value = 0
    await transfer(dut, command(1, 0x3D, 0xD9))
    assert int(dut.reg_req_o.value) == 1
    dut.rst_n_i.value = 0
    await Timer(50, unit="ns")
    assert int(dut.reg_req_o.value) == 0
    dut.csn_i.value = 1
    dut.rst_n_i.value = 1
    dut.reg_ready_enable_i.value = 1
    await Timer(200, unit="ns")
    assert int(dut.memory[0x3D].value) == 0
    bins["reset_aborts_reg_bus_wait"] = True

    # MISO bit23 is pre-driven and the next bit changes only after a falling edge.
    dut._log.info("TEST STEP 24: MISO predrive, falling-edge advance and CSN idle clamp")
    dut.memory[0x3E].value = 0x96
    await transfer(dut, command(0, 0x3E, 0))
    await Timer(100, unit="ns")
    expected_frame = int(dut.response_mailbox_o.value)
    dut.csn_i.value = 0
    await Timer(40, unit="ns")
    assert int(dut.tx_frame_o.value) == expected_frame
    assert int(dut.miso_o.value) == ((expected_frame >> 23) & 1)
    dut.mosi_i.value = 0
    dut.sck_i.value = 1
    await Timer(30, unit="ns")
    assert int(dut.miso_o.value) == ((expected_frame >> 23) & 1)
    dut.sck_i.value = 0
    await Timer(10, unit="ns")
    assert int(dut.miso_o.value) == ((expected_frame >> 22) & 1)
    dut.csn_i.value = 1
    # Allow the CSN-domain frame-close event to traverse the clk_i synchronizer
    # before the next test snapshots the accumulated frame-error count.
    await Timer(200, unit="ns")
    assert int(dut.miso_o.value) == 0
    bins["miso_edge_and_idle_behavior"] = True

    # Exact-length boundary set: 0/1/23/63 are invalid; 24 was covered above.
    dut._log.info("TEST STEP 25: frame length boundaries 0, 1, 23 and 63 clocks")
    before_frame_errors = counts["err_spi_frame_set_o"]
    for clocks in (0, 1, 23, 63):
        half_period_ns = 20 if clocks == 63 else 50
        await transfer(
            dut,
            command(1, 0x3F, clocks),
            clocks=clocks,
            half_period_ns=half_period_ns,
        )
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 4
    assert int(dut.memory[0x3F].value) == 0
    bins["frame_length_boundaries"] = True

    # Address boundaries exercise both direct address halves.
    dut._log.info("TEST STEP 26: full address boundaries 0x00, 0x7F, 0x80 and 0xFF")
    dut.frame_bit7_en_i.value = 1
    for address, value in ((0x00, 0x10), (0x7F, 0x7F), (0x80, 0x80), (0xFF, 0xF0)):
        await transfer(
            dut,
            command(1, address & 0x7F, value, direct_bit7=(address >> 7) & 1),
        )
    for address, value in ((0x00, 0x10), (0x7F, 0x7F), (0x80, 0x80), (0xFF, 0xF0)):
        assert int(dut.memory[address].value) == value
    bins["full_address_boundaries"] = True

    # Timeout must remain single-shot while CSN is low, rearm after CSN high,
    # and suppress the closing short-frame error for the poisoned transaction.
    dut._log.info("TEST STEP 27: timeout single-shot, rearm and no duplicate frame error")
    before_timeout = counts["err_spi_to_set_o"]
    before_frame_errors = counts["err_spi_frame_set_o"]
    dut.csn_i.value = 0
    await Timer(5000, unit="ns")
    timeout_after_first_window = counts["err_spi_to_set_o"]
    await Timer(5000, unit="ns")
    assert timeout_after_first_window == before_timeout + 1
    assert counts["err_spi_to_set_o"] == before_timeout + 1
    await clock_spi_bits(dut, command(1, 0x40, 0x40), 8)
    dut.csn_i.value = 1
    await Timer(500, unit="ns")
    assert counts["err_spi_frame_set_o"] == before_frame_errors
    dut.csn_i.value = 0
    await Timer(5000, unit="ns")
    dut.csn_i.value = 1
    await Timer(500, unit="ns")
    assert counts["err_spi_to_set_o"] == before_timeout + 2
    bins["timeout_single_shot_rearm"] = True
    bins["timeout_suppresses_duplicate_frame_error"] = True

    # Fill the depth-4 command FIFO while clk_i is paused, reject the fifth
    # frame, then restart clk_i and prove ordered recovery of accepted frames.
    dut._log.info("TEST STEP 28: FIFO full rejection, depth/wrap pressure and recovery")
    before_frame_errors = counts["err_spi_frame_set_o"]
    clock_task.cancel()
    await Timer(100, unit="ns")
    fifo_frames = [(0x41 + index, 0x51 + index) for index in range(5)]
    for address, value in fifo_frames:
        await transfer(dut, command(1, address, value))
    assert int(dut.command_full_o.value) == 1
    clock_task = cocotb.start_soon(Clock(dut.clk_i, 35.72, unit="ns").start())
    await Timer(1500, unit="ns")
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 1
    for address, value in fifo_frames[:4]:
        assert int(dut.memory[address].value) == value
    assert int(dut.memory[fifo_frames[4][0]].value) == 0
    # Both read-pointer synchronizer stages and wr_full_o advance only on CSN
    # rising edges.  Exercise the documented source-domain recovery latency,
    # then prove that the next qualified frame is accepted.
    for _ in range(3):
        await transfer(dut, 0, clocks=0)
    await transfer(dut, command(1, 0x46, 0x66))
    assert int(dut.memory[0x46].value) == 0x66
    assert counts["err_spi_frame_set_o"] == before_frame_errors + 4
    bins["fifo_full_reject_and_recover"] = True
    bins["fifo_order_and_depth"] = True

    # All exported sideband events are specified as one-clk pulses.
    dut._log.info("TEST STEP 29: all observed sideband events are one clk_i cycle wide")
    await Timer(200, unit="ns")
    assert all(width <= 1 for width in max_widths.values()), max_widths
    bins["sideband_single_cycle_pulses"] = True

    running[0] = False
    await RisingEdge(dut.clk_i)
    monitor.cancel()

    assert all(bins.values())
    out = Path("results")
    out.mkdir(exist_ok=True)
    coverage = {"hit": len(bins), "total": len(bins), "bins": bins}
    (out / "coverage.json").write_text(json.dumps(coverage, indent=2))
    rows = "\n".join(f"| {name} | PASS |" for name in bins)
    (out / "coverage.md").write_text(
        f"# SPI coverage\n\nHit: {len(bins)}/{len(bins)}\n\n"
        "| Bin | Result |\n|---|---|\n" + rows + "\n"
    )
    dut._log.info("SPI VERIFY COMPLETE: coverage=%d/%d, artifacts=results", len(bins), len(bins))
