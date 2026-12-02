#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
R53_NS=$(terraform -chdir="${ROOT_DIR}/persistent" output -json route53_name_servers | jq -r '.[0]')
DOMAIN=$(grep -E '^domain_name' "${ROOT_DIR}/persistent/terraform.tfvars" | sed -E 's/.*=[[:space:]]*"([^"]+)".*/\1/')
LOG_FILE="${ROOT_DIR}/docs/drill.log"

echo "Polling api.${DOMAIN} via Route 53 NS (${R53_NS})..."
echo "Logging to ${LOG_FILE} (Press Ctrl+C to stop)"
echo "--- Drill started at $(date) ---" | tee -a "$LOG_FILE"

while true; do
  TARGET=$(dig @"$R53_NS" "api.${DOMAIN}" +short | head -n1 | sed 's/\.$//')
  if [[ -n "$TARGET" ]]; then
    RESP=$(curl -s -m 2 "http://${TARGET}/region" || echo "FAIL")
  else
    RESP="DNS_EMPTY"
  fi
  echo "$(date +%T) [${TARGET}] -> ${RESP}" | tee -a "$LOG_FILE"
  sleep 1
done
