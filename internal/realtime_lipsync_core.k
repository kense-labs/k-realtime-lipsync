namespace realtime_lipsync_core;
import std;

inline fn rtp_to_ms(rtp_ts: i64, clock_hz: i64) -> i64 {
    return (rtp_ts * 1000) / clock_hz;
}

inline fn abs_i64(x: i64) -> i64 { return if x < 0 { -x } else { x }; }
