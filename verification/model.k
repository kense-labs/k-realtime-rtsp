import std;
import realtime_rtsp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let cseqs = [5, 6];
    for st in 4 {
        for cmd in 1..5 {
            for ci in 2 {
                var s = realtime_rtsp::new_session();
                s.state = st;
                s.last_cseq = 5;
                let r = realtime_rtsp::play_session(s, cmd, cseqs[ci], 0);
                let state_ok = (cmd == 1 && st == 0) || (cmd == 2 && (st == 1 || st == 2)) || (cmd == 3 && st == 2) || (cmd == 4 && st != 3);
                let exp = cseqs[ci] > 5 && state_ok;
                let post = if exp {
                    r.rc == 0 && r.status == 200 && s.last_cseq == cseqs[ci]
                } else {
                    r.rc != 0 && s.state == st && s.last_cseq == 5
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
