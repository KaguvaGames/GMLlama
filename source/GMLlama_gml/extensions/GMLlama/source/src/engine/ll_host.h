// GMLlama: the working side. One Host has one model and does one thing after the other, on a thread or in a Web Worker
#pragma once

#include "core/ll_types.h"

#include <functional>
#include <map>
#include <memory>

struct llama_model;
struct llama_context;
struct llama_sampler;

namespace gll
{
    struct Platform
    {
        std::function<void(Event&)> emit;
        std::function<bool(std::int32_t id)> stop;                   // was this job cancelled, or everything?
        std::function<bool(const std::string& path, std::string& real, std::string& why)> locate; // a file that llama.cpp can open (Android: copied out of the APK)
    };

    class Host
    {
    public:
        explicit Host(Platform p) : p_(std::move(p)) {}
        ~Host();
        Host(const Host&) = delete;
        Host& operator=(const Host&) = delete;
        void execute(Command& c);

    private:
        struct Chat
        {
            llama_context* ctx = nullptr;
            std::string chat_template, error;
            std::int32_t status = Ok;
            std::vector<Message> history;
            std::vector<std::int32_t> cached; // the tokens that are in the context now
        };
        struct Output
        {
            std::string text, thinking;
            std::int32_t tokens = 0, finish = FinishError;
        };
        Platform p_;
        llama_model* model_ = nullptr;
        ModelFacts facts_;
        std::map<std::int32_t, Chat> chats_;
        llama_context* scratch_ = nullptr; // for llama_complete: kept while it is big enough
        llama_context* embed_ = nullptr;   // for llama_embed
        std::int32_t busy_ = 0;            // what p_.stop is asked about

        void load(Command& c);
        void chat_create(Command& c);
        void chat_edit(Command& c);
        void say(Command& c);
        void complete(Command& c);
        void embed(Command& c);

        void tell_chat(std::int32_t id, const Chat& ch);
        std::string render(const Chat& ch, bool add_assistant, std::string& why) const;
        bool tokenize(const std::string& text, std::vector<std::int32_t>& out) const;
        // Puts `tokens` into the context, keeping what is already there in front. 0, or a Status
        std::int32_t feed(llama_context* ctx, std::vector<std::int32_t>& cached, const std::vector<std::int32_t>& tokens, std::string& why);
        // Writes the answer, token by token
        std::int32_t generate(std::int32_t job, llama_context* ctx, std::vector<std::int32_t>& cached, const Settings& s, std::int32_t most, Output& out, std::string& why);
        llama_sampler* sampler(const Settings& s, std::string& why) const;
        llama_context* new_context(std::int32_t n_ctx, std::int32_t batch, bool embeddings, std::string& why) const;
        static bool stop_now(void* self);
    };

    std::string library_version();
    std::string system_info();
    std::string support_problem(); // "": this processor can run it
    double clock_ms();
}
