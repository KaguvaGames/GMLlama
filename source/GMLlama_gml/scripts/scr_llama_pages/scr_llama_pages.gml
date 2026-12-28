// The demo's pages. Each has update(), draw(x, y, w, h) and destroy().

// ---- Menu --------------------------------------------------------------------------------------------------------------

function MenuPage() constructor
{
    shot = 0;
    static update = function()
    {
        if (!global.autotest) return;
        if (++shot == 30) demo_screenshot("menu");
        if (shot == 40) demo_next();
    };
    static draw = function(_x, _y, _w, _h)
    {
        _y = demo_text(_x, _y + 10, _w, "GMLlama", c_white, fnt_llama_big);
        _y = demo_text(_x, _y, _w, "A language model inside the game: no internet, no account. Characters that answer the player, and answers your code can read.", #B8C0CC);
        _y += 16;
        var _bw = min(_w, 640);
        if (demo_button(_x, _y, _bw, 80, "Talk to the innkeeper")) global.demo_go = 1;
        _y += 96;
        if (demo_button(_x, _y, _bw, 80, "Game tools: quests, choices, meaning")) global.demo_go = 2;
        _y += 96;
        if (demo_button(_x, _y, _bw, 80, "Self-test")) global.demo_go = 3;
        _y += 110;
        var _speaker = file_exists(DEMO_BIG_MODEL) && os_browser == browser_not_a_browser ? "Qwen2.5 0.5B" : "SmolLM 135M";
        _y = demo_text(_x, _y, _w, "GMLlama " + llama_get_version() + ", llama.cpp " + llama_get_library_version() + ". Characters speak with " + _speaker + ".", #8A93A0);
        if (llama_get_support() != LlamaStatus.Ok) demo_text(_x, _y, _w, llama_get_support_reason(), c_yellow);
    };
    static destroy = function() {};
}

// ---- Game tools: answers the game's code reads ------------------------------------------------------------------------

function QuestPage() constructor
{
    // the answer is always JSON of this shape: a grammar made from the schema allows nothing else
    static schema = @'{"type":"object","properties":{
        "title":{"type":"string","maxLength":40},
        "giver":{"type":"string","maxLength":30},
        "goal":{"type":"string","maxLength":120},
        "danger":{"enum":["low","medium","high"]},
        "reward_gold":{"type":"integer","minimum":10,"maximum":500}},
        "required":["title","giver","goal","danger","reward_gold"],"additionalProperties":false}';
    static moods = ["friendly", "suspicious", "angry"];
    // what the player may mean: a name, and a sentence that says it (the vectors compare sentences better than names)
    static intents = ["buy something", "sell my loot", "ask the way", "pick a fight", "say goodbye"];
    // two short sentences for each: the nearest sentence gives the intent (index div 2). Small vector models compare words
    // as much as meaning, so short, plain examples work best
    static examples = ["I want to buy that.", "How much does this cost?", "I want to sell my loot.", "What will you pay me for these?",
        "Which way to the castle?", "Where is the road to town?", "I will fight you!", "Draw your sword.", "Goodbye.", "I have to go now, see you later."];
    chat = -1;
    quest = undefined;
    quest_info = "";
    quest_job = -1;
    mood = "";
    mood_job = -1;
    embedder = -1;
    embed_error = "";
    intent_vectors = undefined;
    intent_line = "";
    intent_result = "";
    seed = 1;
    step = 0;

    static ready = function() { return demo_speaker_problem() == ""; };
    static make_quest = function()
    {
        if (!ready() || quest_job >= 0) return;
        if (chat < 0)
        {
            var _o = new LlamaChatOptions();
            _o.system = "You write short quests for a fantasy role-playing game. Answer only with JSON.";
            chat = llama_chat_create(demo_speaker_model(), _o);
        }
        llama_chat_reset(chat);
        var _s = new LlamaSettings();
        _s.json_schema = schema;
        _s.seed = seed++;
        _s.max_tokens = 160;
        _s.temperature = 0.9;
        quest_info = "writing...";
        quest_job = llama_chat_say(chat, "Write a new quest for the village of Oakford.", _s, method(self, function(_r)
        {
            quest_job = -1;
            quest = llama_result_json(_r);
            quest_info = _r.status != LlamaStatus.Ok ? _r.error_message : (quest == undefined ? "not JSON: " + _r.text : string(_r.tokens) + " tokens, " + string_format(_r.tokens_per_second, 1, 1) + " tokens/s");
        }));
    };
    static guard_mood = function()
    {
        if (!ready() || mood_job >= 0) return;
        var _s = new LlamaSettings();
        _s.grammar = llama_grammar_choice(array_map(moods, function(_m) { return " " + _m; }));    // the space belongs to the word, see scr_llama_inn
        _s.seed = seed++;
        _s.temperature = 1;
        mood = "...";
        mood_job = llama_complete(demo_speaker_model(), "A tired town guard meets a stranger with a bloody sword at midnight. The guard's mood (friendly, suspicious or angry) is:", _s, method(self, function(_r)
        {
            mood_job = -1;
            mood = _r.status == LlamaStatus.Ok ? string_trim(_r.text) : _r.error_message;
        }));
    };
    static understand = function(_line)
    {
        intent_line = _line;
        intent_result = "...";
        if (embedder < 0)
        {
            embedder = llama_model_load(DEMO_EMBED_MODEL, undefined, method(self, function(_i) { if (!_i.ready) embed_error = _i.error_message; }));
            llama_embed(embedder, examples, method(self, function(_r) { if (_r.status == LlamaStatus.Ok) intent_vectors = _r.vectors; else embed_error = _r.error_message; }));
        }
        llama_embed(embedder, [_line], method(self, function(_r)
        {
            if (_r.status != LlamaStatus.Ok) { intent_result = _r.error_message; return; }
            if (intent_vectors == undefined) { intent_result = embed_error; return; }
            var _best = llama_vector_nearest(_r.vectors[0], intent_vectors);
            intent_result = intents[_best div 2] + "  (" + string_format(llama_vector_similarity(_r.vectors[0], intent_vectors[_best]), 1, 2) + ")";
        }));
    };
    static update = function()
    {
        if (!global.autotest) return;
        step++;
        if (step == 2) understand("Can I buy that shiny shield from you?");
        if (step > 2 && step < 100000 && ready()) { make_quest(); guard_mood(); step = 100000; }
        if (step > 100000 && quest_job < 0 && mood_job < 0 && intent_result != "...")
        {
            check("quest is JSON with every field", is_struct(quest) && variable_struct_exists(quest, "reward_gold") && variable_struct_exists(quest, "danger"), quest_info);
            check("guard mood is a choice", array_contains(moods, mood), mood);
            check("the shield question is buying", string_pos("buy something", intent_result) == 1, intent_result);
            step = -1000000;
        }
        if (step == -1000000 + 5) demo_screenshot("tools");
        if (step == -1000000 + 20) demo_next();
    };
    static draw = function(_x, _y, _w, _h)
    {
        var _problem = demo_speaker_problem();
        if (_problem != "") _y = demo_text(_x, _y, _w, _problem, c_yellow);
        var _bw = min(420, _w * 0.4);
        // a quest as JSON
        if (demo_button(_x, _y, _bw, 64, "New quest (JSON)")) make_quest();
        var _qx = _x + _bw + 20, _qw = _w - _bw - 20, _qy = _y;
        if (is_struct(quest))
        {
            _qy = demo_text(_qx, _qy, _qw, string(quest[$ "title"]) + "  -  from " + string(quest[$ "giver"]), #F2E2B8);
            _qy = demo_text(_qx, _qy, _qw, string(quest[$ "goal"]));
            _qy = demo_text(_qx, _qy, _qw, "Danger: " + string(quest[$ "danger"]) + "    Reward: " + string(quest[$ "reward_gold"]) + " gold", #9CC3FF);
        }
        _qy = demo_text(_qx, _qy, _qw, quest_info, #8A93A0);
        _y = max(_y + 80, _qy + 10);
        // one of a few words, with a grammar
        if (demo_button(_x, _y, _bw, 64, "Guard's mood (choice)")) guard_mood();
        demo_text(_qx, _y + 14, _qw, mood == "" ? "friendly, suspicious or angry: the model can't answer anything else" : "The guard is " + mood, mood == "" ? #8A93A0 : c_white);
        _y += 90;
        // what the player meant, with sentence vectors
        if (demo_button(_x, _y, _bw, 64, "What did I mean?")) demo_ask("Say something to the shopkeeper", method(self, understand));
        var _iy = demo_text(_qx, _y, _qw, intent_line == "" ? "Type anything: the nearest of " + string(array_length(intents)) + " intents is found by meaning, not words" : "\"" + intent_line + "\"", #9CC3FF);
        if (intent_result != "") demo_text(_qx, _iy, _qw, "means: " + (intent_vectors == undefined && embed_error != "" ? embed_error : intent_result));
    };
    static destroy = function()
    {
        if (chat >= 0) llama_chat_destroy(chat);
        if (embedder >= 0) llama_model_unload(embedder);
    };
}
