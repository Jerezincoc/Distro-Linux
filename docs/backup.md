# Backup do IpeOS

- Quando você salva arquivos em Documentos, `~/Projetos` ou `/mnt/blender`, aparece a pergunta
  "Fazer o backup agora?". "Agora" liga o `ipeos-backup.service`.
- O backup roda como **administrador** (restic, incremental: só guarda o que mudou) para
  `/mnt/backup/restic`. O seu usuário pode só **pedir** o backup: não consegue ler, mudar nem apagar.
  Assim um vírus de resgate ou um agente de IA rodando como você não destrói o backup.
- Senha: `/etc/ipeos/restic-senha` (só administrador). Anote fora do PC: sem ela o backup não abre.
- Histórico guardado: últimos 14 dias, 8 semanas e 12 meses.

## Ver e restaurar

```bash
sudo ipeos-backup-agora --lista                       # lista os backups
sudo RESTIC_CACHE_DIR=/var/cache/ipeos-restic restic -r /mnt/backup/restic \
     --password-file /etc/ipeos/restic-senha restore latest \
     --target /tmp/restaurado --include /home/SEU_USUARIO/Documentos/arquivo.odt
sudo chown -R "$USER:" /tmp/restaurado                # devolve os arquivos para você
```

Para mudar as pastas do backup: `sudo nano /etc/ipeos/backup.conf` (uma pasta por linha).
Se mudar, ajuste também `~/.config/ipeos/backup.conf` (as pastas que o vigia observa).
