from art_lib import *
import art_cards as C

N = 128
D = (lg("st", [(0, "#ffffff"), (1, "#8a96ae")], 0, 0, 1, 0) + lg("gold", [(0, "#ffe9a0"), (1, "#b8861c")]) + lg("rd", [(0, "#ff7a6a"), (1, "#a01c24")])
     + lg("bl", [(0, "#7ab4ff"), (1, "#244a9a")]) + lg("gr", [(0, "#c4ccd8"), (1, "#5a6478")]) + lg("fl1", [(0, "#ffd84a"), (1, "#ff6a1a")])
     + lg("fl2", [(0, "#fff6b0"), (1, "#ffb02a")]) + lg("pu", [(0, "#d49aff"), (1, "#6a2ab0")]) + lg("wd", [(0, "#b0763a"), (1, "#5a3414")], 0, 0, 1, 0)
     + lg("gn", [(0, "#a6f07a"), (1, "#2a8a3a")]) + lg("sk", [(0, "#ffd9b0"), (1, "#d89a6a")]) + lg("liq_a", [(0, "#ff9a4a"), (1, "#d02a10")])
     + lg("liq_b", [(0, "#7ab4ff"), (1, "#1a4ac0")]) + lg("liq_c", [(0, "#ff8ab0"), (1, "#c01a6a")]) + lg("liq_d", [(0, "#f4ff7a"), (1, "#7ac01a")])
     + lg("liq_e", [(0, "#ff7a7a"), (1, "#c01a2a")]) + lg("liq_f", [(0, "#d49aff"), (1, "#7a1ac0")]) + lg("liq_g", [(0, "#a6f07a"), (1, "#2a8a3a")]) + lg("liq_h", [(0, "#7affd8"), (1, "#1a9a8a")]) + lg("liq_i", [(0, "#ffb84a"), (1, "#c05a10")]))

def icon(body):
    return svg(N, N, D + SHADOW_DEF, g(body, "translate(64,64)"))

def tint(m): return m

