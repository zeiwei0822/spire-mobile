import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import art_chars
ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "art")

def write(sub, name, text):
    d = os.path.join(ROOT, sub)
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, name + ".svg"), "w") as f:
        f.write(text)

for name, fn in art_chars.ALL.items():
    write("enemies", name, fn())
try:
    import art_cards
    art_cards.generate(write)
except ImportError:
    pass
try:
    import art_icons
    art_icons.generate(write)
except ImportError:
    pass
print("art generated")
