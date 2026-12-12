import std;
import proc_limits from "..";
import os;
fn main() {
    var limits = proc_limits::Limits { wall_ms: 5000, stdout_bytes: 3, stderr_bytes: 2, total_bytes: 5 };
    let cmd = "k\x00run\x00tests/child.k\x00\x00"; var x = proc_limits::Snapshot { .. };
    assert(proc_limits::apply_limits(cmd, limits, x) == 0 && x.status == 0 && x.stdout_bytes == 3 && x.stderr_bytes == 2 && proc_poll(x.handle, 0) == -1);
    assert(proc_limits::apply_limits("k\x00run\x00tests/child.k\x00--\x00fail\x00\x00", limits, x) == 0 && x.status == 19 && x.closed);
    let handle = x.handle; limits.wall_ms = 0; assert(proc_limits::apply_limits(cmd, limits, x) == 1 && x.handle == handle);
    limits.wall_ms = 30; assert(proc_limits::limits_diagnostic(proc_limits::apply_limits("k\x00run\x00tests/child.k\x00--\x00sleep\x00\x00", limits, x)) == "wall time" && proc_poll(x.handle, 0) == -1);
    limits.wall_ms = 5000; assert(proc_limits::apply_limits("k\x00run\x00tests/child.k\x00--\x00flood\x00\x00", limits, x) == 3 && x.closed && x.stdout_bytes > 3 && proc_poll(x.handle, 0) == -1);
    var y = proc_limits::Snapshot { .. }; assert(proc_limits::apply_limits(cmd, limits, y) == 0 && y.status == 0 && y.stdout_bytes == 3 && x.handle != y.handle);
    print("E2E OK");
}
