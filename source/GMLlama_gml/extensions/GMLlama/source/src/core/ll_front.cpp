#include "ll_front.h"
#include "ll_text.h"

#include <algorithm>
#include <cmath>
#include <map>
#include <mutex>

namespace gll::front
{
    namespace
    {
        struct Model
        {
            ModelState state;
            ModelCallback loaded;
        };
        struct Chat
        {
            std::int32_t model = 0;
            std::int32_t pending = 0; // commands sent that the working side has not answered yet
            ChatState state;
        };
        struct Job
        {
            std::int32_t model = 0, chat = 0;
            ResultCallback done;
            TokenCallback tell;
            std::vector<std::pair<std::int32_t, std::string>> early; // tokens that came before llama_job_on_token
        };
        struct All
        {
            std::mutex lock;
            std::map<std::int32_t, Model> models;
            std::map<std::int32_t, Chat> chats;
            std::map<std::int32_t, Job> jobs;
            std::int32_t next = 1;
            std::string error;
        };
        // never destroyed: a thread may still look at it while the game closes
        All& all()
        {
            static All* a = new All;
            return *a;
        }
        using Guard = std::lock_guard<std::mutex>;

        constexpr std::size_t kMostWaiting = 64; // jobs of one model that may wait

        std::string number(std::int32_t n) { return std::to_string(n); }
        // Under the lock
        Model* usable(std::int32_t m, std::int32_t& status, std::string& why)
        {
            const auto i = all().models.find(m);
            if (i == all().models.end()) { status = InvalidHandle; why = "there is no model " + number(m); return nullptr; }
            if (i->second.state.status != Ok) { status = i->second.state.status; why = "the model did not load: " + i->second.state.error; return nullptr; }
            std::size_t waiting = 0;
            for (const auto& j : all().jobs) waiting += j.second.model == m;
            if (waiting >= kMostWaiting) { status = Busy; why = std::to_string(kMostWaiting) + " jobs of this model already wait"; return nullptr; }
            return &i->second;
        }
        Chat* find_chat(std::int32_t c, std::int32_t& status, std::string& why)
        {
            const auto i = all().chats.find(c);
            if (i == all().chats.end()) { status = InvalidHandle; why = "there is no chat " + number(c); return nullptr; }
            const auto m = all().models.find(i->second.model);
            if (m != all().models.end() && m->second.state.status != Ok) { status = m->second.state.status; why = "the model did not load: " + m->second.state.error; return nullptr; }
            return &i->second;
        }
        std::string clean(const std::string& s) { return valid_utf8(joined_halves(s)); }
    }

    std::int32_t fail(std::int32_t status, const std::string& why)
    {
        Guard g(all().lock);
        all().error = why;
        return status;
    }
    std::string last_error()
    {
        Guard g(all().lock);
        return all().error;
    }

    std::int32_t load(std::string path, std::string bytes, const ModelOptions& o, ModelCallback done)
    {
        if (path.empty() && bytes.empty()) return fail(InvalidArgument, "no file name and no data");
        if (o.gpu_layers < -1 || o.gpu_layers > 1000) return fail(InvalidArgument, "gpu_layers must be -1 (all) to 1000");
        if (o.threads < 0 || o.threads > 64) return fail(InvalidArgument, "threads must be 0 to 64");
        std::int32_t id;
        {
            Guard g(all().lock);
            id = all().next++;
            Model& m = all().models[id];
            m.state.model = id;
            m.loaded = std::move(done);
        }
        backend::start(id);
        Command c;
        c.kind = Command::Load;
        c.path = std::move(path);
        c.bytes = std::move(bytes);
        c.model = o;
        backend::send(id, std::move(c));
        return id;
    }

    namespace
    {
        // Everybody who waits for an answer gets one
        std::int32_t end(std::int32_t model, bool forget, std::int32_t status, const std::string& why)
        {
            ModelState state;
            ModelCallback loaded;
            std::vector<std::pair<std::int32_t, ResultCallback>> jobs;
            {
                Guard g(all().lock);
                const auto i = all().models.find(model);
                if (i == all().models.end()) { all().error = "there is no model " + number(model); return InvalidHandle; }
                Model& m = i->second;
                m.state.ready = false;
                m.state.status = status;
                m.state.error = why;
                state = m.state;
                loaded = std::move(m.loaded);
                m.loaded = nullptr;
                if (forget)
                {
                    all().models.erase(i);
                    for (auto k = all().chats.begin(); k != all().chats.end();) k = k->second.model == model ? all().chats.erase(k) : std::next(k);
                }
                for (auto k = all().jobs.begin(); k != all().jobs.end();)
                {
                    if (k->second.model != model) { ++k; continue; }
                    jobs.emplace_back(k->first, std::move(k->second.done));
                    k = all().jobs.erase(k);
                }
            }
            backend::close(model);
            if (loaded) loaded(state);
            Result r;
            r.status = status;
            r.error = why;
            r.finish = status == Cancelled ? FinishCancelled : FinishError;
            for (const auto& j : jobs)
                if (j.second) j.second(j.first, r);
            return Ok;
        }
    }

