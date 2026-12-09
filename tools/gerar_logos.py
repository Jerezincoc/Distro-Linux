#!/usr/bin/env python3
"""Gera os SVGs do logo IpeOS (opcoes A e B) a partir de formas e da fonte Inter (OFL).
Uso: python3 tools/gerar_logos.py [pasta_saida]
Requer: fonttools e a fonte Inter (Inter-Medium.otf)."""
import sys, os
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

FONT = os.environ.get("IPEOS_INTER", "/usr/share/fonts/opentype/inter/Inter-Medium.otf")
FONT_FINA = os.environ.get("IPEOS_INTER_FINA", "/usr/share/fonts/opentype/inter/Inter-Light.otf")
OUT = sys.argv[1] if len(sys.argv) > 1 else "brand/svg"

PAL = {  # tokens/ipeos.tokens.json
    "claro":  {"accent": "#E8B931", "deep": "#B98A12", "ink": "#292824", "os": "#8A6700", "caret": "#8A6700"},
    "escuro": {"accent": "#E8B931", "deep": "#C99A1E", "ink": "#EDEAE3", "os": "#E8B931", "caret": "#E8B931"},
    "mono":   {"accent": "#292824", "deep": "#292824", "ink": "#292824", "os": "#292824", "caret": "#292824"},
    "mono-branco": {"accent": "#FFFFFF", "deep": "#FFFFFF", "ink": "#FFFFFF", "os": "#FFFFFF", "caret": "#FFFFFF"},
}

def rect(x, y, w, h, r, fill):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"/>'

# Opcao B (escolhida): copa de tres blocos + tronco com dois galhos. Coordenadas da arte
# aprovada (937x613), reduzidas por transform para um quadrado 120x120.
B_COPA = [
    "M330,250 L330,190 C330,130 375,90 440,90 L525,91 C560,92 590,100 610,118 C630,136 638,165 637,205 "
    "L636,225 Q636,246 614,247 L572,248 C540,250 520,270 507,296 C500,312 495,323 475,323 L372,323 "
    "C350,323 340,312 334,300 Z",
    "M290,240 L335,240 L335,300 L350,312 C370,325 378,345 372,365 C366,395 340,415 310,415 L265,415 "
    "C225,415 195,375 195,330 C195,280 235,240 290,240 Z",
    "M570,262 L690,258 C725,258 745,290 745,330 C745,375 715,410 675,411 L560,413 "
    "C530,413 508,395 507,372 C506,320 530,268 570,262 Z",
]
B_TRONCO = ("M398,550 C410,505 416,475 410,455 C402,432 382,412 350,392 L366,352 C385,372 405,392 417,405 "
            "C424,380 428,350 430,320 L459,320 C459,350 458,385 455,405 C470,392 490,372 512,358 L530,385 "
            "C497,418 477,450 473,482 C470,512 478,535 487,550 Z")

def icone_b(c):
    """Opcao B: copa de tres blocos arredondados e tronco com dois galhos. viewBox 0 0 120 120"""
    copa = "\n".join(f'<path d="{d}" fill="{c["accent"]}"/>' for d in B_COPA)
    return (f'<g transform="translate(-34 -4) scale(0.2)">\n<path d="{B_TRONCO}" fill="{c["ink"]}"/>\n{copa}\n</g>')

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

def palavra(font, fina, x, y, size, c):
    """"Ipe" em Inter Medium com o circunflexo (^) na cor de destaque; "OS" em Inter Light (fino)."""
    t_i, x1 = texto(font, "Ip", x, y, size, c["ink"])
    t_e, x2 = texto(font, "e", x1, y, size, c["ink"])
    gs = font.getGlyphSet(); cmap = font.getBestCmap(); k = size / font["head"].unitsPerEm
    wc = gs[cmap[0x2C6]].width * k; we = x2 - x1
    cx = x1 + (we - wc) / 2 + CAR_DX * size
    t_c, _ = texto(font, "\u02c6", cx, y + CAR_DY * size, size, c["caret"])
    t_os, x3 = texto(fina, "OS", x2 + 0.02 * size, y, size, c["os"])
    return f"{t_i}\n{t_e}\n{t_c}\n{t_os}", x3

CAR_DX, CAR_DY = 0.0, 0.025  # ajuste fino do circunflexo (fracao do corpo)

def svg(w, h, corpo, titulo):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" role="img" aria-label="{titulo}">\n'
            f'<title>{titulo}</title>\n{corpo}\n</svg>\n')

def main():
    os.makedirs(OUT, exist_ok=True)
    font = TTFont(FONT); fina = TTFont(FONT_FINA)
    for nome, c in PAL.items():
        open(f"{OUT}/opcao-b-icone-{nome}.svg", "w").write(svg(120, 120, icone_b(c), "IpeOS icone"))
        open(f"{OUT}/opcao-a-arvore-{nome}.svg", "w").write(svg(120, 120, arvore_a(c), "IpeOS arvore"))
        pal, x = palavra(font, fina, 132, 84, 72, c)
        open(f"{OUT}/opcao-a-logo-completo-{nome}.svg", "w").write(
            svg(int(x + 8), 120, f'<g>{arvore_a(c)}</g>\n{pal}', "IpeOS"))
        open(f"{OUT}/opcao-b-logo-horizontal-{nome}.svg", "w").write(
            svg(int(x + 8), 120, f'<g>{icone_b(c)}</g>\n{pal}', "IpeOS"))

if __name__ == "__main__":
    main()
