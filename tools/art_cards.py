from art_lib import *

W, H = 256, 192
GRADS = (lg("st", [(0, "#ffffff"), (1, "#8a96ae")], 0, 0, 1, 0) + lg("gold", [(0, "#ffe9a0"), (1, "#b8861c")])
         + lg("fl1", [(0, "#ffd84a"), (1, "#ff6a1a")]) + lg("fl2", [(0, "#fff6b0"), (1, "#ffb02a")])
         + lg("bl", [(0, "#6aa8ff"), (1, "#244a9a")]) + lg("wd", [(0, "#b0763a"), (1, "#5a3414")], 0, 0, 1, 0)
         + lg("sk", [(0, "#ffd9b0"), (1, "#d89a6a")]) + lg("rd", [(0, "#ff6a5a"), (1, "#a01c24")])
         + lg("gr", [(0, "#c4ccd8"), (1, "#5a6478")]) + lg("pu", [(0, "#c47aff"), (1, "#5a2a9a")]))

def sword(a=0, s=1.0, x=0, y=0):
    body = (poly([(-9, -88), (0, -104), (9, -88), (9, 28), (-9, 28)], "url(#st)", INK, 5) + line(0, -92, 0, 22, "#c8d0e0", 3)
            + rect(-32, 28, 64, 12, "url(#gold)", 5, INK, 5) + rect(-6, 40, 12, 34, "#6a3a1a", 4, INK, 4) + circ(0, 80, 10, "url(#gold)", INK, 4))
    return g(body, f"translate({x},{y}) rotate({a}) scale({s})")

def shield(s=1.0, x=0, y=0, fill="url(#bl)", emblem=True):
    body = path("M-56 -62 L56 -62 L56 0 Q56 52 0 84 Q-56 52 -56 0Z", fill, INK, 6) + path("M-44 -50 L44 -50 L44 0 Q44 42 0 70 Q-44 42 -44 0Z", "none", "url(#gold)", 5)
    if emblem:
        body += poly([(0, -30), (10, -6), (36, -6), (15, 10), (23, 36), (0, 20), (-23, 36), (-15, 10), (-36, -6), (-10, -6)], "url(#gold)", INK, 4)
    return g(body, f"translate({x},{y}) scale({s})")

def flame(s=1.0, x=0, y=0):
    body = (path("M0 -90 C40 -40 70 -10 56 30 C48 62 20 74 0 74 C-20 74 -48 62 -56 30 C-66 -10 -30 -40 0 -90Z", "url(#fl1)", INK, 6)
            + path("M0 -40 C24 -8 40 10 32 38 C26 56 12 62 0 62 C-12 62 -26 56 -32 38 C-38 10 -20 -8 0 -40Z", "url(#fl2)", None, 0))
    return g(body, f"translate({x},{y}) scale({s})")

def fist(s=1.0, x=0, y=0):
    body = "".join(rect(-48 + i * 25, -50, 22, 46, "url(#sk)", 11, INK, 5) for i in range(4))
    body += rect(-52, -20, 104, 70, "url(#sk)", 22, INK, 6) + rect(-70, 8, 34, 24, "url(#sk)", 11, INK, 5) + rect(-56, 52, 112, 26, "url(#rd)", 8, INK, 5)
    return g(body, f"translate({x},{y}) scale({s})")

def hammer(s=1.0, x=0, y=0, a=0):
    body = rect(-9, -40, 18, 140, "url(#wd)", 5, INK, 5) + rect(-56, -78, 112, 56, "url(#gr)", 10, INK, 6) + rect(-56, -78, 112, 14, "#e8edf8", 8, None, 0, 'opacity="0.5"') + rect(-56, -50, 22, 28, "#4a5268", 6, INK, 4) + rect(34, -50, 22, 28, "#4a5268", 6, INK, 4)
    return g(body, f"translate({x},{y}) rotate({a}) scale({s})")

def axe(s=1.0, x=0, y=0, a=0):
    body = rect(-7, -80, 14, 170, "url(#wd)", 5, INK, 5) + path("M7 -76 C70 -90 82 -10 7 -2 Q36 -38 7 -76Z", "url(#gr)", INK, 6) + path("M-7 -76 C-70 -90 -82 -10 -7 -2 Q-36 -38 -7 -76Z", "url(#gr)", INK, 6)
    return g(body, f"translate({x},{y}) rotate({a}) scale({s})")

