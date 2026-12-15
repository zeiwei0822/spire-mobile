from art_lib import *

S = 400  # sprite canvas

def _soften(body):
    """Painterly pass: ink outlines become thin, translucent and warm-dark instead of thick black."""
    import re
    body = re.sub(r'stroke="#17121f" stroke-width="([0-9.]+)"',
                  lambda m: 'stroke="#1c1018" stroke-opacity="0.55" stroke-width="%.1f"' % (float(m.group(1)) * 0.5), body)
    return body

def sprite(defs, body):
    return svg(S, S, SHADOW_DEF + defs, _soften(body))

def jaw_worm():
    d = lg("sk", [(0, "#a6e07a"), (1, "#3f8f3a")]) + lg("sk2", [(0, "#7cc45a"), (1, "#2f6e2c")]) + rg("mouth", [(0, "#8a1f34"), (1, "#3a0a18")])
    b = shadow(200, 366, 130, 22)
    b += ell(200, 320, 105, 48, "url(#sk2)") + ell(200, 285, 115, 55, "url(#sk2)")
    for y in (300, 330):
        b += path(f"M110 {y} Q200 {y+22} 290 {y}", "none", "#27591f", 4)
    b += ell(200, 185, 130, 125, "url(#sk)")
    b += path("M95 120 Q200 60 305 120", "none", "#c6f2a0", 8, 'opacity="0.55"')
    b += ell(200, 218, 88, 72, "url(#mouth)")
    b += ell(200, 258, 52, 26, "#e8607a", "#7a1428", 5)
    for i in range(6):
        x = 140 + i * 24
        b += poly([(x - 11, 152), (x + 11, 152), (x, 184 - (i % 2) * 6)], "#fbf6e6", "#7a6a50", 4)
    for i in range(5):
        x = 152 + i * 24
        b += poly([(x - 10, 284), (x + 10, 284), (x, 258)], "#fbf6e6", "#7a6a50", 4)
    for x in (148, 252):
        b += circ(x, 112, 24, "#ffe45c") + ell(x, 112, 6, 18, INK, None, 0)
    b += path("M118 84 L174 104", "none", INK, 10) + path("M282 84 L226 104", "none", INK, 10)
    b += ell(200, 330, 100, 30, "#14380f", None, 0, 'opacity="0.35"')
    b += path("M92 170 Q80 110 130 78 Q104 120 112 170Z", "#c6f2a0", None, 0, 'opacity="0.4"')
    b += ell(164, 98, 44, 14, "#eaffd0", None, 0, 'opacity="0.35" transform="rotate(-18 164 98)"')
    for (x, y, r) in ((110, 200, 6), (292, 196, 7), (130, 140, 5), (276, 150, 5), (100, 250, 6), (300, 250, 6)):
        b += circ(x, y, r, "#2f6e2c", None, 0, 'opacity="0.5"')
    b += path("M120 96 Q150 80 176 96", "none", "#2a6a26", 6) + path("M280 96 Q250 80 224 96", "none", "#2a6a26", 6)
    b += ell(200, 234, 60, 34, "#e8607a", None, 0, 'opacity="0.25"')
    return sprite(d, b)

def cultist():
    d = lg("robe", [(0, "#b02a3e"), (1, "#4a0f1c")]) + lg("beak", [(0, "#fff4d8"), (1, "#c9b78e")]) + lg("sash", [(0, "#f0c860"), (1, "#a07818")])
    b = shadow(200, 366, 125, 20)
    b += path("M200 28 C140 50 122 118 126 176 L82 346 Q200 382 318 346 L274 176 C278 118 260 50 200 28Z", "url(#robe)")
    b += path("M126 176 Q200 206 274 176", "none", "#e0606f", 5, 'opacity="0.5"')
    b += path("M150 100 Q200 20 250 100 Q262 160 200 186 Q138 160 150 100Z", "#150a16", "#150a16", 4)
    b += path("M158 140 Q200 96 242 140 Q236 182 200 238 Q164 182 158 140Z", "url(#beak)", "#6a5a3a", 5)
    b += path("M200 150 L200 236", "none", "#8a7a52", 3)
    for x in (182, 218):
        b += ell(x, 146, 10, 7, "#150a16", None, 0) + circ(x, 146, 4, "#ffd84a", None, 0)
    b += path("M120 262 Q200 300 280 262 L286 292 Q200 330 114 292Z", "url(#sash)", "#5a3c08", 5)
    b += circ(200, 290, 12, "#ffe08a", "#5a3c08", 4)
    b += ell(104, 250, 26, 40, "#7a1a2c", INK, 5, 'transform="rotate(14 104 250)"') + ell(296, 250, 26, 40, "#7a1a2c", INK, 5, 'transform="rotate(-14 296 250)"')
    b += circ(92, 288, 15, "#d8b48a", INK, 5) + circ(308, 288, 15, "#d8b48a", INK, 5)
    return sprite(d, b)

def louse():
    d = lg("bd", [(0, "#f08060"), (1, "#a8302a")]) + lg("hd", [(0, "#c8503c"), (1, "#7a1c22")])
    b = shadow(200, 360, 125, 18)
    for sx in (-1, 1):
        for i, y in enumerate((250, 290, 330)):
            x1 = 200 + sx * 95
            b += path(f"M{x1} {y-10} L{200+sx*150} {y+10 - i*8} L{200+sx*160} {y+34}", "none", INK, 11)
    b += ell(200, 255, 125, 100, "url(#bd)")
    for i, y in enumerate((215, 255, 295)):
        b += path(f"M{110+i*8} {y} Q200 {y+26} {290-i*8} {y}", "none", "#7a1c22", 8, 'opacity="0.8"')
    b += path("M110 215 Q200 150 290 215", "none", "#ffc0a8", 8, 'opacity="0.5"')
    b += ell(200, 150, 70, 54, "url(#hd)")
    b += path("M170 108 Q150 60 120 62", "none", INK, 7) + path("M230 108 Q250 60 280 62", "none", INK, 7)
    b += circ(120, 62, 9, "#ffd84a") + circ(280, 62, 9, "#ffd84a")
    for x in (176, 224):
        b += circ(x, 148, 20, "#fff") + circ(x + (3 if x > 200 else -3), 152, 9, INK, None, 0)
    b += path("M168 182 Q200 200 232 182", "none", INK, 6)
    b += path("M130 230 Q150 196 190 190", "none", "#ffd8c4", 9, 'opacity="0.5"')
    b += path("M130 300 Q200 340 270 300", "none", "#4a0e14", 10, 'opacity="0.35"')
    b += path("M200 156 L200 340", "none", "#7a1c22", 5, 'opacity="0.55"')
    for sx in (-1, 1):
        b += path(f"M{200+sx*60} 122 Q{200+sx*80} 100 {200+sx*70} 80", "none", "#7a1c22", 5)
    for x in (150, 250):
        b += path(f"M{x-12} 270 L{x+12} 270", "none", "#ffd0b8", 4, 'opacity="0.4"')
    return sprite(d, b)

def slime():
    d = lg("sl", [(0, "#8ef0d0"), (1, "#16907a")]) + rg("hi", [(0, "#fff", .8), (1, "#fff", 0)])
    b = shadow(200, 360, 140, 20)
    b += path("M64 336 C30 262 62 150 138 116 C192 90 252 96 292 138 C344 192 374 282 336 336 Q200 372 64 336Z", "url(#sl)")
    b += ell(160, 160, 52, 26, "url(#hi)", None, 0, 'transform="rotate(-25 160 160)"')
    for (x, y, r) in ((110, 290, 14), (292, 300, 10), (250, 190, 8), (90, 220, 9)):
        b += circ(x, y, r, "#c4fff0", "#16907a", 3, 'opacity="0.7"')
    for x in (150, 250):
        b += ell(x, 232, 26, 32, "#fff") + ell(x + (4 if x > 200 else -4), 238, 12, 17, INK, None, 0) + circ(x - 4, 230, 4, "#fff", None, 0)
    b += path("M170 296 Q200 318 230 296", "none", INK, 7)
    b += path("M92 336 Q92 372 104 372 Q116 372 116 340", "#16907a", INK, 5) + path("M300 340 Q304 376 314 374 Q324 372 322 336", "#16907a", INK, 5)
    b += ell(200, 290, 120, 40, "#0a5a4a", None, 0, 'opacity="0.35"')
    b += path("M104 190 Q96 150 130 128", "none", "#eafff8", 10, 'opacity="0.55"')
    b += circ(240, 150, 8, "#fff", None, 0, 'opacity="0.55"') + circ(262, 170, 5, "#fff", None, 0, 'opacity="0.5"')
    b += circ(200, 262, 30, "#0e7a66", None, 0, 'opacity="0.25"') + circ(214, 120, 10, "#b8ffe8", None, 0, 'opacity="0.5"')
    b += path("M130 332 Q200 352 270 332", "none", "#c4fff0", 5, 'opacity="0.5"')
    return sprite(d, b)

