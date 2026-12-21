namespace proc_limits;
import std;
import os;

struct Limits { wall_ms: i64, stdout_bytes: i64, stderr_bytes: i64, total_bytes: i64 }
struct Snapshot { status: i32 = -1, elapsed_ns: i64 = 0, stdout_bytes: i64 = 0, stderr_bytes: i64 = 0, handle: i64 = 0, closed: bool = false }

inline fn default_limits() -> Limits {
    return Limits { wall_ms: 30000, stdout_bytes: 1048576, stderr_bytes: 1048576, total_bytes: 2097152 };
}

inline fn validate_limits(limits: Limits) -> bool {
    return limits.wall_ms > 0 && limits.stdout_bytes >= 0 && limits.stderr_bytes >= 0 && limits.total_bytes >= 0;
}

inline fn validate_cmd(cmd: const u8[:]) -> bool {
    let n = cmd.len;
    if n < 3 || cmd[0] == 0 || cmd[n - 1] != 0 || cmd[n - 2] != 0 { return false; }
    for j in 1..(n - 1) {
        if cmd[j] == 0 && cmd[j - 1] == 0 { return false; }
    }
    return true;
}

inline fn merge_limits(a: Limits, b: Limits) -> Limits {
    return Limits {
        wall_ms: if a.wall_ms < b.wall_ms { a.wall_ms } else { b.wall_ms },
        stdout_bytes: if a.stdout_bytes < b.stdout_bytes { a.stdout_bytes } else { b.stdout_bytes },
        stderr_bytes: if a.stderr_bytes < b.stderr_bytes { a.stderr_bytes } else { b.stderr_bytes },
        total_bytes: if a.total_bytes < b.total_bytes { a.total_bytes } else { b.total_bytes }
    };
}

inline fn check_usage(limits: Limits, elapsed_ms: i64, stdout_bytes: i64, stderr_bytes: i64) -> i64 {
    if !validate_limits(limits) || elapsed_ms < 0 || stdout_bytes < 0 || stderr_bytes < 0 { return 1; }
    if elapsed_ms >= limits.wall_ms { return 2; }
    if stdout_bytes > limits.stdout_bytes { return 3; }
    if stderr_bytes > limits.stderr_bytes { return 4; }
    if stdout_bytes > limits.total_bytes - stderr_bytes { return 5; }
    return 0;
}

inline fn is_limit_exceeded(rc: i64) -> bool {
    return rc >= 2 && rc <= 5;
}

inline fn limits_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request"; }
    if rc == 2 { return "wall time"; }
    if rc == 3 { return "stdout limit"; }
    if rc == 4 { return "stderr limit"; }
    if rc == 5 { return "total limit"; }
    return "process I/O";
}

// Supervise a direct child. Output counts include the first offending chunk and exclude unread data.
inline fn apply_limits(cmd: const u8[:], limits: Limits, out: Snapshot&) -> i64 {
    if !validate_limits(limits) || !validate_cmd(cmd) { return 1; }
    let start = clock_ns();
    let id = proc_spawn_ex(cmd, "", "", true, "", true, true);
    if id <= 0 { return 6; }
    var a: i64 = 0;
    var b: i64 = 0;
    var rc: i64 = 0;
    var buf = str("");
    loop {
        let elapsed = (clock_ns() - start) / 1000000;
        if elapsed >= limits.wall_ms { rc = 2; break; }
        let remaining = limits.wall_ms - elapsed;
        let flags = proc_poll(id, if remaining > 5 { 5 } else { remaining as i32 });
        if flags < 0 { rc = 6; break; }
        buf.clear();
        let x = proc_read_out(id, buf, 4096);
        buf.clear();
        let y = proc_read_err(id, buf, 4096);
        if x == -1 || y == -1 { rc = 6; break; }
        if x > 0 { a += x; }
        if y > 0 { b += y; }
        if a > limits.stdout_bytes { rc = 3; break; }
        if b > limits.stderr_bytes { rc = 4; break; }
        if a > limits.total_bytes - b { rc = 5; break; }
        if (flags & 4) != 0 && x == 0 && y == 0 { break; }
    }
    if rc != 0 { proc_kill(id, 9); }
    let status = proc_wait(id);
    proc_close(id);
    out.status = status;
    out.elapsed_ns = clock_ns() - start;
    out.stdout_bytes = a;
    out.stderr_bytes = b;
    out.handle = id;
    out.closed = true;
    if status < 0 { return 6; }
    return rc;
}
