# Relatório da rodada 1 (08/12/2026)

## Resumo
O repositório ainda está **vazio** (só o commit inicial). A thread que escreve a configuração do IpeOS não enviou nada. Por isso montei o kit de testes e rodei o que dá hoje; a conferência da configuração fica para quando os arquivos chegarem.

## Passou
- Os 3 scripts de teste não têm erros de shellcheck.
- Teste do fluxo de assinatura com .pfx **falso**: abrir com senha, assinar (RSA-SHA256 e CMS/PKCS7), verificar e recusar senha errada. 6 de 6 OK em Python 3 com a biblioteca `cryptography`.

## Falhou / pendente
- `auto/verificar-config.sh`: 24 itens FALTA, porque não há configuração no repositório ainda. Rode de novo quando a thread de configuração enviar os arquivos.

## Não deu para fazer aqui
- Não há Docker em funcionamento e o acesso aos repositórios do Fedora está bloqueado na nuvem. Então não deu para: testar instalação de pacotes num contêiner Fedora, nem conferir se os nomes dos pacotes existem. Isso fica para a VM.
- Nada de interface (dock, atalhos, modos) pode ser visto sem a VM com KDE.

## Só no PC real
Ver `hardware-real.md` (Blender com RX 7600, Red Dead, Steam, WhatsApp, TPM, monitores, periféricos).

## Pontos de atenção (opções, sem decidir por você)
1. **Programa do FGTS:** o teste usa certificado falso. O portal Conectividade Social pode exigir Windows; se exigir, as opções são VM Windows de apoio ou usar o Windows só para isso.
2. **Ponto de restauração:** exige Btrfs + Snapper (padrão do Fedora KDE é Btrfs, o que ajuda) ou outra ferramenta. A escolha ainda não aparece no plano.
3. **Sandbox:** Flatpak é o caminho natural, mas Steam, Brave e Blender têm versão Flatpak e RPM com permissões diferentes; vale decidir qual formato usar.
4. **"Backup ao salvar":** não existe pronto no KDE; será um programa feito sob medida e precisa de teste próprio.
5. **TPM na VM:** sem TPM virtual, o destrave automático só testa no PC real.
