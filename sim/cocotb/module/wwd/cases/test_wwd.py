"""WWD independent specification-driven checks; 100 cycles/ms except production case."""
import json
import random
import uuid
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer

PERIOD_MS = (1, 2, 5, 10)
RATIOS = (50, 60, 70, 75, 80, 90, 92, 95)
RUN_ID = uuid.uuid4().hex
COV_DIR = Path('results/runs') / RUN_ID


def mark(case, bins):
    COV_DIR.mkdir(parents=True, exist_ok=True)
    (COV_DIR / f'{case}.json').write_text(json.dumps(bins, indent=2))


from tb.wwd_env import outputs, start, reset, tick, configure, advance












@cocotb.test()
async def test_window_boundaries(d):
    await start(d)
    tested = 0
    for period, ms in enumerate(PERIOD_MS):
        total = 100 * ms
        for ratio, pct in enumerate(RATIOS):
            closed = total * pct // 100
            # Exactly one cycle before the first open cycle: rejected.
            await configure(d, period, ratio, count=7)
            await advance(d, closed - 2)
            before, after = await tick(d, service_i=1)
            assert (before['error_pulse_o'], before['ok_pulse_o'], after['loop_o']) == (1, 0, 2), f'locked P={total} ratio={pct} boundary={closed} {before} {after}'
            # The first open cycle: accepted; no prior error.
            await configure(d, period, ratio, count=7)
            await advance(d, closed - 1)
            before, after = await tick(d, service_i=1)
            assert (before['error_pulse_o'], before['ok_pulse_o'], after['loop_o']) == (0, 1, 0), f'open P={total} ratio={pct} boundary={closed} {before} {after}'
            # Service on final period cycle is accepted, without timeout.
            await configure(d, period, ratio, count=7)
            await advance(d, total - 2)
            before, after = await tick(d, service_i=1)
            assert (before['ok_pulse_o'], before['timeout_pulse_o'], after['loop_o']) == (1, 0, 0), f'last P={total} ratio={pct} {before} {after}'
            tested += 1
        d._log.info('period=%d scaled cycles: all 8 ratios, locked/open/last boundaries passed', total)
    mark('test_window_boundaries', {'4_periods_x_8_ratios_x_3_edges': tested == 32})


@cocotb.test()
async def test_timeout_and_priority(d):
    await start(d)
    for period, ms in enumerate(PERIOD_MS):
        total = 100 * ms
        await configure(d, period=period, ratio=5, count=7)
        await advance(d, total - 2)
        pre, post = await tick(d)
        assert pre['timeout_pulse_o'] == 1 and pre['error_pulse_o'] == 1 and post['loop_o'] == 2 and post['error_o'] == 1, f'period timeout {total}: {pre} {post}'
        pre2, post2 = await tick(d)
        assert pre2['timeout_pulse_o'] == 0 and post2['loop_o'] == 2, f'timeout repeated {pre2} {post2}'
        d._log.info('timeout period=%d cycles expected loop=2 actual=%d', total, post['loop_o'])
    mark('test_timeout_and_priority', {'four_period_timeout': True, 'timeout_is_one_cycle': True})


@cocotb.test()
async def test_fault_recovery(d):
    await start(d)
    for count in range(8):
        limit = 2 * (count + 1)
        await configure(d, period=3, ratio=7, count=count)
        for n in range(1, count + 2):
            pre, post = await tick(d, service_i=1)
            assert post['loop_o'] == 2*n and post['error_o'] == 1, f'threshold={limit} error #{n} {post}'
            assert pre['fault_pulse_o'] == int(n == count + 1), f'fault set at {limit}, n={n}: {pre}'
            assert post['fault_o'] == int(n == count + 1), f'fault threshold {limit}: {post}'
            await tick(d, service_i=0)
        # Prevent implicit repeated service and open bypass; correct service recovers by one.
        await tick(d, service_i=0, always_open_i=1)
        pre, post = await tick(d, service_i=1)
        assert pre['ok_pulse_o'] == 1 and post['error_o'] == 0 and post['loop_o'] == limit-1 and post['fault_o'] == 0, f'recovery limit={limit}: {post}'
        for _ in range(limit + 1):
            await tick(d, service_i=0)
            await tick(d, service_i=1)
        assert outputs(d)['loop_o'] == 0, 'loop counter underflowed'
        d._log.info('threshold=%d: +2 to fault, correct service clears first error and subtracts one, saturates at zero', limit)
    mark('test_fault_recovery', {'all_8_thresholds': True, 'fault_set_pulse': True, 'correct_service_recovers': True, 'saturates_at_zero': True})


