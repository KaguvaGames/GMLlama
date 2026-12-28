draw_clear(#14171D);
draw_set_font(fnt_llama);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
var _y = 12;
if (variable_struct_exists(page, "whole_screen"))
{
    page.draw(0, 0, global.gui_w, global.gui_h);
    if (page.whole_screen && demo_button(12, 12, 190, 50, "< Menu")) global.demo_go = 0;
    return;
}
if (global.demo_page != 0)
{
    // on phones there is no other way back: always visible, top left
    if (demo_button(12, 12, 250, 64, "< Back to menu")) global.demo_go = 0;
    demo_text(280, 24, global.gui_w - 300, global.demo_pages[global.demo_page].title, c_white);
    _y = 92;
}
page.draw(20, _y, global.gui_w - 40, global.gui_h - _y - 12);
