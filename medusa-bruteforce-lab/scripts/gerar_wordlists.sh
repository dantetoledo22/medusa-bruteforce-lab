#!/usr/bin/env bash
# Gera as wordlists simples usadas no laboratorio.
# Uso: bash gerar_wordlists.sh
set -euo pipefail

# --- FTP / DVWA ---
echo -e "user\nmsfadmin\nadmin\nroot"            > users.txt
echo -e "123456\npassword\nqwerty\nmsfadmin"     > pass.txt

# --- SMB (password spraying) ---
echo -e "user\nmsfadmin\nservice"                > smb_users.txt
echo -e "password\n123456\nWelcome123\nmsfadmin" > senhas_spray.txt

echo "[+] Wordlists geradas:"
wc -l users.txt pass.txt smb_users.txt senhas_spray.txt
