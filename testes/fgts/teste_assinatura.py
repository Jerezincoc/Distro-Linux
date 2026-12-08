#!/usr/bin/env python3
"""Teste do fluxo "assinar com certificado .pfx" em Python puro (modo -I recomendado).

Não usa o certificado real nem o programa de guias do FGTS. Gera um .pfx FALSO
(autoassinado) e prova que o Python do Fedora consegue: ler .pfx com senha,
assinar um arquivo (CMS/PKCS7 e RSA-SHA256) e verificar a assinatura.

Para testar o SEU programa depois: defina IPEOS_PFX=/caminho/cert.pfx e
IPEOS_PFX_SENHA=... (só na VM, nunca em repositório). Requer: pip install cryptography
Uso: python3 -I testes/fgts/teste_assinatura.py
"""
import datetime
import os
import sys
import tempfile
from pathlib import Path

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa
from cryptography.hazmat.primitives.serialization import pkcs12, pkcs7
from cryptography.x509.oid import NameOID

resultados = []


def check(nome, fn):
    try:
        fn()
        resultados.append((True, nome))
    except Exception as e:  # noqa: BLE001
        resultados.append((False, f"{nome}: {type(e).__name__}: {e}"))


def gerar_pfx(destino: Path, senha: bytes):
    chave = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    nome = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "TESTE IPEOS (nao e valido)")])
    agora = datetime.datetime.now(datetime.timezone.utc)
    cert = (x509.CertificateBuilder().subject_name(nome).issuer_name(nome)
            .public_key(chave.public_key()).serial_number(x509.random_serial_number())
            .not_valid_before(agora).not_valid_after(agora + datetime.timedelta(days=30))
            .sign(chave, hashes.SHA256()))
    destino.write_bytes(pkcs12.serialize_key_and_certificates(
        b"teste", chave, cert, None, serialization.BestAvailableEncryption(senha)))


def main():
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        real = os.environ.get("IPEOS_PFX")
        senha = os.environ.get("IPEOS_PFX_SENHA", "senha-teste").encode()
        pfx = Path(real) if real else d / "teste.pfx"
        if not real:
            check("Gerar .pfx de teste", lambda: gerar_pfx(pfx, senha))
        dados = b"GUIA FGTS DE TESTE - conteudo ficticio\n"
        estado = {}

        def abrir():
            estado["k"], estado["c"], _ = pkcs12.load_key_and_certificates(pfx.read_bytes(), senha)
            assert estado["k"] is not None and estado["c"] is not None
        check("Abrir .pfx com senha", abrir)
        if "k" not in estado:
            return

        def rsa_sig():
            s = estado["k"].sign(dados, padding.PKCS1v15(), hashes.SHA256())
            estado["c"].public_key().verify(s, dados, padding.PKCS1v15(), hashes.SHA256())
        check("Assinatura RSA-SHA256 confere", rsa_sig)

        def cms():
            der = (pkcs7.PKCS7SignatureBuilder().set_data(dados)
                   .add_signer(estado["c"], estado["k"], hashes.SHA256())
                   .sign(serialization.Encoding.DER, [pkcs7.PKCS7Options.DetachedSignature]))
            assert len(der) > 100
        check("Assinatura CMS/PKCS7 destacada (.p7s)", cms)

        def senha_errada():
            try:
                pkcs12.load_key_and_certificates(pfx.read_bytes(), b"errada")
            except ValueError:
                return
            raise AssertionError("aceitou senha errada")
        check("Senha errada é recusada", senha_errada)

        def validade():
            c = estado["c"]
            fim = c.not_valid_after_utc
            if fim < datetime.datetime.now(datetime.timezone.utc):
                raise AssertionError(f"certificado vencido em {fim:%d/%m/%Y}")
        check("Certificado dentro da validade", validade)


main()
for ok, msg in resultados:
    print(("OK     " if ok else "FALHA  ") + msg)
print("\nLimite: isto NÃO testa o portal Conectividade Social nem o certificado ICP-Brasil real.")
sys.exit(0 if all(o for o, _ in resultados) else 1)