def fungi_beast():
    d = lg("cap", [(0, "#a45ccc"), (1, "#521f78")]) + lg("st", [(0, "#f4e6c4"), (1, "#b89c6a")])
    b = shadow(200, 366, 115, 18)
    b += path("M130 190 L120 330 Q200 356 280 330 L270 190Z", "url(#st)")
    b += ell(150, 352, 30, 14, "#b89c6a") + ell(250, 352, 30, 14, "#b89c6a")
    b += path("M30 198 C24 62 376 62 370 198 Q200 232 30 198Z", "url(#cap)")
    for i in range(9):
        x = 60 + i * 35
        b += path(f"M{x} 206 L{x+6} 222", "none", "#3a1458", 4)
    for (x, y, r) in ((110, 130, 22), (200, 100, 28), (290, 132, 20), (160, 168, 12), (250, 170, 14), (66, 172, 11), (336, 172, 11)):
        b += circ(x, y, r, "#e8c8f8", "#7a3aa0", 4, 'opacity="0.9"')
    for x, s in ((170, 1), (230, -1)):
        b += ell(x, 262, 16, 19, "#fff", INK, 4) + circ(x + s * 3, 266, 8, INK, None, 0)
    b += path("M142 232 L186 250", "none", INK, 8) + path("M258 232 L214 250", "none", INK, 8)
    b += path("M168 306 Q200 288 232 306 Q200 326 168 306Z", "#5a1830", INK, 5)
    b += poly([(180, 300), (190, 300), (185, 310)], "#fff", None, 0) + poly([(210, 300), (220, 300), (215, 310)], "#fff", None, 0)
    for (x, y) in ((60, 60), (340, 80), (80, 30), (320, 36)):
        b += circ(x, y, 6, "#e8c8f8", None, 0, 'opacity="0.6"')
    return sprite(d, b)

def gremlin_nob():
    d = lg("sk", [(0, "#c4dc6a"), (1, "#5a7a28")]) + lg("cl", [(0, "#a8723a"), (1, "#5a3818")]) + lg("cth", [(0, "#f0a030"), (1, "#9a4a10")])
    b = shadow(200, 368, 150, 20)
    b += g(rect(-16, -150, 32, 180, "url(#cl)", 14) + "".join(poly([(-16, y), (-36, y + 8), (-16, y + 22)], "#d8d0c0", INK, 4) + poly([(16, y + 30), (36, y + 38), (16, y + 52)], "#d8d0c0", INK, 4) for y in (-120, -60)), "translate(334,176) rotate(22)")
    b += ell(200, 296, 130, 96, "url(#sk)")
    b += ell(200, 310, 80, 62, "#d8ec92", "#5a7a28", 4, 'opacity="0.8"')
    b += path("M104 330 L296 330 L286 372 L114 372Z", "url(#cth)", INK, 5)
    b += ell(82, 292, 40, 62, "url(#sk)", INK, 6, 'transform="rotate(12 82 292)"') + ell(318, 292, 40, 62, "url(#sk)", INK, 6, 'transform="rotate(-12 318 292)"')
    b += circ(74, 340, 26, "#9ab850") + circ(326, 340, 26, "#9ab850")
    b += poly([(120, 126), (60, 108), (110, 168)], "url(#sk)", INK, 6) + poly([(280, 126), (340, 108), (290, 168)], "url(#sk)", INK, 6)
    b += ell(200, 150, 82, 74, "url(#sk)")
    b += path("M130 104 L172 126", "none", INK, 12) + path("M270 104 L228 126", "none", INK, 12)
    for x in (166, 234):
        b += ell(x, 140, 14, 12, "#ffe45c", INK, 4) + circ(x, 142, 5, INK, None, 0)
    b += path("M150 186 Q200 216 250 186 L244 200 Q200 232 156 200Z", "#4a1020", INK, 5)
    b += poly([(160, 192), (172, 192), (166, 166)], "#fffaf0", INK, 4) + poly([(228, 192), (240, 192), (234, 166)], "#fffaf0", INK, 4)
    b += path("M156 160 L184 170", "none", "#e8402a", 6) + path("M244 160 L216 170", "none", "#e8402a", 6) + path("M190 82 L200 104 L210 82", "none", "#e8402a", 6)
    b += ell(200, 330, 100, 26, "#2a4010", None, 0, 'opacity="0.35"')
    b += path("M130 268 Q160 250 190 268 M210 268 Q240 250 270 268", "none", "#5a7a28", 6, 'opacity="0.7"')
    b += path("M80 250 Q60 290 74 330", "none", "#e0f090", 6, 'opacity="0.45"')
    b += path("M150 112 Q200 92 250 112", "none", "#e0f090", 6, 'opacity="0.45"')
    b += path("M210 60 L232 100", "none", "#e8402a", 5) + path("M168 168 L178 180 M222 168 L232 180", "none", "#5a7a28", 4)
    for x in (118, 150, 182, 214, 246, 278):
        b += circ(x, 351, 5, "#ffd070", INK, 2)
    b += path("M246 116 L256 140", "none", "#5a7a28", 5) + path("M240 122 L250 146", "none", "#5a7a28", 4)
    return sprite(d, b)

def sentinel():
    d = lg("st", [(0, "#e4e9f2"), (1, "#6a748a")]) + lg("dk", [(0, "#8a94aa"), (1, "#3a4258")]) + rg("eye", [(0, "#fff2c0"), (0.3, "#ff7a3a"), (1, "#a01010")])
    b = shadow(200, 368, 120, 18)
    b += line(200, 62, 200, 30, INK, 8) + circ(200, 26, 10, "#ff4a3a")
    b += rect(66, 152, 44, 150, "url(#dk)", 18) + rect(290, 152, 44, 150, "url(#dk)", 18)
    b += circ(88, 318, 26, "url(#st)") + circ(312, 318, 26, "url(#st)")
    b += rect(134, 308, 52, 44, "url(#dk)", 12) + rect(214, 308, 52, 44, "url(#dk)", 12)
    b += rect(124, 62, 152, 252, "url(#st)", 44)
    b += rect(84, 108, 66, 56, "url(#dk)", 22) + rect(250, 108, 66, 56, "url(#dk)", 22)
    b += circ(200, 148, 48, "#2a2e3c") + circ(200, 148, 38, "url(#eye)", "#10121a", 4)
    b += ell(188, 134, 9, 6, "#fff", None, 0, 'opacity="0.8"')
    b += rect(152, 214, 96, 70, "#aab2c6", 14, INK, 5)
    for x in (170, 200, 230):
        b += line(x, 224, x, 274, "#5a6278", 4)
    for (x, y) in ((140, 84), (260, 84), (140, 300), (260, 300)):
        b += circ(x, y, 5, "#e8edf8", "#4a5268", 2)
    b += path("M132 100 Q130 220 146 290", "none", "#ffffff", 8, 'opacity="0.45"')
    b += rect(124, 252, 152, 62, "#10121a", 22, None, 0, 'opacity="0.18"')
    for k in range(5):
        b += line(166, 292 + k * 0, 234, 292, "#10121a", 0, "")
    for x in (176, 200, 224):
        b += rect(x - 7, 232, 14, 8, "#ff9a4a", 3, None, 0, 'opacity="0.8"')
    b += path("M162 82 L174 96 M238 90 L226 104 M180 70 L196 78", "none", "#4a5268", 3)
    b += circ(200, 148, 56, "none", "#ff7a3a", 4, 'opacity="0.35"')
    b += path("M84 120 L148 120 M252 120 L316 120", "none", "#e8edf8", 4, 'opacity="0.5"')
    b += path("M76 188 L100 188 M300 188 L324 188 M76 230 L100 230 M300 230 L324 230", "none", "#10121a", 3, 'opacity="0.5"')
    return sprite(d, b)

def book_of_stabbing():
    d = lg("cv", [(0, "#9a3a3a"), (1, "#4a1616")]) + lg("bl", [(0, "#f4f6fa"), (1, "#8a94a8")], 0, 0, 1, 0) + lg("pg", [(0, "#fff6dc"), (1, "#d8c8a0")]) + rg("ey", [(0, "#ffe4a0"), (1, "#e05020")])
    b = shadow(200, 372, 110, 16)
    blade = path("M0 -150 L14 -56 L-14 -56Z", "url(#bl)", INK, 5) + rect(-8, -56, 16, 34, "#7a4a2a", 4, INK, 4) + rect(-22, -62, 44, 10, "#d8a838", 3, INK, 4)
    for a in (-78, -52, -26, 0, 26, 52, 78):
        b += g(blade, f"translate(200,205) rotate({a}) translate(0,-30)")
    b += g(
        rect(120, 112, 168, 214, "url(#pg)", 8, INK, 5) +
        rect(108, 100, 168, 214, "url(#cv)", 10, INK, 6) +
        rect(108, 100, 26, 214, "#3a1010", 8, INK, 5) +
        rect(124, 116, 140, 182, "none", 8, "#e8bc4a", 4) +
        circ(194, 206, 44, "#e8bc4a", INK, 5) + circ(194, 206, 34, "url(#ey)", INK, 4) + ell(194, 206, 7, 24, INK, None, 0) +
        "".join(poly([(194 + dx * 34, 206 + dy * 34), (194 + dx * 58, 206 + dy * 58), (194 + dy * 8 + dx * 34, 206 - dx * 8 + dy * 34)], "#e8bc4a", INK, 3) for dx, dy in ((0, -1), (0, 1), (1, 0), (-1, 0))),
        "rotate(-4 200 210)")
    return sprite(d, b)

