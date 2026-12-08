# Só dá para testar no PC de verdade

A máquina virtual não tem a RX 7600, o TPM do PC, nem os seus periféricos.

| O que | Por que não dá na VM | Como testar |
|---|---|---|
| **Blender com a RX 7600** | Sem GPU real (ROCm/HIP ou Vulkan) | Render de uma cena de teste; conferir que o Blender usa a GPU (Cycles com HIP) e compara o tempo com o do Windows |
| **Red Dead Redemption (Steam/Proton)** | Precisa de GPU e Vulkan | Rodar com Proton atual, anotar FPS e travamentos; modo Jogo ligado |
| **Minecraft e CurseForge** | Pesado para VM; app CurseForge no Linux a confirmar | Instalar o launcher oficial, abrir um modpack |
| **Steam e Stardew** | GPU e bibliotecas | Instalar, baixar, jogar 15 min |
| **WhatsApp Web no Brave** | Precisa do seu celular e conta | Instalar como app, receber aviso, conferir que silencia em Jogo/Estudo |
| **Destrave pelo TPM** | VM quase nunca tem TPM real | Instalar no NVMe e ver se liga sem pedir senha de disco |
| **Dois monitores reais, 1920x1080** | VM simula, não é igual | Dock, Meta+Shift+seta, brilho e cores |
| **Teclado Redragon "Ucal Pro" e mouse Marvo** | Periféricos USB | Teclas, botões extras, luz |
| **Dongle Bluetooth USB** | Passa para VM com dificuldade | Ligar sob demanda e parear |
| **Discos reais (NVMe, 2 SATA, HD)** | VM usa discos virtuais | Montagem, velocidade, backup no HD |
| **RAM ociosa real (1,5 a 2,5 GB)** | VM mede diferente | Medir de novo no PC depois da instalação |
| **Certificado .pfx real e Conectividade Social** | Dado sensível e portal real | Testar na VM só se aceitar; senão usar a VM Windows de apoio |
