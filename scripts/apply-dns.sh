#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TFVARS_FILE="${ROOT_DIR}/persistent/terraform.tfvars"

if [[ ! -f "$TFVARS_FILE" ]]; then
  echo "Error: ${TFVARS_FILE} not found." >&2
  exit 1
fi

DOMAIN_NAME=$(grep -E '^domain_name' "$TFVARS_FILE" | sed -E 's/.*=[[:space:]]*"([^"]+)".*/\1/')
PRIMARY_ALB=$(kubectl --context primary get ingress failover-api -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
SECONDARY_ALB=$(kubectl --context secondary get ingress failover-api -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [[ -z "$PRIMARY_ALB" || -z "$SECONDARY_ALB" ]]; then
  echo "Error: Could not fetch both ALB hostnames from kubectl." >&2
  exit 1
fi

echo "Domain:        ${DOMAIN_NAME}"
echo "Primary ALB:   ${PRIMARY_ALB}"
echo "Secondary ALB: ${SECONDARY_ALB}"

cd "${ROOT_DIR}/dns"
terraform init -reconfigure -backend-config="bucket=eks-failover-tfstate-431182550599"
terraform apply \
  -var="domain_name=${DOMAIN_NAME}" \
  -var="primary_alb_hostname=${PRIMARY_ALB}" \
  -var="secondary_alb_hostname=${SECONDARY_ALB}"