def guardian():
    d = lg("br", [(0, "#f0c868"), (1, "#8a5a20")]) + lg("dk", [(0, "#b88438"), (1, "#5a3810")]) + rg("core", [(0, "#ffffff"), (0.35, "#ffe060"), (1, "#e8501a")]) + rg("vis", [(0, "#fff"), (1, "#ff8030")])
    b = shadow(200, 374, 160, 20)
    b += rect(40, 170, 72, 160, "url(#dk)", 28) + rect(288, 170, 72, 160, "url(#dk)", 28)
    b += circ(76, 340, 40, "url(#br)") + circ(324, 340, 40, "url(#br)")
    for (x, dx) in ((76, -1), (324, 1)):
        b += poly([(x - 12, 316), (x, 296), (x + 12, 316)], "#fff0c0", INK, 4)
    b += rect(116, 318, 68, 50, "url(#dk)", 14) + rect(216, 318, 68, 50, "url(#dk)", 14)
    b += path("M104 150 Q200 120 296 150 L274 328 Q200 346 126 328Z", "url(#br)")
    b += path("M126 190 Q200 210 274 190", "none", "#5a3810", 5)
    b += circ(200, 236, 52, "#5a3810") + circ(200, 236, 42, "url(#core)", INK, 4)
    for a in range(0, 360, 45):
        b += g(poly([(0, -52), (7, -64), (-7, -64)], "#ffe060", INK, 3), f"translate(200,236) rotate({a})")
    for (x, dx) in ((92, -1), (308, 1)):
        b += circ(x, 150, 50, "url(#br)") + poly([(x - 22, 112), (x, 56), (x + 22, 112)], "#fff0c0", INK, 5) + circ(x, 150, 20, "url(#dk)", INK, 4)
    b += rect(150, 52, 100, 92, "url(#br)", 26)
    b += rect(164, 82, 72, 24, "#1a0a08", 10, INK, 4) + rect(170, 88, 60, 12, "url(#vis)", 6, None, 0)
    b += poly([(184, 54), (200, 10), (216, 54)], "#fff0c0", INK, 5)
    return sprite(d, b)

def player():
    d = (lg("st", [(0, "#f2f5fc"), (0.5, "#a4afc4"), (1, "#5a6580")]) + lg("stv", [(0, "#cfd6e6"), (1, "#505b74")], 0, 0, 1, 0)
         + lg("dk", [(0, "#6a7690"), (1, "#262c40")]) + lg("cape", [(0, "#c83038"), (1, "#5a0e1c")]) + lg("cape2", [(0, "#e8545a"), (1, "#8a1a2a")])
         + lg("sw", [(0, "#ffffff"), (0.5, "#cfd8e8"), (1, "#8a96ae")], 0, 0, 1, 0) + lg("gold", [(0, "#ffe9a0"), (1, "#b88a20")])
         + lg("lea", [(0, "#8a5a30"), (1, "#3e2410")]) + rg("visor", [(0, "#bfe8ff"), (1, "#2a6ab0")]) + rg("shd", [(0, "#d84a4a"), (1, "#7a1424")], .4, .35, .7))
    b = shadow(200, 374, 130, 16)
    # cape behind
    b += path("M126 150 Q58 250 82 366 L318 366 Q342 250 274 150Z", "url(#cape)")
    b += path("M126 150 Q96 250 108 366 L150 366 Q140 260 162 168Z", "#3a0812", None, 0, 'opacity="0.45"')
    b += path("M274 150 Q304 250 292 366 L250 366 Q260 260 238 168Z", "url(#cape2)", None, 0, 'opacity="0.35"')
    # legs: greaves + boots
    for x in (142, 208):
        b += rect(x, 292, 50, 62, "url(#dk)", 12) + rect(x + 6, 296, 14, 54, "#9aa6c0", 6, None, 0, 'opacity="0.35"')
        b += path(f"M{x-6} 340 L{x+58} 340 L{x+64} 368 L{x-12} 368Z", "url(#stv)", INK, 6)
        b += ell(x + 25, 296, 28, 14, "url(#st)", INK, 5)
    # sword (right hand side, behind torso)
    sw = (poly([(-11, -158), (0, -180), (11, -158), (11, 24), (-11, 24)], "url(#sw)") + line(0, -158, 0, 18, "#8a96ae", 3)
          + path("M-44 24 Q0 6 44 24 L44 36 Q0 20 -44 36Z", "url(#gold)", INK, 5) + rect(-6, 36, 12, 42, "url(#lea)", 4, INK, 4)
          + circ(0, 84, 11, "url(#gold)", INK, 4) + line(-6, 48, 6, 44, "#c89a5a", 3) + line(-6, 60, 6, 56, "#c89a5a", 3))
    b += g(sw, "translate(322,176) rotate(18)")
    # torso: breastplate over tabard
    b += path("M146 300 L254 300 L262 330 L138 330Z", "url(#cape2)", INK, 6)
    b += path("M146 168 Q200 150 254 168 L262 300 L138 300Z", "url(#stv)")
    b += path("M160 176 Q200 164 240 176 L246 286 L154 286Z", "url(#st)", None, 0)
    b += path("M200 170 L200 288", "none", "#5a6580", 4) + path("M156 214 Q200 230 244 214", "none", "#5a6580", 4) + path("M154 250 Q200 266 246 250", "none", "#5a6580", 4)
    b += path("M168 182 Q188 178 190 196", "none", "#ffffff", 5, 'opacity="0.6"')
    b += rect(148, 280, 104, 20, "url(#gold)", 6, INK, 5) + circ(200, 290, 10, "url(#visor)", INK, 4)
    # pauldrons
    b += path("M104 176 Q112 140 152 156 L150 210 Q120 220 100 206Z", "url(#st)") + path("M296 176 Q288 140 248 156 L250 210 Q280 220 300 206Z", "url(#st)")
    for x, y in ((120, 168), (280, 168)):
        b += circ(x, y, 5, "url(#gold)", INK, 3)
    b += path("M110 160 Q124 148 146 160", "none", "#ffffff", 4, 'opacity="0.6"')
    # shield arm: bracer + kite shield
    b += rect(78, 206, 34, 60, "url(#dk)", 12) + ell(94, 268, 22, 16, "url(#stv)", INK, 5)
    b += path("M52 222 L140 222 L140 290 Q140 340 96 366 Q52 340 52 290Z", "url(#shd)")
    b += path("M62 232 L130 232 L130 288 Q130 328 96 350 Q62 328 62 288Z", "none", "url(#gold)", 5)
    b += path("M96 240 L96 346 M62 276 L130 276", "none", "#ffd98a", 5, 'opacity="0.85"')
    b += circ(96, 276, 11, "url(#gold)", INK, 4)
    # helmet: dome, plume, cheek guards, glowing visor slit
    b += path("M168 78 Q120 16 74 50 Q108 62 124 92 Q130 100 148 96Z", "url(#cape2)")
    b += path("M168 74 Q140 28 104 36 Q128 52 136 86Z", "#ff9a8a", None, 0, 'opacity="0.55"')
    b += path("M142 128 Q140 56 200 52 Q260 56 258 128 L258 160 Q258 178 240 182 L160 182 Q142 178 142 160Z", "url(#st)")
    b += path("M156 66 Q200 40 244 66", "none", "#ffffff", 5, 'opacity="0.6"')
    b += path("M200 52 L200 112", "none", "#6a7690", 5)
    b += path("M150 100 L250 100 L246 132 L154 132Z", "#10131e", INK, 5) + rect(160, 108, 80, 9, "url(#visor)", 4, None, 0)
    b += path("M200 112 L200 170", "none", "#7a86a0", 4) + path("M170 140 L230 140 M174 154 L226 154", "none", "#6a7690", 4)
    return sprite(d, b)

def acid_slime():
    s = slime()
    for a, b in (("#8ef0d0", "#d6f56a"), ("#16907a", "#6a9a14"), ("#c4fff0", "#f0ffb0")):
        s = s.replace(a, b)
    return s

def looter():
    d = lg("cl", [(0, "#6a5a8a"), (1, "#2a2040")]) + lg("sk", [(0, "#ffd9b0"), (1, "#d89a6a")])
    b = shadow(200, 366, 110, 18)
    b += path("M110 340 L130 190 Q200 160 270 190 L290 340 Q200 362 110 340Z", "url(#cl)")
    b += circ(200, 150, 62, "url(#sk)")
    b += path("M130 140 Q200 50 270 140 Q200 110 130 140Z", "#2a2040", INK, 6)
    b += rect(130, 138, 140, 34, "#1a1428", 12, INK, 5) + ell(172, 154, 10, 8, "#ffe45c", None, 0) + ell(228, 154, 10, 8, "#ffe45c", None, 0)
    b += path("M170 196 Q200 214 230 196", "none", INK, 6)
    b += path("M286 250 Q330 236 340 290 Q344 330 304 334 Q276 330 286 250Z", "url(#gold)", INK, 6) + circ(312, 290, 12, "#a07018", None, 0)
    return sprite(d, b)

