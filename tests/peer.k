import std;
import net;
import desktop_display from "..";
fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l); print(net::local_port(l));
    for i in 2 {
        let fd = net::accept(l, 5000); assert(fd > 0); defer net::close(fd);
        var hello = str(""); assert(desktop_display::read_exact(fd, 12, hello) && hello[..] == "l\0\x0b\0\0\0\0\0\0\0\0\0");
        var b: u8[144] = [0; 144]; b[6] = 32; b[8] = 255; b[20] = 2;
        b[32] = 11; b[53] = 4; b[55] = 3; b[71] = 1; b[72] = 24; b[74] = 1;
        b[104] = 22; b[124] = 128; b[125] = 7; b[126] = 56; b[127] = 4;
        assert(net::write_all(fd, "\x01\0\x0b\0\0\0\x24\0") && net::write_all(fd, b[..]));
    }
}
