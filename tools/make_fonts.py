"""Bakes the demo's two font resources from tools/assets/notosans-regular.ttf (OFL, a subset: U+0020 - U+03FF, with the
phonetic letters). Font resources, because an HTML5 game can't draw a font that font_add made. Needs Pillow and fontTools.

    python tools/make_fonts.py [name...]       then: python tools/gen_project.py
fnt_llama_film, for the 1920 x 1080 promo film, has only U+0020 - U+00FF (English, Spanish, French...).
"""
import sys
import os
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TTF = os.path.join(ROOT, "tools", "assets", "notosans-regular.ttf")
FONTS = {"fnt_llama": (20, 26), "fnt_llama_big": (32, 43), "fnt_llama_film": (44, 58)}  # name -> size in points, in pixels
LAST = {"fnt_llama_film": 0xFF}  # the last letter, when not all of them
W = 1024


def bake(name, points, pixels):
    font = ImageFont.truetype(TTF, pixels)
    ascent, descent = font.getmetrics()
    height = ascent + descent
    im = Image.new("L", (W, 2048), 0)
    draw = ImageDraw.Draw(im)
    x = y = 2
    rows = []
    last = LAST.get(name, 0x10FFFF)
    for c in sorted(c for c in TTFont(TTF).getBestCmap() if c <= last):
        ch = chr(c)
        left, _t, right, _b = font.getbbox(ch)
        w = max(1, right - left)
        if x + w + 2 > W:
            x, y = 2, y + height + 2
        draw.text((x - left, y), ch, font=font, fill=255)
        rows.append('    "%d":{"character":%d,"h":%d,"offset":%d,"shift":%d,"w":%d,"x":%d,"y":%d,},' % (c, c, height, left, round(font.getlength(ch)), w, x, y))
        x += w + 2
    tall = 256
    while tall < y + height + 2:
        tall *= 2
    im = im.crop((0, 0, W, tall))
    out = Image.new("RGBA", im.size, (255, 255, 255, 0))
    out.putalpha(im)
    folder = os.path.join(ROOT, "source", "GMLlama_gml", "fonts", name)
    os.makedirs(folder, exist_ok=True)
    out.save(os.path.join(folder, name + ".png"), optimize=True)
    with open(os.path.join(folder, name + ".yy"), "w", newline="\n", encoding="utf-8") as f:
        f.write('''{
  "$GMFont":"",
  "%%Name":"%s",
  "AntiAlias":1,
  "applyKerning":0,
  "ascender":%d,
  "ascenderOffset":0,
  "bold":false,
  "canGenerateBitmap":false,
  "charset":0,
  "first":0,
  "fontName":"Noto Sans",
  "glyphOperations":0,
  "glyphs":{
%s
  },
  "hinting":0,
  "includeTTF":false,
  "interpreter":0,
  "italic":false,
  "kerningPairs":[],
  "last":0,
  "lineHeight":%d,
  "maintainGms1Font":false,
  "name":"%s",
  "parent":{
    "name":"Fonts",
    "path":"folders/Demo/Fonts.yy",
  },
  "pointRounding":0,
  "ranges":[
    {"lower":32,"upper":%d,},
  ],
  "regenerateBitmap":false,
  "resourceType":"GMFont",
  "resourceVersion":"2.0",
  "sampleText":"abcdef ABCDEF 0123456789",
  "sdfSpread":8,
  "size":%.1f,
  "styleName":"Regular",
  "textureGroupId":{
    "name":"Default",
    "path":"texturegroups/Default",
  },
  "TTFName":"",
  "usesSDF":false,
}''' % (name, ascent, "\n".join(rows), height, name, min(last, 1023), points))
    print(name, len(rows), "letters,", im.size, os.path.getsize(os.path.join(folder, name + ".png")) // 1024, "KB")


for n, (pt, px) in FONTS.items():
    if len(sys.argv) < 2 or n in sys.argv[1:]:
        bake(n, pt, px)
