# Pendências e riscos

## O usuário decide
1. Conceito: **Mineral, Névoa ou Grafite** (viram presets do Klassy).
2. Texto secundário no claro: manter **#77746C** (4,21:1, abaixo do mínimo de legibilidade) ou aceitar **#66635B** (5,4:1).
3. Cores de erro, aviso, sucesso e informação (a paleta não tem). Sugerir tons mineral discretos, nunca o amarelo do destaque.
4. Logo, boot, sons: não escolhidos.
5. Onde entra o ornamento (tabela em [ornamento.md](ornamento.md)).
6. Nome final e marca: "IPÊ" tem registro em vigor na classe 9 (Lupatech) e classe 40; "IPÊ OS" não apareceu, mas só um procurador do INPI confirma.

## Riscos técnicos (por impacto)
1. **Notificação bolinha → cartão**: não é nativa. Exige código próprio (ver [movimento.md](movimento.md)).
2. **Klassy exige Plasma 6.6+**: conferir qual Fedora estável traz essa versão; se não, esperar ou usar versão anterior do Klassy.
3. **Apps fora do Qt** (Brave, Steam, VSCodium, Obsidian, OnlyOffice) não seguem totalmente o tema.
4. **Carrossel de recentes** não é nativo.
5. **Licença do Klassy** a confirmar antes de empacotar na ISO.
6. **Magic Lamp com dock oculto** pode animar do lugar errado.

## O que foi e não foi verificado
Verificado em páginas oficiais: tipos e pastas de tema do Plasma, estrutura do Global Theme no Plasma 6 (manifesto obrigatório, layout, lockscreen), recursos e requisitos do Klassy. **Não testado** em Fedora real (nada foi instalado). Itens com 🟡 e ❓ precisam da VM.