@cocotb.test()
async def test_configuration_commit(d):
    await start(d)
    await configure(d, period=0, ratio=0, count=7)
    await advance(d, 19)  # elapsed 20/100, still closed in original configuration
    await tick(d, period_i=3, ratio_i=7, count_i=0)
    await advance(d, 28)
    pre, post = await tick(d, service_i=1)
    assert pre['error_pulse_o'] == 1 and post['loop_o'] == 2, f'config changed in-flight: {pre} {post}'
    # Bad service is still a commit boundary for the current RTL; verify that
    # the newly selected 1000-cycle/95% window is active on the next interval.
    await tick(d, service_i=0)
    await advance(d, 99)
    assert outputs(d)['loop_o'] == 2, 'period changed before/after commit incorrectly'
    pre, post = await tick(d, service_i=1)
    assert pre['error_pulse_o'] == 1 and post['loop_o'] == 2 and post['fault_o'] == 1, f'new threshold not active: {pre} {post}'
    d._log.info('configuration stable until service, then committed atomically (including bad service)')
    mark('test_configuration_commit', {'no_midperiod_reconfiguration': True, 'bad_service_commits': True, 'threshold_clip': True})


@cocotb.test()
async def test_interval_counter(d):
    await start(d)
    await configure(d, period=3, ratio=0, count=7, always_open=1)
    await advance(d, 300)
    before, after = await tick(d, service_i=1)
    snapshot = after['cc_low_o'] | (after['cc_mid_o'] << 8) | (after['cc_high_o'] << 16)
    assert before['ok_pulse_o'] == 1 and snapshot == 301, f'expected 301 clock cycles, got {snapshot}'
    await tick(d, service_i=0, always_open_i=0)
    before, after = await tick(d, service_i=1)
    snapshot_after = after['cc_low_o'] | (after['cc_mid_o'] << 8) | (after['cc_high_o'] << 16)
    assert before['error_pulse_o'] == 1 and snapshot_after == snapshot, f'bad service changed captured count {snapshot_after}'
    d._log.info('good service captured %d cycles; bad service held that result', snapshot)
    mark('test_interval_counter', {'24bit_snapshot_crosses_byte': True, 'bad_service_preserves_snapshot': True})


@cocotb.test()
async def test_disable_reset_and_reenable(d):
    await start(d)
    await configure(d, period=0, ratio=0, count=7)
    pre, post = await tick(d, service_i=1)
    assert post['loop_o'] == 2 and post['error_o'] == 1
    pre, post = await tick(d, enable_i=0, service_i=0)
    assert post['error_o'] == 0 and post['fault_o'] == 0, f'disable failed to clear error/mask fault {post}'
    # Characterize actual loop retention; specification has no disable contract.
    assert post['loop_o'] == 2
    pre, post = await tick(d, enable_i=1)
    assert post['loop_o'] == 2, f're-enable did not retain loop count {post}'
    await reset(d)
    assert outputs(d)['loop_o'] == 0 and outputs(d)['error_o'] == 0, 'reset did not clear'
    # Characterize behavior at the fault threshold across disable/re-enable.
    await configure(d, period=0, ratio=0, count=0)
    _, post = await tick(d, service_i=1)
    assert post['loop_o'] == 2 and post['fault_o'] == 1
    _, post = await tick(d, enable_i=0, service_i=0)
    assert post['loop_o'] == 2 and post['fault_o'] == 0
    _, post = await tick(d, enable_i=1)
    assert post['loop_o'] == 2 and post['fault_o'] == 1, f'fault did not return on re-enable: {post}'
    d._log.info('disable clears error and masks fault but retains loop count; reset clears count')
    mark('test_disable_reset_and_reenable', {'disable_masks_fault': True, 'reenable_retains_loop_characterized': True, 'reset_clears_state': True})


@cocotb.test()
async def test_production_periods(d):
    await start(d)
    # Exercise all four real clock-count settings; no time acceleration.
    for period, ms in enumerate(PERIOD_MS):
        await reset(d)
        await tick(d, period_i=period, ratio_i=5, count_i=7)
        await tick(d, enable_i=1)
        cycles = 28_000 * ms
        for _ in range(cycles - 2):
            await RisingEdge(d.clk_i)
        await FallingEdge(d.clk_i)
        await Timer(2, unit='ns')
        assert int(d.prod_timeout_o.value) == 1, f'production {ms}ms timeout not asserted at count {cycles-1}'
        await RisingEdge(d.clk_i)
        await Timer(2, unit='ns')
        assert int(d.prod_loop_o.value) == 2 and int(d.prod_error_o.value) == 1, f'production {ms}ms timeout result mismatch'
        d._log.info('production period %d ms: timeout at %d cycles, loop counter=2', ms, cycles)
    mark('test_production_periods', {'28mhz_1_2_5_10ms': True})


