/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
page_name = "menu";
page_w = 0;
page_h = 0;
ui_hit = false; // the pointer was on a button or panel in the last frame: a click there is not on the field
ui_next = false;
press_index = -1; // the autotest's button round: the number of the button to press in this frame
press_seen = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMREGEX_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then every button pressed once, then the log file, and the game ends. GMREGEX_SPEED=1 or ?speed=1: only the speed
// page, with more rounds
var _desktop = os_browser == browser_not_a_browser;
autotest = DEMO_AUTOTEST || (_desktop && environment_get_variable("GMREGEX_AUTOTEST") != "");
speed = _desktop && environment_get_variable("GMREGEX_SPEED") != "";
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
    if (string_pos("speed", parameter_string(_i)) > 0) speed = true;
}
if (speed) autotest = true;
order = speed ? ["speed"] : ["tests", "playground", "speed", "menu"];
press_order = speed ? [] : ["menu", "playground", "speed", "tests"];
turn = -1;
frames = 0;
shot = "";
speed_log = [];
press_turn = -1; // the page of the button round
press_k = 0;
press_count = 0;
press_wait = 0;
press_total = 0;
press_page = 0;
press_log = [];

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    page_name = _name;
    switch (_name)
    {
        case "playground": page = new DemoPlaygroundPage(); break;
        case "speed": page = new DemoSpeedPage(speed ? 60 : (autotest ? 3 : 15)); break;
        case "tests": page = new DemoTestsPage(); break;
    }
    return;
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GRX: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmregex_autotest_log.txt");
        if (variable_global_exists("rx_state")) for (var _i = 0; _i < array_length(global.rx_state.lines); _i++) file_text_write_string(_f, global.rx_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