def mad_gremlin():
    d = lg("gk", [(0, "#8ac070"), (1, "#3a6a2a")])
    b = shadow(200, 366, 100, 16)
    b += path("M130 340 L150 220 Q200 200 250 220 L270 340 Q200 360 130 340Z", "#5a4a3a")
    b += path("M90 150 L40 110 L110 120Z M310 150 L360 110 L290 120Z", "url(#gk)", INK, 6)
    b += ell(200, 160, 100, 84, "url(#gk)") + circ(165, 150, 22, "#fff") + circ(235, 150, 22, "#fff") + circ(170, 154, 9, "#c01010", None, 0) + circ(230, 154, 9, "#c01010", None, 0)
    b += path("M130 124 L186 142 M270 124 L214 142", "none", INK, 8) + path("M160 200 L175 188 L190 204 L205 188 L220 204 L235 188 L246 200", "#fff", INK, 5)
    b += path("M280 260 L350 200 L362 214 L296 282Z", "#9a9aa8", INK, 5)
    return sprite(d, b)

def spiker():
    d = lg("sp", [(0, "#8a8aa8"), (1, "#3a3a58")])
    b = shadow(200, 366, 130, 18)
    for a in range(0, 360, 30):
        b += g(poly([(-26, -108), (0, -176), (26, -108)], "url(#st)", INK, 5), f"translate(200,210) rotate({a})")
    b += circ(200, 210, 112, "url(#sp)") + ell(160, 160, 40, 20, "#fff", None, 0, 'opacity="0.35"')
    b += circ(165, 210, 20, "#fff") + circ(235, 210, 20, "#fff") + circ(168, 214, 9, INK, None, 0) + circ(232, 214, 9, INK, None, 0)
    b += path("M150 190 L186 204 M250 190 L214 204", "none", INK, 8) + path("M170 262 Q200 280 230 262", "none", INK, 7)
    return sprite(d, b)

def slime_boss():
    s = slime()
    for a, b in (("#8ef0d0", "#c8f070"), ("#16907a", "#5a8a10"), ("#c4fff0", "#eaffb0")):
        s = s.replace(a, b)
    crown = ('<g transform="translate(200 64)">' + path("M-70 40 L-70 -20 L-35 14 L0 -40 L35 14 L70 -20 L70 40Z", "url(#gold)", INK, 6)
             + circ(-70, -22, 8, "#ff5a4a", INK, 3) + circ(0, -42, 8, "#7ab4ff", INK, 3) + circ(70, -22, 8, "#ff5a4a", INK, 3) + '</g>')
    gold = lg("gold", [(0, "#ffe9a0"), (1, "#b8861c")])
    i = s.rindex("</svg>")
    s = s[:i] + "<defs>" + gold + "</defs>" + crown + s[i:]
    return s


def creature(c1, c2, shape="round", eyes=2, feats=(), mood="angry", accent="#ffe45c"):
    d = lg("cb", [(0, c1), (1, c2)]) + lg("ac", [(0, "#ffe9a0"), (1, "#b8861c")]) + lg("mt", [(0, "#d4dae6"), (1, "#6a7488")])
    b = shadow(200, 366, 130, 18)
    if "wings" in feats:
        b += path("M110 190 C20 110 10 220 40 270 C80 250 100 240 120 250Z", "url(#cb)", INK, 6) + path("M290 190 C380 110 390 220 360 270 C320 250 300 240 280 250Z", "url(#cb)", INK, 6)
    if "tentacles" in feats:
        for x in (110, 160, 240, 290):
            b += path(f"M{x} 320 Q{x-30} 350 {x-10} 372 Q{x+10} 380 {x+20} 350", "none", INK, 18) + path(f"M{x} 320 Q{x-30} 350 {x-10} 372 Q{x+10} 380 {x+20} 350", "none", c2, 10)
    if "spikes" in feats:
        for a in range(-80, 90, 32):
            b += g(poly([(-16, -118), (0, -168), (16, -118)], "url(#mt)", INK, 5), f"translate(200,215) rotate({a})")
    if shape == "round":
        b += ell(200, 220, 122, 112, "url(#cb)"); top, cy = 118, 200
    elif shape == "tall":
        b += rect(112, 90, 176, 262, "url(#cb)", 78, INK, 6); top, cy = 90, 170
    else:
        b += ell(200, 262, 164, 92, "url(#cb)"); top, cy = 190, 240
    b += ell(168, top + 40, 40, 16, "#fff", None, 0, 'opacity="0.28"')
    if "horns" in feats:
        b += path(f"M130 {top+14} Q92 {top-40} 118 {top-56} Q140 {top-16} 160 {top+2}Z", "#f4ead0", INK, 5) + path(f"M270 {top+14} Q308 {top-40} 282 {top-56} Q260 {top-16} 240 {top+2}Z", "#f4ead0", INK, 5)
    if "ears" in feats:
        b += circ(118, top + 6, 30, c1, INK, 6) + circ(282, top + 6, 30, c1, INK, 6)
    if "crown" in feats:
        b += path(f"M140 {top+6} L140 {top-34} L170 {top-8} L200 {top-50} L230 {top-8} L260 {top-34} L260 {top+6}Z", "url(#ac)", INK, 5)
    if "armor" in feats:
        b += path(f"M120 {cy+60} Q200 {cy+30} 280 {cy+60} L270 {cy+120} Q200 {cy+140} 130 {cy+120}Z", "url(#mt)", INK, 6) + "".join(circ(x, cy + 92, 6, INK, None, 0) for x in (150, 200, 250))
    if "hood" in feats:
        b += path(f"M110 {cy+40} Q110 {top-26} 200 {top-30} Q290 {top-26} 290 {cy+40} Q200 {cy-30} 110 {cy+40}Z", "#2a1a3a", INK, 6)
    if "clock" in feats:
        b += circ(200, cy + 30, 70, "#f4ead0", INK, 6) + line(200, cy + 30, 200, cy - 22, INK, 7) + line(200, cy + 30, 238, cy + 44, INK, 7) + circ(200, cy + 30, 6, INK, None, 0)
    ey = cy
    if eyes == 1:
        b += circ(200, ey, 36, "#fff") + circ(204, ey + 4, 18, accent, INK, 4) + circ(204, ey + 4, 8, INK, None, 0)
    elif eyes >= 3:
        for x, y, r in ((160, ey - 10, 20), (240, ey - 10, 20), (200, ey + 40, 16), (130, ey + 38, 12), (270, ey + 38, 12)):
            b += circ(x, y, r, "#fff") + circ(x + 2, y + 3, r * .45, INK, None, 0)
    elif "clock" not in feats:
        for x in (162, 238):
            b += circ(x, ey, 22, "#fff") + circ(x + (3 if x > 200 else -3), ey + 4, 10, accent if mood == "angry" else INK, INK, 3) + circ(x + (3 if x > 200 else -3), ey + 4, 5, INK, None, 0)
        if mood == "angry":
            b += path(f"M134 {ey-30} L186 {ey-12} M266 {ey-30} L214 {ey-12}", "none", INK, 9)
    if "fangs" in feats:
        b += path(f"M158 {ey+56} Q200 {ey+84} 242 {ey+56} Q200 {ey+68} 158 {ey+56}Z", "#2a0a10", INK, 4) + "".join(poly([(x, ey + 60), (x + 8, ey + 60), (x + 4, ey + 76)], "#fff", None, 0) for x in (170, 196, 222))
    elif "clock" not in feats and eyes != 1:
        b += path(f"M168 {ey+54} Q200 {ey+74} 232 {ey+54}", "none", INK, 7)
    # finishing: underside shade, glossy rim light, belly patch, scuffs
    if shape == "round":
        b += ell(200, 290, 96, 38, "#000", None, 0, 'opacity="0.22"') + ell(200, 262, 70, 50, "#fff", None, 0, 'opacity="0.10"')
        b += path("M96 200 Q100 140 150 116", "none", "#fff", 9, 'opacity="0.32"')
    elif shape == "tall":
        b += rect(128, 110, 22, 200, "#fff", 11, None, 0, 'opacity="0.18"') + rect(250, 110, 30, 230, "#000", 14, None, 0, 'opacity="0.2"')
        b += ell(200, 330, 70, 14, "#000", None, 0, 'opacity="0.25"')
    else:
        b += ell(200, 312, 130, 30, "#000", None, 0, 'opacity="0.22"') + path("M60 250 Q80 205 130 196", "none", "#fff", 9, 'opacity="0.3"')
    for (x, y) in ((130, cy + 80), (270, cy + 70), (150, cy - 60), (255, cy - 50)):
        b += circ(x, y, 5, "#000", None, 0, 'opacity="0.14"')
    b += path(f"M150 {cy+100} L168 {cy+92} M232 {cy+98} L250 {cy+104}", "none", "#000", 4, 'opacity="0.2"')
    return sprite(d, b)

