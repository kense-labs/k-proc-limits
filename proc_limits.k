namespace proc_limits;
import std;
import os;
struct Limits { wall_ms: i64, stdout_bytes: i64, stderr_bytes: i64, total_bytes: i64 }
struct Snapshot { status: i32 = -1, elapsed_ns: i64 = 0, stdout_bytes: i64 = 0, stderr_bytes: i64 = 0, handle: i64 = 0, closed: bool = false }
inline fn limits_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid request"; } if rc == 2 { return "wall time"; } if rc == 3 { return "stdout limit"; } if rc == 4 { return "stderr limit"; } if rc == 5 { return "total limit"; } return "process I/O"; }
// Supervise a direct child. Output counts include the first offending chunk and exclude unread data.
inline fn apply_limits(cmd: const u8[:], limits: Limits, out: Snapshot&) -> i64 {
    if limits.wall_ms <= 0 || limits.stdout_bytes < 0 || limits.stderr_bytes < 0 || limits.total_bytes < 0 { return 1; }
    if cmd.len < 3 || cmd[0] == 0 || cmd[cmd.len - 1] != 0 || cmd[cmd.len - 2] != 0 { return 1; }
    for j in 1..cmd.len - 1 { if cmd[j] == 0 && cmd[j - 1] == 0 { return 1; } }
    let start = clock_ns(); let id = proc_spawn_ex(cmd, "", "", true, "", true, true); if id <= 0 { return 6; }
    var a = 0; var b = 0; var rc = 0; var buf = str("");
    loop {
        let elapsed = (clock_ns() - start) / 1000000; if elapsed >= limits.wall_ms { rc = 2; break; }
        let remaining = limits.wall_ms - elapsed; let flags = proc_poll(id, if remaining > 5 { 5 } else { remaining as i32 });
        if flags < 0 { rc = 6; break; }
        buf.clear(); let x = proc_read_out(id, buf, 4096); buf.clear(); let y = proc_read_err(id, buf, 4096);
        if x == -1 || y == -1 { rc = 6; break; }
        if x > 0 { a += x; } if y > 0 { b += y; }
        if a > limits.stdout_bytes { rc = 3; break; }
        if b > limits.stderr_bytes { rc = 4; break; }
        if a > limits.total_bytes - b { rc = 5; break; }
        if (flags & 4) != 0 && x == 0 && y == 0 { break; }
    }
    if rc != 0 { proc_kill(id, 9); }
    let status = proc_wait(id); proc_close(id);
    out.status = status; out.elapsed_ns = clock_ns() - start; out.stdout_bytes = a; out.stderr_bytes = b; out.handle = id; out.closed = true;
    if status < 0 { return 6; } return rc;
}