    std::int32_t release(std::int32_t model) { return end(model, true, Cancelled, "the model was unloaded"); }
    void on_broken(std::int32_t model, std::int32_t status, const std::string& why)
    {
        (void)fail(status, why);
        (void)end(model, false, status, why);
    }

    bool state(std::int32_t model, ModelState& s)
    {
        Guard g(all().lock);
        const auto i = all().models.find(model);
        if (i != all().models.end()) { s = i->second.state; return true; }
        s.model = model;
        s.status = InvalidHandle;
        s.error = all().error = "there is no model " + number(model);
        return false;
    }

    std::int32_t check(Settings& s)
    {
        if (s.max_tokens < 1 || s.max_tokens > 32768) return fail(InvalidArgument, "max_tokens must be 1 to 32768");
        if (!(s.temperature >= 0 && s.temperature <= 5)) return fail(InvalidArgument, "temperature must be 0 to 5");
        if (!(s.top_p > 0 && s.top_p <= 1)) return fail(InvalidArgument, "top_p must be more than 0, at most 1");
        if (!(s.min_p >= 0 && s.min_p < 1)) return fail(InvalidArgument, "min_p must be 0 to less than 1");
        if (s.top_k < 0 || s.top_k > 100000) return fail(InvalidArgument, "top_k must be 0 (all) to 100000");
        if (!(s.repeat_penalty >= 0.5 && s.repeat_penalty <= 3)) return fail(InvalidArgument, "repeat_penalty must be 0.5 to 3 (1: none)");
        if (s.repeat_last_n < 0 || s.repeat_last_n > 8192) return fail(InvalidArgument, "repeat_last_n must be 0 to 8192");
        if (s.seed < -1 || s.seed > 4294967294LL) return fail(InvalidArgument, "seed must be -1 (different every time) or 0 to 4294967294");
        if (s.stop.size() > 16) return fail(InvalidArgument, "there are " + std::to_string(s.stop.size()) + " stop texts, 16 is the most");
        for (std::string& t : s.stop)
        {
            t = clean(t);
            if (t.empty() || t.size() > 200) return fail(InvalidArgument, "a stop text must have 1 to 200 bytes");
        }
        if (s.grammar.size() > 65536 || s.json_schema.size() > 65536) return fail(InvalidArgument, "the grammar or the JSON schema is longer than 64 KB");
        if ((!s.grammar.empty()) + (!s.json_schema.empty()) + s.json > 1) return fail(InvalidArgument, "use only one of grammar, json_schema and json");
        s.grammar = clean(s.grammar);
        s.json_schema = clean(s.json_schema);
        return Ok;
    }

    namespace
    {
        // A command for a chat: it goes to the model's working side in order with everything else
        std::int32_t to_chat(std::int32_t chat, Command&& c, const std::function<void(Chat&)>& here)
        {
            std::int32_t model = 0, status = Ok;
            std::string why;
            {
                Guard g(all().lock);
                Chat* x = find_chat(chat, status, why);
                if (x)
                {
                    model = x->model;
                    ++x->pending;
                    if (here) here(*x);
                }
            }
            if (status != Ok) return fail(status, why);
            c.chat = chat;
            backend::send(model, std::move(c));
            return Ok;
        }
    }

    std::int32_t chat_create(std::int32_t model, ChatOptions o)
    {
        if (o.context < 64 || o.context > 262144) return fail(InvalidArgument, "context_size must be 64 to 262144 tokens");
        if (o.batch < 16 || o.batch > 8192) return fail(InvalidArgument, "batch_size must be 16 to 8192");
        if (o.system.size() > 1000000 || o.chat_template.size() > 100000) return fail(InvalidArgument, "the system text or the template is too long");
        o.system = clean(o.system);
        o.chat_template = clean(o.chat_template);
        std::int32_t status = Ok, id = 0;
        std::string why;
        {
            Guard g(all().lock);
            if (usable(model, status, why))
            {
                id = all().next++;
                Chat& c = all().chats[id];
                c.model = model;
                c.pending = 1;
                c.state.context_size = o.context;
                if (!o.system.empty()) c.state.history.push_back({RoleSystem, o.system});
            }
        }
        if (status != Ok) return fail(status, why);
        Command c;
        c.kind = Command::ChatCreate;
        c.chat = id;
        c.chat_options = std::move(o);
        backend::send(model, std::move(c));
        return id;
    }

