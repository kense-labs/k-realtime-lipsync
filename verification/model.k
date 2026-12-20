import std;
import realtime_lipsync from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let v_ms_list = [900, 960, 1000, 1040, 1100];
    let thrs = [0, 40, 80];
    for vi in 5 {
        for ti in 3 {
            let r = realtime_lipsync::align_clocks(48000, 48000, v_ms_list[vi] * 90, 90000, thrs[ti]);
            let exp = thrs[ti] >= 1;
            let skew = v_ms_list[vi] - 1000;
            let ab = if skew < 0 { -skew } else { skew };
            let want_sync = ab <= thrs[ti];
            let post = if exp {
                r.rc == 0 && r.skew_ms == skew && r.in_sync == want_sync && (r.action == 0) == want_sync
            } else {
                r.rc == 1 && !r.in_sync
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
