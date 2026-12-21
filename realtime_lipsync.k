namespace realtime_lipsync;
import std;
import .internal.realtime_lipsync_core;

// Action: 0=IN_SYNC, 1=DROP_VIDEO (video behind audio), 2=HOLD_VIDEO (video ahead of audio)
struct SyncDecision {
    ok:      bool = false,
    rc:      i64  = 0,
    skew_ms: i64  = 0, // video_ms - audio_ms
    action:  i64  = 0,
    in_sync: bool = false,
}

inline fn lipsync_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_clock_rate_or_threshold"; }
    return "unknown_lipsync_error";
}

inline fn align_clocks(
    audio_rtp:   i64,
    audio_hz:    i64,
    video_rtp:   i64,
    video_hz:    i64,
    max_skew_ms: i64,
) -> SyncDecision {
    if audio_hz <= 0 || video_hz <= 0 || audio_rtp < 0 || video_rtp < 0 || max_skew_ms < 1 {
        return SyncDecision { ok: false, rc: 1, .. };
    }
    let a_ms = realtime_lipsync_core::rtp_to_ms(audio_rtp, audio_hz);
    let v_ms = realtime_lipsync_core::rtp_to_ms(video_rtp, video_hz);
    let skew = v_ms - a_ms;
    let abs_skew = realtime_lipsync_core::abs_i64(skew);
    if abs_skew <= max_skew_ms {
        return SyncDecision { ok: true, rc: 0, skew_ms: skew, action: 0, in_sync: true };
    }
    let act = if skew < 0 { 1 } else { 2 };
    return SyncDecision { ok: true, rc: 0, skew_ms: skew, action: act, in_sync: false };
}