# --- intents / statuses
def i_attack(): return icon(C.sword(40, .55, 0, 4))
def i_block(): return icon(C.shield(.7, 0, -4))
def i_buff(): return icon(path("M0 -52 L40 -4 L16 -4 L16 48 L-16 48 L-16 -4 L-40 -4Z", "url(#fl1)", INK, 6))
def i_debuff(): return icon(path("M0 52 L40 4 L16 4 L16 -48 L-16 -48 L-16 4 L-40 4Z", "url(#pu)", INK, 6))
def s_strength(): return icon(circ(0, 0, 48, "url(#rd)", INK, 6) + C.sword(40, .5, 0, 4))
def s_vulnerable(): return icon(path("M-38 -42 L38 -42 L38 0 Q38 34 0 52 Q-38 34 -38 0Z", "url(#fl1)", INK, 6) + path("M-4 -42 L10 -12 L-10 4 L8 40", "none", INK, 7))
def s_weak(): return icon(circ(0, 0, 44, "url(#bl)", INK, 6) + path("M-24 -10 Q0 -34 24 -10", "none", INK, 7) + path("M-22 24 Q0 6 22 24", "none", INK, 7) + circ(-16, -10, 4, "#fff", None, 0) + circ(16, -10, 4, "#fff", None, 0) + path("M0 -56 L0 -46", "none", INK, 5))
def s_poison(): return icon(C.drop(.62, 0, 6))
def s_dexterity(): return icon(circ(0, 0, 48, "url(#gn)", INK, 6) + C.boot(.4, 0, 6))
def s_frail(): return icon(circ(0, 0, 46, "#8a96ae", INK, 6) + path("M-26 -10 L-6 -2 L-24 14 L-4 24 M10 -22 L24 4 L8 12 L26 34", "none", INK, 6))
def s_metallicize(): return icon(circ(0, 0, 48, "url(#gr)", INK, 6) + C.shield(.45, 0, 0, "url(#bl)", False))
def s_thorns(): return icon(C.spikeball(.55))
def s_barricade(): return icon(C.bricks(.6))
def s_feel_no_pain(): return icon(circ(0, 0, 48, "url(#gr)", INK, 6) + C.hp_drop(.4, 0, 6))
def s_combust(): return icon(circ(0, 0, 48, "#3a1a10", INK, 6) + C.flame(.4, 0, 6))
def s_brutality(): return icon(circ(0, 0, 48, "url(#pu)", INK, 6) + C.demon(.32, 0, 4))
def s_strength_down(): return icon(circ(0, 0, 48, "#6a3030", INK, 6) + path("M0 30 L26 -2 L10 -2 L10 -30 L-10 -30 L-10 -2 L-26 -2Z", "#ff9a8a", INK, 4))
def s_berserk(): return icon(circ(0, 0, 48, "url(#pu)", INK, 6) + C.bolt_energy(.5, 0, 0))
def s_rupture(): return icon(circ(0, 0, 48, "#5a1a1a", INK, 6) + C.hp_drop(.42, 0, 6))
def s_corruption(): return icon(circ(0, 0, 48, "#2a1840", INK, 6) + C.skull(.4, 0, 4))
def s_artifact(): return icon(circ(0, 0, 48, "url(#gold)", INK, 6) + C.shield(.4, 0, 0, "url(#bl)", False))
def s_dark_embrace(): return icon(circ(0, 0, 48, "#241a38", INK, 6) + C.skull(.36, -6, 2) + C.cards_fan(.25, 16, 14))
def s_juggernaut(): return icon(circ(0, 0, 48, "url(#gr)", INK, 6) + C.sword(35, .4, 0, 0))
def s_double_tap(): return icon(circ(0, 0, 48, "url(#st)", INK, 6) + C.sword(-30, .35, -10, 0) + C.sword(30, .35, 10, 0))
def s_rage(): return icon(circ(0, 0, 48, "#7a2010", INK, 6) + C.flame(.4, 0, 6))
def s_ritual(): return icon(poly([(0, -50), (14, -14), (50, -14), (20, 8), (32, 46), (0, 22), (-32, 46), (-20, 8), (-50, -14), (-14, -14)], "url(#pu)", INK, 6))

# --- ui
def u_coin(): return icon(circ(0, 0, 46, "url(#gold)", INK, 6) + circ(0, 0, 32, "none", "#a07018", 4) + path("M-8 -18 L-8 18 M8 -18 L8 18 M-18 -8 L18 -8 M-18 8 L18 8", "none", "#a07018", 5))
def u_heart(): return icon(path("M0 46 C-60 6 -48 -44 -20 -44 C-8 -44 0 -34 0 -28 C0 -34 8 -44 20 -44 C48 -44 60 6 0 46Z", "url(#rd)", INK, 6) + ell(-22, -22, 10, 6, "#fff", None, 0, 'opacity="0.6"'))
def u_deck(): return icon(C.cards_fan(.62, 0, 4))

# --- potions
def bottle(liq):
    return icon(rect(-12, -56, 24, 22, "#d8c8a0", 4, INK, 5) + path("M-12 -36 L-12 -22 C-44 -8 -46 44 -26 52 L26 52 C46 44 44 -8 12 -22 L12 -36Z", "#e8f4ff", INK, 6, 'fill-opacity="0.55"')
                + path("M-34 10 C-40 30 -34 44 -22 48 L22 48 C34 44 40 30 34 10 C16 18 -16 2 -34 10Z", f"url(#{liq})", None, 0) + ell(-20, 14, 5, 12, "#fff", None, 0, 'opacity="0.6"'))

def glyph(b, liq): return icon(rect(-12, -56, 24, 22, "#d8c8a0", 4, INK, 5) + path("M-12 -36 L-12 -22 C-44 -8 -46 44 -26 52 L26 52 C46 44 44 -8 12 -22 L12 -36Z", "#e8f4ff", INK, 6, 'fill-opacity="0.55"')
                               + path("M-34 10 C-40 30 -34 44 -22 48 L22 48 C34 44 40 30 34 10 C16 18 -16 2 -34 10Z", f"url(#{liq})", None, 0) + b)

