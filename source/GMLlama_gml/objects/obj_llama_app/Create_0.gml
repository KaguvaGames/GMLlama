/// The demo: a menu, and pages behind it (scr_llama_pages). The models are loaded when a page first needs them
global.demo_lines = [];
global.demo_passed = 0;
global.demo_failed = 0;
global.demo_hold = 0;       // a browser is being photographed until then
global.demo_go = -1;
global.demo_asking = undefined;
global.demo_speaker = -1;
global.demo_speaker_name = "";
global.demo_speaker_device = "";
global.demo_speaker_error = "";
global.window_w = 0;
global.window_h = 0;
global.gui_w = 1280;
global.gui_h = 720;
global.autotest = environment_get_variable("GMLLAMA_AUTOTEST") != "" || os_get_config() == "Autotest";    // phones have no environment variables
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) global.autotest = true;
exception_unhandled_handler(function(_e)
{
    demo_log("GML ERROR " + string(_e[$ "longMessage"]) + " " + string(_e));
    demo_log("done RESULT=FAIL");
    return 0;
});
demo_log("GMLlama " + llama_get_version() + ", llama.cpp " + llama_get_library_version() + ", os_type " + string(os_type) + ", browser " + string(os_browser));
demo_log("system: " + llama_get_system_info());
demo_screen();

global.demo_pages = [
    { title: "Menu", make: function() { return new MenuPage(); } },
    { title: "The innkeeper", make: function() { return new InnPage(); } },
    { title: "Quest board", make: function() { return new QuestPage(); } },
    { title: "Self-test", make: function() { return new TestPage(); } }
];
// the autotest: the self-test first, then a picture of every page
global.demo_test_order = [3, 1, 2, 0];
global.demo_test_order_at = 0;
// GMLLAMA_SHOW=1: the inn makes a film of itself, pictures in the folder show (tools/mac/ll_show_mac.sh)
global.demo_show = os_browser == browser_not_a_browser && environment_get_variable("GMLLAMA_SHOW") != "";
if (global.demo_show) global.autotest = false;
global.demo_page = global.demo_show ? 1 : (global.autotest ? 3 : 0);
page = global.demo_pages[global.demo_page].make();
page_time = 0;