def gear(cx, cy, r, teeth, fill, stroke=INK):
    import math
    pts = []
    for i in range(teeth * 2):
        a = math.pi * i / teeth
        rr = r if i % 2 == 0 else r * 0.78
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return poly(pts, fill, stroke, 5) + circ(cx, cy, r * 0.32, "#17121f", None, 0)

def collector_boss():
    d = lg("rb", [(0, "#8a4ab8"), (1, "#2a0e4a")]) + lg("gl", [(0, "#fff2b0"), (1, "#e0902a")]) + rg("lamp", [(0, "#fff8c8", .9), (1, "#ffb030", 0)])
    b = shadow(200, 372, 140, 18)
    b += path("M200 40 C120 60 100 150 112 220 L70 364 Q200 392 330 364 L288 220 C300 150 280 60 200 40Z", "url(#rb)")
    b += path("M112 220 Q200 252 288 220", "none", "#d8a0ff", 5, 'opacity="0.5"')
    b += path("M150 120 Q200 30 250 120 Q258 170 200 198 Q142 170 150 120Z", "#0e0618")
    for x in (176, 224):
        b += ell(x, 138, 11, 8, "#ffd84a", None, 0) + circ(x, 138, 4, INK, None, 0)
    b += path("M170 176 Q200 190 230 176", "none", "#d8a0ff", 4)
    # hanging jars and trinkets on a belt
    b += path("M94 262 Q200 306 306 262", "none", "#6a4a1a", 8)
    for (x, y, c) in ((120, 290, "#7aff9a"), (160, 306, "#ff7ab8"), (200, 312, "#7ab8ff"), (240, 306, "#ffd84a"), (280, 290, "#c47aff")):
        b += line(x, y - 22, x, y - 4, "#6a4a1a", 4) + rect(x - 13, y - 4, 26, 32, c, 8, INK, 4, 'opacity="0.9"') + rect(x - 15, y - 8, 30, 8, "#8a6a30", 3, INK, 3) + rect(x - 6, y + 2, 5, 18, "#fff", 2, None, 0, 'opacity="0.5"')
    # big lantern in raised hand
    b += path("M300 170 L330 120", "none", "#4a2a6a", 18) + circ(334, 112, 60, "url(#lamp)", None, 0)
    b += rect(314, 96, 40, 52, "url(#gl)", 10, INK, 5) + path("M318 96 Q334 70 350 96", "none", INK, 5) + circ(334, 124, 8, "#fff8c8", None, 0)
    b += path("M90 170 Q70 210 96 236", "none", "#4a2a6a", 18) + circ(98, 240, 14, "#d8b8ff", INK, 4)
    return sprite(d, b)

def automaton_boss():
    d = lg("br", [(0, "#f0c070"), (1, "#7a4a18")]) + lg("br2", [(0, "#b8803a"), (1, "#4a2a0c")]) + rg("core", [(0, "#fff6c0"), (0.4, "#ff9a30"), (1, "#a02010")])
    b = shadow(200, 372, 140, 18)
    b += rect(150, 20, 24, 64, "url(#br2)", 6) + path("M146 24 Q130 0 150 -8 Q160 10 160 24Z", "#7a7a8a", None, 0, 'opacity="0.0"')
    for k, (x, y, r) in enumerate(((162, 8, 14), (176, -4, 18))):
        b += circ(x, y + 14, r, "#8a8a9a", None, 0, 'opacity="0.35"')
    b += rect(110, 76, 180, 180, "url(#br)", 34)
    b += rect(122, 88, 156, 156, "url(#br2)", 26, INK, 4, 'opacity="0.45"')
    b += circ(200, 168, 62, "#2a1a0a") + circ(200, 168, 50, "url(#core)", INK, 4)
    b += path("M200 122 L200 214 M154 168 L246 168", "none", "#5a2a0a", 4, 'opacity="0.5"')
    b += rect(150, 36, 100, 56, "url(#br)", 18) + rect(164, 52, 72, 14, "#1a0a06", 6, None, 0) + rect(176, 55, 22, 8, "#ff5a3a", 3, None, 0)
    b += gear(94, 190, 44, 9, "url(#br)") + gear(306, 190, 44, 9, "url(#br)")
    b += rect(64, 232, 60, 90, "url(#br2)", 18) + rect(276, 232, 60, 90, "url(#br2)", 18)
    b += circ(94, 332, 28, "url(#br)") + circ(306, 332, 28, "url(#br)")
    b += rect(138, 250, 52, 100, "url(#br2)", 14) + rect(210, 250, 52, 100, "url(#br2)", 14) + rect(128, 344, 70, 24, "url(#br)", 10) + rect(204, 344, 70, 24, "url(#br)", 10)
    for (x, y) in ((126, 96), (274, 96), (126, 236), (274, 236)):
        b += circ(x, y, 6, "#ffe9a0", INK, 3)
    b += path("M122 100 L122 230", "none", "#fff2c0", 6, 'opacity="0.35"')
    return sprite(d, b)

def awakened_boss():
    d = lg("wg", [(0, "#c8a0ff"), (1, "#3a1a8a")]) + lg("bd", [(0, "#6a3ac0"), (1, "#1a0a4a")]) + rg("halo", [(0, "#ffd0ff", .8), (1, "#a050ff", 0)])
    b = shadow(200, 374, 120, 16)
    b += circ(200, 110, 110, "url(#halo)", None, 0)
    for sx in (-1, 1):
        b += path(f"M{200+sx*50} 170 C{200+sx*200} 40 {200+sx*190} 200 {200+sx*150} 290 C{200+sx*110} 250 {200+sx*80} 250 {200+sx*50} 270Z", "url(#wg)")
        for k in range(4):
            b += path(f"M{200+sx*60} {190+k*14} Q{200+sx*130} {150+k*34} {200+sx*160} {170+k*34}", "none", "#4a2a9a", 3, 'opacity="0.55"')
    b += path("M200 70 C140 90 128 190 134 250 L106 366 Q200 392 294 366 L266 250 C272 190 260 90 200 70Z", "url(#bd)")
    b += path("M200 120 L200 366", "none", "#c8a0ff", 4, 'opacity="0.35"')
    for (x, y) in ((176, 240), (224, 240), (200, 290)):
        b += circ(x, y, 9, "#ffe0ff", INK, 3) + circ(x, y, 3.5, "#8a1a6a", None, 0)
    b += circ(200, 120, 56, "#2a1858") + circ(200, 120, 48, "#12082a", None, 0)
    b += path("M162 78 Q140 20 120 12 Q132 50 148 86Z", "#f4ead0", INK, 5) + path("M238 78 Q260 20 280 12 Q268 50 252 86Z", "#f4ead0", INK, 5)
    for x in (180, 220):
        b += path(f"M{x-14} 114 Q{x} 100 {x+14} 114 Q{x} 126 {x-14} 114Z", "#ff5ac0", INK, 3) + circ(x, 114, 4, "#fff", None, 0)
    b += path("M184 150 Q200 160 216 150", "none", "#ff5ac0", 4)
    return sprite(d, b)

def time_eater_boss():
    d = lg("cb", [(0, "#f4e2a0"), (1, "#a8801c")]) + lg("fr", [(0, "#c8a040"), (1, "#5a4210")]) + rg("fc", [(0, "#fffbea"), (1, "#e0cfa0")])
    import math
    b = shadow(200, 374, 140, 18)
    for (x, y, r, t) in ((70, 120, 40, 8), (330, 110, 34, 7), (60, 300, 30, 7), (342, 300, 38, 8)):
        b += gear(x, y, r, t, "url(#fr)")
    for a in range(0, 360, 30):  # outer ring of ticks
        pass
    b += circ(200, 210, 150, "url(#fr)", INK, 7) + circ(200, 210, 130, "url(#fc)", INK, 5)
    for i in range(12):
        a = math.radians(i * 30)
        x1, y1 = 200 + 112 * math.sin(a), 210 - 112 * math.cos(a)
        x2, y2 = 200 + 126 * math.sin(a), 210 - 126 * math.cos(a)
        b += line(x1, y1, x2, y2, INK, 5 if i % 3 == 0 else 3)
    b += poly([(200, 40), (214, 60), (186, 60)], "url(#cb)", INK, 4)
    b += path("M130 188 Q160 160 186 186", "none", INK, 9) + path("M270 188 Q240 160 214 186", "none", INK, 9)
    for x in (160, 240):
        b += ell(x, 206, 20, 22, "#fff", INK, 4) + circ(x + (4 if x > 200 else -4), 212, 10, "#a01010", INK, 3) + circ(x + (4 if x > 200 else -4), 212, 4, INK, None, 0)
    b += path("M150 262 Q200 304 250 262 Q200 282 150 262Z", "#3a0a10", INK, 5)
    for x in (166, 190, 214, 236):
        b += poly([(x - 6, 268), (x + 6, 268), (x, 282)], "#fff", None, 0)
    b += line(200, 210, 252, 150, INK, 12) + line(200, 210, 252, 150, "#6a5018", 6) + line(200, 210, 164, 292, INK, 9) + line(200, 210, 164, 292, "#6a5018", 4) + circ(200, 210, 9, "url(#fr)", INK, 4)
    b += path("M92 170 Q104 100 170 68", "none", "#fff", 8, 'opacity="0.35"')
    return sprite(d, b)