    std::int32_t chat_destroy(std::int32_t chat)
    {
        std::int32_t model = 0;
        std::vector<std::int32_t> jobs;
        {
            Guard g(all().lock);
            const auto i = all().chats.find(chat);
            if (i == all().chats.end()) { all().error = "there is no chat " + number(chat); return InvalidHandle; }
            model = i->second.model;
            all().chats.erase(i);
            for (const auto& j : all().jobs)
                if (j.second.chat == chat) jobs.push_back(j.first);
        }
        for (std::int32_t j : jobs) backend::cancel(model, j); // they still answer, with Cancelled
        Command c;
        c.kind = Command::ChatDestroy;
        c.chat = chat;
        backend::send(model, std::move(c));
        return Ok;
    }

    std::int32_t chat_add(std::int32_t chat, Message m)
    {
        if (m.role < RoleSystem || m.role > RoleAssistant) return fail(InvalidArgument, "role must be a LlamaRole");
        if (m.text.size() > 1000000) return fail(InvalidArgument, "the text is longer than 1 MB");
        m.text = clean(m.text);
        Command c;
        c.kind = Command::ChatAdd;
        c.message = m;
        return to_chat(chat, std::move(c), [&m](Chat& x) { x.state.history.push_back(m); });
    }

    std::int32_t chat_reset(std::int32_t chat)
    {
        Command c;
        c.kind = Command::ChatReset;
        return to_chat(chat, std::move(c), [](Chat& x) {
            auto& h = x.state.history;
            h.erase(std::remove_if(h.begin(), h.end(), [](const Message& m) { return m.role != RoleSystem; }), h.end());
        });
    }

    std::int32_t chat_system(std::int32_t chat, std::string text)
    {
        if (text.size() > 1000000) return fail(InvalidArgument, "the text is longer than 1 MB");
        text = clean(text);
        Command c;
        c.kind = Command::ChatSystem;
        c.text = text;
        return to_chat(chat, std::move(c), [&text](Chat& x) {
            auto& h = x.state.history;
            h.erase(std::remove_if(h.begin(), h.end(), [](const Message& m) { return m.role == RoleSystem; }), h.end());
            if (!text.empty()) h.insert(h.begin(), Message{RoleSystem, text});
        });
    }

    bool chat_view(std::int32_t chat, ChatView& v)
    {
        Guard g(all().lock);
        const auto i = all().chats.find(chat);
        v.chat = chat;
        if (i == all().chats.end())
        {
            v.state.status = InvalidHandle;
            v.state.error = all().error = "there is no chat " + number(chat);
            return false;
        }
        v.model = i->second.model;
        v.state = i->second.state;
        v.jobs = 0;
        for (const auto& j : all().jobs) v.jobs += j.second.chat == chat;
        return true;
    }

    namespace
    {
        std::int32_t new_job(std::int32_t model, ResultCallback done, Command&& c)
        {
            std::int32_t status = Ok, id = 0;
            std::string why;
            {
                Guard g(all().lock);
                if (usable(model, status, why))
                {
                    id = all().next++;
                    Job& j = all().jobs[id];
                    j.model = model;
                    j.done = std::move(done);
                }
            }
            if (status != Ok) return fail(status, why);
            c.id = id;
            backend::send(model, std::move(c));
            return id;
        }
    }

    std::int32_t say(std::int32_t chat, std::string text, Settings s, ResultCallback done)
    {
        std::int32_t status = check(s);
        if (status != Ok) return status;
        if (text.size() > 1000000) return fail(InvalidArgument, "the text is longer than 1 MB");
        text = clean(text);
        std::int32_t model = 0, id = 0;
        std::string why;
        {
            Guard g(all().lock);
            Chat* x = find_chat(chat, status, why);
            if (x && usable(x->model, status, why))
            {
                model = x->model;
                id = all().next++;
                Job& j = all().jobs[id];
                j.model = model;
                j.chat = chat;
                j.done = std::move(done);
                ++x->pending; // before it is sent: the answer can come at once
                if (!text.empty()) x->state.history.push_back({RoleUser, text});
            }
        }
        if (status != Ok) return fail(status, why);
        Command c;
        c.kind = Command::Say;
        c.id = id;
        c.chat = chat;
        c.text = std::move(text);
        c.settings = std::move(s);
        backend::send(model, std::move(c));
        return id;
    }

    std::int32_t complete(std::int32_t model, std::string prompt, Settings s, std::int32_t context, ResultCallback done)
    {
        std::int32_t status = check(s);
        if (status != Ok) return status;
        if (prompt.empty()) return fail(InvalidArgument, "the prompt is empty");
        if (prompt.size() > 4000000) return fail(InvalidArgument, "the prompt is longer than 4 MB");
        if (context != 0 && (context < 64 || context > 262144)) return fail(InvalidArgument, "context_size must be 0 (enough for the prompt and the answer) or 64 to 262144");
        Command c;
        c.kind = Command::Complete;
        c.text = clean(prompt);
        c.settings = std::move(s);
        c.chat_options.context = context;
        return new_job(model, std::move(done), std::move(c));
    }