POTIONS = {"fire_potion": "liq_a", "block_potion": "liq_b", "strength_potion": "liq_e", "swift_potion": "liq_d", "health_potion": "liq_c", "weak_potion": "liq_f", "poison_potion": "liq_g", "dexterity_potion": "liq_h", "fear_potion": "liq_f", "explosive_potion": "liq_i", "energy_potion": "liq_b"}

# --- relics
def r_burning_blood(): return icon(rect(-18, -50, 36, 20, "#d8c8a0", 4, INK, 5) + path("M-18 -30 L-34 10 Q-34 50 0 50 Q34 50 34 10 L18 -30Z", "#e8f4ff", INK, 6, 'fill-opacity="0.5"') + path("M-30 8 Q-30 46 0 46 Q30 46 30 8Z", "url(#rd)", None, 0) + C.flame(.3, 0, 10))
def r_vajra(): return icon(rect(-8, -34, 16, 68, "url(#gold)", 4, INK, 5) + "".join(path(f"M{sx*-8} {y} Q{sx*-36} {y*1.1} {sx*-26} {y*1.5}", "none", INK, 12) + path(f"M{sx*-8} {y} Q{sx*-36} {y*1.1} {sx*-26} {y*1.5}", "none", "#f0c040", 6) for sx in (-1, 1) for y in (-40, 40)) + circ(0, 0, 14, "url(#gold)", INK, 5))
def r_anchor(): return icon(path("M0 -40 L0 40 M-28 -10 L28 -10", "none", INK, 14) + path("M0 -40 L0 40 M-28 -10 L28 -10", "none", "#aab4c8", 7) + path("M-40 14 Q-36 46 0 46 Q36 46 40 14", "none", INK, 14) + path("M-40 14 Q-36 46 0 46 Q36 46 40 14", "none", "#aab4c8", 7) + circ(0, -46, 9, "none", INK, 7) + circ(0, -46, 9, "none", "#aab4c8", 3))
def r_lantern(): return icon(rect(-22, -50, 44, 10, "url(#gr)", 4, INK, 5) + rect(-28, -40, 56, 80, "url(#fl2)", 12, INK, 6) + rect(-24, 40, 48, 10, "url(#gr)", 4, INK, 5) + C.flame(.22, 0, 6) + path("M-14 -50 Q0 -68 14 -50", "none", INK, 5))
def r_bag(): return icon(path("M-30 -20 Q-44 40 -24 50 L24 50 Q44 40 30 -20Z", "url(#wd)", INK, 6) + path("M-30 -20 Q0 -4 30 -20 L22 -40 Q0 -30 -22 -40Z", "#c8905a", INK, 6) + circ(0, -34, 8, "url(#gold)", INK, 4) + path("M-10 10 L10 10 M0 0 L0 20", "none", "#e8c89a", 5))
def r_strawberry(): return icon(path("M0 -34 C40 -34 46 6 0 50 C-46 6 -40 -34 0 -34Z", "url(#rd)", INK, 6) + path("M-18 -40 L0 -26 L18 -40 L8 -46 L0 -38 L-8 -46Z", "url(#gn)", INK, 4) + "".join(ell(x, y, 3, 5, "#ffe08a", None, 0) for x, y in ((-14, -6), (12, -8), (0, 8), (-8, 24), (10, 20))))
def r_orichalcum(): return icon(circ(0, 0, 44, "url(#gold)", INK, 6) + circ(0, 0, 30, "none", "#b8861c", 5) + poly([(0, -22), (20, 0), (0, 22), (-20, 0)], "#fff6c0", "#b8861c", 4) + ell(-18, -22, 12, 6, "#fff", None, 0, 'opacity="0.6"'))
def r_meat(): return icon(path("M-30 -30 C-50 -40 -54 -8 -36 -2 L10 44 C20 56 44 50 40 30 C38 20 24 18 18 8 L-14 -34Z", "url(#rd)", INK, 6) + path("M-30 -30 C-50 -40 -54 -8 -36 -2", "none", "#fff6e0", 8) + circ(-36, -34, 10, "#f4ead0", INK, 5) + circ(-46, -16, 10, "#f4ead0", INK, 5))

