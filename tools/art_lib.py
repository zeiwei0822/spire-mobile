"""Tiny SVG helpers. Only features Godot's ThorVG loader supports (shapes, gradients, strokes, opacity, transforms)."""
INK = "#17121f"

def svg(w, h, defs, body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}"><defs>{defs}</defs>{body}</svg>\n'

def stops(ss):
    out = ""
    for s in ss:
        off, col = s[0], s[1]
        op = s[2] if len(s) > 2 else 1
        out += f'<stop offset="{off}" stop-color="{col}" stop-opacity="{op}"/>'
    return out

def lg(id, ss, x1=0, y1=0, x2=0, y2=1):
    return f'<linearGradient id="{id}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{stops(ss)}</linearGradient>'

def rg(id, ss, cx=.5, cy=.5, r=.5, fx=None, fy=None):
    f = f' fx="{fx}" fy="{fy}"' if fx is not None else ""
    return f'<radialGradient id="{id}" cx="{cx}" cy="{cy}" r="{r}"{f}>{stops(ss)}</radialGradient>'

def _st(stroke, sw, extra=""):
    s = f' stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"' if stroke else ""
    return s + (" " + extra if extra else "")

def path(d, fill, stroke=INK, sw=6, extra=""):
    return f'<path d="{d}" fill="{fill}"{_st(stroke, sw, extra)}/>'

def ell(cx, cy, rx, ry, fill, stroke=INK, sw=6, extra=""):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}"{_st(stroke, sw, extra)}/>'

def circ(cx, cy, r, fill, stroke=INK, sw=6, extra=""):
    return f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}"{_st(stroke, sw, extra)}/>'

def rect(x, y, w, h, fill, rx=0, stroke=INK, sw=6, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}"{_st(stroke, sw, extra)}/>'

def poly(pts, fill, stroke=INK, sw=6, extra=""):
    p = " ".join(f"{x},{y}" for x, y in pts)
    return f'<polygon points="{p}" fill="{fill}"{_st(stroke, sw, extra)}/>'

def line(x1, y1, x2, y2, stroke=INK, sw=6, extra=""):
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" {extra}/>'

def g(body, transform="", extra=""):
    t = f' transform="{transform}"' if transform else ""
    return f'<g{t} {extra}>{body}</g>'

def shadow(cx=200, cy=362, rx=120, ry=20):
    return ell(cx, cy, rx, ry, "url(#sh)", None, 0)

SHADOW_DEF = rg("sh", [(0, "#000", .55), (1, "#000", 0)])
