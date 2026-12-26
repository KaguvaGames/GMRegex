// The demo's pages: the playground (type a pattern and a text, see the matches) and speed. The self-test page is in scr_rx_tests.

#macro RX_MARKS [ #ffb454, #5cc8ff, #7bdc9a, #c39bff, #ff8fb1, #f2e36b]

/// A text field. Returns true when it was touched or clicked (the page then gives it the keyboard)
function demo_field(_x, _y, _w, _h, _label, _text, _focus, _error_at = 0)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    if (_over) obj_rx_app.ui_next = true;
    demo_round(_x, _y, _w, _h, _focus ? #233047 : #1f2738, 10);
    if (_focus) draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, 10, 10, DEMO_COOL, DEMO_COOL, true);
    demo_text(_x + 12, _y + 4, _label, DEMO_SOFT, 16);
    draw_set_font(fnt_rx_mono);
    var _s = 0.8, _cw = string_width("M") * _s, _room = floor((_w - 24) / _cw);
    var _shown = string_length(_text) > _room ? string_copy(_text, string_length(_text) - _room + 1, _room) : _text;
    var _skip = string_length(_text) - string_length(_shown);
    if (_error_at > 0 && _error_at - _skip >= 1)
    {
        var _ex = _x + 12 + (_error_at - _skip - 1) * _cw;
        draw_rectangle_color(_ex, _y + _h - 10, _ex + _cw, _y + _h - 6, DEMO_BAD, DEMO_BAD, DEMO_BAD, DEMO_BAD, false);
    }
    draw_text_transformed_color(_x + 12, _y + _h - 30, _shown, _s, _s, 0, DEMO_TEXT, DEMO_TEXT, DEMO_TEXT, DEMO_TEXT, 1);
    if (_focus && (current_time div 500) mod 2 == 0)
    {
        var _cx = _x + 12 + string_length(_shown) * _cw;
        draw_rectangle_color(_cx, _y + _h - 30, _cx + 2, _y + _h - 8, c_white, c_white, c_white, c_white, false);
    }
    return demo_press(_over);
}