def _bg(fill="url(#gr)"): return circ(0, 0, 48, fill, INK, 6)
def r_bronze(): return icon(_bg("url(#wd)") + C.spikeball(.42))
def r_flower(): return icon("".join(circ(28 * __import__("math").cos(a * 1.2566), 28 * __import__("math").sin(a * 1.2566), 18, "#ff9ac0", INK, 4) for a in range(5)) + circ(0, 0, 14, "url(#fl2)", INK, 4))
def r_marbles(): return icon(path("M-30 -20 Q-44 40 -24 50 L24 50 Q44 40 30 -20Z", "url(#bl)", INK, 6) + circ(-12, 14, 10, "#ff7a7a", INK, 3) + circ(10, 26, 10, "#7aff9a", INK, 3) + circ(12, 4, 10, "#ffe45c", INK, 3))
def r_vial(): return icon(rect(-10, -50, 20, 18, "#d8c8a0", 4, INK, 5) + path("M-10 -32 L-10 -18 C-36 -6 -36 42 -18 50 L18 50 C36 42 36 -6 10 -18 L10 -32Z", "#e8f4ff", INK, 6, 'fill-opacity="0.55"') + path("M-28 10 C-30 36 -22 46 -14 48 L14 48 C22 46 30 36 28 10Z", "url(#rd)", None, 0))
def r_stone(): return icon(ell(0, 4, 46, 38, "url(#gr)", INK, 6) + ell(-14, -10, 14, 8, "#fff", None, 0, 'opacity="0.5"'))
def r_horn(): return icon(path("M-40 40 Q-50 -30 10 -46 Q40 -50 44 -30 Q10 -24 -4 6 Q-8 30 -40 40Z", "#f4ead0", INK, 6) + path("M-40 40 L-20 30", "none", INK, 6))
def r_urn(): return icon(path("M-22 -44 L22 -44 L14 -28 Q46 -4 34 30 Q26 48 0 48 Q-26 48 -34 30 Q-46 -4 -14 -28Z", "url(#wd)", INK, 6) + circ(0, 6, 14, "url(#gold)", INK, 4))
def r_mango(): return icon(ell(0, 6, 40, 44, "url(#fl1)", INK, 6) + path("M0 -36 Q20 -56 34 -44 Q20 -30 0 -36Z", "url(#gn)", INK, 4) + ell(-14, -8, 8, 14, "#fff", None, 0, 'opacity="0.5"'))
def r_pear(): return icon(path("M0 -40 C24 -40 20 -14 36 10 C50 38 28 52 0 52 C-28 52 -50 38 -36 10 C-20 -14 -24 -40 0 -40Z", "url(#gn)", INK, 6) + path("M0 -40 L6 -54", "none", INK, 6))
def r_oldcoin(): return icon(circ(0, 0, 46, "url(#gold)", INK, 6) + circ(0, 0, 32, "none", "#a07018", 4) + rect(-8, -8, 16, 16, "none", 0, "#a07018", 5))
def r_pillow(): return icon(rect(-46, -30, 92, 60, "#ff9ac0", 20, INK, 6) + path("M-30 -14 L30 -14 M-30 4 L30 4 M-30 20 L30 20", "none", "#ffd0e0", 4))
def r_whet(): return icon(rect(-44, -10, 88, 34, "url(#gr)", 12, INK, 6) + C.sword(-70, .45, 10, -16))
def r_belt(): return icon(rect(-48, -10, 96, 22, "url(#wd)", 6, INK, 6) + rect(-10, -14, 20, 30, "url(#gold)", 4, INK, 4) + rect(-30, 12, 16, 26, "#e8f4ff", 6, INK, 4) + rect(14, 12, 16, 26, "#e8f4ff", 6, INK, 4))
def r_fan(): return icon(path("M0 40 L-44 -20 Q0 -52 44 -20Z", "url(#gold)", INK, 6) + path("M0 40 L-20 -30 M0 40 L0 -36 M0 40 L20 -30", "none", INK, 4))
def r_nunchaku(): return icon(path("M-36 36 L-8 -10", "none", INK, 16) + path("M-36 36 L-8 -10", "none", "#c8905a", 9) + path("M36 -36 L8 10", "none", INK, 16) + path("M36 -36 L8 10", "none", "#c8905a", 9) + path("M-8 -10 Q0 0 8 10", "none", "#aab4c8", 5))
def r_ink(): return icon(path("M-26 -10 Q-34 44 -16 48 L16 48 Q34 44 26 -10Z", "#1a1e3a", INK, 6) + rect(-12, -36, 24, 26, "#c8905a", 4, INK, 5) + C.drop(.22, 0, 22))
def r_skull(): return icon(C.skull(.62, 0, 2))
def r_ornithopter(): return icon(path("M0 0 Q-44 -40 -48 -6 Q-30 14 0 0 Q30 14 48 -6 Q44 -40 0 0Z", "url(#bl)", INK, 6) + circ(0, 4, 8, "#e8c89a", INK, 4))
def r_snake(): return icon(circ(0, 0, 36, "none", INK, 12) + circ(0, 0, 36, "none", "#6ac85a", 6) + circ(0, -36, 9, "#6ac85a", INK, 4))
def r_hourglass(): return icon(path("M-28 -46 L28 -46 L4 0 L28 46 L-28 46 L-4 0Z", "#e8c89a", INK, 6) + path("M-14 40 L14 40 L0 20Z", "#c8c8d8", INK, 3))
RELICS = {"ornamental_fan": r_fan, "nunchaku": r_nunchaku, "ink_bottle": r_ink, "red_skull": r_skull, "toy_ornithopter": r_ornithopter, "ring_of_the_snake": r_snake, "mercury_hourglass": r_hourglass, "bronze_scales": r_bronze, "happy_flower": r_flower, "bag_of_marbles": r_marbles, "blood_vial": r_vial, "oddly_smooth_stone": r_stone, "horn_cleat": r_horn, "bird_faced_urn": r_urn, "mango": r_mango, "pear": r_pear, "old_coin": r_oldcoin, "regal_pillow": r_pillow, "whetstone": r_whet, "potion_belt": r_belt,
          "burning_blood": r_burning_blood, "vajra": r_vajra, "anchor": r_anchor, "lantern": r_lantern, "bag_of_prep": r_bag, "strawberry": r_strawberry, "orichalcum": r_orichalcum, "meat_on_bones": r_meat}

