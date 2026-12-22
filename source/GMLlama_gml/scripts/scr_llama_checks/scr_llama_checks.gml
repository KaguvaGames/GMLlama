// The self-test: every function, wrong input and wrong order, repeatable answers, grammars, speed.
// Steps run one after another; a step that starts work sets `wait` and the callback clears it.

function TestPage() constructor
{
    lines = [];        // what the page shows
    at = 0;
    wait = false;
    wait_since = 0;
    model = -1;
    embedder = -1;
    chat = -1;
    first = "";
    tokens = "";
    last = undefined;
    vectors = undefined;
    speed = [];
    hashes = [];
    ended = false;

    static say = function(_s) { array_push(lines, _s); if (array_length(lines) > 200) array_delete(lines, 0, 1); demo_log(_s); };
    static ok = function(_name, _good, _detail = "") { var _r = check(_name, _good, _detail); array_push(lines, (_r ? "ok  " : "FAIL  ") + _name); return _r; };
    static eq = function(_name, _got, _want) { return ok(_name, _got == _want, "got " + string(_got) + ", want " + string(_want)); };
    /// Settings for repeatable answers
    static fixed = function(_seed = 42, _max = 40)
    {
        var _s = new LlamaSettings();
        _s.seed = _seed;
        _s.max_tokens = _max;
        _s.temperature = 0.8;
        return _s;
    };
    static go = function() { wait = true; wait_since = current_time; };
    static done = function() { wait = false; };
    /// A text's fingerprint for the log: the same on every machine when the answers are the same
    static hash = function(_s) { return string_copy(sha1_string_utf8(_s), 1, 12); };

    steps = [
        // ---- before anything is loaded: wrong input and wrong order, answered at once ---------------------------------
        function()
        {
            say("GMLlama " + llama_get_version() + ", llama.cpp " + llama_get_library_version());
            ok("support", llama_get_support() == LlamaStatus.Ok, llama_get_support_reason());
            ok("system info", string_length(llama_get_system_info()) > 0);
            var _st = llama_get_stats();
            eq("nothing loaded yet", _st.models + _st.chats + _st.jobs, 0);
            eq("empty file name", llama_model_load("", undefined, function(_i) {}), LlamaStatus.InvalidArgument);
            ok("last_error says why", string_length(llama_last_error()) > 0);
            var _o = new LlamaModelOptions();
            _o.threads = 999;
            eq("too many threads", llama_model_load(DEMO_CHAT_MODEL, _o, function(_i) {}), LlamaStatus.InvalidArgument);
            eq("chat of no model", llama_chat_create(12345, undefined), LlamaStatus.InvalidHandle);
            eq("say to no chat", llama_chat_say(12345, "hi", undefined, function(_r) {}), LlamaStatus.InvalidHandle);
            eq("complete with no model", llama_complete(12345, "hi", undefined, function(_r) {}), LlamaStatus.InvalidHandle);
            eq("embed with no model", llama_embed(12345, ["hi"], function(_r) {}), LlamaStatus.InvalidHandle);
            eq("cancel no job", llama_job_cancel(12345), LlamaStatus.InvalidHandle);
            ok("no job is active", !llama_job_is_active(12345));
            eq("unload no model", llama_model_unload(12345), LlamaStatus.InvalidHandle);
            eq("destroy no chat", llama_chat_destroy(12345), LlamaStatus.InvalidHandle);
            ok("info of no model", !llama_model_get_info(12345).ready);
        },
        // a file that isn't there: the callback says so
        function()
        {
            go();
            var _m = llama_model_load("llama/models/not_there.gguf", undefined, method(self, function(_i)
            {
                eq("missing file", _i.status, LlamaStatus.FileNotFound);
                // a model that failed keeps its number, with the reason, until it is unloaded
                eq("failed model says why", llama_model_get_info(_i.model).status, LlamaStatus.FileNotFound);
                eq("unload a failed model", llama_model_unload(_i.model), LlamaStatus.Ok);
                done();
            }));
            if (!ok("missing file starts", _m >= 0)) done();
        },
        // a file that isn't a model
        function()
        {
            go();
            var _m = llama_model_load("llama/ofl-notosans.txt", undefined, method(self, function(_i)
            {
                ok("not a model", !_i.ready && _i.status != LlamaStatus.Ok, _i.status);
                llama_model_unload(_i.model);
                done();
            }));
            if (_m < 0) done();
        },
        // ---- the chat model ------------------------------------------------------------------------------------------
        function()
        {
            go();
            var _t = current_time;
            model = llama_model_load(DEMO_CHAT_MODEL, undefined, method(self, function(_i)
            {
                ok("model loads", _i.ready, _i.error_message);
                if (_i.ready)
                {
                    say("model: " + _i.name + " (" + _i.architecture + "), " + string(_i.parameters) + " parameters, " + string(_i.layers) + " layers, template " + _i.chat_template
                        + ", " + string(_i.threads) + " threads, " + (_i.device == LlamaDevice.Graphics ? _i.device_name : "processor") + ", " + string(round(_i.load_ms)) + " ms");
                    ok("has a chat template", _i.has_chat_template);
                    ok("knows its size", _i.parameters > 100000000 && _i.context_train >= 2048 && _i.vocabulary > 1000, _i.parameters);
                    ok("isn't an embedding model", !_i.embedding_model);
                }
                done();
            }));
            ok("load returns a number", model >= 0);
            // calls made before it is ready wait in line
            ok("not ready at once", !llama_model_is_ready(model));
        },
        function()
        {
            var _o = new LlamaChatOptions();
            _o.system = "You are a helpful assistant. Answer briefly.";
            _o.context_size = 1024;
            chat = llama_chat_create(model, _o);
            ok("chat", chat >= 0, llama_last_error());
            _o.context_size = 10;
            eq("too small a context", llama_chat_create(model, _o), LlamaStatus.InvalidArgument);
            var _s = fixed();
            _s.temperature = -1;
            eq("temperature below 0", llama_chat_say(chat, "hi", _s, function(_r) {}), LlamaStatus.InvalidArgument);
            _s = fixed();
            _s.top_p = 2;
            eq("top_p above 1", llama_chat_say(chat, "hi", _s, function(_r) {}), LlamaStatus.InvalidArgument);
            _s = fixed();
            _s.seed = 0.5;
            eq("a seed with a fraction", llama_chat_say(chat, "hi", _s, function(_r) {}), LlamaStatus.InvalidArgument);
            _s = fixed();
            _s.grammar = "root ::= \"a\"";
            _s.json = true;
            eq("grammar and json together", llama_chat_say(chat, "hi", _s, function(_r) {}), LlamaStatus.InvalidArgument);
            // no text: the character speaks first (a greeting), without a line from the player
            var _greet = llama_chat_say(chat, "", fixed(1, 8), function(_r) {});
            ok("empty text lets the character speak", _greet > 0, llama_last_error());
            eq("reset after the greeting", llama_chat_reset(chat), LlamaStatus.Ok);
            eq("role out of range", llama_chat_add(chat, 7, "x"), LlamaStatus.InvalidArgument);
            eq("history: only the system message", array_length(llama_chat_get_info(chat).history), 1);
        },
        // an answer, its tokens one by one
        function()
        {
            go();
            tokens = "";
            var _j = llama_chat_say(chat, "Name three colours.", fixed(), method(self, function(_r)
            {
                ok("answer", _r.status == LlamaStatus.Ok && string_length(_r.text) > 0, _r.error_message);
                say("answer (" + string(_r.tokens) + " tokens, " + LlamaFinishName(_r.finish) + "): " + _r.text);
                eq("tokens add up to the text", string_trim(tokens), string_trim(_r.text));
                ok("prompt counted", _r.prompt_tokens > 10 && _r.context_used >= _r.prompt_tokens + _r.tokens - 1, _r.prompt_tokens);
                ok("ends or runs out", _r.finish == LlamaFinish.End || _r.finish == LlamaFinish.Length, _r.finish);
                first = _r.text;
                done();
            }));
            ok("say returns a job", _j >= 0, llama_last_error());
            ok("job active", llama_job_is_active(_j));
            llama_job_on_token(_j, method(self, function(_t) { tokens += _t.text; }));
        },
        function()
        {
            var _h = llama_chat_get_info(chat).history;
            eq("history: system, user, assistant", array_length(_h), 3);
            if (array_length(_h) == 3) { eq("user's line kept", _h[1].text, "Name three colours."); eq("answer kept", _h[2].role, LlamaRole.Assistant); }
            eq("reset", llama_chat_reset(chat), LlamaStatus.Ok);
            eq("reset keeps the system message", array_length(llama_chat_get_info(chat).history), 1);
        },
        // the same seed gives the same answer
        function()
        {
            go();
            llama_chat_say(chat, "Name three colours.", fixed(), method(self, function(_r)
            {
                eq("same seed, same answer", _r.text, first);
                array_push(hashes, "seeded " + hash(_r.text));
                done();
            }));
        },
        // greedy: the same everywhere
        function()
        {
            go();
            var _s = fixed(1, 32);
            _s.temperature = 0;
            llama_complete(model, "Once upon a time, in a small village,", _s, method(self, function(_r)
            {
                ok("complete", _r.status == LlamaStatus.Ok && string_length(_r.text) > 0, _r.error_message);
                say("complete: " + _r.text);
                array_push(hashes, "greedy " + hash(_r.text));
                first = _r.text;
                done();
            }));
        },
        function()
        {
            go();
            var _s = fixed(999, 32);
            _s.temperature = 0;
            llama_complete(model, "Once upon a time, in a small village,", _s, method(self, function(_r) { eq("greedy ignores the seed", _r.text, first); done(); }));
        },
        // a grammar: only the choices
        function()
        {
            go();
            last = { left: 6, good: 0, seen: "" };
            for (var _i = 0; _i < 6; _i++)
            {
                var _s = fixed(100 + _i, 8);
                _s.temperature = 1.2;
                _s.grammar = llama_grammar_choice(["yes", "no", "maybe later"]);
                llama_complete(model, "Will you help the knight? Answer: ", _s, method(self, function(_r)
                {
                    if (_r.status == LlamaStatus.Ok && array_contains(["yes", "no", "maybe later"], _r.text)) last.good++;
                    last.seen += "[" + _r.text + "]";
                    if (--last.left == 0) { eq("grammar answers are always a choice " + last.seen, last.good, 6); done(); }
                }));
            }
        },
        // JSON of any shape, then of a schema
        function()
        {
            go();
            last = { left: 5, good: 0, bad: "" };
            for (var _i = 0; _i < 5; _i++)
            {
                var _s = fixed(200 + _i, 80);
                _s.json = true;
                llama_complete(model, "A shop item as JSON with a name and a price: ", _s, method(self, function(_r)
                {
                    var _v = llama_result_json(_r);
                    if (_r.json && _r.json_valid && is_struct(_v)) last.good++;
                    else last.bad = _r.text;
                    if (--last.left == 0) { eq("json answers always parse", last.good, 5); if (last.bad != "") say("not JSON: " + last.bad); else say("json: " + _r.text); done(); }
                }));
            }
        },
        function()
        {
            go();
            last = { left: 5, good: 0, bad: "" };
            for (var _i = 0; _i < 5; _i++)
            {
                var _s = fixed(300 + _i, 120);
                _s.json_schema = @'{"type":"object","properties":{"name":{"type":"string","maxLength":30},"mood":{"enum":["happy","angry","sad"]},"gold":{"type":"integer","minimum":0,"maximum":99}},"required":["name","mood","gold"],"additionalProperties":false}';
                llama_chat_say(chat, "Make up a villager.", _s, method(self, function(_r)
                {
                    var _v = llama_result_json(_r);
                    var _good = is_struct(_v) && is_string(_v[$ "name"]) && array_contains(["happy", "angry", "sad"], _v[$ "mood"]) && is_numeric(_v[$ "gold"]) && _v.gold == floor(_v.gold) && _v.gold >= 0 && _v.gold <= 99;
                    if (_good) last.good++;
                    else last.bad = _r.status == LlamaStatus.Ok ? _r.text : _r.error_message;
                    if (--last.left == 0) { eq("schema answers always fit", last.good, 5); if (last.bad != "") say("did not fit: " + last.bad); done(); }
                }));
            }
        },
        function()
        {
            go();
            var _s = fixed();
            _s.grammar = "root ::= this is not a grammar";
            var _j = llama_complete(model, "x", _s, method(self, function(_r) { eq("bad grammar", _r.status, LlamaStatus.BadGrammar); done(); }));
            if (_j < 0) { eq("bad grammar", _j, LlamaStatus.BadGrammar); done(); }
        },
        function()
        {
            go();
            var _s = fixed();
            _s.json_schema = "{not json";
            var _j = llama_complete(model, "x", _s, method(self, function(_r) { eq("bad schema", _r.status, LlamaStatus.BadGrammar); done(); }));
            if (_j < 0) { eq("bad schema", _j, LlamaStatus.BadGrammar); done(); }
        },
        // stop texts
        function()
        {
            go();
            var _s = fixed(5, 60);
            _s.temperature = 0;
            _s.stop = [","];
            llama_complete(model, "Apples, pears, plums, cherries, grapes, lemons", _s, method(self, function(_r)
            {
                ok("stops at a stop text", _r.finish == LlamaFinish.StopText && string_pos(",", _r.text) == 0, LlamaFinishName(_r.finish) + " [" + _r.text + "]");
                done();
            }));
        },
        // cancel after the first token, and a job waiting behind it
        function()
        {
            go();
            last = { cancelled: false, behind: false, count: 0 };
            var _s = fixed(7, 400);
            _s.temperature = 0;    // the story of the greedy check above: long, the same everywhere
            var _j = llama_complete(model, "Once upon a time, in a small village,", _s, method(self, function(_r)
            {
                last.cancelled = _r.finish == LlamaFinish.Cancelled && _r.status == LlamaStatus.Cancelled;
                ok("cancelled answer", last.cancelled, LlamaFinishName(_r.finish) + " " + string(_r.tokens) + " tokens");
            }));
            var _me = self;
            llama_job_on_token(_j, method({ me: _me, job: _j }, function(_t) { if (++me.last.count == 1) llama_job_cancel(job); }));
            var _s2 = fixed(8, 4);
            var _k = llama_complete(model, "Hello", _s2, method(self, function(_r)
            {
                ok("the next job still runs", _r.status == LlamaStatus.Ok, _r.error_message);
                done();
            }));
            // a waiting job cancelled before it starts
            var _w = llama_complete(model, "Never", fixed(9, 4), method(self, function(_r) { eq("cancelled before it starts", _r.status, LlamaStatus.Cancelled); }));
            eq("cancel a waiting job", llama_job_cancel(_w), LlamaStatus.Ok);
        },
        // a long conversation in a small context: the oldest lines go
        function()
        {
            go();
            var _o = new LlamaChatOptions();
            _o.system = "You are a parrot.";
            _o.context_size = 256;
            last = { chat: llama_chat_create(model, _o), left: 8, dropped: 0, good: 0 };
            for (var _i = 0; _i < 8; _i++)
            {
                llama_chat_say(last.chat, "Tell me about the number " + string(_i) + " in a few words, please, it matters a lot to me.", fixed(400 + _i, 40), method(self, function(_r)
                {
                    if (_r.status == LlamaStatus.Ok) last.good++;
                    last.dropped += _r.dropped_messages;
                    if (--last.left == 0)
                    {
                        eq("a small context keeps answering", last.good, 8);
                        ok("old lines dropped", last.dropped > 0, last.dropped);
                        var _info = llama_chat_get_info(last.chat);
                        ok("system message stays", array_length(_info.history) > 0 && _info.history[0].role == LlamaRole.System);
                        ok("context within size", _info.context_used <= _info.context_size, string(_info.context_used) + "/" + string(_info.context_size));
                        llama_chat_destroy(last.chat);
                        done();
                    }
                }));
            }
        },
        // lines added by the game, and the system message changed
        function()
        {
            go();
            llama_chat_reset(chat);
            eq("add a line", llama_chat_add(chat, LlamaRole.User, "My name is Robin."), LlamaStatus.Ok);
            eq("add an answer", llama_chat_add(chat, LlamaRole.Assistant, "Nice to meet you, Robin."), LlamaStatus.Ok);
            eq("change the system message", llama_chat_set_system(chat, "You are a pirate. Answer briefly."), LlamaStatus.Ok);
            var _s = fixed(11, 30);
            llama_chat_say(chat, "What is my name?", _s, method(self, function(_r)
            {
                ok("answer after added lines", _r.status == LlamaStatus.Ok, _r.error_message);
                say("name answer: " + _r.text);
                var _h = llama_chat_get_info(chat).history;
                ok("history has the added lines", array_length(_h) == 5 && _h[0].text == "You are a pirate. Answer briefly.", array_length(_h));
                done();
            }));
        },
        // ---- sentence vectors -----------------------------------------------------------------------------------------
        function()
        {
            go();
            embedder = llama_model_load(DEMO_EMBED_MODEL, undefined, method(self, function(_i)
            {
                ok("embedding model loads", _i.ready && _i.embedding_model, _i.error_message);
                done();
            }));
        },
        function()
        {
            go();
            llama_embed(embedder, ["The cat sat on the mat.", "A kitten is sitting on a rug.", "Stock prices fell sharply today."], method(self, function(_r)
            {
                ok("embed", _r.status == LlamaStatus.Ok && array_length(_r.vectors) == 3, _r.error_message);
                if (array_length(_r.vectors) == 3)
                {
                    eq("384 numbers", _r.dimensions, 384);
                    var _a = llama_vector_similarity(_r.vectors[0], _r.vectors[1]), _b = llama_vector_similarity(_r.vectors[0], _r.vectors[2]);
                    say("cat/kitten " + string_format(_a, 1, 3) + ", cat/stocks " + string_format(_b, 1, 3));
                    ok("alike meanings are nearer", _a > _b + 0.1);
                    ok("length 1", abs(llama_vector_similarity(_r.vectors[0], _r.vectors[0]) - 1) < 0.001);
                    vectors = _r.vectors;
                    array_push(hashes, "vector " + string_format(_r.vectors[0].values[0], 1, 4));
                }
                done();
            }));
        },
        function()
        {
            go();
            llama_embed(embedder, ["The cat sat on the mat."], method(self, function(_r)
            {
                ok("the same text, the same vector", vectors != undefined && _r.status == LlamaStatus.Ok && abs(llama_vector_similarity(_r.vectors[0], vectors[0]) - 1) < 0.0001);
                done();
            }));
        },
        function()
        {
            go();
            var _j = llama_embed(model, ["vectors from the chat model too"], method(self, function(_r)
            {
                ok("embed with a chat model", _r.status == LlamaStatus.Ok && _r.dimensions > 0, _r.error_message);
                done();
            }));
            if (_j < 0) { ok("embed with a chat model", false, llama_last_error()); done(); }
        },
        // ---- a model from a buffer ------------------------------------------------------------------------------------
        function()
        {
            if (os_browser != browser_not_a_browser) return;    // there the included files are read with buffer_load_async
            var _b = buffer_load(DEMO_EMBED_MODEL);
            if (!ok("model file read", _b >= 0)) return;
            go();
            eq("buffer out of range", llama_model_load_buffer(_b, 0, buffer_get_size(_b) + 1, undefined, function(_i) {}), LlamaStatus.InvalidArgument);
            var _m = llama_model_load_buffer(_b, 0, buffer_get_size(_b), undefined, method(self, function(_i)
            {
                ok("model from a buffer", _i.ready, _i.error_message);
                llama_embed(_i.model, ["The cat sat on the mat."], method(self, function(_r)
                {
                    ok("the same vector from a buffer's model", vectors != undefined && _r.status == LlamaStatus.Ok && abs(llama_vector_similarity(_r.vectors[0], vectors[0]) - 1) < 0.0001);
                    llama_model_unload(last);
                    done();
                }));
            }));
            last = _m;
            buffer_delete(_b);    // copied: the buffer can go at once
        },
        // ---- speed ----------------------------------------------------------------------------------------------------
        function()
        {
            go();
            var _s = fixed(1, 64);
            _s.temperature = 0;
            _s.stop = ["\n\n\n\n\n\n"];
            llama_complete(model, "The history of the old castle on the hill begins", _s, method(self, function(_r)
            {
                array_push(speed, "SmolLM 135M: " + string_format(_r.tokens_per_second, 1, 1) + " tokens/s writing, " + string_format(_r.prompt_tokens_per_second, 1, 1) + " tokens/s reading (" + string(_r.tokens) + " tokens)");
                say("SPEED smollm-135m gen=" + string_format(_r.tokens_per_second, 1, 1) + " prompt=" + string_format(_r.prompt_tokens_per_second, 1, 1));
                ok("speed measured", _r.tokens > 0 && _r.tokens_per_second > 0);
                var _mb = llama_get_stats().memory_mb;
                say("MEMORY smollm-135m " + string(round(_mb)) + " MB");
                ok("memory is known", os_browser != browser_not_a_browser ? _mb == 0 : _mb > 10, _mb);
                done();
            }));
        },
        // the bigger model, when it is there (tools/fetch_models.sh demo)
        function()
        {
            if (os_browser != browser_not_a_browser || !file_exists(DEMO_BIG_MODEL)) { say("Qwen2.5 0.5B not here: no speed for it"); return; }
            go();
            last = llama_model_load(DEMO_BIG_MODEL, undefined, method(self, function(_i)
            {
                if (!ok("Qwen2.5 0.5B loads", _i.ready, _i.error_message)) { done(); return; }
                say("qwen: " + string(_i.threads) + " threads, " + (_i.device == LlamaDevice.Graphics ? _i.device_name : "processor") + ", " + string(round(_i.load_ms)) + " ms");
                var _s = fixed(1, 64);
                _s.temperature = 0;
                llama_complete(_i.model, "The history of the old castle on the hill begins", _s, method(self, function(_r)
                {
                    array_push(speed, "Qwen2.5 0.5B: " + string_format(_r.tokens_per_second, 1, 1) + " tokens/s writing, " + string_format(_r.prompt_tokens_per_second, 1, 1) + " tokens/s reading");
                    say("SPEED qwen2.5-0.5b gen=" + string_format(_r.tokens_per_second, 1, 1) + " prompt=" + string_format(_r.prompt_tokens_per_second, 1, 1));
                    array_push(hashes, "qwen " + hash(_r.text));
                    say("MEMORY qwen2.5-0.5b " + string(round(llama_get_stats().memory_mb)) + " MB");
                    llama_model_unload(last);
                    if (os_type != os_ios && os_type != os_macosx) { done(); return; }
                    // Apple devices: the same with the graphics chip (Metal)
                    var _o = new LlamaModelOptions();
                    _o.gpu_layers = -1;
                    last = llama_model_load(DEMO_BIG_MODEL, _o, method(self, function(_i)
                    {
                        if (!ok("Qwen2.5 0.5B loads with gpu_layers -1", _i.ready, _i.error_message)) { done(); return; }
                        if (_i.device != LlamaDevice.Graphics) { say("qwen gpu: processor (" + _i.fallback_reason + ")"); llama_model_unload(last); done(); return; }
                        var _s = fixed(1, 64);
                        _s.temperature = 0;
                        llama_complete(_i.model, "The history of the old castle on the hill begins", _s, method(self, function(_r)
                        {
                            array_push(speed, "Qwen2.5 0.5B, graphics chip: " + string_format(_r.tokens_per_second, 1, 1) + " tokens/s writing, " + string_format(_r.prompt_tokens_per_second, 1, 1) + " tokens/s reading");
                            say("SPEED qwen2.5-0.5b-gpu gen=" + string_format(_r.tokens_per_second, 1, 1) + " prompt=" + string_format(_r.prompt_tokens_per_second, 1, 1));
                            say("MEMORY qwen2.5-0.5b-gpu " + string(round(llama_get_stats().memory_mb)) + " MB");
                            ok("answer with the graphics chip", _r.status == LlamaStatus.Ok && _r.tokens > 0, _r.error_message);
                            llama_model_unload(last);
                            done();
                        }));
                    }));
                }));
            }));
        },
        // the graphics chip on Apple devices (Metal); elsewhere the processor is used and the info says why
        function()
        {
            go();
            var _o = new LlamaModelOptions();
            _o.gpu_layers = -1;
            last = llama_model_load(DEMO_CHAT_MODEL, _o, method(self, function(_i)
            {
                if (!ok("model with gpu_layers -1", _i.ready, _i.error_message)) { done(); return; }
                var _apple = os_type == os_macosx || os_type == os_ios;
                say("gpu_layers -1: " + (_i.device == LlamaDevice.Graphics ? _i.device_name + ", " + string(_i.gpu_layers) + " layers" : "processor (" + _i.fallback_reason + ")"));
                ok("graphics chip used, or the reason given", _i.device == LlamaDevice.Graphics ? _apple : _i.fallback_reason != "");
                var _s = fixed(1, 64);
                _s.temperature = 0;
                llama_complete(_i.model, "The history of the old castle on the hill begins", _s, method(self, function(_r)
                {
                    var _info = llama_model_get_info(last);
                    if (_info.device == LlamaDevice.Graphics)
                    {
                        array_push(speed, "SmolLM 135M, graphics chip: " + string_format(_r.tokens_per_second, 1, 1) + " tokens/s writing, " + string_format(_r.prompt_tokens_per_second, 1, 1) + " tokens/s reading");
                        say("SPEED smollm-135m-gpu gen=" + string_format(_r.tokens_per_second, 1, 1) + " prompt=" + string_format(_r.prompt_tokens_per_second, 1, 1));
                    }
                    ok("answer with gpu_layers -1", _r.status == LlamaStatus.Ok && _r.tokens > 0, _r.error_message);
                    llama_model_unload(last);
                    done();
                }));
            }));
        },
        // ---- wrong order and cleanup ----------------------------------------------------------------------------------
        function()
        {
            go();
            // a model unloaded while it writes: its job still gets its callback, and nothing is left
            var _j = llama_complete(model, "Write a very long poem about the sea.", fixed(3, 300), method(self, function(_r)
            {
                ok("job of an unloaded model ends", _r.status != LlamaStatus.Ok || _r.finish == LlamaFinish.Cancelled, _r.status);
                done();
            }));
            eq("unload while writing", llama_model_unload(model), LlamaStatus.Ok);
            eq("chat of an unloaded model", llama_chat_say(chat, "hi", undefined, function(_r) {}), LlamaStatus.InvalidHandle);
            eq("unload twice", llama_model_unload(model), LlamaStatus.InvalidHandle);
            model = -1;
            chat = -1;
        },
        function()
        {
            llama_model_unload(embedder);
            embedder = -1;
            var _st = llama_get_stats();
            eq("everything is gone", _st.models + _st.chats + _st.jobs, 0);
            say("fingerprints: " + string_join_ext(", ", hashes));
            for (var _i = 0; _i < array_length(speed); _i++) say(speed[_i]);
        }
    ];

    static update = function()
    {
        if (ended) return;
        if (wait)
        {
            if (current_time - wait_since > 600000) { ok("step " + string(at) + " ends in time", false); wait = false; }
            return;
        }
        if (at < array_length(steps))
        {
            var _f = method(self, steps[at++]);
            _f();
            return;
        }
        ended = true;
        demo_screenshot("selftest");
        say("self-test: " + string(global.demo_passed) + " passed, " + string(global.demo_failed) + " failed");
        if (global.autotest) demo_next();
    };
    static draw = function(_x, _y, _w, _h)
    {
        _y = demo_text(_x, _y, _w, ended ? "Done: " + string(global.demo_passed) + " passed, " + string(global.demo_failed) + " failed" : "Testing... step " + string(at) + " of " + string(array_length(steps)), global.demo_failed > 0 ? c_yellow : #9CE39C);
        for (var _i = 0; _i < array_length(speed); _i++) _y = demo_text(_x, _y, _w, speed[_i], #9CC3FF);
        // the newest lines that fit
        var _n = max(0, floor((_h - _y) / 30) - 1), _from = max(0, array_length(lines) - _n);
        draw_set_font(fnt_llama);
        for (var _i = _from; _i < array_length(lines); _i++)
        {
            var _s = lines[_i];
            draw_set_colour(string_pos("FAIL", _s) == 1 ? c_yellow : #B8C0CC);
            draw_text(_x, _y, string_length(_s) > 110 ? string_copy(_s, 1, 110) + "..." : _s);
            _y += 30;
        }
        draw_set_colour(c_white);
    };
    static destroy = function()
    {
        if (model >= 0) llama_model_unload(model);
        if (embedder >= 0) llama_model_unload(embedder);
    };
}

/// A LlamaFinish as a word, for the log
function LlamaFinishName(_f)
{
    static names = ["end", "length", "stop text", "cancelled", "context full", "error"];
    return _f >= 0 && _f < array_length(names) ? names[_f] : string(_f);
}
