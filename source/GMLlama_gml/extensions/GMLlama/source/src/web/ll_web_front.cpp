// GMLlama in a browser, the page's side: checks the calls like everywhere else, and sends the work to a Web Worker for each
// model (ll_web_worker.cpp) as bytes. tools/web/bridge.js carries them
#include "core/ll_front.h"

#define IMPORT(name) __attribute__((import_module("env"), import_name(#name)))
#define EXPORT extern "C" __attribute__((used, visibility("default")))

extern "C" IMPORT(gll_page_open) void gll_page_open(std::int32_t model);
extern "C" IMPORT(gll_page_send) void gll_page_send(std::int32_t model, std::int32_t id, const char* bytes, std::int32_t size, const char* path);
extern "C" IMPORT(gll_page_cancel) void gll_page_cancel(std::int32_t model, std::int32_t id);
extern "C" IMPORT(gll_page_close) void gll_page_close(std::int32_t model);
extern "C" IMPORT(gll_page_can) std::int32_t gll_page_can(); // fast WebAssembly and workers
extern "C" IMPORT(gll_page_threads) std::int32_t gll_page_threads(); // threads a worker can use (1 without the COOP and COEP headers)

namespace gll::backend
{
    void start(std::int32_t model) { gll_page_open(model); }
    void send(std::int32_t model, Command&& c)
    {
        const std::string b = pack(c);
        // only a job can be cancelled
        const bool job = c.kind == Command::Say || c.kind == Command::Complete || c.kind == Command::Embed;
        gll_page_send(model, job ? c.id : 0, b.data(), static_cast<std::int32_t>(b.size()), c.path.c_str());
    }
    void cancel(std::int32_t model, std::int32_t id) { gll_page_cancel(model, id); }
    void close(std::int32_t model) { gll_page_close(model); }
    void wait_closed() {}
    std::string support_problem() { return gll_page_can() ? "" : "this browser is too old: GMLlama needs WebAssembly with SIMD (browsers since 2023)"; }
    std::string library_version() { return LLAMA_CPP_VERSION; }
    // the page has no ggml: what the worker's build has
    std::string system_info() { return gll_page_threads() > 1 ? "WebAssembly SIMD, " + std::to_string(gll_page_threads()) + " threads" : "WebAssembly SIMD, 1 thread"; }
}

EXPORT void gll_page_event(std::int32_t model, const char* bytes, std::int32_t size)
{
    gll::Event e;
    if (gll::unpack(bytes, static_cast<std::size_t>(size), e)) gll::front::on_event(model, e);
}
EXPORT void gll_page_broken(std::int32_t model, std::int32_t status, const char* why) { gll::front::on_broken(model, status, why); }