# --- map nodes
def n_battle(): return icon(C.sword(-40, .5, -4, 2) + C.sword(40, .5, 4, 2))
def n_elite(): return icon(circ(0, -4, 36, "#e8e0d0", INK, 6) + ell(-14, -6, 9, 11, INK, None, 0) + ell(14, -6, 9, 11, INK, None, 0) + path("M-12 22 L-12 36 M0 22 L0 38 M12 22 L12 36", "none", INK, 5) + path("M-30 -28 L-46 -52 L-18 -38M30 -28 L46 -52 L18 -38", "url(#fl1)", INK, 5))
def n_rest(): return icon(path("M-44 44 L44 24 M44 44 L-44 24", "none", INK, 14) + path("M-44 44 L44 24 M44 44 L-44 24", "none", "#8a5a2a", 8) + C.flame(.5, 0, -4))
def n_shop(): return icon(path("M-30 -20 Q-46 46 -26 50 L26 50 Q46 46 30 -20Z", "url(#gold)", INK, 6) + path("M-18 -22 Q0 -46 18 -22", "none", INK, 7) + circ(0, 18, 16, "none", "#a07018", 5) + path("M0 8 L0 28", "none", "#a07018", 5))
def n_event(): return icon(circ(0, 0, 46, "url(#pu)", INK, 6) + path("M-16 -16 Q-16 -34 0 -34 Q18 -34 18 -18 Q18 -8 0 0 L0 10", "none", "#fff", 9) + circ(0, 28, 6, "#fff", None, 0))
def n_boss(): return icon(path("M-44 30 L-44 -20 L-22 6 L0 -34 L22 6 L44 -20 L44 30Z", "url(#gold)", INK, 6) + rect(-44, 30, 88, 14, "url(#gold)", 4, INK, 5) + "".join(circ(x, y, 6, c, INK, 3) for x, y, c in ((-44, -22, "#ff5a4a"), (0, -36, "#7ab4ff"), (44, -22, "#ff5a4a"))))

