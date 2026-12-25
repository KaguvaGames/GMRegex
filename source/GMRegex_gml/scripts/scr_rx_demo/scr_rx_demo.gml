// The demo's buttons, texts and colours. The pages are in scr_rx_pages, the autotest in scr_rx_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a
#macro DEMO_LILAC #c39bff

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_rx);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_x() { return device_mouse_x_to_gui(0); }
function demo_mouse_y() { return device_mouse_y_to_gui(0); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(demo_mouse_x(), demo_mouse_y(), _x, _y, _x + _w, _y + _h);
}
/// Is the pointer on a button or panel of the page (not on the playing field)?
function demo_over_ui() { return demo_mouse_y() < 64 || obj_rx_app.ui_hit; }
/// A button: true when it was clicked or touched just now
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    if (_over) obj_rx_app.ui_next = true;
    demo_round(_x, _y, _w, _h, _lit ? #2c6e93 : (_over ? #35435f : #27324a));
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    return demo_press(_over);
}
/// Was a button pressed just now? In the autotest's button round, every button of a page is pressed once, one in each frame
function demo_press(_over)
{
    with (obj_rx_app)
    {
        if (!autotest) return _over && mouse_check_button_pressed(mb_left);
        var _k = press_seen;
        press_seen++;
        return _k == press_index;
    }
    return false;
}
/// A slider. Returns the value it has now
function demo_slider(_key, _x, _y, _w, _name, _value, _low, _high, _digits = 0)
{
    static _held = "";
    if (!mouse_check_button(mb_left)) _held = "";
    if (demo_mouse_in(_x - 10, _y, _w + 20, 56)) obj_rx_app.ui_next = true;
    if (mouse_check_button_pressed(mb_left) && demo_mouse_in(_x - 10, _y, _w + 20, 56) && !obj_rx_app.autotest) _held = _key;
    if (_held == _key) _value = lerp(_low, _high, clamp((demo_mouse_x() - _x) / _w, 0, 1));
    var _at = _x + _w * clamp((_value - _low) / (_high - _low), 0, 1);
    demo_text(_x, _y, _name, DEMO_SOFT, 20);
    demo_text(_x + _w, _y, string_format(_value, 1, _digits), DEMO_TEXT, 20, fa_right);
    demo_round(_x, _y + 36, _w, 8, DEMO_LINE, 6);
    demo_round(_x, _y + 36, max(8, _at - _x), 8, DEMO_COOL, 6);
    demo_dot(_at, _y + 40, 11, c_white);
    return _value;
}
/// A row of choices: returns the index chosen
function demo_choice(_x, _y, _w, _names, _value, _size = 20)
{
    var _n = array_length(_names), _bw = (_w - 6 * (_n - 1)) / _n;
    for (var _i = 0; _i < _n; _i++) if (demo_button(_x + _i * (_bw + 6), _y, _bw, 40, _names[_i], _i == _value, _size)) _value = _i;
    return _value;
}
/// A panel at the side of a page: the pointer on it is not on the field
function demo_panel(_x, _y, _w, _h)
{
    if (demo_mouse_in(_x, _y, _w, _h)) obj_rx_app.ui_next = true;
    draw_set_alpha(0.92);
    demo_round(_x, _y, _w, _h, DEMO_PANEL, 18);
    draw_set_alpha(1);
}
/// 23,358
function demo_count(_n)
{
    var _t = string_format(_n, 1, 0), _out = "";
    while (string_length(_t) > 3)
    {
        _out = "," + string_copy(_t, string_length(_t) - 2, 3) + _out;
        _t = string_copy(_t, 1, string_length(_t) - 3);
    }
    return _t + _out;
}