def lightning(s=1.0, x=0, y=0):
    return g(poly([(14, -96), (-46, 8), (-6, 8), (-26, 90), (50, -20), (6, -20), (36, -96)], "url(#fl2)", INK, 6), f"translate({x},{y}) scale({s})")

def cards_fan(s=1.0, x=0, y=0):
    body = ""
    for a, c in ((-24, "#3a5a9a"), (0, "#5a7ac0"), (24, "#8aa8e8")):
        body += g(rect(-34, -56, 68, 100, c, 8, INK, 5) + circ(0, -6, 14, "url(#gold)", INK, 4), f"rotate({a} 0 50)")
    return g(body, f"translate({x},{y}) scale({s})")

def rings(s=1.0, x=0, y=0):
    body = "".join(circ(0, 0, r, "none", "#9ad0ff", w, f'opacity="{o}"') for r, w, o in ((24, 10, 1), (48, 8, .8), (72, 6, .55), (94, 4, .3)))
    return g(body + circ(0, 0, 12, "#fff", None, 0), f"translate({x},{y}) scale({s})")

def slash(s=1.0, x=0, y=0):
    body = ""
    for i, (dx, dy, o) in enumerate(((0, 0, 1), (-26, 24, .75), (26, -24, .75))):
        body += path(f"M{-80+dx} {-40+dy} Q{0+dx} {-80+dy} {80+dx} {30+dy} Q{0+dx} {-40+dy} {-80+dx} {-40+dy}Z", "#fff6c8", "#ff9a3a", 3, f'opacity="{o}"')
    return g(body, f"translate({x},{y}) scale({s})")

def demon(s=1.0, x=0, y=0):
    body = (path("M-50 -40 Q-84 -90 -60 -104 Q-40 -70 -26 -56Z", "url(#fl2)", INK, 5) + path("M50 -40 Q84 -90 60 -104 Q40 -70 26 -56Z", "url(#fl2)", INK, 5)
            + circ(0, 0, 62, "url(#rd)", INK, 6) + path("M-44 -14 L-14 -2 L-44 6Z", "#ffe45c", INK, 4) + path("M44 -14 L14 -2 L44 6Z", "#ffe45c", INK, 4)
            + path("M-34 26 Q0 54 34 26 Q0 38 -34 26Z", "#2a0a10", INK, 4) + "".join(poly([(x0, 28 + abs(x0) * 0.02), (x0 + 8, 28), (x0 + 4, 40)], "#fff", None, 0) for x0 in (-18, -4, 10)))
    return g(body, f"translate({x},{y}) scale({s})")

def club(s=1.0, x=0, y=0, a=0):
    body = path("M-14 -100 C-48 -100 -52 -20 -22 10 L22 10 C52 -20 48 -100 14 -100Z", "url(#wd)", INK, 6) + rect(-12, 6, 24, 90, "url(#wd)", 8, INK, 5)
    for (px, py) in ((-34, -70), (34, -70), (-38, -34), (38, -34), (0, -100)):
        body += poly([(px - 8, py + 6), (px * 1.35, py - 6), (px + 8, py - 12)], "url(#st)", INK, 3)
    return g(body, f"translate({x},{y}) rotate({a}) scale({s})")

def backdrop(c1, c2):
    d = rg("bgc", [(0, c1), (1, c2)], .5, .45, .75)
    return d, rect(0, 0, W, H, "url(#bgc)", 0, None, 0) + rect(0, 0, W, H, "none", 0, "#000", 0)

ATK = ("#a8402a", "#3a1010")
SKL = ("#2a6aa8", "#0e1e3a")
PWR = ("#8a3ac0", "#26103e")
GRY = ("#6a7488", "#1e2330")
PSN = ("#3a8a3a", "#0e2a12")

def drop(s=1.0, x=0, y=0, fill="url(#gn)"):
    return g(path("M0 -92 C44 -34 64 -6 52 30 C44 60 20 74 0 74 C-20 74 -44 60 -52 30 C-64 -6 -44 -34 0 -92Z", fill, INK, 6) + ell(-20, 12, 9, 20, "#fff", None, 0, 'opacity="0.5"'), f"translate({x},{y}) scale({s})")