# --- backgrounds (1280x720, landscape)
BW, BH = 1280, 720
HORIZON = 410

def bg(top, mid, bottom, accent, torch=False, stars=False, tower=False, brick=True):
    d = lg("sky", [(0, top), (0.55, mid), (1, bottom)]) + rg("vig", [(0, "#000", 0), (0.7, "#000", 0.12), (1, "#000", 0.7)], .5, .5, .8) + rg("glow", [(0, accent, .55), (1, accent, 0)])
    d += lg("floor", [(0, bottom, 0), (1, "#000", .6)]) + lg("pil", [(0, "#000", .1), (0.5, "#fff", .25), (1, "#000", .35)], 0, 0, 1, 0) + lg("fog", [(0, "#c8d0ff", 0), (0.5, "#c8d0ff", .16), (1, "#c8d0ff", 0)])
    b = rect(0, 0, BW, BH, "url(#sky)", 0, None, 0)
    if stars:
        import random
        r = random.Random(7)
        for _ in range(110):
            b += circ(r.randint(0, BW), r.randint(0, 400), r.choice((1, 1.5, 2)), "#fff", None, 0, f'opacity="{r.uniform(.3,.9):.2f}"')
        b += circ(300, 150, 52, "#fff6d8", None, 0) + circ(300, 150, 130, "url(#glow)", None, 0)
    if tower:
        b += path("M0 600 L180 470 L330 540 L520 430 L720 520 L900 450 L1100 520 L1280 470 L1280 720 L0 720Z", "#14142a", None, 0)
        tx = 900
        b += path(f"M{tx-52} 640 L{tx-38} 250 L{tx-68} 250 L{tx} 70 L{tx+68} 250 L{tx+38} 250 L{tx+52} 640Z", "#0c0c1e", None, 0)
        for (dx, y) in ((-6, 330), (14, 410), (-4, 500)):
            b += rect(tx + dx - 9, y, 18, 34, "#ffd070", 6, None, 0)
    elif brick:
        import random
        rr = random.Random(11)
        for row in range(0, 9):
            y = row * 50
            off = 60 if row % 2 else 0
            for x in range(-60 + off, BW + 60, 120):
                sh = rr.choice(("#000", "#000", "#fff"))
                b += rect(x + 2, y + 2, 116, 46, sh, 4, None, 0, f'opacity="{rr.uniform(.04, .17):.2f}"')
            b += line(0, y, BW, y, "#000", 2, 'opacity="0.28"')
            for x in range(-60 + off, BW + 60, 120):
                b += line(x, y, x, y + 50, "#000", 2, 'opacity="0.22"')
        for x in (170, 1110):
            b += path(f"M{x-52} 400 L{x-52} 170 Q{x} 90 {x+52} 170 L{x+52} 400Z", "#05060e", None, 0, 'opacity="0.6"')
            b += path(f"M{x-40} 390 L{x-40} 178 Q{x} 112 {x+40} 178 L{x+40} 390Z", accent, None, 0, 'opacity="0.2"')
            # light shaft falling through the arch onto the floor
            b += path(f"M{x-36} 200 L{x+36} 200 L{x+170} {HORIZON+170} L{x-110} {HORIZON+170}Z", accent, None, 0, 'opacity="0.07"')
        for x in (420, 860):  # pillars
            b += rect(x - 26, 60, 52, 350, "url(#pil)", 6, None, 0, 'opacity="0.55"') + rect(x - 34, 52, 68, 16, "#000", 4, None, 0, 'opacity="0.35"') + rect(x - 34, 396, 68, 16, "#000", 4, None, 0, 'opacity="0.35"')
    if torch:
        for x in (60, 1220):
            b += circ(x, 300, 170, "url(#glow)", None, 0) + rect(x - 6, 320, 12, 80, "#3a2412", 3, None, 0) + C.flame(.34, x, 284)
    b += rect(0, HORIZON, BW, BH - HORIZON, "url(#floor)", 0, None, 0)
    b += path(f"M0 {HORIZON} L{BW} {HORIZON}", "none", "#000", 3, 'opacity="0.35"')
    for i in range(-7, 8):
        b += path(f"M{640 + i*70} {HORIZON} L{640 + i*190} {BH}", "none", "#000", 2, 'opacity="0.24"')
    for k, y in enumerate((430, 462, 508, 575, 665)):  # receding floor slabs
        b += line(0, y, BW, y, "#000", 2, f'opacity="{0.14 + k * 0.03:.2f}"')
    b += rect(0, HORIZON - 40, BW, 110, "url(#fog)", 0, None, 0)
    b += rect(0, 0, BW, BH, "url(#vig)", 0, None, 0)
    return svg(BW, BH, D + d, b)

