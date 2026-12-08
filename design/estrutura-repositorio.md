# Estrutura do repositório

```
distro-linux/
├── README.md
├── design/                 documentação de design (este diretório)
├── tokens/
│   └── ipeos.tokens.json   fonte única de cores, raios, fontes, movimento
├── plasma/                 o que vira arquivo do KDE
│   ├── colors/             esquemas .colors (gerados dos tokens)
│   ├── plasma-style/       tema do Plasma (SVG)
│   ├── look-and-feel/      Global Theme org.ipeos.desktop (layout, lockscreen, splash)
│   ├── kwin/               efeitos QML, alternador de apps, regras
│   ├── icons/              ícones e cursores
│   ├── cursors/
│   ├── konsole/            perfil e esquema do terminal (visual Kali)
│   ├── sddm/               tema de login
│   └── plymouth/           tema de boot
├── fonts/                  só LEIAME e lista de pacotes (fontes vêm do Fedora)
├── wallpapers/             papéis e ornamento (SVG, licença livre)
├── brand/                  logos: original/ (raster de referência) e svg/ (opções A e B)
├── assets/                 outros assets (quando houver)
├── tools/                  gerar_logos.py; (futuro) gerador de tokens -> arquivos do KDE
├── packaging/              (futuro) specs RPM e kickstart da ISO
└── docs/                   (futuro) guia do usuário em português
```

As pastas `plasma/*` estão vazias de propósito (`.gitkeep`): **nada implementado ainda**.

## Fluxo
1. Editar `tokens/ipeos.tokens.json`.
2. `tools/gerar.py` (a escrever) cria esquemas de cor, SVGs e QML de tokens.
3. Testar na VM Fedora KDE.
4. Empacotar em RPM (um por camada) e gerar ISO com kickstart.

## Licenças
Código GPL-3.0-or-later ou MIT (a decidir); arte e ornamento CC-BY-SA 4.0 ou CC0; fontes OFL. Como a distro será publicada, todo asset deve ter licença registrada em `assets/LICENSES.md` (a criar quando houver assets). Marca "IpeOS": não registrada e com risco no INPI (ver pendências).
