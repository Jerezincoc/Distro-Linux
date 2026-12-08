# Testes do IpeOS

Nada aqui mexe no seu PC. Tudo roda na nuvem (pasta `auto/`, `fgts/`) ou dentro de uma máquina virtual (pasta `vm/`).

| Pasta | O que é | Onde roda |
|---|---|---|
| `auto/lint-scripts.sh` | Procura erros nos scripts (shellcheck) | qualquer lugar |
| `auto/verificar-config.sh` | Confere se o repositório contém o que foi decidido | qualquer lugar |
| `fgts/teste_assinatura.py` | Testa abrir .pfx e assinar, com certificado FALSO | qualquer lugar (`python3 -I`) |
| `vm/roteiro-vm.md` | Checklist passo a passo na máquina virtual | VM com Fedora KDE |
| `vm/verificar-dentro-da-vm.sh` | Confere serviços, pacotes, RAM por dentro | dentro da VM |
| `hardware-real.md` | O que só dá para testar no PC de verdade | PC real |
| `relatorio.md` | Resultado da primeira rodada | — |