def skull(s=1.0, x=0, y=0):
    return g(circ(0, -8, 54, "#e8e0d0", INK, 6) + rect(-30, 30, 60, 34, "#e8e0d0", 8, INK, 6) + ell(-20, -8, 14, 16, INK, None, 0) + ell(20, -8, 14, 16, INK, None, 0)
             + path("M0 10 L-8 26 L8 26Z", INK, None, 0) + path("M-14 40 L-14 62 M0 40 L0 62 M14 40 L14 62", "none", INK, 5), f"translate({x},{y}) scale({s})")

def boot(s=1.0, x=0, y=0):
    return g(path("M-30 -70 L20 -70 L22 -10 C60 0 70 20 66 50 L-40 50 Q-44 -10 -30 -70Z", "url(#wd)", INK, 6) + rect(-44, 50, 112, 18, "#3a2410", 6, INK, 5) + path("M-30 -40 L18 -40 M-32 -16 L20 -16", "none", INK, 5), f"translate({x},{y}) scale({s})")

def bolt_energy(s=1.0, x=0, y=0):
    return g(circ(0, 0, 66, "url(#bl)", INK, 6) + poly([(10, -46), (-24, 6), (-2, 6), (-12, 46), (26, -8), (4, -8), (22, -46)], "url(#fl2)", INK, 5), f"translate({x},{y}) scale({s})")

def hp_drop(s=1.0, x=0, y=0):
    return drop(s, x, y, "url(#rd)")

def wound_mark(s=1.0, x=0, y=0):
    return g(path("M-70 -50 L70 50", "none", "#c02030", 16) + path("M-70 -50 L70 50", "none", "#ff7a7a", 6) + path("M-20 40 L-30 74 M10 20 L2 56", "none", "#c02030", 8), f"translate({x},{y}) scale({s})")

def spiral(s=1.0, x=0, y=0):
    return g(path("M0 0 Q20 -16 24 4 Q24 34 -10 34 Q-54 30 -52 -14 Q-48 -62 6 -64 Q70 -62 72 6", "none", INK, 14) + path("M0 0 Q20 -16 24 4 Q24 34 -10 34 Q-54 30 -52 -14 Q-48 -62 6 -64 Q70 -62 72 6", "none", "#ffe45c", 7), f"translate({x},{y}) scale({s})")

def bricks(s=1.0, x=0, y=0):
    b = ""
    for r in range(4):
        for k in range(3):
            b += rect(-66 + k * 44 + (22 if r % 2 else 0) - (22 if r % 2 else 0), -70 + r * 36, 42, 34, "#b0643a" if (r + k) % 2 else "#c8794a", 4, INK, 4)
    return g(b, f"translate({x},{y}) scale({s})")

def spikeball(s=1.0, x=0, y=0):
    b = ""
    for a in range(0, 360, 45):
        b += g(poly([(-10, -40), (0, -86), (10, -40)], "url(#st)", INK, 4), f"rotate({a})")
    return g(b + circ(0, 0, 44, "url(#gr)", INK, 6) + ell(-14, -14, 12, 7, "#fff", None, 0, 'opacity="0.5"'), f"translate({x},{y}) scale({s})")

def blob(s=1.0, x=0, y=0):
    return g(path("M-60 40 C-80 -10 -40 -60 0 -62 C50 -62 80 -10 60 40Z", "url(#gn)", INK, 6) + ell(-18, -22, 14, 8, "#fff", None, 0, 'opacity="0.6"') + ell(-20, 4, 8, 12, INK, None, 0) + ell(20, 4, 8, 12, INK, None, 0), f"translate({x},{y}) scale({s})")

def card(pal, motif):
    d, bg = backdrop(*pal)
    return svg(W, H, GRADS + d, bg + g(motif, "translate(128,96)"))

def sc(m, k=0.9):
    return g(m, f"scale({k})")

