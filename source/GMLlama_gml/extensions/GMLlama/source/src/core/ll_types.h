// GMLlama: what the game's side and the working side tell each other. The working side is a thread on native platforms and a
// Web Worker in a browser, so everything here can also be written into bytes and read back.
#pragma once

#include <cstdint>
#include <cstring>
#include <string>
#include <type_traits>
#include <vector>

namespace gll
{
    enum Status : std::int32_t { Ok = 0, InvalidHandle = -1, InvalidArgument = -2, FileNotFound = -3, LoadFailed = -4, OutOfMemory = -5, NotSupported = -6, Cancelled = -7, Failed = -8,
        BadGrammar = -9, ContextFull = -10, Busy = -11 };
    enum Finish : std::int32_t { FinishEnd = 0, FinishLength = 1, FinishStopText = 2, FinishCancelled = 3, FinishContextFull = 4, FinishError = 5 };
    enum Role : std::int32_t { RoleSystem = 0, RoleUser = 1, RoleAssistant = 2 };

    struct ModelOptions
    {
        std::int32_t gpu_layers = 0, threads = 0;
        bool mmap = true;
        template<class A> void io(A& a) { a(gpu_layers, threads, mmap); }
    };
    // How to write the answer: sampling, length, stop texts and grammar
    struct Settings
    {
        std::int32_t max_tokens = 256, top_k = 40, repeat_last_n = 64;
        double temperature = 0.8, top_p = 0.95, min_p = 0.05, repeat_penalty = 1.1;
        std::int64_t seed = -1; // -1: different every time
        std::vector<std::string> stop;
        std::string grammar, json_schema;
        bool json = false, stream = true, keep_thinking = false;
        template<class A> void io(A& a) { a(max_tokens, top_k, repeat_last_n, temperature, top_p, min_p, repeat_penalty, seed, stop, grammar, json_schema, json, stream, keep_thinking); }
    };
    struct Message
    {
        std::int32_t role = RoleUser;
        std::string text;
        template<class A> void io(A& a) { a(role, text); }
    };
    struct ChatOptions
    {
        std::string system, chat_template;
        std::int32_t context = 2048, batch = 512;
        template<class A> void io(A& a) { a(system, chat_template, context, batch); }
    };

    struct Command
    {
        enum Kind : std::int32_t { Load = 1, ChatCreate, ChatDestroy, ChatAdd, ChatReset, ChatSystem, Say, Complete, Embed };
        std::int32_t kind = 0, id = 0, chat = 0; // id: the job or the chat
        std::string path, bytes, text;           // a file to read, or the model itself
        ModelOptions model;
        ChatOptions chat_options;
        Settings settings;
        Message message;
        std::vector<std::string> texts;
        template<class A> void io(A& a) { a(kind, id, chat, path, bytes, text, model, chat_options, settings, message, texts); }
    };

    struct ModelFacts
    {
        std::string name, architecture, description, chat_template, device_name, fallback;
        double parameters = 0, bytes = 0, load_ms = 0;
        std::int32_t context_train = 0, embedding_size = 0, layers = 0, vocabulary = 0, device = 0, gpu_layers = 0, threads = 0;
        bool has_template = false, embedding_model = false;
        template<class A> void io(A& a) { a(name, architecture, description, chat_template, device_name, fallback, parameters, bytes, load_ms, context_train, embedding_size, layers, vocabulary, device, gpu_layers, threads, has_template, embedding_model); }
    };
    struct Result
    {
        std::int32_t status = Ok, finish = FinishError, prompt_tokens = 0, tokens = 0, cached_tokens = 0, context_used = 0, context_size = 0, dropped = 0;
        std::string error, text, thinking;
        double prompt_ms = 0, generate_ms = 0, load_ms = 0;
        bool json = false, json_valid = false;
        std::vector<std::vector<float>> vectors; // embeddings
        template<class A> void io(A& a) { a(status, finish, prompt_tokens, tokens, cached_tokens, context_used, context_size, dropped, error, text, thinking, prompt_ms, generate_ms, load_ms, json, json_valid, vectors); }
    };
    struct ChatState
    {
        std::int32_t status = Ok, context_used = 0, context_size = 0;
        double context_bytes = 0;
        std::string error, chat_template;
        std::vector<Message> history;
        template<class A> void io(A& a) { a(status, context_used, context_size, context_bytes, error, chat_template, history); }
    };
    struct Event
    {
        enum Kind : std::int32_t { Loaded = 1, Token, Finished, Chat };
        std::int32_t kind = 0, id = 0, status = Ok, index = 0;
        std::string error, text;
        ModelFacts facts;
        Result result;
        ChatState chat;
        template<class A> void io(A& a) { a(kind, id, status, index, error, text, facts, result, chat); }
    };

    // Bytes and back. Both sides are always the same build, so there are no versions
    class Writer
    {
    public:
        std::string out;
        template<class... T> void operator()(T&... v) { (put(v), ...); }

    private:
        void put(std::string& s) { size(s.size()); out += s; }
        template<class T> void put(std::vector<T>& v)
        {
            size(v.size());
            if constexpr (std::is_arithmetic_v<T>) out.append(reinterpret_cast<const char*>(v.data()), v.size() * sizeof(T));
            else for (T& x : v) put(x);
        }
        template<class T> void put(T& v)
        {
            if constexpr (std::is_arithmetic_v<T>) out.append(reinterpret_cast<const char*>(&v), sizeof v);
            else v.io(*this);
        }
        void size(std::size_t n) { std::uint32_t u = static_cast<std::uint32_t>(n); put(u); }
    };
    class Reader
    {
    public:
        Reader(const char* p, std::size_t n) : p_(p), end_(p + n) {}
        bool good = true;
        template<class... T> void operator()(T&... v) { (get(v), ...); }

    private:
        const char *p_, *end_;
        void get(std::string& s)
        {
            const std::size_t n = size(1);
            if (good) { s.assign(p_, n); p_ += n; }
        }
        template<class T> void get(std::vector<T>& v)
        {
            v.clear();
            if constexpr (std::is_arithmetic_v<T>)
            {
                const std::size_t n = size(sizeof(T));
                if (!good) return;
                v.resize(n);
                if (n) std::memcpy(v.data(), p_, n * sizeof(T));
                p_ += n * sizeof(T);
            }
            else
            {
                const std::size_t n = size(1);
                for (std::size_t i = 0; good && i < n; ++i) { v.emplace_back(); get(v.back()); }
            }
        }
        template<class T> void get(T& v)
        {
            if constexpr (std::is_arithmetic_v<T>)
            {
                if (static_cast<std::size_t>(end_ - p_) < sizeof v) { good = false; return; }
                std::memcpy(&v, p_, sizeof v);
                p_ += sizeof v;
            }
            else v.io(*this);
        }
        std::size_t size(std::size_t each) // a count, checked against what is left
        {
            std::uint32_t n = 0;
            get(n);
            if (static_cast<std::size_t>(n) * each > static_cast<std::size_t>(end_ - p_)) good = false;
            return good ? n : 0;
        }
    };
    template<class T> std::string pack(T& v) { Writer w; w(v); return std::move(w.out); }
    template<class T> bool unpack(const char* p, std::size_t n, T& v) { Reader r(p, n); r(v); return r.good; }
}