@cocotb.test()
async def test_production_open_boundary(d):
    await start(d)
    # 10 ms * 95% = 266,000 cycles; exercises a 3-byte snapshot.
    await reset(d)
    await tick(d, period_i=3, ratio_i=7, count_i=7)
    await tick(d, enable_i=1)
    closed = 266_000
    for _ in range(closed - 1):
        await RisingEdge(d.clk_i)
    await FallingEdge(d.clk_i)
    d.service_i.value = 1
    await Timer(2, unit='ns')
    assert int(d.prod_ok_o.value) == 1, 'production 95% window not open at 266000 cycles'
    await RisingEdge(d.clk_i)
    await Timer(2, unit='ns')
    captured = int(d.prod_cc_low_o.value) | (int(d.prod_cc_mid_o.value) << 8) | (int(d.prod_cc_high_o.value) << 16)
    assert captured == closed, f'production 24-bit interval expected {closed}, got {captured}'
    assert int(d.prod_loop_o.value) == 0 and int(d.prod_error_o.value) == 0
    d._log.info('production 10ms/95%% first-open edge accepted; interval=0x%06x (%d cycles)', captured, captured)
    mark('test_production_open_boundary', {'production_10ms_95pct_open': True, 'production_24bit_3byte_snapshot': True})


@cocotb.test()
async def test_random_reference(d):
    await start(d)
    rng = random.Random(0x79803)
    for trial in range(12):
        p = rng.randrange(4); ratio = rng.randrange(8); threshold = 2 * (rng.randrange(8)+1)
        count_setting = (threshold // 2) - 1
        total = 100 * PERIOD_MS[p]; closed = total * RATIOS[ratio] // 100
        await configure(d, p, ratio, count_setting)
        # After configure: 1 elapsed edge; snapshot counter also equals 1.
        window = 1; loop = 0; sticky = 0; interval = 1; captured = 0
        for cycle in range(220):
            req = int(rng.randrange(19) == 0)
            bypass = int(rng.randrange(11) == 0)
            pre, post = await tick(d, service_i=req, always_open_i=bypass)
            good = bool(req and (bypass or window >= closed))
            timeout = bool(window == total-1 and not req)
            bad = bool(req and not good) or timeout
            expected_fault_pulse = bool(bad and loop < threshold and loop >= threshold-2)
            assert (pre['ok_pulse_o'], pre['error_pulse_o'], pre['timeout_pulse_o'], pre['fault_pulse_o']) == (int(good),int(bad),int(timeout),int(expected_fault_pulse)), f'trial={trial} cycle={cycle} pre={pre}'
            if good: loop=max(0,loop-1); sticky=0; captured=interval; interval=0
            else: interval=min((1<<24)-1,interval+1)
            if bad: loop=min(threshold,loop+2); sticky=1
            if req or window == total-1: window=0
            else: window+=1
            actual_capture=post['cc_low_o']|(post['cc_mid_o']<<8)|(post['cc_high_o']<<16)
            assert (post['loop_o'],post['error_o'],post['fault_o'],actual_capture)==(loop,sticky,int(loop>=threshold),captured), f'trial={trial} cycle={cycle} expected {(loop,sticky,int(loop>=threshold),captured)} actual={post}'
    d._log.info('random scoreboard passed: 12 seeded scenarios x 220 cycles, seed 0x79803')
    mark('test_random_reference', {'seeded_reference_scenarios': True})


@cocotb.test()
async def test_coverage_summary(d):
    cases=['test_window_boundaries','test_timeout_and_priority','test_fault_recovery','test_configuration_commit','test_interval_counter','test_disable_reset_and_reenable','test_production_periods','test_production_open_boundary','test_random_reference']
    report={}
    for case in cases:
        p=COV_DIR / f'{case}.json'
        report[case]=json.loads(p.read_text()) if p.exists() else {'case_passed': False}
    bins=[(f'{case}.{name}',bool(value)) for case, values in report.items() for name,value in values.items()]
    summary={'run_id':RUN_ID,'hit':sum(v for _,v in bins),'total':len(bins),'cases':report}
    out=Path('results');out.mkdir(exist_ok=True)
    (out/'coverage.json').write_text(json.dumps(summary,indent=2)+'\n')
    lines=['# WWD functional coverage','',f"Hit: {summary['hit']}/{summary['total']}",'','| Bin | Result |','|---|---|']
    lines.extend(f"| {name} | {'PASS' if v else 'NOT HIT'} |" for name,v in bins)
    (out/'coverage.md').write_text('\n'.join(lines)+'\n')
    d._log.info('WWD coverage: %d/%d bins; results/coverage.json and results/coverage.md',summary['hit'],summary['total'])