def eyes_glow(b, pts, col="#ffe45c", r=9):
    for (x, y) in pts:
        b += ell(x, y, r, r * 0.8, col, INK, 3) + circ(x, y, r * 0.35, INK, None, 0)
    return b

def bandit_bear():
    d = lg("fu", [(0, "#c0884a"), (1, "#5a3414")]) + lg("be", [(0, "#e8c898"), (1, "#a8784a")])
    b = shadow(200, 368, 140, 20)
    b += circ(130, 98, 26, "url(#fu)") + circ(270, 98, 26, "url(#fu)") + circ(130, 98, 12, "#e8a89a", None, 0) + circ(270, 98, 12, "#e8a89a", None, 0)
    b += rect(96, 250, 62, 100, "url(#fu)", 28) + rect(242, 250, 62, 100, "url(#fu)", 28)
    b += ell(200, 238, 120, 110, "url(#fu)") + ell(200, 262, 70, 70, "url(#be)", None, 0)
    b += rect(60, 190, 50, 100, "url(#fu)", 24) + rect(290, 190, 50, 100, "url(#fu)", 24)
    b += poly([(60, 285), (72, 312), (84, 288), (96, 312), (108, 285)], "#f4f0e0", INK, 3) + poly([(292, 285), (304, 312), (316, 288), (328, 312), (340, 285)], "#f4f0e0", INK, 3)
    b += ell(200, 140, 92, 74, "url(#fu)") + ell(200, 168, 44, 32, "url(#be)") + ell(200, 156, 14, 9, INK, None, 0)
    b += path("M200 165 L200 178 M178 186 Q200 198 222 186", "none", INK, 4)
    b += poly([(184, 186), (190, 202), (196, 188)], "#fff", INK, 2) + poly([(204, 188), (210, 202), (216, 186)], "#fff", INK, 2)
    b += eyes_glow("", [(165, 122), (235, 122)], "#ffe45c", 11)
    b += path("M146 106 L184 118 M254 106 L216 118", "none", INK, 7)
    b += path("M120 150 L170 128", "none", "#7a1a1a", 6) + path("M150 204 L250 226", "none", "#3a2a1a", 14) + circ(200, 216, 14, "#d8b040", INK, 4)
    b += path("M118 130 Q130 100 180 92", "none", "#fff", 7, 'opacity="0.3"')
    return sprite(d, b)

def snake_plant():
    d = lg("st", [(0, "#8ad068"), (1, "#2a6a2a")]) + lg("pt", [(0, "#ff8ab0"), (1, "#b01a5a")])
    b = shadow(200, 368, 110, 18)
    b += ell(200, 336, 84, 26, "#5a3a1a") + path("M140 336 Q150 270 200 260 Q250 270 260 336Z", "#6a4a24", INK, 5)
    for (x0, x1, c) in ((150, 90, 0), (250, 310, 0)):
        b += path(f"M{200} 290 Q{x0} 240 {x1} 190 Q{x1-10} 130 {x1+10} 100", "none", INK, 22) + path(f"M{200} 290 Q{x0} 240 {x1} 190 Q{x1-10} 130 {x1+10} 100", "none", "#4a9a3a", 14)
    b += path("M200 300 Q180 220 200 160", "none", INK, 30) + path("M200 300 Q180 220 200 160", "none", "url(#st)", 22)
    b += ell(200, 110, 70, 62, "url(#pt)")
    for a in range(0, 360, 45):
        import math
        x = 200 + 70 * math.cos(math.radians(a)); y = 110 + 62 * math.sin(math.radians(a))
        b += poly([(x - 8 * math.sin(math.radians(a)), y + 8 * math.cos(math.radians(a))), (x + 8 * math.sin(math.radians(a)), y - 8 * math.cos(math.radians(a))), (200 + 96 * math.cos(math.radians(a)), 110 + 88 * math.sin(math.radians(a)))], "#ffd0e0", INK, 3)
    b += ell(200, 118, 46, 40, "#4a0a2a") + path("M162 108 L176 128 L190 108 L204 128 L218 108 L232 128 L238 108", "#fff", INK, 3)
    b += eyes_glow("", [(180, 90), (220, 90)], "#d6f56a", 9)
    b += path("M150 80 Q180 56 240 70", "none", "#fff", 6, 'opacity="0.4"')
    return sprite(d, b)

def shelled_parasite():
    d = lg("sh", [(0, "#ffc070"), (1, "#a8481a")]) + lg("sk", [(0, "#d89aa0"), (1, "#7a3a50")])
    b = shadow(200, 366, 140, 20)
    for x in (110, 150, 250, 290):
        b += path(f"M{x} 320 L{x + (-20 if x < 200 else 20)} 354", "none", INK, 10) + path(f"M{x} 320 L{x + (-20 if x < 200 else 20)} 354", "none", "#7a3a50", 5)
    b += ell(200, 270, 126, 66, "url(#sk)")
    b += path("M70 280 Q70 80 200 70 Q330 80 330 280 Q200 310 70 280Z", "url(#sh)")
    for k, (r1, r2) in enumerate(((54, 120), (100, 190), (150, 250))):
        b += path(f"M{70 + k * 4} {280 - k * 4} Q{110 + k*14} {r1 + 50} 200 {70 + k*4}", "none", "#7a2a0a", 4, 'opacity="0.55"')
        b += path(f"M{330 - k * 4} {280 - k * 4} Q{290 - k*14} {r1 + 50} 200 {70 + k*4}", "none", "#7a2a0a", 4, 'opacity="0.55"')
    b += path("M200 74 L200 290", "none", "#7a2a0a", 4, 'opacity="0.55"')
    b += path("M100 200 Q120 120 190 90", "none", "#fff", 9, 'opacity="0.4"')
    b += ell(200, 292, 70, 40, "url(#sk)") + eyes_glow("", [(168, 288), (232, 288)], "#fff6a0", 11)
    b += path("M170 312 Q200 326 230 312", "none", INK, 5) + poly([(180, 314), (186, 326), (192, 316)], "#fff", INK, 2) + poly([(208, 316), (214, 326), (220, 314)], "#fff", INK, 2)
    return sprite(d, b)

def chosen():
    d = lg("rb", [(0, "#b48ae8"), (1, "#3a1a6a")]) + lg("sk", [(0, "#f4d8c0"), (1, "#c08a6a")]) + rg("or", [(0, "#fff"), (0.4, "#c8a8ff"), (1, "#6a3ab0")])
    b = shadow(200, 366, 100, 16)
    b += path("M104 352 L134 170 Q200 130 266 170 L296 352 Q200 372 104 352Z", "url(#rb)")
    b += path("M200 180 L200 352", "none", "#e8d080", 5) + path("M136 250 Q200 270 264 250", "none", "#e8d080", 5)
    for y in (230, 290):
        b += circ(200, y, 8, "#e8d080", INK, 3)
    b += path("M134 190 Q90 230 84 290", "none", INK, 22) + path("M134 190 Q90 230 84 290", "none", "url(#rb)", 14)
    b += path("M266 190 Q310 150 322 110", "none", INK, 22) + path("M266 190 Q310 150 322 110", "none", "url(#rb)", 14)
    b += circ(326, 92, 26, "url(#or)", INK, 4) + circ(326, 92, 40, "none", "#c8a8ff", 3, 'opacity="0.5"')
    b += circ(84, 296, 11, "url(#sk)", INK, 4)
    b += circ(200, 130, 54, "url(#sk)") + path("M136 140 Q136 60 200 56 Q264 60 264 140 Q250 96 200 94 Q150 96 136 140Z", "#2a1a4a", INK, 5)
    b += path("M150 138 Q200 162 250 138 L250 170 Q200 190 150 170Z", "#e8e0f0", INK, 4, 'opacity="0.0"')
    b += ell(178, 134, 11, 7, "#fff", INK, 3) + ell(222, 134, 11, 7, "#fff", INK, 3) + circ(178, 134, 4, "#7a2ae0", None, 0) + circ(222, 134, 4, "#7a2ae0", None, 0)
    b += path("M180 164 Q200 176 220 164", "none", INK, 5) + path("M150 168 Q200 230 250 168 Q250 210 200 232 Q150 210 150 168Z", "#d8d0e8", INK, 4)
    b += path("M160 66 L200 36 L240 66", "none", "#e8d080", 6) + circ(200, 36, 7, "#ff4a6a", INK, 3)
    return sprite(d, b)

