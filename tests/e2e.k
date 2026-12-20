import std;
import realtime_rtsp from "..";

fn main() {
    // 01: SETUP -> PLAY -> PAUSE -> TEARDOWN lifecycle
    var s = realtime_rtsp::new_session();
    assert(realtime_rtsp::play_session(s, 1, 1, 0).state == 1);
    let r2 = realtime_rtsp::play_session(s, 2, 2, 5000);
    assert(r2.ok && r2.state == 2 && s.npt_pos_ms == 5000);
    assert(realtime_rtsp::play_session(s, 3, 3, 0).state == 1);
    assert(realtime_rtsp::play_session(s, 4, 4, 0).state == 3);

    // 02: diagnostics for 455 invalid state, duplicate CSeq, negative NPT
    var s2 = realtime_rtsp::new_session();
    let e1 = realtime_rtsp::play_session(s2, 2, 1, 0);
    assert(!e1.ok && e1.rc == 2 && e1.status == 455 && realtime_rtsp::rtsp_diagnostic(e1.rc) == "method_not_valid_in_this_state_455");
    assert(realtime_rtsp::play_session(s2, 1, 2, 0).ok);
    let e2 = realtime_rtsp::play_session(s2, 2, 2, 0);
    assert(!e2.ok && e2.rc == 1 && realtime_rtsp::rtsp_diagnostic(e2.rc) == "invalid_rtsp_command_or_cseq");
    let e3 = realtime_rtsp::play_session(s2, 2, 3, -1);
    assert(!e3.ok && e3.rc == 3 && e3.status == 457 && realtime_rtsp::rtsp_diagnostic(e3.rc) == "invalid_npt_range_457");

    // 03: isolated replay
    let r3 = realtime_rtsp::play_session(s2, 2, 3, 0);
    assert(r3.ok && r3.state == 2);
    // diagnostic coverage
    assert(realtime_rtsp::rtsp_diagnostic(0) == "ok");
    assert(realtime_rtsp::rtsp_diagnostic(1) == "invalid_rtsp_command_or_cseq");
    assert(realtime_rtsp::rtsp_diagnostic(2) == "method_not_valid_in_this_state_455");
    assert(realtime_rtsp::rtsp_diagnostic(3) == "invalid_npt_range_457");
    assert(realtime_rtsp::rtsp_diagnostic(99) == "unknown_rtsp_error");
    assert(realtime_rtsp::rtsp_diagnostic(-1) == "unknown_rtsp_error");
    // edge coverage
    let e4 = realtime_rtsp::play_session(s2, 1, 4, 0);
    assert(!e4.ok && e4.rc == 2 && e4.status == 455);
    assert(realtime_rtsp::play_session(s2, 3, 5, 0).ok);
    let e5 = realtime_rtsp::play_session(s2, 3, 6, 0);
    assert(!e5.ok && e5.rc == 2 && e5.status == 455);
    let e6 = realtime_rtsp::play_session(s, 4, 5, 0);
    assert(!e6.ok && e6.rc == 2 && e6.status == 455);
    print("E2E OK");
}
