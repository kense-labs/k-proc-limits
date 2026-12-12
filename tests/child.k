import std;
import os;
fn main() {
    var mode = str(""); arg(1, mode);
    if mode[..] == "sleep" { sleep_ms(2000); return; }
    if mode[..] == "flood" { for i in 100000 { write_stdout("abcdef"); } return; }
    if mode[..] == "fail" { exit(19); }
    write_stdout("abc"); write_stderr("de");
}