def _slaver(c1, c2, trim, hat):
    d = lg("tn", [(0, c1), (1, c2)]) + lg("sk", [(0, "#f0cfa8"), (1, "#b87a52")]) + lg("mt", [(0, "#e8edf8"), (1, "#7a8298")])
    b = shadow(200, 366, 100, 16)
    b += rect(142, 300, 44, 56, "#2a2030", 12) + rect(214, 300, 44, 56, "#2a2030", 12)
    b += path("M118 312 L134 170 Q200 142 266 170 L282 312 Q200 330 118 312Z", "url(#tn)")
    b += rect(122, 262, 156, 20, "#3a2a1a", 6, INK, 4) + rect(188, 260, 24, 24, "#d8b040", 4, INK, 3)
    b += path("M134 184 Q100 230 104 280", "none", INK, 22) + path("M134 184 Q100 230 104 280", "none", "url(#tn)", 14)
    b += circ(104, 286, 12, "url(#sk)", INK, 4)
    b += path("M266 184 Q296 160 316 130", "none", INK, 22) + path("M266 184 Q296 160 316 130", "none", "url(#tn)", 14) + circ(318, 124, 12, "url(#sk)", INK, 4)
    b += path("M318 126 Q350 110 354 70 M318 126 L330 160", "none", INK, 7) + path("M318 126 Q350 110 354 70", "none", "#a0743a", 3)
    b += path("M354 70 L366 50 M354 70 L342 50", "none", INK, 5)
    b += rect(170, 150, 60, 22, "url(#mt)", 8, INK, 4)
    b += circ(200, 116, 46, "url(#sk)")
    b += hat(trim)
    b += ell(184, 120, 8, 7, "#fff", INK, 3) + ell(216, 120, 8, 7, "#fff", INK, 3) + circ(184, 121, 3, INK, None, 0) + circ(216, 121, 3, INK, None, 0)
    b += path("M170 108 L194 114 M230 108 L206 114", "none", INK, 5) + path("M186 142 Q200 134 214 142", "none", INK, 5)
    b += path("M126 200 Q120 240 126 290", "none", "#fff", 6, 'opacity="0.3"')
    return sprite(d, b)

def slaver_blue():
    def hat(t):
        return path("M152 98 Q150 56 200 52 Q250 56 248 98 Q200 84 152 98Z", "#2a3a6a", INK, 5) + rect(148, 92, 104, 12, "#c8d4f0", 4, INK, 3)
    return _slaver("#6a9ae0", "#1a3a7a", "#c8d4f0", hat)

def slaver_red():
    def hat(t):
        return path("M150 104 Q148 50 200 46 Q252 50 250 104 Q200 90 150 104Z", "#7a1a1a", INK, 5) + poly([(160, 70), (150, 36), (182, 56)], "#e8e0c8", INK, 3) + poly([(240, 70), (250, 36), (218, 56)], "#e8e0c8", INK, 3)
    return _slaver("#e06a5a", "#7a1a1a", "#e8e0c8", hat)

def taskmaster():
    d = lg("sk", [(0, "#e8604a"), (1, "#6a1410")]) + lg("ar", [(0, "#6a6a7a"), (1, "#25252f")])
    b = shadow(200, 368, 130, 20)
    b += rect(122, 296, 60, 58, "url(#ar)", 14) + rect(218, 296, 60, 58, "url(#ar)", 14)
    b += path("M92 190 Q86 110 200 100 Q314 110 308 190 L292 310 Q200 330 108 310Z", "url(#sk)")
    b += path("M104 150 Q200 200 296 150 L292 220 Q200 260 108 220Z", "url(#ar)", INK, 5)
    for x in (140, 170, 200, 230, 260):
        b += poly([(x - 8, 150), (x, 130), (x + 8, 150)], "#b8b8c8", INK, 3)
    b += circ(110, 150, 34, "url(#ar)", INK, 5) + circ(290, 150, 34, "url(#ar)", INK, 5)
    for (x, a) in ((110, -1), (290, 1)):
        b += poly([(x - 10, 124), (x, 80), (x + 10, 124)], "#b8b8c8", INK, 4)
    b += path("M96 180 Q50 250 60 310", "none", INK, 26) + path("M96 180 Q50 250 60 310", "none", "url(#sk)", 18)
    b += path("M304 180 Q350 230 340 290", "none", INK, 26) + path("M304 180 Q350 230 340 290", "none", "url(#sk)", 18)
    b += path("M340 292 Q380 330 330 366 Q300 340 340 292", "none", "#c8a060", 5) + line(340, 292, 300, 366, "#c8a060", 4)
    b += circ(200, 96, 52, "url(#sk)") + poly([(158, 66), (146, 22), (184, 52)], "#f0e8d0", INK, 4) + poly([(242, 66), (254, 22), (216, 52)], "#f0e8d0", INK, 4)
    b += path("M162 94 L192 106 M238 94 L208 106", "none", INK, 8) + eyes_glow("", [(180, 106), (220, 106)], "#ffe45c", 8)
    b += rect(172, 122, 56, 20, "#2a0808", 8, INK, 4) + poly([(180, 122), (186, 134), (192, 122)], "#fff", None, 0) + poly([(208, 122), (214, 134), (220, 122)], "#fff", None, 0)
    return sprite(d, b)

def orb_walker():
    d = rg("or", [(0, "#d6fff8"), (0.45, "#5ad0c0"), (1, "#0e5a54")]) + lg("lg", [(0, "#8a94aa"), (1, "#3a4258")])
    b = shadow(200, 368, 120, 18)
    for (x, s) in ((110, -1), (290, 1)):
        b += path(f"M{200 + s*50} 200 L{x} 250 L{x + s*14} 350", "none", INK, 18) + path(f"M{200 + s*50} 200 L{x} 250 L{x + s*14} 350", "none", "url(#lg)", 10)
        b += circ(x, 250, 11, "#ffb070", INK, 3) + poly([(x + s*14 - 16, 352), (x + s*14 + 16, 352), (x + s*14, 332)], "#5a6278", INK, 4)
    for (x, s) in ((160, -1), (240, 1)):
        b += path(f"M{x} 250 L{x + s*10} 350", "none", INK, 16) + path(f"M{x} 250 L{x + s*10} 350", "none", "url(#lg)", 8)
    b += circ(200, 180, 112, "#0a2a28") + circ(200, 180, 100, "url(#or)", INK, 5)
    b += circ(200, 180, 100, "none", "#ffb070", 4, 'opacity="0.5"')
    b += ell(200, 180, 100, 30, "none", "#0e5a54", 3, 'opacity="0.5"') + path("M200 80 Q150 180 200 280 Q250 180 200 80Z", "none", "#0e5a54", 3, 'opacity="0.5"')
    b += circ(200, 172, 30, "#fff6e0", INK, 5) + circ(200, 172, 16, "#ff7a3a", None, 0) + circ(200, 172, 7, INK, None, 0) + circ(194, 166, 4, "#fff", None, 0)
    b += path("M130 120 Q150 90 190 80", "none", "#fff", 9, 'opacity="0.5"')
    for a in (30, 90, 150):
        import math
        b += circ(200 + 118 * math.cos(math.radians(a - 90)), 180 + 118 * math.sin(math.radians(a - 90)), 8, "#ffb070", INK, 3)
    return sprite(d, b)

def darkling():
    d = lg("bd", [(0, "#8a6ac0"), (1, "#140a28")]) + rg("gl", [(0, "#ff9ab0"), (1, "#ff2a5a")])
    b = shadow(200, 366, 130, 18)
    for k, x in enumerate((90, 130, 270, 310)):
        b += path(f"M{x} 300 Q{x + (-30 if x < 200 else 30)} 330 {x + (-36 if x < 200 else 36)} 360", "none", INK, 16) + path(f"M{x} 300 Q{x + (-30 if x < 200 else 30)} 330 {x + (-36 if x < 200 else 36)} 360", "none", "#2a1a4a", 8)
    b += path("M70 250 Q60 120 200 100 Q340 120 330 250 Q330 330 200 340 Q70 330 70 250Z", "url(#bd)")
    b += path("M92 300 Q110 330 140 310 Q160 340 190 316 Q220 342 250 316 Q280 336 308 300", "#140a28", None, 0)
    b += poly([(110, 120), (96, 50), (150, 104)], "#2a1a4a", INK, 5) + poly([(290, 120), (304, 50), (250, 104)], "#2a1a4a", INK, 5)
    b += path("M100 90 Q110 150 124 200 M300 90 Q290 150 276 200", "none", "#9a7ae0", 4, 'opacity="0.4"')
    b += ell(150, 184, 28, 20, "url(#gl)", INK, 4) + ell(250, 184, 28, 20, "url(#gl)", INK, 4)
    b += ell(150, 184, 6, 15, INK, None, 0) + ell(250, 184, 6, 15, INK, None, 0)
    b += path("M104 232 Q200 296 296 232 Q290 282 200 300 Q110 282 104 232Z", "#1a0a1a", INK, 4)
    for x in range(130, 280, 24):
        b += poly([(x, 248 + abs(x - 200) * 0.05), (x + 10, 248 + abs(x-200)*0.05), (x + 5, 270)], "#fff", INK, 2)
    b += path("M100 150 Q130 110 200 108", "none", "#fff", 7, 'opacity="0.25"')
    return sprite(d, b)

