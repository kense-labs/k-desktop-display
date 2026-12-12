import std;
import desktop_display from "..";
import net;
import os;
fn main() {
    let server = proc_spawn_ex("k\0run\0tests/peer.k\0\0", "", "", true, "", true, false); assert(server > 0); defer proc_close(server);
    var port = str(""); for tick in 500 { let flags = proc_poll(server, 20); if (flags & 1) != 0 { let n = proc_read_out(server, port, 80); if n > 0 && contains(port, 10) { break; } } }
    assert(port.len > 0);
    let p, ok = parse_int(trim(port)); assert(ok);
    var c = desktop_display::Context { .. }; var d = desktop_display::Displays { .. };
    for i in 2 {
        let fd = net::connect_tcp("127.0.0.1", p as i32, 3000); assert(fd > 0); defer net::close(fd);
        assert(desktop_display::handshake(fd, "", d) == 0 && d.count == 2 && d.screens[0].w == 1024 && d.screens[1].h == 1080);
        let h = desktop_display::restore(c, d);
        assert(h > 0 && c.selected == (if i == 0 { 11 } else { 22 }) && desktop_display::focus(c, h, true));
        let next = desktop_display::activate(c, d, 1 - i);
        assert(next > h && !c.focused && !desktop_display::focus(c, h, true));
        assert(desktop_display::activate(c, d, 2) == 0 && desktop_display::focus(c, next, true));
        assert(desktop_display::close_display(c, next) && !desktop_display::focus(c, next, true) && !c.focused);
    }
    assert(desktop_display::display_diagnostic(desktop_display::list_displays("bad", d)) == "invalid setup" && d.count == 2);
    assert(proc_wait(server) == 0); native_test(); print("E2E OK");
}

fn native_test() {
    var tmp = str(""); assert(temp_dir(tmp));
    let dir = str(tmp, "/k-hidden-", clock_ns()); assert(make_dir(dir)); defer delete_dir(dir);
    let source = str(dir, "/desktop_display.k"); let test = str(dir, "/hidden.k");
    var core = str(""); var adapter = str("");
    assert(read_file("desktop_display.k", core) && read_file("internal/hidden.k", adapter));
    assert(write_file(source, core)); defer delete_file(source);
    assert(write_file(test, adapter)); defer delete_file(test);
    let cmd = str("k\0run\0", test, "\0\0");
    let id = proc_spawn_ex(cmd, "", "", true, "", false, false);
    assert(id > 0); defer proc_close(id); assert(proc_wait(id) == 0);
}
