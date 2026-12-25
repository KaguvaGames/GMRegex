/// @desc The page, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
ui_hit = ui_next;
ui_next = false;
press_count = press_seen; // the buttons drawn in the last frame
press_seen = 0;
press_index = -1;
if (!regex_is_ready()) exit; // browsers: for a moment after the start
if (page != undefined) page.step(min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}

// the autotest, part 1: each page for a while, and a picture of it
frames++;
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
if (turn < array_length(order))
{
    var _name = order[turn];
    if ((_name == "tests" && !global.rx_state.done) || (_name == "speed" && !page.done))
    {
        frames = 0;
        exit;
    }
    if (_name == "speed" && frames == 1) speed_log = page.log;
    if (frames == 10) shot = _name;
    if (frames < (os_browser == browser_not_a_browser ? 13 : 60)) exit; // in a browser the picture is taken from outside, a little later
    frames = 0;
    turn++;
    if (turn < array_length(order)) open_page(order[turn]);
    exit;
}

// part 2: every button of every page pressed once, one in every third frame
if (press_turn < array_length(press_order))
{
    if (press_turn < 0 || press_k > press_count)
    {
        if (press_turn >= 0) array_push(press_log, $"buttons of {press_order[press_turn]}: {press_page} pressed");
        press_page = 0;
        press_turn++;
        press_k = 0;
        press_wait = 3;
        if (press_turn < array_length(press_order)) open_page(press_order[press_turn]);
        exit;
    }
    var _want = press_order[press_turn];
    if (page_name != _want) open_page(_want); // a button that opened another page: back to the one being pressed
    if (_want == "speed" && !page.done) exit;
    if (press_wait > 0)
    {
        press_wait--;
        exit;
    }
    if (press_k < press_count)
    {
        press_index = press_k;
        press_total++;
        press_page++;
    }
    press_k++;
    press_wait = 2;
    exit;
}

// the end: the log
if (speed) global.rx_state = { passed: RX_CHECKS, failed: 0, lines: [] };
var _t = global.rx_state;
// the exact number, so that a run that leaves something out is no PASS
var _pressed = speed || press_total >= 20;
var _result = _t.failed == 0 && _t.passed == RX_CHECKS && _pressed ? "PASS" : "FAIL";
var _text = $"{regex_get_version()}, on os {os_type}, browser {os_browser}\n";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
for (var _i = 0; _i < array_length(speed_log); _i++) _text += speed_log[_i] + "\n";
for (var _i = 0; _i < array_length(press_log); _i++) _text += press_log[_i] + "\n";
_text += speed ? "speed only\n" : $"{press_total} buttons pressed\n{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
for (var _i = 0; _i < array_length(speed_log); _i++) show_debug_message("GRX: " + speed_log[_i]);
for (var _i = 0; _i < array_length(press_log); _i++) show_debug_message("GRX: " + press_log[_i]);
show_debug_message($"GRX: {_t.passed} passed, {_t.failed} failed, {press_total} buttons pressed RESULT={_result}");
open_page("menu");
autotest = false;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmregex_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type == os_android) open_page("playground"); // the emulator's script takes a picture of it
    else if (os_type != os_ios) game_end(); // an iPhone app does not end itself: the log is in the file
}
