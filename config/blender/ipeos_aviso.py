# IpeOS: avisa quando um render do Blender termina (ou e cancelado).
# Como funciona: o Blender (que roda em sandbox) só escreve um arquivinho na pasta
# /mnt/blender/.ipeos/. O IpeOS (fora da sandbox) vigia essa pasta e mostra o aviso.
# Carregado sozinho por estar em <BLENDER_USER_SCRIPTS>/startup (ver scripts/usuario/50-avisos.sh).
# NAO CONFIRMADO: testar na VM com a versao do Blender instalada (docs/testes-vm.md).
import os
import time

import bpy
from bpy.app.handlers import persistent

PASTA = "/mnt/blender/.ipeos"


def _marcar(nome):
    try:
        os.makedirs(PASTA, exist_ok=True)
        with open(os.path.join(PASTA, nome), "w") as f:
            f.write(str(time.time()))
    except OSError:
        pass  # sem acesso a pasta: simplesmente nao avisa


@persistent
def _fim(*_args):
    _marcar("render-terminou")


@persistent
def _cancelado(*_args):
    _marcar("render-cancelado")


def register():
    bpy.app.handlers.render_complete.append(_fim)
    bpy.app.handlers.render_cancel.append(_cancelado)


register()
