namespace realtime_rtsp;
import std;
import .internal.realtime_rtsp_core;

// State: 0=INIT, 1=READY, 2=PLAYING, 3=CLOSED
struct RtspSession {
    state:      i64 = 0,
    last_cseq:  i64 = 0,
    npt_pos_ms: i64 = 0,
}

struct RtspResult {
    ok:     bool = false,
    rc:     i64  = 0,
    status: i64  = 200,
    state:  i64  = 0,
}

inline fn new_session() -> RtspSession {
    return RtspSession { state: 0, last_cseq: 0, npt_pos_ms: 0 };
}

inline fn rtsp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_rtsp_command_or_cseq"; }
    if rc == 2 { return "method_not_valid_in_this_state_455"; }
    if rc == 3 { return "invalid_npt_range_457"; }
    return "unknown_rtsp_error";
}

inline fn play_session(st: RtspSession&, cmd: i64, cseq: i64, npt_start_ms: i64) -> RtspResult {
    if !realtime_rtsp_core::valid_cmd(cmd) || cseq <= st.last_cseq {
        return RtspResult { ok: false, rc: 1, status: 400, state: st.state };
    }
    if npt_start_ms < 0 {
        return RtspResult { ok: false, rc: 3, status: 457, state: st.state };
    }
    if cmd == 1 { // SETUP
        if st.state != 0 {
            return RtspResult { ok: false, rc: 2, status: 455, state: st.state };
        }
        st.state = 1;
    } else if cmd == 2 { // PLAY
        if st.state != 1 && st.state != 2 {
            return RtspResult { ok: false, rc: 2, status: 455, state: st.state };
        }
        st.state = 2;
        st.npt_pos_ms = npt_start_ms;
    } else if cmd == 3 { // PAUSE
        if st.state != 2 {
            return RtspResult { ok: false, rc: 2, status: 455, state: st.state };
        }
        st.state = 1;
    } else { // TEARDOWN
        if st.state == 3 {
            return RtspResult { ok: false, rc: 2, status: 455, state: st.state };
        }
        st.state = 3;
    }
    st.last_cseq = cseq;
    return RtspResult { ok: true, rc: 0, status: 200, state: st.state };
}