/// The playground: a pattern, flags, a text with its matches marked, the groups, a replacement and a split
function DemoPlaygroundPage() constructor
{
    title = "Playground";
    presets = [
        { name: "Dates", pattern: "(?<year>\\d{4})-(?<month>\\d\\d)-(?<day>\\d\\d)", flags: 0, rep: "${day}/${month}/${year}",
          text: "Saves: 2026-12-25 boss.sav, 2027-01-03 forest.sav\nBackup made 2026-11-30, next one 2027-02-14." },
        { name: "Commands", pattern: "^/(?<cmd>\\w+)\\s+(?<who>\\w+)\\s*(?<n>\\d*)$", flags: RegexFlag.Multiline, rep: "[$1 $2 x$3]",
          text: "/give Ana 3\n/kick Bob\nhello everyone!\n/heal Cleo 25" },
        { name: "Doubled words", pattern: "\\b(\\w+)\\s+\\1\\b", flags: RegexFlag.Caseless, rep: "$1",
          text: "This is is a test of the the demo.\nThe game Game saves saves well." },
        { name: "Colours", pattern: "#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})\\b", flags: 0, rep: "<$0>",
          text: "player #ffb454, enemy #5CC8FF,\nwall #333 and #12345 (not a colour)" },
        { name: "Any language", pattern: "\\w+", flags: RegexFlag.Unicode, rep: "[$0]",
          text: "Ñandú über café Ωmega naïve\nfaçade Straße Ελλάδα" },
        { name: "Numbers", pattern: "-?\\d+(?:\\.\\d+)?", flags: 0, rep: "#",
          text: "HP 100, speed -2.5, gold 1,250\nand pi is 3.14159" },
        { name: "Runaway", pattern: "^(a+)+$", flags: 0, rep: "x",
          text: "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa!\n(this pattern backtracks without end: the match limit stops it)" }];
    preset = 0;
    focus = 0; // 0 none, 1 pattern, 2 text, 3 replacement
    ask = -1; // get_string_async on phones
    ask_field = 0;
    re = -1;
    key = "";
    static load = function(_i)
    {
        preset = _i;
        var _p = presets[_i];
        pattern = _p.pattern;
        flags = _p.flags;
        text = _p.text;
        with_text = _p.rep;
        focus = 0;
        key = "";
    };
    load(0);

    /// Compiles and searches again when something changed
    static refresh = function()
    {
        var _key = string(flags) + chr(1) + pattern + chr(1) + text + chr(1) + with_text;
        if (_key == key) return;
        key = _key;
        if (re > 0) regex_free(re);
        matches = [];
        replaced = "";
        pieces = [];
        error = "";
        error_at = 0;
        took = 0;
        re = regex_compile(pattern, flags);
        if (re < 0)
        {
            error = regex_last_error();
            error_at = regex_last_error_offset();
            return;
        }
        var _t0 = get_timer();
        matches = regex_match_all(re, text);
        if (regex_last_error_code() != RegexError.Ok) { error = regex_last_error(); return; }
        took = (get_timer() - _t0) / 1000;
        replaced = regex_replace(re, text, with_text);
        if (regex_last_error_code() != RegexError.Ok) error = "Replacement: " + regex_last_error();
        pieces = regex_split(re, text);
    };

    static set_field = function(_which, _value)
    {
        if (_which == 1) pattern = _value;
        else if (_which == 2) text = _value;
        else if (_which == 3) with_text = _value;
    };
    static get_field = function(_which) { return _which == 1 ? pattern : (_which == 2 ? text : with_text); };
    static touch = function(_which)
    {
        if (obj_rx_app.autotest) { focus = _which; return; }
        if (os_type == os_android || os_type == os_ios)
        {
            ask_field = _which;
            ask = get_string_async(["", "Pattern", "Text", "Replace with"][_which], get_field(_which));
            return;
        }
        focus = _which;
        keyboard_string = get_field(_which);
    };
    static answer = function(_id, _ok, _result) { if (_id == ask && _ok) set_field(ask_field, _result); ask = -1; };

    static step = function(_seconds)
    {
        if (focus > 0 && !obj_rx_app.autotest)
        {
            if (keyboard_check_pressed(vk_enter) && focus == 2) keyboard_string += "\n";
            if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_tab)) focus = keyboard_check_pressed(vk_tab) ? (focus mod 3) + 1 : 0;
            if (focus > 0 && keyboard_check_pressed(vk_tab)) keyboard_string = get_field(focus);
            if (focus > 0) set_field(focus, keyboard_string);
            if (mouse_check_button_pressed(mb_left) && !obj_rx_app.ui_hit) focus = 0;
        }
        refresh();
    };
    static scene = function() {};

    static draw = function()
    {
        refresh();
        // the pattern, with a mark where it is wrong
        if (demo_field(24, 76, 836, 60, "Pattern", pattern, focus == 1, error_at)) touch(1);
        // flags
        var _names = ["i  Caseless", "m  Multiline", "s  Dot all", "x  Extended", "u  Unicode"];
        var _bits = [RegexFlag.Caseless, RegexFlag.Multiline, RegexFlag.DotAll, RegexFlag.Extended, RegexFlag.Unicode];
        for (var _i = 0; _i < 5; _i++)
        {
            if (demo_button(24 + _i * 168, 144, 160, 40, _names[_i], (flags & _bits[_i]) != 0, 18)) flags = flags ^ _bits[_i];
        }
        // the text, with every match marked in its colour
        var _tx = 24, _ty = 192, _tw = 836, _th = 290;
        if (demo_mouse_in(_tx, _ty, _tw, _th)) obj_rx_app.ui_next = true;
        demo_round(_tx, _ty, _tw, _th, focus == 2 ? #233047 : #1f2738, 10);
        if (focus == 2) draw_roundrect_color_ext(_tx, _ty, _tx + _tw - 1, _ty + _th - 1, 10, 10, DEMO_COOL, DEMO_COOL, true);
        if (demo_press(demo_mouse_in(_tx, _ty, _tw, _th))) touch(2);
        demo_text(_tx + 12, _ty + 4, "Text   (matches are marked; tap a field to type)", DEMO_SOFT, 16);
        draw_text_marked(_tx + 12, _ty + 30, _tw - 24, _th - 36);
        // the replacement and its result
        if (demo_field(24, 490, 836, 60, "Replace with   ($1, ${name}, $0, $$)", with_text, focus == 3)) touch(3);
        demo_round(24, 558, 836, 80, DEMO_PANEL, 10);
        demo_text(36, 562, "Result of regex_replace", DEMO_SOFT, 16);
        draw_set_font(fnt_rx_mono);
        var _lines = string_split(string_replace_all(replaced, "\r", ""), "\n");
        for (var _i = 0; _i < min(2, array_length(_lines)); _i++) draw_text_transformed_color(36, 584 + _i * 24, string_copy(_lines[_i], 1, 66), 0.8, 0.8, 0, DEMO_GOOD, DEMO_GOOD, DEMO_GOOD, DEMO_GOOD, 1);
        // examples
        demo_text(24, 646, "Examples", DEMO_SOFT, 16);
        for (var _i = 0; _i < array_length(presets); _i++) if (demo_button(24 + _i * 176, 668, 168, 40, presets[_i].name, _i == preset, 18)) load(_i);
        // the matches and their groups
        demo_panel(876, 76, 380, 584);
        if (error != "")
        {
            demo_text(896, 90, re < 0 ? "The pattern is wrong" : "The search stopped", DEMO_BAD, 26);
            demo_text_wrapped(896, 130, error, DEMO_BAD, 18, 340);
        }
        else
        {
            var _n = array_length(matches);
            demo_text(896, 88, _n == 1 ? "1 match" : $"{_n} matches", DEMO_TEXT, 30);
            demo_text(1236, 98, $"{string_format(took, 1, 2)} ms", DEMO_SOFT, 16, fa_right);
            var _y = 134;
            for (var _i = 0; _i < _n && _y < 560; _i++)
            {
                var _m = matches[_i], _c = RX_MARKS[_i mod array_length(RX_MARKS)];
                demo_round(896, _y + 6, 8, 18, _c, 4);
                demo_text(914, _y, $"\"{string_copy(_m.text, 1, 24)}\" at {_m.start}", DEMO_TEXT, 20);
                _y += 26;
                for (var _g = 1; _g < array_length(_m.groups) && _y < 560; _g++)
                {
                    var _name = regex_group_name(re, _g);
                    demo_text(930, _y, (_name != "" ? _name : $"${_g}") + " = " + (_m.starts[_g] > 0 ? $"\"{string_copy(_m.groups[_g], 1, 22)}\"" : "(no part)"), DEMO_SOFT, 18);
                    _y += 22;
                }
                _y += 4;
            }
            if (_n == 0) demo_text(896, 134, "Nothing matches.", DEMO_SOFT, 20);
            var _split = "";
            for (var _i = 0; _i < min(6, array_length(pieces)); _i++) _split += $"[{string_copy(string_replace_all(string_replace_all(pieces[_i], "\r", ""), "\n", " "), 1, 12)}] ";
            demo_text(896, 568, $"regex_split: {array_length(pieces)} pieces", DEMO_SOFT, 16);
            demo_text(896, 590, _split, DEMO_TEXT, 16);
        }
        demo_text(1066, 620, "Uses PCRE2 " + string_copy(regex_library_version(), 1, 5), DEMO_SOFT, 16, fa_center);
    };

    /// The text in lines, the characters of each match on a band of its colour, groups underlined
    static draw_text_marked = function(_x, _y, _w, _h)
    {
        draw_set_font(fnt_rx_mono);
        var _s = 0.8, _cw = string_width("M") * _s, _lh = 26, _len = string_length(text);
        var _mark = array_create(_len + 2, -1), _group = array_create(_len + 2, 0), _empty = [];
        for (var _i = 0; _i < array_length(matches); _i++)
        {
            var _m = matches[_i];
            if (_m.length == 0) array_push(_empty, _m.start);
            for (var _k = _m.start; _k < _m.start + _m.length; _k++) _mark[_k] = _i;
            for (var _g = 1; _g < array_length(_m.groups); _g++) for (var _k = _m.starts[_g]; _k < _m.starts[_g] + _m.lengths[_g]; _k++) if (_m.starts[_g] > 0) _group[_k] = _g;
        }
        var _col = 0, _row = 0, _line = "", _cols = floor(_w / _cw), _rows = floor(_h / _lh);
        for (var _k = 1; _k <= _len + 1; _k++)
        {
            var _ch = _k <= _len ? string_char_at(text, _k) : "\n";
            for (var _e = 0; _e < array_length(_empty); _e++) if (_empty[_e] == _k && _row < _rows)
            {
                var _ex = _x + _col * _cw - 1;
                draw_rectangle_color(_ex, _y + _row * _lh, _ex + 2, _y + _row * _lh + 22, DEMO_HOT, DEMO_HOT, DEMO_HOT, DEMO_HOT, false);
            }
            if (_ch == "\r") continue;
            if (_ch == "\n" || _col >= _cols)
            {
                if (_row < _rows) draw_text_transformed_color(_x, _y + _row * _lh, _line, _s, _s, 0, DEMO_TEXT, DEMO_TEXT, DEMO_TEXT, DEMO_TEXT, 1);
                _row++;
                _col = 0;
                _line = "";
                if (_ch == "\n") continue;
            }
            if (_row < _rows && _k <= _len && _mark[_k] >= 0)
            {
                var _c = RX_MARKS[_mark[_k] mod array_length(RX_MARKS)], _bx = _x + _col * _cw;
                draw_set_alpha(0.38);
                draw_rectangle_color(_bx, _y + _row * _lh, _bx + _cw, _y + _row * _lh + 22, _c, _c, _c, _c, false);
                draw_set_alpha(1);
                if (_group[_k] > 0) draw_rectangle_color(_bx, _y + _row * _lh + 21, _bx + _cw, _y + _row * _lh + 23, _c, _c, _c, _c, false);
            }
            _line += _ch;
            _col++;
        }
    };
    static clean = function() { if (re > 0) regex_free(re); re = -1; };
}