MOTIFS = {
    "strike": (ATK, lambda: sword(35, 1.0)),
    "defend": (SKL, lambda: shield(1.0, 0, -4)),
    "bash": (ATK, lambda: hammer(0.95, 0, -6, 28)),
    "cleave": (ATK, lambda: slash(1.0) + sword(-50, .7, 36, 6)),
    "pommel": (ATK, lambda: sword(180, .9, 0, -4) + cards_fan(.45, 62, 38)),
    "shrug": (SKL, lambda: shield(.8, -8, -4) + cards_fan(.45, 66, 38)),
    "twin_strike": (ATK, lambda: sword(-38, .95, -10, 0) + sword(38, .95, 10, 0)),
    "iron_wave": (ATK, lambda: shield(.75, -22, 6) + sword(32, .85, 30, -2)),
    "clothesline": (ATK, lambda: fist(.85, 0, -4)),
    "thunderclap": (SKL, lambda: lightning(1.0) + rings(.5)),
    "true_grit": (GRY, lambda: shield(1.0, 0, -4, "url(#gr)", False) + g(circ(0, 4, 22, "#4a5268", INK, 5) + line(-12, -8, 12, 16, "#2a3040", 4), "")),
    "heavy_blade": (ATK, lambda: sword(25, .88, 0, 2)),
    "wild_strike": (ATK, lambda: flame(1.0, 0, 6) + sword(40, .8, 0, 0)),
    "flame_barrier": (SKL, lambda: shield(1.0, 0, 6) + flame(.7, 0, -10)),
    "inflame": (PWR, lambda: flame(.95, 0, 6)),
    "uppercut": (ATK, lambda: fist(.95, 0, 6)),
    "battle_trance": (SKL, lambda: cards_fan(1.15, 0, 4)),
    "carnage": (ATK, lambda: axe(1.0, 0, 0, 30)),
    "shockwave": (SKL, lambda: rings(1.05)),
    "impervious": (SKL, lambda: flame(0.0) + shield(1.0, 0, -6, "url(#gold)", True)),
    "demon_form": (PWR, lambda: demon(.88, 0, 8)),
    "bludgeon": (ATK, lambda: club(.82, 0, 6, 22)),
    "immolate": (ATK, lambda: flame(1.0, 0, 6)),
    "anger": (ATK, lambda: flame(.8, 0, 8) + sword(40, .7, 30, -4)),
    "pummel": (ATK, lambda: fist(.7, -30, -4) + fist(.7, 36, 12) + slash(.5, 0, -40)),
    "bloodletting": (SKL, lambda: hp_drop(1.0, 0, 6)),
    "offering": (PWR, lambda: hp_drop(.8, -18, 8) + cards_fan(.55, 54, 30) + bolt_energy(.45, 54, -52)),
    "intimidate": (SKL, lambda: skull(.95, 0, 4)),
    "disarm": (SKL, lambda: sword(40, .9, 0, 0) + path("M-70 -60 L70 70 M70 -60 L-70 70", "none", "#ff5a4a", 12)),
    "metallicize": (PWR, lambda: shield(1.0, 0, -4, "url(#gr)", False) + g(circ(0, 4, 24, "url(#st)", INK, 5), "")),
    "ghostly_armor": (SKL, lambda: g(shield(1.0, 0, -4, "url(#bl)", False), 'opacity="0.55"')),
    "seeing_red": (SKL, lambda: bolt_energy(1.0, 0, 0)),
    "protect": (SKL, lambda: shield(1.05, 0, -6, "url(#gold)", True)),
    "deadly_poison": (PSN, lambda: drop(1.0, 0, 6)),
    "footwork": (PWR, lambda: boot(.95, 0, 8)),
    "flex": (SKL, lambda: fist(.9, 0, 6) + path("M60 -60 L60 -90 M48 -76 L60 -92 L72 -76", "none", "#ffe45c", 8)),
    "feel_no_pain": (PWR, lambda: shield(.9, 0, -6, "url(#gr)", False) + hp_drop(.4, 0, 6)),
    "barricade": (PWR, lambda: bricks(.95, 0, 0)),
    "combust": (PWR, lambda: flame(.95, 0, 6) + skull(.35, 0, 22)),
    "brutality": (PWR, lambda: demon(.75, 0, 8) + hp_drop(.35, 64, -52)),
    "body_slam": (ATK, lambda: shield(.85, -8, -4) + fist(.6, 52, 30)),
    "hemokinesis": (ATK, lambda: hp_drop(.85, -22, 8) + sword(35, .8, 30, -4)),
    "power_through": (SKL, lambda: shield(.9, 0, -4) + wound_mark(.4, 0, 8)),
    "entrench": (SKL, lambda: shield(.7, -34, 4) + shield(.95, 28, -4, "url(#gold)", True)),
    "limit_break": (SKL, lambda: fist(.8, -20, 10) + bolt_energy(.5, 56, -44)),
    "decay": (GRY, lambda: skull(.8, 0, 4) + path("M-60 60 L60 -60", "none", "#7a2a9a", 10)),
    "clumsy": (GRY, lambda: g(boot(.8, 0, 6), 'opacity="0.6"') + path("M-60 -60 L60 60 M60 -60 L-60 60", "none", "#7a2a9a", 8)),
    "injury": (GRY, lambda: wound_mark(1.0) + skull(.4, 50, -40)),
    "whirlwind": (ATK, lambda: slash(1.0) + slash(.8, 0, 0) + sword(0, .7, 0, 0)),
    "armaments": (SKL, lambda: shield(.85, -12, 0) + hammer(.55, 56, 12, 30)),
    "reaper": (ATK, lambda: axe(1.0, 0, 6, 25) + hp_drop(.35, 58, -50)),
    "sword_boomerang": (ATK, lambda: sword(60, .8, -30, 0) + sword(-30, .6, 40, 20) + path("M-60 60 Q0 100 70 40", "none", "#ffe45c", 6)),
    "perfected_strike": (ATK, lambda: sword(35, 1.0) + poly([(0, -90), (12, -62), (40, -62), (18, -44), (26, -16), (0, -34), (-26, -16), (-18, -44), (-40, -62), (-12, -62)], "url(#gold)", INK, 4)),
    "second_wind": (SKL, lambda: cards_fan(.8, -20, 8) + path("M30 -40 Q70 -60 80 -20 Q90 20 50 30", "none", "#cfe8ff", 9)),
    "dark_embrace": (PWR, lambda: skull(.8, 0, 4) + cards_fan(.4, 62, 34)),
    "juggernaut": (PWR, lambda: shield(.9, 0, -4, "url(#gr)", False) + sword(35, .6, 30, 6)),
    "fiend_fire": (ATK, lambda: flame(1.0, 0, 6) + cards_fan(.4, -56, 40) + skull(.3, 56, 40)),
    "double_tap": (SKL, lambda: sword(-30, .8, -24, 0) + sword(30, .8, 24, 0) + sword(0, .6, 0, 20)),
    "rage": (SKL, lambda: demon(.7, 0, 6) + flame(.35, 0, -64)),
    "spot_weakness": (SKL, lambda: circ(0, 0, 60, "none", "#ffe45c", 8) + path("M0 -80 L0 80 M-80 0 L80 0", "none", "#ffe45c", 6) + sword(40, .5, 0, 0)),
    "headbutt": (ATK, lambda: fist(.85, 0, 6) + cards_fan(.4, 60, -50)),
    "warcry": (SKL, lambda: demon(.7, 0, 6) + rings(.6)),
    "burning_pact": (SKL, lambda: flame(.9, 0, 8) + cards_fan(.45, 56, 34)),
    "dropkick": (ATK, lambda: boot(.9, 0, 8) + slash(.6, 30, -30)),
    "berserk": (PWR, lambda: demon(.9, 0, 8) + bolt_energy(.45, 60, -50)),
    "rupture": (PWR, lambda: hp_drop(.8, 0, 6) + bolt_energy(.4, 56, -48)),
    "corruption": (PWR, lambda: skull(.9, 0, 4) + flame(.5, 0, 50)),
    "reckless_charge": (ATK, lambda: boot(.8, 0, 4) + sword(30, .7, 36, -10)),
    "thunder_roll": (ATK, lambda: lightning(1.0) + slash(.8)),
    "quick_slash": (ATK, lambda: slash(1.0) + bolt_energy(.4, 56, -50)),
    "blood_pact": (SKL, lambda: hp_drop(.9, 0, 6) + cards_fan(.4, 60, -40)),
    "bulwark": (SKL, lambda: shield(1.1, 0, -4) + bricks(.5, 0, 52)),
    "execute": (ATK, lambda: skull(.8, 0, 8) + sword(0, .9, 0, -30)),
    "ravage": (ATK, lambda: slash(1.0) + slash(.7) + spikeball(.4, 56, 46)),
    "rally": (SKL, lambda: shield(.8, 0, 4) + cards_fan(.45, 0, -48)),
    "wound": (GRY, lambda: wound_mark(1.0)),
    "dazed": (GRY, lambda: spiral(1.0, 0, 6)),
    "slimed": (PSN, lambda: blob(1.0, 0, 8)),
}

def generate(write):
    for name, (pal, fn) in MOTIFS.items():
        write("cards", name, card(pal, fn()))