def writhing_mass():
    d = lg("fl", [(0, "#f08ac0"), (1, "#6a1a50")]) + rg("ey", [(0, "#fff"), (1, "#ffe0f0")])
    b = shadow(200, 368, 140, 20)
    import math
    for k in range(7):
        a = -150 + k * 50
        x = 200 + 140 * math.cos(math.radians(a)); y = 230 + 110 * math.sin(math.radians(a)) * 0.9
        d_ = f"M200 240 Q{(200 + x) / 2 + (20 if k % 2 else -20)} {(240 + y) / 2 - 30} {x} {y}"
        b += path(d_, "none", INK, 26) + path(d_, "none", "#c8508a", 18)
        b += circ(x, y, 12, "#ffb0d8", INK, 4)
    b += path("M80 250 Q70 120 200 100 Q330 120 320 250 Q320 330 200 340 Q80 330 80 250Z", "url(#fl)")
    for (x, y, r) in ((140, 130, 10), (270, 150, 8), (120, 240, 9), (290, 260, 11), (200, 310, 8)):
        b += circ(x, y, r, "#8a2a68", INK, 3) + circ(x - 2, y - 2, r * 0.3, "#ffb0d8", None, 0)
    for (x, y, r) in ((200, 150, 26), (146, 214, 20), (254, 214, 20)):
        b += circ(x, y, r, "url(#ey)", INK, 4) + circ(x, y + 2, r * 0.5, "#a01a5a", None, 0) + circ(x, y + 2, r * 0.22, INK, None, 0)
    b += path("M120 190 Q130 140 190 112", "none", "#fff", 8, 'opacity="0.35"')
    return sprite(d, b)

def repulsor():
    d = lg("mt", [(0, "#d8dee8"), (1, "#4a5468")]) + rg("cr", [(0, "#e0f4ff"), (0.4, "#5ab0ff"), (1, "#1a3a9a")])
    b = shadow(200, 368, 110, 16)
    b += path("M200 330 L200 370", "none", INK, 6)
    import math
    for a in range(0, 360, 30):
        r = math.radians(a)
        b += poly([(200 + 100 * math.cos(r - 0.12), 190 + 100 * math.sin(r - 0.12)), (200 + 150 * math.cos(r), 190 + 150 * math.sin(r)), (200 + 100 * math.cos(r + 0.12), 190 + 100 * math.sin(r + 0.12))], "#b8c0d0", INK, 4)
    b += circ(200, 190, 108, "url(#mt)", INK, 6) + circ(200, 190, 84, "#2a3244", INK, 4)
    b += circ(200, 190, 66, "url(#cr)", INK, 4) + circ(200, 190, 66, "none", "#e0f4ff", 3, 'opacity="0.5"')
    b += circ(200, 190, 34, "#10142a", INK, 4) + circ(200, 190, 20, "#ff4a4a", None, 0) + circ(200, 190, 8, INK, None, 0) + circ(194, 184, 4, "#fff", None, 0)
    for a in (45, 135, 225, 315):
        r = math.radians(a)
        b += circ(200 + 96 * math.cos(r), 190 + 96 * math.sin(r), 7, "#8a94aa", INK, 3)
    b += path("M126 130 Q150 96 196 88", "none", "#fff", 9, 'opacity="0.5"')
    return sprite(d, b)

def nemesis():
    d = lg("rb", [(0, "#e8e8f8"), (1, "#4a4a78")]) + rg("ey", [(0, "#fff"), (0.4, "#9a9aff"), (1, "#3a3ab0")])
    b = shadow(200, 368, 110, 14)
    b += path("M60 220 Q40 110 130 60 Q100 130 140 200Z", "#8a8ac0", INK, 4, 'opacity="0.8"') + path("M340 220 Q360 110 270 60 Q300 130 260 200Z", "#8a8ac0", INK, 4, 'opacity="0.8"')
    b += path("M110 366 Q120 220 140 150 Q200 110 260 150 Q280 220 290 366 Q250 340 200 372 Q150 340 110 366Z", "url(#rb)")
    for x in (150, 180, 220, 250):
        b += path(f"M{x} 350 Q{x + 6} 280 {x - 4} 220", "none", "#6a6aa0", 3, 'opacity="0.6"')
    b += path("M140 160 Q70 210 76 270", "none", INK, 20) + path("M140 160 Q70 210 76 270", "none", "url(#rb)", 12)
    b += path("M260 160 Q330 210 324 270", "none", INK, 20) + path("M260 160 Q330 210 324 270", "none", "url(#rb)", 12)
    for x in (76, 324):
        b += path(f"M{x} 270 l-10 34 M{x} 270 l0 38 M{x} 270 l10 34", "none", INK, 5)
    b += path("M132 150 Q130 56 200 48 Q270 56 268 150 Q250 96 200 94 Q150 96 132 150Z", "url(#rb)")
    b += path("M146 150 Q146 78 200 72 Q254 78 254 150 Q254 190 200 196 Q146 190 146 150Z", "#0a0a1e", INK, 4)
    b += ell(176, 140, 14, 18, "url(#ey)", None, 0) + ell(224, 140, 14, 18, "url(#ey)", None, 0) + ell(176, 142, 3, 11, INK, None, 0) + ell(224, 142, 3, 11, INK, None, 0)
    b += path("M178 172 Q200 180 222 172", "none", "#6a6aff", 3, 'opacity="0.7"')
    b += circ(200, 66, 8, "#9a9aff", INK, 3)
    b += path("M126 120 Q130 80 166 62", "none", "#fff", 7, 'opacity="0.5"')
    return sprite(d, b)

def giant_head():
    d = lg("st", [(0, "#e8dcc0"), (1, "#7a6a4a")]) + lg("cr", [(0, "#ffe488"), (1, "#a07018")]) + rg("ey", [(0, "#fff"), (1, "#ffe0b0")])
    b = shadow(200, 372, 150, 18)
    b += path("M60 220 Q50 70 200 52 Q350 70 340 220 Q340 340 200 358 Q60 340 60 220Z", "url(#st)")
    for (x1, y1, x2, y2) in ((90, 120, 120, 150), (300, 100, 280, 150), (110, 290, 150, 300), (270, 296, 300, 270)):
        b += path(f"M{x1} {y1} L{x2} {y2} l8 -10", "none", "#5a4a2a", 3, 'opacity="0.6"')
    b += path("M118 36 L130 -4 L165 28 L200 -10 L235 28 L270 -4 L282 36Z", "url(#cr)", INK, 5)
    b += rect(116, 34, 168, 22, "url(#cr)", 6, INK, 5) + circ(200, 45, 8, "#ff4a6a", INK, 3) + circ(150, 45, 5, "#5ab0ff", INK, 2) + circ(250, 45, 5, "#5ab0ff", INK, 2)
    b += path("M104 110 L176 138 M296 110 L224 138", "none", INK, 12)
    b += ell(146, 160, 38, 30, "url(#ey)", INK, 5) + ell(254, 160, 38, 30, "url(#ey)", INK, 5)
    b += circ(150, 164, 16, "#ff9a3a", INK, 3) + circ(250, 164, 16, "#ff9a3a", INK, 3) + circ(150, 164, 7, INK, None, 0) + circ(250, 164, 7, INK, None, 0)
    b += path("M200 178 Q180 240 196 252 Q216 252 210 236", "none", "#9a8a68", 6)
    b += path("M110 280 Q200 340 290 280 Q290 310 200 330 Q110 310 110 280Z", "#2a1a14", INK, 5)
    for x in range(132, 280, 22):
        b += rect(x, 288 + (6 if abs(x - 200) > 60 else 0), 16, 18, "#fff6dc", 3, INK, 3)
    b += path("M96 130 Q90 190 100 250", "none", "#fff", 8, 'opacity="0.35"')
    return sprite(d, b)


ALL = {
    "bandit_bear": bandit_bear,
    "snake_plant": snake_plant,
    "shelled_parasite": shelled_parasite,
    "chosen": chosen,
    "slaver_blue": slaver_blue,
    "slaver_red": slaver_red,
    "taskmaster": taskmaster,
    "bronze_automaton": automaton_boss,
    "collector": collector_boss,
    "orb_walker": orb_walker,
    "darkling": darkling,
    "writhing_mass": writhing_mass,
    "repulsor": repulsor,
    "nemesis": nemesis,
    "giant_head": giant_head,
    "awakened_one": awakened_boss,
    "time_eater": time_eater_boss,
"mad_gremlin": mad_gremlin, "spiker": spiker, "slime_boss": slime_boss, "acid_slime": acid_slime, "looter": looter, "jaw_worm": jaw_worm, "cultist": cultist, "louse": louse, "slime": slime, "fungi_beast": fungi_beast,
       "gremlin_nob": gremlin_nob, "sentinel": sentinel, "book_of_stabbing": book_of_stabbing, "guardian": guardian, "player": player}
