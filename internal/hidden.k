import std;
import gfx;
import desktop_display;
fn main() {
    var c = desktop_display::Context { .. };
    for i in 2 {
        assert(gfx::open("K hidden output", 64, 64, gfx::WINDOW_HIDDEN | gfx::WINDOW_ONLY));
        let size = gfx::screen_size(); assert(size.x > 0 && size.y > 0 && gfx::display_scale() > 0.0);
        var d = desktop_display::Displays { count: 1, .. }; d.screens[0] = desktop_display::Monitor { root: 1, w: size.x, h: size.y };
        let ticket = desktop_display::restore(c, d); assert(ticket == i + 1 && c.selected == 1);
        assert(gfx::inject_focus(true) && gfx::frame() && desktop_display::focus(c, ticket, gfx::focused()) && c.focused);
        assert(desktop_display::close_display(c, ticket)); gfx::close();
        assert(!desktop_display::focus(c, ticket, true) && !c.focused);
    }
}
