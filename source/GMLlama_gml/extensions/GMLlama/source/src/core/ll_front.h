// GMLlama: the game's side. Knows every model, chat and job, checks what the game asks for, and passes answers on.
// The same on every platform; `backend` is a thread per model (src/native/ll_thread.cpp) or a Web Worker (src/web/ll_web_front.cpp)
#pragma once

#include "ll_types.h"

#include <functional>

namespace gll
{
    namespace backend
    {
        void start(std::int32_t model);
        void send(std::int32_t model, Command&& c);
        void cancel(std::int32_t model, std::int32_t id);
        void close(std::int32_t model); // stops what it does and forgets it. Answers that still come are ignored
        void wait_closed();             // until nothing runs any more
        std::string support_problem();
        std::string library_version();
        std::string system_info();
    }

    struct ModelState
    {
        std::int32_t model = 0, status = Ok;
        bool ready = false;
        std::string error;
        ModelFacts facts;
    };
    struct ChatView
    {
        std::int32_t chat = 0, model = 0, jobs = 0;
        ChatState state;
    };

    using ModelCallback = std::function<void(const ModelState&)>;
    using ResultCallback = std::function<void(std::int32_t job, const Result&)>;
    using TokenCallback = std::function<void(std::int32_t job, std::int32_t index, const std::string& text)>;

    namespace front
    {
        std::int32_t fail(std::int32_t status, const std::string& why); // remembers the reason and gives the status back
        std::string last_error();

        std::int32_t load(std::string path, std::string bytes, const ModelOptions& o, ModelCallback done);
        std::int32_t release(std::int32_t model);
        bool state(std::int32_t model, ModelState& s);

        std::int32_t check(Settings& s);
        std::int32_t chat_create(std::int32_t model, ChatOptions o);
        std::int32_t chat_destroy(std::int32_t chat);
        std::int32_t chat_add(std::int32_t chat, Message m);
        std::int32_t chat_reset(std::int32_t chat);
        std::int32_t chat_system(std::int32_t chat, std::string text);
        bool chat_view(std::int32_t chat, ChatView& v);

        std::int32_t say(std::int32_t chat, std::string text, Settings s, ResultCallback done);
        std::int32_t complete(std::int32_t model, std::string prompt, Settings s, std::int32_t context, ResultCallback done);
        std::int32_t embed(std::int32_t model, std::vector<std::string> texts, ResultCallback done);
        std::int32_t follow(std::int32_t job, TokenCallback tell);
        std::int32_t cancel(std::int32_t job);
        bool active_job(std::int32_t job);

        void counts(std::int32_t& models, std::int32_t& chats, std::int32_t& jobs);
        void shutdown();

        void on_event(std::int32_t model, Event& e); // from the backend, on any thread
        void on_broken(std::int32_t model, std::int32_t status, const std::string& why); // the backend died (a Web Worker can)
    }
}
