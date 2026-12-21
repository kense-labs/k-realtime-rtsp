namespace realtime_rtsp_core;
import std;

// Cmd: 1=SETUP, 2=PLAY, 3=PAUSE, 4=TEARDOWN
inline fn valid_cmd(cmd: i64) -> bool { return cmd >= 1 && cmd <= 4; }
