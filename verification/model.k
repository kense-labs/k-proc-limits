import std;
import proc_limits from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    var k = 0;
    for a in 3 { for b in 3 { for total in 3 {
        let limits = proc_limits::Limits { wall_ms: 10000, stdout_bytes: 2 + a, stderr_bytes: 1 + b, total_bytes: 4 + total };
        var x = proc_limits::Snapshot { .. }; let rc = proc_limits::apply_limits("k\x00run\x00tests/child.k\x00\x00", limits, x);
        let want = a != 0 && b != 0 && total != 0;
        var ok = (rc == 3 && a == 0 && x.stdout_bytes == 3) || (rc == 4 && b == 0 && x.stderr_bytes == 2) || (rc == 5 && total == 0 && x.stdout_bytes + x.stderr_bytes == 5);
        if want { ok = x.status == 0 && x.stdout_bytes == 3 && x.stderr_bytes == 2; }
        law(k, want, rc == 0, ok && x.handle > 0 && x.closed && proc_poll(x.handle, 0) == -1); k += 1;
    } } }
}