/// Words that wrap at a width
function demo_text_wrapped(_x, _y, _text, _color, _size, _w)
{
    draw_set_font(fnt_rx);
    var _s = _size / 32;
    draw_text_ext_transformed_color(_x, _y, _text, _size * 1.25 / _s, _w / _s, _s, _s, 0, _color, _color, _color, _color, 1);
}

/// Speed: GMRegex against plain GML that does the same job
function DemoSpeedPage(_rounds) constructor
{
    title = "Speed";
    rounds = _rounds;
    round_now = 0;
    index = 0;
    done = false;
    log = [];
    // a text of about 60 KB: words, numbers and e-mail addresses
    var _words = ["goblin", "sword", "castle", "42", "gold", "ana@kaguva.games", "dragon", "1999", "bob@example.org", "shield", "night", "7"];
    text = "";
    for (var _i = 0; _i < 6000; _i++) text += _words[(_i * 7 + _i div 13) mod array_length(_words)] + ((_i mod 11) == 10 ? "\n" : " ");
    names = [];
    for (var _i = 0; _i < 2000; _i++) array_push(names, _i mod 5 == 0 ? $"bad name {_i}" : $"Player_{_i}");
    rows = [
        { name: "Count the numbers in a 60 KB text", gml: "GML, string_foreach", ext: "regex_count_matches(\"\\d+\")", a: [], b: [], more: [] },
        { name: "Check 2,000 player names (letter, then 2-15 letters, digits or _)", gml: "GML, char by char", ext: "regex_test_many, one call", a: [], b: [],
          more: [{ name: "1.0: regex_test_full per name", list: [] }] },
        { name: "Find the 1,000 e-mail addresses in a 60 KB text", gml: "GML, string_split, then look for @", ext: "regex_find_all, one call", a: [], b: [],
          more: [{ name: "regex_match_all, structs", list: [] }, { name: "1.0: a call per value", list: [] }] },
        { name: "Replace every number in a 60 KB text", gml: "GML, string_foreach into a buffer", ext: "regex_replace", a: [], b: [], more: [] },
        { name: "A runaway pattern on 30 characters", gml: "(no GML way)", ext: "stopped by the match limit", a: [], b: [], more: [] }];

    // The GML side reads the text once from start to end (string_foreach, string_split): string_char_at(_t, _i) in a loop
    // starts from the beginning of the text at every call in a browser, and took 50 s there for 60 KB.
    static gml_count_numbers = function(_t)
    {
        var _s = { n: 0, inside: false };
        string_foreach(_t, method(_s, function(_ch)
        {
            var _c = ord(_ch), _d = _c >= 48 && _c <= 57;
            if (_d && !inside) n++;
            inside = _d;
        }));
        return _s.n;
    };
    static gml_name_ok = function(_s)
    {
        var _len = string_length(_s);
        if (_len < 3 || _len > 16) return false;
        for (var _i = 1; _i <= _len; _i++)
        {
            var _c = ord(string_char_at(_s, _i));
            var _letter = (_c >= 65 && _c <= 90) || (_c >= 97 && _c <= 122);
            if (_i == 1 ? !_letter : !(_letter || (_c >= 48 && _c <= 57) || _c == 95)) return false;
        }
        return true;
    };
    static gml_emails = function(_t)
    {
        var _out = [], _words = string_split(string_replace_all(_t, "\n", " "), " ", true);
        for (var _i = 0; _i < array_length(_words); _i++) if (string_pos("@", _words[_i]) > 1) array_push(_out, _words[_i]);
        return _out;
    };
    static gml_replace_numbers = function(_t)
    {
        var _s = { b: buffer_create(string_byte_length(_t) + 1, buffer_grow, 1), inside: false };
        string_foreach(_t, method(_s, function(_ch)
        {
            var _c = ord(_ch), _d = _c >= 48 && _c <= 57;
            if (!_d) buffer_write(b, buffer_text, _ch);
            else if (!inside) buffer_write(b, buffer_text, "#");
            inside = _d;
        }));
        buffer_write(_s.b, buffer_u8, 0);
        var _out = buffer_peek(_s.b, 0, buffer_string);
        buffer_delete(_s.b);
        return _out;
    };
    static measure = function(_row)
    {
        var _t0 = get_timer(), _r1 = 0, _r2 = 0, _t2 = -1, _t3 = -1, _t4 = -1;
        switch (_row)
        {
            case 0: _r1 = gml_count_numbers(text); _t0 = [_t0, get_timer()]; _r2 = regex_count_matches("\\d+", text); break;
            case 1:
                for (var _i = 0; _i < 2000; _i++) _r1 += gml_name_ok(names[_i]);
                _t0 = [_t0, get_timer()];
                var _re = regex_compile("[A-Za-z][A-Za-z0-9_]{2,15}");
                var _ok = regex_test_many(_re, names, true);
                for (var _i = 0; _i < array_length(_ok); _i++) _r2 += _ok[_i] ? 1 : 0;
                _t2 = get_timer();
                var _r3 = 0;
                for (var _i = 0; _i < 2000; _i++) _r3 += regex_test_full(_re, names[_i]);
                _t3 = get_timer();
                regex_free(_re);
                if (_r3 != _r1) rx_log($"  speed: names one call each gave {_r3}");
                break;
            case 2:
                _r1 = array_length(gml_emails(text));
                _t0 = [_t0, get_timer()];
                var _mail = "[\\w.+-]+@[\\w-]+\\.[\\w.]+";
                _r2 = array_length(regex_find_all(_mail, text));
                _t2 = get_timer();
                var _r3 = array_length(regex_match_all(_mail, text));
                _t3 = get_timer();
                var _r4 = array_length(__regex_match_all_each(_mail, text));
                _t4 = get_timer();
                if (_r3 != _r1 || _r4 != _r1) rx_log($"  speed: e-mails as structs gave {_r3} and {_r4}");
                break;
            case 3: _r1 = string_length(gml_replace_numbers(text)); _t0 = [_t0, get_timer()]; _r2 = string_length(regex_replace("\\d+", text, "#")); break;
            case 4: _t0 = [_t0, get_timer()]; regex_test("^(a+)+$", string_repeat("a", 30) + "!"); _r1 = 1; _r2 = 1; break;
        }
        var _t1 = _t2 >= 0 ? _t2 : get_timer();
        if (_t3 >= 0) array_push(rows[_row].more[0].list, (_t3 - _t2) / 1000);
        if (_t4 >= 0) array_push(rows[_row].more[1].list, (_t4 - _t3) / 1000);
        if (_r1 != _r2) rx_log($"  speed: row {_row} gave {_r1} in GML and {_r2} with GMRegex");
        array_push(rows[_row].a, (_t0[1] - _t0[0]) / 1000);
        array_push(rows[_row].b, (_t1 - _t0[1]) / 1000);
    };
    static middle = function(_list)
    {
        if (array_length(_list) == 0) return 0;
        var _c = array_create(array_length(_list));
        array_copy(_c, 0, _list, 0, array_length(_list));
        array_sort(_c, true);
        return _c[array_length(_c) div 2];
    };
    static step = function(_seconds)
    {
        if (done) return;
        measure(index);
        index++;
        if (index >= array_length(rows)) { index = 0; round_now++; }
        if (round_now >= rounds)
        {
            done = true;
            for (var _i = 0; _i < array_length(rows); _i++)
            {
                var _line = $"speed: {rows[_i].name}: {rows[_i].gml} {string_format(middle(rows[_i].a), 1, 2)} ms, {rows[_i].ext} {string_format(middle(rows[_i].b), 1, 2)} ms";
                var _more = rows[_i].more;
                for (var _j = 0; _j < array_length(_more); _j++) _line += $", {_more[_j].name} {string_format(middle(_more[_j].list), 1, 2)} ms";
                array_push(log, _line);
            }
        }
    };
    static scene = function() {};
    static draw = function()
    {
        demo_round(24, 76, 1232, 584, DEMO_PANEL, 18);
        demo_text(48, 92, "Middle value of the rounds, in milliseconds, on this device", DEMO_SOFT, 20);
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i], _y = 140 + _i * 100;
            demo_text(48, _y, _r.name, DEMO_TEXT, 24);
            var _a = middle(_r.a), _b = middle(_r.b);
            demo_text(64, _y + 36, _r.gml, DEMO_SOFT, 20);
            demo_text(560, _y + 36, string_pos("(", _r.gml) == 1 ? "" : string_format(_a, 1, 2), DEMO_HOT, 22, fa_right);
            demo_text(620, _y + 36, _r.ext, DEMO_SOFT, 20);
            demo_text(1220, _y + 36, string_format(_b, 1, 2), DEMO_GOOD, 22, fa_right);
            var _more = _r.more, _line = "";
            for (var _j = 0; _j < array_length(_more); _j++) _line += (_j > 0 ? "    " : "") + $"{_more[_j].name}: {string_format(middle(_more[_j].list), 1, 2)}";
            if (_line != "") demo_text(1220, _y + 64, _line, DEMO_SOFT, 17, fa_right);
        }
        demo_text(DEMO_W / 2, 668, done ? $"{rounds} rounds done" : $"Round {round_now + 1} of {rounds}...", DEMO_SOFT, 22, fa_center);
        if (done && demo_button(1040, 610, 196, 40, "Again", false, 20))
        {
            done = false; round_now = 0; index = 0;
            for (var _i = 0; _i < array_length(rows); _i++)
            {
                rows[_i].a = []; rows[_i].b = [];
                var _more = rows[_i].more;
                for (var _j = 0; _j < array_length(_more); _j++) _more[_j].list = [];
            }
        }
    };
    static clean = function() {};
}
