#!/usr/bin/env python3
"""Gera os SVGs do logo IpeOS (opcoes A e B) a partir de formas e da fonte Inter (OFL).
Uso: python3 tools/gerar_logos.py [pasta_saida]
Requer: fonttools e a fonte Inter (Inter-Medium.otf)."""
import sys, os
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

FONT = os.environ.get("IPEOS_INTER", "/usr/share/fonts/opentype/inter/Inter-Medium.otf")
OUT = sys.argv[1] if len(sys.argv) > 1 else "brand/svg"

PAL = {  # tokens/ipeos.tokens.json
    "claro":  {"accent": "#E8B931", "deep": "#B98A12", "ink": "#292824", "os": "#8A6700"},
    "escuro": {"accent": "#E8B931", "deep": "#C99A1E", "ink": "#EDEAE3", "os": "#E8B931"},
    "mono":   {"accent": "#292824", "deep": "#292824", "ink": "#292824", "os": "#292824"},
    "mono-branco": {"accent": "#FFFFFF", "deep": "#FFFFFF", "ink": "#FFFFFF", "os": "#FFFFFF"},
}

def rect(x, y, w, h, r, fill):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"/>'

def icone_b(c):
    """Opcao B: tres blocos arredondados (copa) e tronco minimo. viewBox 0 0 120 120"""
    return "\n".join([
        rect(30, 10, 54, 42, 16, c["accent"]),
        rect(6, 36, 40, 30, 15, c["accent"]),
        rect(66, 46, 48, 30, 15, c["accent"]),
        f'<path d="M54 70 H70 C69 84 71 96 76 108 H48 C53 96 55 84 54 70 Z" fill="{c["ink"]}"/>',
    ])

def arvore_a(c):
    """Opcao A: copa com blocos de dois tons, galhos finos e linha de chao."""
    return "\n".join([
        rect(30, 8, 54, 40, 16, c["accent"]),
        rect(6, 30, 38, 28, 14, c["accent"]),
        rect(62, 36, 46, 28, 14, c["accent"]),
        rect(42, 20, 22, 22, 8, c["deep"]),
        rect(14, 42, 20, 16, 7, c["deep"]),
        rect(72, 48, 24, 16, 7, c["deep"]),
        f'<path d="M60 112 C60 94 59 78 58 50 M59 86 C52 78 44 70 36 60 M59 80 C66 74 74 68 84 64" '
        f'fill="none" stroke="{c["ink"]}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
        f'<path d="M12 114 C40 108 80 108 112 112" fill="none" stroke="{c["ink"]}" stroke-width="3" stroke-linecap="round"/>',
    ])

def texto(font, s, x, y, size, fill):
    gs = font.getGlyphSet(); cmap = font.getBestCmap(); upm = font["head"].unitsPerEm
    k = size / upm; d = []; cx = x
    for ch in s:
        gn = cmap[ord(ch)]; pen = SVGPathPen(gs)
        gs[gn].draw(TransformPen(pen, (k, 0, 0, -k, cx, y)))
        d.append(pen.getCommands()); cx += gs[gn].width * k
    return f'<path d="{" ".join(d)}" fill="{fill}"/>', cx

def svg(w, h, corpo, titulo):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" role="img" aria-label="{titulo}">\n'
            f'<title>{titulo}</title>\n{corpo}\n</svg>\n')

def main():
    os.makedirs(OUT, exist_ok=True)
    font = TTFont(FONT)
    for nome, c in PAL.items():
        open(f"{OUT}/opcao-b-icone-{nome}.svg", "w").write(svg(120, 120, icone_b(c), "IpeOS icone"))
        open(f"{OUT}/opcao-a-arvore-{nome}.svg", "w").write(svg(120, 120, arvore_a(c), "IpeOS arvore"))
        t1, x = texto(font, "Ipê", 132, 84, 72, c["ink"])
        t2, x = texto(font, "OS", x + 2, 84, 72, c["os"])
        open(f"{OUT}/opcao-a-logo-completo-{nome}.svg", "w").write(
            svg(int(x + 8), 120, f'<g>{arvore_a(c)}</g>\n{t1}\n{t2}', "IpeOS"))
        t1, x = texto(font, "Ipê", 132, 84, 72, c["ink"])
        t2, x = texto(font, "OS", x + 2, 84, 72, c["os"])
        open(f"{OUT}/opcao-b-logo-horizontal-{nome}.svg", "w").write(
            svg(int(x + 8), 120, f'<g>{icone_b(c)}</g>\n{t1}\n{t2}', "IpeOS"))

if __name__ == "__main__":
    main()
