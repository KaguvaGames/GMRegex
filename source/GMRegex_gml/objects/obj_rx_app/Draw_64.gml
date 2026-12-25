/// @desc The page, its buttons, or the menu
if (page != undefined)
{
    if (regex_is_ready()) page.scene();
    draw_set_alpha(0.85);
    demo_round(-20, -20, DEMO_W + 40, 84, DEMO_BACK, 0); // the title bar, over the scene
    draw_set_alpha(1);
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMRegex", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 118, "Regular expressions for GameMaker, the same on every platform", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["playground", "Playground", "Type a pattern and a text,\nsee the matches, groups and replace", DEMO_HOT],
    ["speed", "Speed", "Measured on this device,\nagainst plain GML", DEMO_COOL],
    ["tests", "Self-test", "Every function, wrong patterns,\nrunaway searches and checksums", DEMO_GOOD]];
var _go = "";
for (var _i = 0; _i < 3; _i++)
{
    var _x = 360, _y = 176 + _i * 154;
    var _over = demo_mouse_in(_x, _y, 560, 138);
    if (_over) ui_next = true;
    demo_round(_x, _y, 560, 138, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 94, _cards[_i][3], 6);
    demo_text(_x + 32, _y + 12, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 60, _cards[_i][2], DEMO_SOFT, 24);
    if (demo_press(_over)) _go = _cards[_i][0];
}
var _ready = regex_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{regex_get_version()} with PCRE2 {string_copy(regex_library_version(), 1, 5)} by Philip Hazel and the PCRE2 project (BSD licence)" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
