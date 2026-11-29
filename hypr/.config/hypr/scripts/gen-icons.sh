#!/usr/bin/env bash
# Genera una versión de Chicago95 por tema, con el amarillo cambiado por el
# color de acento del tema. Resultado: ~/.local/share/icons/Chicago95-<tema>
SRC="${CHICAGO95_SRC:-/usr/share/icons/Chicago95}"
THEMES="${THEMES_DIR:-$HOME/dotfiles/themes}"
OUT="${ICONS_OUT:-$HOME/.local/share/icons}"

[ -d "$SRC" ] || { echo "No encuentro $SRC (instala chicago95-icon-theme-git)"; exit 1; }

for d in "$THEMES"/*/; do
    t="$(basename "${d%/}")"
    [ "$t" = "current" ] && continue
    accent=$(sed -n 's/^@define-color accent *#\([0-9a-fA-F]*\);/\1/p' "$d/waybar.css" 2>/dev/null)
    [ -n "$accent" ] || continue
    echo "→ $t (#$accent)"
    python3 - "$SRC" "$OUT/Chicago95-$t" "$accent" "$t" << 'PY'
import sys, os, colorsys
import numpy as np
from PIL import Image
src, dst, accent, name = sys.argv[1:5]
ah, as_, av = colorsys.rgb_to_hsv(*[int(accent[i:i+2], 16) / 255 for i in (0, 2, 4)])
base = np.array(colorsys.hsv_to_rgb(ah, as_, 1.0))

os.makedirs(dst, exist_ok=True)
# index.theme: mismo que el original, con otro nombre y heredando de Chicago95
with open(os.path.join(src, 'index.theme')) as f:
    lines = f.read().splitlines()
out = []
for l in lines:
    if l.startswith('Name='):
        out.append(f'Name=Chicago95-{name}')
        out.append('Inherits=Chicago95,hicolor')
    elif l.startswith('Inherits='):
        continue
    else:
        out.append(l)
with open(os.path.join(dst, 'index.theme'), 'w') as f:
    f.write('\n'.join(out) + '\n')

count = 0
for root, _, files in os.walk(src):
    for fn in files:
        if not fn.endswith('.png'):
            continue
        p = os.path.join(root, fn)
        if os.path.islink(p):
            continue
        try:
            img = np.asarray(Image.open(p).convert('RGBA')).astype(np.float32) / 255
        except Exception:
            continue
        r, g, b, a = img[..., 0], img[..., 1], img[..., 2], img[..., 3]
        mask = (r > 0.35) & (g > 0.35) & (b < 0.6 * np.minimum(r, g)) & (np.abs(r - g) < 0.25) & (a > 0)
        if not mask.any():
            continue
        v = np.max(img[..., :3], axis=-1)
        new = np.clip(av * v * 1.15, 0, 1)[..., None] * base
        img[..., :3] = np.where(mask[..., None], new, img[..., :3])
        target = os.path.join(dst, os.path.relpath(p, src))
        os.makedirs(os.path.dirname(target), exist_ok=True)
        Image.fromarray((img * 255).astype(np.uint8)).save(target)
        count += 1
print(f'   {count} iconos recoloreados')

# Iconos de la lock screen a ×2 con vecino más cercano: hyprlock escala con filtro lineal
# y el pixel art sale borroso (la pantalla va a escala 2)
os.makedirs(os.path.join(dst, 'hyprlock'), exist_ok=True)
for rel, name in (('apps/48/stock_keyring.png', 'keys.png'), ('status/16/locked.png', 'lock.png')):
    p = os.path.join(dst, rel)
    if not os.path.exists(p):
        p = os.path.realpath(os.path.join(src, rel))
    im = Image.open(p).convert('RGBA')
    im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(dst, 'hyprlock', name))
PY
done
echo "Listo."
