import std;
import desktop_display from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for shape in 4 { for n in 116 {
        var data: u8[115] = [0; 115]; data[20] = 2; data[32] = 1; data[52] = 11; data[54] = 22;
        data[72] = if shape == 1 { 1 } else { 2 }; data[92] = if shape == 2 { 0 } else { 33 }; data[94] = 44;
        if shape == 3 { data[111] = 1; }
        var d = desktop_display::Displays { count: 7, .. };
        let rc = desktop_display::list_displays(data[0..n], d);
        let want = n == 112 && shape == 0;
        law(k, want, rc == 0, if want { d.count == 2 && d.screens[1].root == 2 && d.screens[1].w == 33 && d.screens[1].h == 44 } else { d.count == 7 }); k += 1;
    } }
}