    std::int32_t embed(std::int32_t model, std::vector<std::string> texts, ResultCallback done)
    {
        if (texts.empty() || texts.size() > 4096) return fail(InvalidArgument, "give 1 to 4096 texts");
        for (std::string& t : texts)
        {
            if (t.size() > 1000000) return fail(InvalidArgument, "a text is longer than 1 MB");
            t = clean(t);
        }
        Command c;
        c.kind = Command::Embed;
        c.texts = std::move(texts);
        return new_job(model, std::move(done), std::move(c));
    }

    std::int32_t follow(std::int32_t job, TokenCallback tell)
    {
        std::vector<std::pair<std::int32_t, std::string>> early;
        {
            Guard g(all().lock);
            const auto i = all().jobs.find(job);
            if (i == all().jobs.end()) { all().error = "there is no job " + number(job) + ", or it is done"; return InvalidHandle; }
            i->second.tell = tell;
            early.swap(i->second.early);
        }
        for (const auto& t : early) tell(job, t.first, t.second);
        return Ok;
    }

    std::int32_t cancel(std::int32_t job)
    {
        std::int32_t model;
        {
            Guard g(all().lock);
            const auto i = all().jobs.find(job);
            if (i == all().jobs.end()) { all().error = "there is no job " + number(job) + ", or it is done"; return InvalidHandle; }
            model = i->second.model;
        }
        backend::cancel(model, job);
        return Ok;
    }

    bool active_job(std::int32_t job)
    {
        Guard g(all().lock);
        return all().jobs.count(job) != 0;
    }

    void counts(std::int32_t& models, std::int32_t& chats, std::int32_t& jobs)
    {
        Guard g(all().lock);
        models = static_cast<std::int32_t>(all().models.size());
        chats = static_cast<std::int32_t>(all().chats.size());
        jobs = static_cast<std::int32_t>(all().jobs.size());
    }

    void shutdown()
    {
        for (;;)
        {
            std::int32_t m;
            {
                Guard g(all().lock);
                if (all().models.empty()) break;
                m = all().models.begin()->first;
            }
            (void)release(m);
        }
        backend::wait_closed();
    }

    void on_event(std::int32_t model, Event& e)
    {
        switch (e.kind)
        {
        case Event::Loaded:
        {
            ModelCallback done;
            ModelState s;
            {
                Guard g(all().lock);
                const auto i = all().models.find(model);
                if (i == all().models.end()) return;
                Model& m = i->second;
                m.state.facts = e.facts;
                m.state.status = e.status;
                m.state.error = e.error;
                m.state.ready = e.status == Ok;
                done = std::move(m.loaded);
                m.loaded = nullptr;
                if (e.status != Ok) all().error = e.error;
                s = m.state;
            }
            if (e.status != Ok) (void)end(model, false, e.status, e.error); // its waiting jobs get the reason
            if (done) done(s);
            return;
        }
        case Event::Chat:
        {
            Guard g(all().lock);
            const auto i = all().chats.find(e.id);
            if (i == all().chats.end()) return;
            Chat& c = i->second;
            if (c.pending > 0) --c.pending;
            // what the game changed since then is not in it yet: only the last answer is the whole truth
            if (c.pending == 0) c.state = e.chat;
            else
            {
                c.state.context_used = e.chat.context_used;
                c.state.context_size = e.chat.context_size;
                c.state.context_bytes = e.chat.context_bytes;
                c.state.chat_template = e.chat.chat_template;
            }
            if (e.chat.status != Ok) { c.state.status = e.chat.status; c.state.error = e.chat.error; all().error = e.chat.error; }
            return;
        }
        case Event::Token:
        {
            TokenCallback tell;
            {
                Guard g(all().lock);
                const auto i = all().jobs.find(e.id);
                if (i == all().jobs.end()) return;
                tell = i->second.tell;
                if (!tell && i->second.early.size() < 100000) i->second.early.emplace_back(e.index, e.text);
            }
            if (tell) tell(e.id, e.index, e.text);
            return;
        }
        case Event::Finished:
        {
            ResultCallback done;
            {
                Guard g(all().lock);
                const auto i = all().jobs.find(e.id);
                if (i == all().jobs.end()) return;
                done = std::move(i->second.done);
                all().jobs.erase(i);
                if (e.result.status != Ok && e.result.status != Cancelled) all().error = e.result.error;
            }
            if (done) done(e.id, e.result);
            return;
        }
        default: return;
        }
    }
}
