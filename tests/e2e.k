import std;
import realtime_lipsync from "..";

fn main() {
    // 01: 48000 audio ticks (1000ms) vs 93600 video ticks (1040ms) -> skew +40ms in sync
    let r1 = realtime_lipsync::align_clocks(48000, 48000, 93600, 90000, 40);
    assert(r1.ok && r1.skew_ms == 40 && r1.in_sync && r1.action == 0);
    // Video lagging by -80ms -> DROP_VIDEO (1)
    let r2 = realtime_lipsync::align_clocks(48000, 48000, 82800, 90000, 40);
    assert(r2.ok && r2.skew_ms == -80 && !r2.in_sync && r2.action == 1);
    // Video ahead by +80ms -> HOLD_VIDEO (2)
    let r3 = realtime_lipsync::align_clocks(48000, 48000, 97200, 90000, 40);
    assert(r3.ok && r3.skew_ms == 80 && !r3.in_sync && r3.action == 2);

    // 02: diagnostics for bad clock rate or threshold
    let e1 = realtime_lipsync::align_clocks(48000, 0, 90000, 90000, 40);
    assert(!e1.ok && e1.rc == 1 && realtime_lipsync::lipsync_diagnostic(e1.rc) == "invalid_clock_rate_or_threshold");
    let e2 = realtime_lipsync::align_clocks(48000, 48000, 90000, 90000, 0);
    assert(!e2.ok && e2.rc == 1);

    // 03: zero skew replay
    let r0 = realtime_lipsync::align_clocks(48000, 48000, 90000, 90000, 10);
    assert(r0.ok && r0.skew_ms == 0 && r0.in_sync);
    // diagnostic coverage
    assert(realtime_lipsync::lipsync_diagnostic(0) == "ok");
    assert(realtime_lipsync::lipsync_diagnostic(1) == "invalid_clock_rate_or_threshold");
    assert(realtime_lipsync::lipsync_diagnostic(99) == "unknown_lipsync_error");
    assert(realtime_lipsync::lipsync_diagnostic(-1) == "unknown_lipsync_error");
    print("E2E OK");
}