BG = {
    "menu": lambda: bg("#0b0c24", "#1a1a44", "#2a2250", "#8a7aff", stars=True, tower=True),
    "map": lambda: bg("#10142c", "#1c2448", "#10142c", "#6a8aff"),
    "battle": lambda: bg("#141a2c", "#222c44", "#10141f", "#5a8aff"),
    "elite": lambda: bg("#241410", "#3a2216", "#160c08", "#ff8a3a", torch=True),
    "boss": lambda: bg("#240a12", "#3e1020", "#14060a", "#ff3a4a", torch=True),
    "rest": lambda: bg("#10141c", "#1c2230", "#0c0e14", "#ff9a3a", torch=True),
    "shop": lambda: bg("#1c1608", "#32260c", "#120e06", "#ffc040", torch=True),
    "event": lambda: bg("#180c28", "#2a1646", "#0e0818", "#c47aff"),
    "plain": lambda: bg("#10121c", "#1a1e2e", "#0c0e16", "#6a7aaa"),
}

def generate(write):
    for n, f in (("intent_attack", i_attack), ("intent_block", i_block), ("intent_buff", i_buff), ("intent_debuff", i_debuff),
                 ("status_strength", s_strength), ("status_vulnerable", s_vulnerable), ("status_weak", s_weak), ("status_ritual", s_ritual), ("status_poison", s_poison), ("status_thorns", s_thorns), ("status_barricade", s_barricade), ("status_feel_no_pain", s_feel_no_pain), ("status_combust", s_combust), ("status_brutality", s_brutality), ("status_strength_down", s_strength_down), ("status_dexterity", s_dexterity), ("status_frail", s_frail), ("status_metallicize", s_metallicize), ("status_berserk", s_berserk), ("status_rupture", s_rupture), ("status_corruption", s_corruption), ("status_artifact", s_artifact), ("status_dark_embrace", s_dark_embrace), ("status_juggernaut", s_juggernaut), ("status_double_tap", s_double_tap), ("status_rage", s_rage),
                 ("coin", u_coin), ("heart", u_heart), ("deck", u_deck),
                 ("node_battle", n_battle), ("node_elite", n_elite), ("node_rest", n_rest), ("node_shop", n_shop), ("node_event", n_event), ("node_boss", n_boss)):
        write("icons", n, f())
    for pid, liq in POTIONS.items():
        extra = {"fire_potion": C.flame(.22, 0, 24), "block_potion": C.shield(.26, 0, 20, "url(#bl)", False), "strength_potion": "", "swift_potion": "", "health_potion": "", "weak_potion": "", "poison_potion": C.drop(.2, 0, 26), "dexterity_potion": "", "fear_potion": C.skull(.2, 0, 24), "explosive_potion": C.flame(.2, 0, 26), "energy_potion": C.bolt_energy(.22, 0, 26)}[pid]
        write("icons", pid, glyph(extra, liq))
    for rid, f in RELICS.items():
        write("icons", rid, f())
    for n, f in BG.items():
        write("bg", n, f())
