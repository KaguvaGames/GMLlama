// GMLlama: helpers in GML. Part of the extension: copy this script together with GMLlama_API.

/// A character the player talks to: one chat with a personality, its words as they come and when they are complete.
///     npc = new LlamaCharacter(model, "You are Brom, a grumpy blacksmith. Answer in one or two short sentences.");
///     npc.say("Can you fix my sword?", function(_r) { show_debug_message(_r.text); });
///     // every frame: draw npc.text, it grows while the character speaks
///     npc.destroy();    // when the character is gone
/// @param {Real} _model a model from llama_model_load
/// @param {String} _personality the system message
/// @param {Struct.LlamaChatOptions} [_options]
function LlamaCharacter(_model, _personality, _options = undefined) constructor
{
    var _o = _options ?? new LlamaChatOptions();
    _o.system = _personality;
    chat = llama_chat_create(_model, _o);
    settings = new LlamaSettings();
    settings.max_tokens = 120;
    settings.temperature = 0.7;
    text = "";          // what the character is saying, growing while it speaks
    job = -1;           // the answer being written, or -1
    result = undefined; // the last LlamaResult
    problem = chat < 0 ? llama_last_error() : "";

    /// Is it writing an answer?
    static is_busy = function() { return job >= 0; };

    /// The player says something. _callback (optional) gets the LlamaResult when the answer is complete. False when it can't start
    static say = function(_text, _callback = undefined)
    {
        if (chat < 0) return false;
        if (job >= 0) llama_job_cancel(job);
        text = "";
        problem = "";
        var _me = self;    // not `self` inside the struct below: there it is not this character
        job = llama_chat_say(chat, _text, settings, method({ callback: _callback, me: _me }, function(_r)
        {
            if (me.job == _r.job) me.job = -1;
            me.result = _r;
            if (_r.status == LlamaStatus.Ok) me.text = _r.text;
            else if (_r.status != LlamaStatus.Cancelled) me.problem = _r.error_message;
            if (callback != undefined) callback(_r);
        }));
        if (job < 0)
        {
            problem = llama_last_error();
            return false;
        }
        llama_job_on_token(job, method(self, function(_t) { if (_t.job == job) text += _t.text; }));
        return true;
    };

    /// Stops the answer being written. Its callback still comes, with LlamaFinish.Cancelled
    static stop = function() { if (job >= 0) llama_job_cancel(job); };

    /// Forgets the conversation (the personality stays)
    static forget = function() { stop(); if (chat >= 0) llama_chat_reset(chat); text = ""; };

    static destroy = function()
    {
        if (chat >= 0) llama_chat_destroy(chat);
        chat = -1;
        job = -1;
    };
}

/// How alike two LlamaVector from llama_embed are: 1 the same meaning, near 0 unrelated (the vectors have length 1)
/// @param {Struct.LlamaVector} _a
/// @param {Struct.LlamaVector} _b
function llama_vector_similarity(_a, _b)
{
    var _x = _a.values, _y = _b.values, _n = min(array_length(_x), array_length(_y)), _s = 0;
    for (var _i = 0; _i < _n; _i++) _s += _x[_i] * _y[_i];
    return _s;
}

/// Which of _candidates (an array of LlamaVector) is closest in meaning to _query. -1 when there are none
function llama_vector_nearest(_query, _candidates)
{
    var _best = -1, _score = -infinity;
    for (var _i = 0; _i < array_length(_candidates); _i++)
    {
        var _s = llama_vector_similarity(_query, _candidates[_i]);
        if (_s > _score) { _score = _s; _best = _i; }
    }
    return _best;
}

/// A grammar (for LlamaSettings.grammar) that lets the model answer only one of _choices, an array of strings
function llama_grammar_choice(_choices)
{
    var _g = "root ::= ";
    for (var _i = 0; _i < array_length(_choices); _i++)
    {
        var _s = string_replace_all(string_replace_all(_choices[_i], "\\", "\\\\"), "\"", "\\\"");
        _s = string_replace_all(string_replace_all(_s, "\n", "\\n"), "\r", "\\r");
        _g += (_i > 0 ? " | " : "") + "\"" + _s + "\"";
    }
    return _g;
}

/// The JSON answer of a LlamaResult (LlamaSettings.json or json_schema) as a struct or array, or undefined when it isn't JSON
function llama_result_json(_result)
{
    if (!_result.json_valid) return undefined;
    try { return json_parse(_result.text); }
    catch (_e) { return undefined; }
}

/// @ignore GMLlama_API writes its texts with this: in a browser, string_byte_length and buffer_write disagree about emoji
function __llama_put_text(_buffer, _text)
{
    if (os_browser == browser_not_a_browser)
    {
        buffer_write(_buffer, buffer_u32, string_byte_length(_text));
        buffer_write(_buffer, buffer_string, _text);
        return;
    }
    var _start = buffer_tell(_buffer);
    buffer_write(_buffer, buffer_u32, 0);
    buffer_write(_buffer, buffer_string, _text);
    buffer_poke(_buffer, _start, buffer_u32, buffer_tell(_buffer) - _start - 5);
}
