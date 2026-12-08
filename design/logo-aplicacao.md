# Onde o logo entra

**Escolhida: opção B (ícone).** A coluna A fica só como referência da alternativa descartada ([brand/README.md](../brand/README.md)). Regra geral: o logo é **pequeno e discreto**, nunca gigante, e o amarelo fica nele, não em volta.

| Lugar | Opção A (árvore completa) | Opção B (ícone) | Notas |
|---|---|---|---|
| **Botão Iniciar do dock** | Não serve (poluída em 24–32 px) | `opcao-b-icone-escuro/claro`, 24–32 px | Segue o tema claro/escuro. Hover: sem brilho, só um fundo de apoio |
| **Menu Iniciar (cabeçalho)** | pode, 48 px | ícone 32 px + "IpêOS" | |
| **Login (SDDM)** | `opcao-a-logo-completo-escuro`, ~160 px de largura, acima do campo da senha | ícone 64 px | Fundo liso escuro com o ornamento. O SDDM não herda fontes: usar o SVG com letras já em contorno ✅ |
| **Tela de bloqueio** | igual ao login, mais discreta (60% de opacidade) | ícone 40 px | Relógio é o protagonista |
| **Boot (Plymouth)** | árvore sozinha, ~128 px, centralizada, fade de 300 ms | ícone sozinho | **Não** animar crescendo muito: disco destrava por TPM, boot curto. Plymouth usa PNG: gerar a partir do SVG no empacotamento |
| **Papéis de parede** | Só no padrão estático, canto inferior, ~96 px, baixa opacidade, e desligável | idem | Papéis animados: **sem logo** (decisão: nada de logotipo gigante) |
| **Sobre o sistema / instalador** | logo completo | | |
| **Ícone do app/pacote, bandeja** | | ícone 16–48 px | |
| **Fundo claro** | `-claro` | `-claro` | "OS" escurecido (#8A6700) |
| **Foto/imagem de fundo** | `-mono-branco` ou `-mono` | idem | |

Tamanho mínimo recomendado: A, 40 px de altura. B, 16 px.
