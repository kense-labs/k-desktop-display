namespace desktop_display;
import std;
import net;
struct Monitor { root: i64 = 0, w: i64 = 0, h: i64 = 0, }
struct Displays { screens: Monitor[16] = [Monitor { .. }; 16], count: i64 = 0, base: i64 = 0, mask: i64 = 0, }
root struct Context { connected: bool = false, serial: i64 = 0, selected: i64 = 0, focused: bool = false, preferred: i64 = 0, }
fn display_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid setup", "invalid screen", "truncated depth", "transport failure", "invalid cookie", "invalid selection"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
fn le(b: const u8[:], p: i64, n: i64) -> i64 {
    if n <= 0 || n > 4 || p < 0 || p > b.len - n { return -1; }
    var v: i64 = 0; for i in n { v = 256 * v + b[p + n - 1 - i]; } return v;
}
// Body of the successful little-endian X11 Setup reply.
fn list_displays(b: const u8[:], out: Displays&) -> i64 {
    if b.len < 32 || b[20] < 1 || b[20] > 16 { return 1; }
    var result = Displays { count: b[20], base: le(b, 4, 4), mask: le(b, 8, 4), .. };
    var at = 32 + 4 * ((le(b, 16, 2) + 3) / 4) + 8 * (b[21] as i64);
    for i in result.count {
        if at > b.len - 40 { return 2; }
        let m = Monitor { root: le(b, at, 4), w: le(b, at + 20, 2), h: le(b, at + 22, 2) };
        if m.root == 0 || m.w == 0 || m.h == 0 { return 2; }
        for j in i { if result.screens[j].root == m.root { return 2; } }
        result.screens[i] = m;
        let depths = b[at + 39]; at += 40;
        for j in depths {
            if at > b.len - 8 { return 3; }
            at += 8 + 24 * le(b, at + 2, 2);
            if at > b.len { return 3; }
        }
    }
    if at != b.len { return 1; }
    out = result; return 0;
}
fn read_exact(fd: i64, n: i64, out: u8[>..]&) -> bool {
    if n < 0 || n > 262140 { return false; }
    var left = n;
    while left > 0 { let got = net::read(fd, out, left); if got <= 0 { return false; } left -= got; }
    return true;
}
fn handshake(fd: i64, cookie: const u8[:], out: Displays&) -> i64 {
    if cookie.len != 0 && cookie.len != 16 { return 5; }
    if fd <= 0 || !net::set_timeout(fd, 3000, 3000) { return 4; }
    var hello = str("l\0\x0b\0\0\0");
    if cookie.len == 0 { hello.append("\0\0\0\0\0\0"); }
    else { hello.append("\x12\0\x10\0\0\0MIT-MAGIC-COOKIE-1\0\0"); hello.append(cookie); }
    if !net::write_all(fd, hello) { return 4; }
    var header = str(""); if !read_exact(fd, 8, header) { return 4; }
    if header[0] != 1 || le(header, 2, 2) != 11 { return 1; }
    var body = str(""); if !read_exact(fd, 4 * le(header, 6, 2), body) { return 4; }
    return list_displays(body, out);
}
fn activate(c: Context&, d: const Displays&, index: i64) -> i64 {
    if index < 0 || index >= d.count || index >= 16 || c.serial == 9223372036854775807 { return 0; }
    c.serial += 1; c.selected = d.screens[index].root; c.preferred = c.selected; c.connected = true; c.focused = false; return c.serial;
}
fn restore(c: Context&, d: const Displays&) -> i64 {
    for i in min(d.count, 16) { if d.screens[i].root == c.preferred { return activate(c, d, i); } }
    return activate(c, d, 0);
}
fn focus(c: Context&, ticket: i64, value: bool) -> bool {
    if !c.connected || ticket != c.serial { return false; } c.focused = value; return true;
}
fn close_display(c: Context&, ticket: i64) -> bool {
    if !focus(c, ticket, false) { return false; } c.connected = false; c.selected = 0; return true;
}
