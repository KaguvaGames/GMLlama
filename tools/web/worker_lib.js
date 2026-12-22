// What src/web/ll_web_worker.cpp calls (em++ --js-library)
mergeInto(LibraryManager.library, {
    gll_worker_emit: function (p, n) { Module.emit(p, n); },
    gll_worker_stop: function (id) { return Module.stopped ? Module.stopped(id) : 0; }
});
