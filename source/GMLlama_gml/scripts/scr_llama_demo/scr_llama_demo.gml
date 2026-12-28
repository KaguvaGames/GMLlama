// GMLlama demo: the models, screen helpers, the log and the autotest.

#macro DEMO_CHAT_MODEL "llama/models/smollm-135m-instruct-q8_0.gguf"
#macro DEMO_BIG_MODEL "llama/models/qwen2.5-0.5b-instruct-q4_k_m.gguf"
#macro DEMO_EMBED_MODEL "llama/models/bge-small-en-v1.5-q8_0.gguf"

/// The model the characters speak with: Qwen2.5 0.5B when tools/fetch_models.sh demo put it there, else SmolLM 135M
function demo_speaker_model()
{
    if (global.demo_speaker < 0)
    {
        var _big = os_browser == browser_not_a_browser && file_exists(DEMO_BIG_MODEL);
        var _own = os_browser == browser_not_a_browser ? environment_get_variable("GMLLAMA_MODEL") : "";     // any other .gguf file
        global.demo_speaker_name = _own != "" ? filename_name(_own) : (_big ? "Qwen2.5 0.5B" : "SmolLM 135M");
        global.demo_speaker = llama_model_load(_own != "" ? _own : (_big ? DEMO_BIG_MODEL : DEMO_CHAT_MODEL), undefined, function(_i)
        {
            if (_i.ready) global.demo_speaker_device = _i.device == LlamaDevice.Graphics ? _i.device_name : "the processor";
            if (_i.ready) demo_log("speaker: " + _i.name + ", " + string(_i.threads) + " threads, " + (_i.device == LlamaDevice.Graphics ? _i.device_name : "processor") + ", " + string(round(_i.load_ms)) + " ms");
            else global.demo_speaker_error = _i.error_message;
        });
        if (global.demo_speaker < 0) global.demo_speaker_error = llama_last_error();
    }
    return global.demo_speaker;
}

/// A line that says what is not ready yet, or "" when the speaker can talk
function demo_speaker_problem()
{
    if (llama_get_support() != LlamaStatus.Ok) return llama_get_support_reason();
    if (global.demo_speaker_error != "") return "The model did not load: " + global.demo_speaker_error + "\nRun tools/fetch_models.sh, then build again.";
    if (!llama_model_is_ready(demo_speaker_model())) return "Loading " + global.demo_speaker_name + "...";
    return "";
}

// ---- the screen: it has the shape of the window, and is 720 units wide or high, so letters are readable on a phone --------

function demo_screen()
{
    var _w = os_browser == browser_not_a_browser ? window_get_width() : browser_width, _h = os_browser == browser_not_a_browser ? window_get_height() : browser_height;
    if (_w < 8 || _h < 8) return;
    if (os_browser != browser_not_a_browser && (window_get_width() != _w || window_get_height() != _h)) window_set_size(_w, _h);
    var _scale = min(_w, _h) / 720;
    global.gui_w = round(_w / _scale);
    global.gui_h = round(_h / _scale);
    if (_w == global.window_w && _h == global.window_h) return;
    global.window_w = _w;
    global.window_h = _h;
    surface_resize(application_surface, _w, _h);
    display_set_gui_size(global.gui_w, global.gui_h);
}

/// Text in a column of _w units. Returns where the next line starts
function demo_text(_x, _y, _w, _str, _col = c_white, _font = fnt_llama)
{
    draw_set_font(_font);
    var _line = _font == fnt_llama ? 34 : 54;
    draw_set_colour(_col);
    draw_text_ext(_x, _y, _str, _line, _w);
    draw_set_colour(c_white);
    var _h = string_height_ext(_str, _line, _w);
    draw_set_font(fnt_llama);
    return _y + max(_line, _h) + 6;
}

/// A button; true in the frame it is pressed
function demo_button(_x, _y, _w, _h, _label, _on = false, _font = fnt_llama)
{
    var _over = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? #2F6FD0 : (_over ? #3A404C : #30353F));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 16, 16, false);
    draw_set_font(_font);
    draw_set_colour(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_ext(_x + _w / 2, _y + _h / 2, _label, 30, _w - 12);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_llama);
    return _over && mouse_check_button_pressed(mb_left) && !global.autotest;
}

/// A filled rectangle. Not draw_rectangle: in the iOS simulator, one that follows a circle is full of holes
function demo_box(_x1, _y1, _x2, _y2)
{
    var _y = (_y1 + _y2) / 2;
    if (_x2 > _x1 && _y2 > _y1) draw_line_width(_x1, _y, _x2, _y, _y2 - _y1);
}

/// The player types a line: a box from the system (on phones and in browsers too). The answer comes to _callback(text)
function demo_ask(_title, _callback)
{
    global.demo_asking = { number: get_string_async(_title, ""), callback: _callback };
}

/// obj_llama_app's Async - Dialog event
function demo_dialog_event()
{
    if (global.demo_asking == undefined || async_load[? "id"] != global.demo_asking.number) return;
    var _a = global.demo_asking;
    global.demo_asking = undefined;
    if (async_load[? "status"] && string_trim(async_load[? "result"]) != "") _a.callback(string_trim(async_load[? "result"]));
}

// ---- the log and the autotest -----------------------------------------------------------------------------------------

function demo_log(_str)
{
    show_debug_message("GMLlama " + _str);
    array_push(global.demo_lines, _str);
    if (os_browser != browser_not_a_browser) return;    // there the test script reads the console
    var _name = "gmllama_autotest_log.txt", _f = array_length(global.demo_lines) == 1 ? file_text_open_write(_name) : file_text_open_append(_name);
    if (_f < 0) return;
    file_text_write_string(_f, _str);
    file_text_writeln(_f);
    file_text_close(_f);
}

function demo_screenshot(_tag)
{
    // in a browser the test script takes the picture when it sees the line in the console
    if (os_browser == browser_not_a_browser) screen_save("gmllama_autotest_" + _tag + ".png");
    else global.demo_hold = current_time + 4000;
    demo_log("screenshot " + _tag);
}

function check(_name, _good, _detail = "")
{
    if (_good) global.demo_passed++;
    else global.demo_failed++;
    demo_log((_good ? "PASS " : "FAIL ") + _name + (_good || _detail == "" ? "" : ": " + string(_detail)));
    return _good;
}
function check_eq(_name, _got, _want) { return check(_name, _got == _want, "got " + string(_got) + ", want " + string(_want)); }

/// Autotest: the next page, or the end
function demo_next()
{
    var _n = global.demo_test_order_at + 1;
    if (_n < array_length(global.demo_test_order))
    {
        global.demo_test_order_at = _n;
        global.demo_go = global.demo_test_order[_n];
        return;
    }
    global.autotest = false;
    demo_log("done RESULT=" + (global.demo_failed == 0 ? "PASS" : "FAIL") + " passed=" + string(global.demo_passed) + " failed=" + string(global.demo_failed));
    if (os_browser == browser_not_a_browser) game_end();
}

/// The widest of `_sizes` (small to large) that the graphics card draws 30 times a second: measured once, at the start. _draw(width) draws the scene on a
/// surface that wide and returns the surface; reading a point of it makes the graphics card finish
function demo_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 32) _best = _sizes[_i];
    return _best;
}
