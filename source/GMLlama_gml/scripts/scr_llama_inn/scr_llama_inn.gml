// The inn: Mara the innkeeper answers whatever the player types. For every line the model does two things:
//   1. it picks how Mara feels about it (llama_grammar_choice: one of five words, nothing else is possible). That moves her face and the lights
//   2. it writes her answer, word by word
// Asked for work, it writes a quest as JSON of a fixed shape: the code reads it and unrolls a scroll.

/// What a mood does to the room: candles, moonlight, red, how far she leans over, smile, brows (-1 worried, 1 angry), eyes open, nod
function inn_mood(_name)
{
    switch (_name)
    {
        case "amused": return [1.15, 0.25, 0, 0.15, 1, -0.1, 0.62, -0.12];
        case "worried": return [0.32, 1.35, 0, 1, -0.55, -1, 1, 0.05];
        case "angry": return [0.80, 0.20, 0.85, 0.75, -0.95, 1, 0.80, 0.10];
        case "sad": return [0.50, 0.80, 0, 0, -0.75, -0.9, 0.55, 0.20];
    }
    return [1, 0.35, 0, 0, 0.75, 0, 0.95, 0];     // cheerful
}

function InnPage() constructor
{
    static moods = ["cheerful", "amused", "worried", "angry", "sad"];
    static replies = ["What's good to eat?", "What are those lights in the old mill?", "Your stew tastes like old boots!", "Do you have any work for me?"];
    // the answer about work: her words and what the game needs, in one go
    static quest_schema = @'{"type":"object","properties":{
        "title":{"type":"string","minLength":6,"maxLength":26},
        "goal":{"type":"string","minLength":20,"maxLength":75},
        "danger":{"enum":["low","medium","high"]},
        "reward_silver":{"type":"integer","minimum":20,"maximum":200},
        "mara_says":{"type":"string","minLength":30,"maxLength":130}},
        "required":["title","goal","danger","reward_silver","mara_says"],"additionalProperties":false}';

    whole_screen = !global.demo_show;
    npc = undefined;
    mood = "cheerful";
    mood_job = -1;
    quest_job = -1;
    quest = undefined;
    quest_open = 0;         // the scroll: 0 rolled up, 1 open
    asked = "";             // the player's last line
    words = "Welcome to the Rusty Kettle, traveller! Come in, sit down, and warm your paws.";
    shown = 0;              // how many letters of it she has said
    waiting = "";           // what the player said before the model was ready
    info = "";
    feel = inn_mood("cheerful");
    clock = 0;
    mouth = 0;
    blink = 2;
    look = 0;
    canvas = -1;
    step = 0;
    wide = 0;               // how many pixels wide the inn is drawn; 0: not measured yet
    seed = -1;              // -1: another answer each time
    failed = "";

    static start = function()
    {
        npc = new LlamaCharacter(demo_speaker_model(),
            "You are Mara, a big friendly bear who runs the Rusty Kettle inn in the village of Oakford. " +
            "You serve mushroom stew, fresh bread and apple cider. A room costs 5 silver a night. " +
            "You are proud of your cooking and get angry when somebody insults it. " +
            "You are secretly afraid of the strange lights in the old mill on the hill: nobody who went there at night came back. " +
            "Talk to the traveller in one or two short sentences, in character. Never say you are an AI.\n" +
            "This is how you talk:\nTraveller: Is it always this cold here?\nMara: Ha! This is summer, dear. Sit by the fire and I'll bring you something hot.\n" +
            "Traveller: Your inn is a pigsty.\nMara: A pigsty?! I scrubbed these floors with my own two paws! Say that again and you sleep in the barn.\n" +
            "Traveller: Who was that man in black?\nMara: Shh... not so loud. He never takes off his hood, and my candles go out when he walks in.");
        npc.settings.max_tokens = 70;
        npc.settings.temperature = 0.7;
        npc.settings.stop = ["\nTraveller:", "\nUser:", "("];     // no "(Mara smiles)"
    };
    static is_busy = function() { return mood_job >= 0 || quest_job >= 0 || (npc != undefined && npc.is_busy()); };
    static wants_work = function(_text)
    {
        _text = string_lower(_text);
        return string_pos("work", _text) > 0 || string_pos("job", _text) > 0 || string_pos("quest", _text) > 0;
    };

    static speak = function(_text)
    {
        if (npc == undefined) { waiting = _text; asked = _text; return; }
        if (is_busy()) return;
        asked = _text;
        words = "";
        shown = 0;
        info = "";
        failed = "";
        quest = undefined;
        // 1. how does she feel about it? A few examples show a small model what is meant
        var _s = new LlamaSettings();
        // the space belongs to the word: a model reads and writes " angry" as one piece, and "-> " would leave it with a piece it never saw there
        _s.grammar = llama_grammar_choice(array_map(moods, function(_m) { return " " + _m; }));
        _s.temperature = 0;
        _s.max_tokens = 6;
        mood_job = llama_complete(demo_speaker_model(),
            "Mara the innkeeper is proud of her food and afraid of the old mill. How does she feel when she hears each line?\n" +
            "\"Good evening!\" -> cheerful\n\"This soup is disgusting.\" -> angry\n\"Something moved near the mill last night.\" -> worried\n" +
            "\"A dog stole my hat and wore it.\" -> amused\n\"My grandmother died.\" -> sad\n\"Can I have a room?\" -> cheerful\n\"You are a terrible cook!\" -> angry\n" +
            "\"What is that strange light?\" -> worried\n\"Sorry, I was only joking.\" -> amused\n\"I need a job.\" -> cheerful\n\"" + string_replace_all(_text, "\"", "'") + "\" ->", _s, method(self, function(_r)
        {
            mood_job = -1;
            if (_r.status == LlamaStatus.Ok) mood = string_trim(_r.text);
            else { failed = _r.error_message; return; }
            // 2. what does she say?
            if (wants_work(asked)) ask_quest();
            else
            {
                npc.settings.seed = seed < 0 ? undefined : seed;
                npc.say(asked + " (Mara is " + mood + ".)", method(self, answered));
            }
        }));
    };
    static answered = function(_r)
    {
        if (_r.status != LlamaStatus.Ok) { failed = _r.status == LlamaStatus.Cancelled ? "" : _r.error_message; return; }
        words = _r.text;
        info = $"{_r.tokens} word pieces in {string_format(_r.generate_ms / 1000, 1, 1)} s, {round(_r.tokens_per_second)} a second";
    };
    static ask_quest = function()
    {
        var _s = new LlamaSettings();
        _s.json_schema = quest_schema;
        _s.max_tokens = 170;
        _s.temperature = 0.7;
        if (seed >= 0) _s.seed = seed;
        quest_job = llama_chat_say(npc.chat, asked + " (Mara offers a job: find out what the lights in the old mill are. Write it as JSON. title: a name for the job, as in a storybook. " +
            "goal: what the traveller has to do, starting with a verb. danger. reward_silver. mara_says: the words that come out of my mouth when I ask you to go there: 'I...')", _s, method(self, function(_r)
        {
            quest_job = -1;
            quest = llama_result_json(_r);
            if (is_struct(quest)) { answered(_r); words = string_trim(quest.mara_says, ["'", " "]); }
            else failed = _r.status == LlamaStatus.Ok ? "not JSON: " + _r.text : _r.error_message;
        }));
    };

    /// Moves her face and the lights towards the mood
    static live = function(_dt)
    {
        clock += _dt;
        if (npc != undefined && npc.is_busy()) words = npc.text;
        // she speaks at the speed of a voice; the model is usually faster
        var _n = string_length(words), _speaking = shown < _n;
        if (_speaking) shown = min(_n, shown + _dt * 34);
        var _open = 0;
        if (_speaking)
        {
            var _c = string_lower(string_char_at(words, max(1, floor(shown))));
            _open = string_pos(_c, "aeiouy") > 0 ? 0.85 : (string_pos(_c, " .,!?mbp") > 0 ? 0.05 : 0.4);
        }
        mouth += (_open - mouth) * (1 - exp(-_dt * 22));
        var _want = inn_mood(mood);
        for (var _i = 0; _i < 8; _i++) feel[_i] += (_want[_i] - feel[_i]) * (1 - exp(-_dt * 3.2));
        blink -= _dt;
        if (blink < -0.14) blink = 1.6 + 2.6 * abs(sin(clock * 12.7));
        look += (((mood == "worried" && sin(clock * 1.3) > 0) ? 1 : 0) - look) * (1 - exp(-_dt * 7));
        quest_open += ((is_struct(quest) && shown > 12 ? 1 : 0) - quest_open) * (1 - exp(-_dt * 5));
    };

    /// The room on a surface of its own, then stretched: a slow graphics card can take a smaller one
    static draw_room = function(_x, _y, _w, _h, _pixels)
    {
        draw_canvas(_w, _h, _pixels);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_tex_filter(false);
    };
    static draw_canvas = function(_w, _h, _pixels)
    {
        var _cw = max(2, round(_pixels)), _ch = max(2, round(_pixels * _h / _w));
        if (surface_exists(canvas) && (surface_get_width(canvas) != _cw || surface_get_height(canvas) != _ch)) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_cw, _ch);
        var _thinks = is_busy() && words == "" ? 1 : 0, _sway = sin(clock * 0.9), _talk = mouth * 0.06 * sin(clock * 9);
        surface_set_target(canvas);
        shader_set(shd_llama_inn);
        shader_set_uniform_f(shader_get_uniform(shd_llama_inn, "u_view"), _w / _h, clock, 0.24 * sin(clock * 0.23), 0.03 * sin(clock * 0.31));
        shader_set_uniform_f(shader_get_uniform(shd_llama_inn, "u_face"), mouth, feel[4], feel[5], blink < 0 ? 0 : feel[6]);
        shader_set_uniform_f(shader_get_uniform(shd_llama_inn, "u_head"), 0.07 * _sway + (look > 0.02 ? -0.30 * look : 0), feel[7] + _talk - 0.10 * _thinks, 0.05 * sin(clock * 0.6) + 0.10 * _thinks, look);
        shader_set_uniform_f(shader_get_uniform(shd_llama_inn, "u_light"), feel[0], feel[1], feel[2], feel[3]);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_cw, 0, 1, 0);
        draw_vertex_texture(0, _ch, 0, 1);
        draw_vertex_texture(_cw, _ch, 1, 1);
        draw_primitive_end();
        shader_reset();
        surface_reset_target();
        return canvas;
    };
    static scroll_line = function(_x, _y, _w, _text, _col, _scale)
    {
        draw_set_colour(_col);
        draw_text_ext_transformed(_x, _y, _text, 34, _w / _scale, _scale, _scale, 0);
        return _y + string_height_ext(_text, 34, _w / _scale) * _scale + 8;
    };
    static draw_scroll = function(_x, _y, _w)
    {
        if (quest_open < 0.02 || !is_struct(quest)) return;
        draw_set_font(fnt_llama);
        var _h = 360 * quest_open, _pad = 26;
        draw_set_alpha(0.35);
        draw_set_colour(c_black);
        demo_box(_x + 8, _y + 10, _x + _w + 8, _y + _h + 14);
        draw_set_alpha(1);
        draw_rectangle_colour(_x, _y, _x + _w, _y + _h, #E9D2A0, #D9BC82, #C9A568, #E2C78F, false);
        if (quest_open > 0.75)
        {
            draw_set_alpha(clamp((quest_open - 0.75) * 5, 0, 1));
            var _ty = _y + 26;
            _ty = scroll_line(_x + _pad, _ty, _w - _pad * 2, quest.title, #6B1F12, 1.18);
            draw_set_colour(#8A5A2C);
            demo_box(_x + _pad, _ty, _x + _w - _pad, _ty + 2);
            _ty = scroll_line(_x + _pad, _ty + 10, _w - _pad * 2, quest.goal, #3A2412, 0.92);
            scroll_line(_x + _pad, _y + 276, _w - _pad * 2, "Danger: " + quest.danger, quest.danger == "low" ? #2E5B22 : (quest.danger == "medium" ? #8A5A10 : #9A1F12), 0.92);
            scroll_line(_x + _pad, _y + 310, _w - _pad * 2, "Reward: " + string(quest.reward_silver) + " silver", #3A2412, 0.92);
            draw_set_alpha(1);
        }
        for (var _i = 0; _i < 2; _i++)
        {
            var _ry = _y + _i * _h;
            draw_rectangle_colour(_x - 10, _ry - 10, _x + _w + 10, _ry, #8A6233, #8A6233, #F1DDB0, #F1DDB0, false);
            draw_rectangle_colour(_x - 10, _ry, _x + _w + 10, _ry + 10, #F1DDB0, #F1DDB0, #7A5429, #7A5429, false);
        }
        draw_set_colour(c_white);
    };
    /// What was said, over the front of the counter
    static draw_words = function(_x, _y, _w, _h)
    {
        draw_set_alpha(0.62);
        draw_rectangle_colour(_x, _y, _x + _w, _y + _h, #120B08, #120B08, #0A0605, #0A0605, false);
        draw_set_alpha(1);
        var _tx = _x + 28, _tw = _w - 56, _ty = _y + 12;
        if (asked != "") _ty = demo_text(_tx, _ty, _tw, "You:  " + asked, #9CC3FF);
        // a long answer moves up, sentence part by sentence part, so that its end stays readable
        var _said = string_replace_all(string_replace_all(string_copy(words, 1, floor(shown)), "\n", " "), "  ", " "), _fits = (_w > global.gui_h ? 80 : 160);
        for (var _i = 0; _i < 300 && string_height_ext(_said, 34, _tw) > _fits; _i++)
        {
            var _cut = string_pos(" ", _said);
            if (_cut <= 0) break;
            _said = string_delete(_said, 1, _cut);
        }
        demo_text(_tx, _ty, _tw, failed != "" ? failed : (words == "" ? (is_busy() ? "..." : "") : _said), failed != "" ? c_yellow : #FFE9BE);
        draw_set_alpha(1);
    };

    static update = function()
    {
        if (global.demo_show) return;       // InnFilm moves everything
        live(min(0.1, delta_time / 1000000));
        if (npc == undefined && demo_speaker_problem() == "")
        {
            start();
            if (waiting != "") speak(waiting);
            waiting = "";
        }
        if (!global.autotest) return;
        // the autotest: an insult, then a question about work, and a picture of each
        step++;
        if (global.demo_speaker_error != "" && step < 100000) { check("speaker loads", false, global.demo_speaker_error); demo_next(); step = -2000000; return; }
        if (npc != undefined && step > 0 && step < 100000) { seed = 1; speak(replies[2]); step = 100000; }
        var _said = !is_busy() && shown >= string_length(words);
        if (step > 100010 && step < 200000 && _said)
        {
            // the tiny test model now and then says nothing at all: ask it again, three times at most
            if (failed == "" && words == "" && seed < 4) { seed++; speak(replies[2]); step = 100000; return; }
            check("innkeeper answers", failed == "" && string_length(words) > 0, failed);
            check("her mood is one of the five", array_contains(moods, mood), mood);
            demo_log("innkeeper, " + mood + ": " + words);
            step = 200000;
        }
        if (step == 200060) demo_screenshot("innkeeper");
        if (step == 200065)
        {
            // how long the graphics card needs for the inn: reading a point makes it finish
            var _pw = surface_get_width(canvas), _t0 = get_timer();
            repeat (10) draw_room(0, 0, global.gui_w, global.gui_h, _pw);
            surface_getpixel(canvas, 5, 5);
            demo_log("the inn: " + string((get_timer() - _t0) / 10000) + " ms a picture, " + string(_pw) + " wide");
        }
        if (step == 200070) { speak(replies[3]); step = 300000; }
        if (step > 300010 && step < 400000 && _said)
        {
            check("the job is JSON with every field", is_struct(quest) && variable_struct_exists(quest, "reward_silver") && variable_struct_exists(quest, "danger"), failed);
            demo_log("job: " + (is_struct(quest) ? json_stringify(quest) : "none"));
            step = 400000;
        }
        if (step == 400060) demo_screenshot("job");
        if (step == 400075) demo_next();
    };

    static draw = function(_x, _y, _w, _h)
    {
        if (global.demo_show) { film ??= new InnFilm(self); film.draw(); return; }
        var _tall = _h > _w, _rows = _tall ? 5 : 1, _bh = 50, _panel = 140 + (_tall ? 82 : 0) + _rows * (_bh + 8) + 8;
        var _room_h = _tall ? _h - _panel : _h;
        // one size on phones and in browsers, a larger one on a computer
        if (wide == 0)
        {
            var _me = self;
            wide = demo_best_width([360, 512, 640, 800, 960], method({ inn: _me, w: _w, h: _room_h }, function(_p) { return inn.draw_canvas(w, h, _p); }));
        }
        draw_room(_x, _y, _w, _room_h, _tall ? min(wide, 512) : wide);
        draw_scroll(_x + 60, _y + 84, min(330, _w - 120));
        var _py = _y + _h - _panel;
        draw_words(_x, _py, _w, _panel);
        var _problem = demo_speaker_problem();
        if (_problem != "") demo_text(_x + 220, _y + 20, _w - 240, _problem, c_yellow);
        else if (info != "") demo_text(_x + 220, _y + 20, _w - 240, info + ", " + mood, #C9B48C);
        // the buttons
        var _busy = is_busy(), _by = _y + _h - _rows * (_bh + 8) - 4, _n = array_length(replies);
        var _type_w = _tall ? _w - 32 : 150, _bw = _tall ? _w - 32 : (_w - 32 - _type_w - _n * 8) / _n, _bx = _x + 16;
        draw_set_font(fnt_llama);
        for (var _i = 0; _i <= _n; _i++)
        {
            var _label = _i == _n ? (_busy ? "Stop" : "Type...") : replies[_i];
            var _px = _tall ? _bx : _bx + _i * (_bw + 8), _pw = _i == _n ? _type_w : _bw, _qy = _tall ? _by + _i * (_bh + 8) : _by;
            if (small_button(_px, _qy, _pw, _bh, _label))
            {
                if (_i < _n) { if (!_busy) speak(replies[_i]); }
                else if (_busy) npc.stop();
                else demo_ask("Say to Mara", method(self, speak));
            }
        }
    };
    static small_button = function(_x, _y, _w, _h, _label)
    {
        var _hit = demo_button(_x, _y, _w, _h, ""), _s = min(0.85, (_w - 20) / max(1, string_width(_label)));
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_transformed(_x + _w / 2, _y + _h / 2, _label, _s, _s, 0);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        return _hit;
    };
    film = undefined;

    static destroy = function()
    {
        if (npc != undefined) npc.destroy();
        if (surface_exists(canvas)) surface_free(canvas);
    };
}

/// The film: 30 pictures a second in the folder show. The model really answers every line while the film is made; while it thinks, no
/// pictures are taken, and the time it took is written on the picture
function InnFilm(_inn) constructor
{
    inn = _inn;
    // what is typed, and the seconds the answer stays
    lines = ["Good evening! What's good to eat?", "What are those lights in the old mill?", "Your stew tastes like old boots!", "Sorry! Do you have any work for me?"];
    at = -1;
    phase = "load";
    t = 0;
    number = 0;
    typed = "";
    began = 0;

    static model_name = function()
    {
        // "qwen2.5-1.5b-instruct-q4_k_m.gguf" -> "Qwen2.5 1.5B"
        var _n = global.demo_speaker_name;
        return string_pos("qwen2.5-1.5b", _n) == 1 ? "Qwen2.5 1.5B" : _n;
    };
    static keep = function()
    {
        if (environment_get_variable("GMLLAMA_SHOW") == "talk") return;     // only the words, in the log
        screen_save("show/" + string_replace_all(string_format(number, 4, 0), " ", "0") + ".png");
        number++;
    };
    static label = function(_x, _y, _text, _alpha)
    {
        draw_set_font(fnt_llama);
        draw_set_alpha(0.55 * _alpha);
        draw_set_colour(c_black);
        draw_roundrect_ext(_x, _y, _x + string_width(_text) * 0.85 + 28, _y + 38, 14, 14, false);
        draw_set_alpha(_alpha);
        draw_set_colour(#F2D9A6);
        draw_text_transformed(_x + 14, _y + 5, _text, 0.85, 0.85, 0);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };
    static draw = function()
    {
        var _w = global.gui_w, _h = global.gui_h, _dt = 1 / 30, _run = true, _said = inn.shown >= string_length(inn.words) && !inn.is_busy();
        switch (phase)
        {
            case "load":
                if (global.demo_speaker_error != "" || llama_get_support() != LlamaStatus.Ok) { demo_log("film: " + global.demo_speaker_error); game_end(); return; }
                if (demo_speaker_problem() != "") return;
                inn.start();
                inn.seed = max(0, real("0" + string_digits(environment_get_variable("GMLLAMA_SEED"))));
                phase = "welcome";
                break;
            case "welcome":
                if (_said && t > 105) next();
                break;
            case "type":            // the player types
                typed = string_copy(lines[at], 1, ceil(t * 1.1));
                inn.asked = typed + (t mod 16 < 9 ? "|" : "");
                if (t > string_length(lines[at]) / 1.1 + 12) { phase = "think"; began = current_time; inn.speak(lines[at]); }
                break;
            case "think":           // the model works: the film waits
                if (inn.is_busy()) { _run = false; break; }
                demo_log($"film: {lines[at]} [{inn.mood}] {inn.words} ({inn.info}) {inn.failed} {is_struct(inn.quest) ? json_stringify(inn.quest) : ""}");
                seconds = (current_time - began) / 1000;
                phase = "answer";
                t = 0;
                break;
            case "answer":
                if (_said) { hold++; if (hold > (is_struct(inn.quest) ? 120 : 54)) next(); }
                break;
        }
        if (!_run) return;
        t++;
        inn.live(_dt);
        inn.draw_room(0, 0, _w, _h, window_get_width());
        inn.draw_scroll(70, 90, 340);
        inn.draw_words(0, _h - 134, _w, 134);
        label(20, 20, "The bear's words come from a language model inside the game, without internet", phase == "welcome" ? clamp(t / 12, 0, 1) : (phase == "type" && at == 0 ? clamp(1 - t / 12, 0, 1) : 0));
        if (phase == "answer") label(20, 20, $"{model_name()} on {global.demo_speaker_device}: mood and words in {string_format(seconds, 1, 1)} s", clamp(t / 10, 0, 1));
        keep();
        if (phase == "end") game_end();
    };
    seconds = 0;
    hold = 0;
    static next = function()
    {
        hold = 0;
        t = 0;
        at++;
        if (at >= array_length(lines)) { phase = "end"; return; }
        phase = "type";
        inn.words = "";
        inn.shown = 0;
        inn.quest = undefined;
    };
}
