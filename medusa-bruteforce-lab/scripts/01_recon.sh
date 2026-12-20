#!/usr/bin/env bash
# Reconhecimento: valida conectividade e mapeia servicos do alvo.
# Uso: bash 01_recon.sh <IP_ALVO>
set -euo pipefail
ALVO="${1:-192.168.23.128}"

echo "[+] Testando conectividade com ${ALVO}..."
ping -c 3 "${ALVO}"

echo "[+] Varredura de portas/servicos principais (21,22,80,139,445)..."
nmap -sV -p 21,22,80,139,445 "${ALVO}"
