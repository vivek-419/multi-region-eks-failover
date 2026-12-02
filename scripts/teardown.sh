#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TFVARS_FILE="${ROOT_DIR}/persistent/terraform.tfvars"
DOMAIN_NAME=$(grep -E '^domain_name' "$TFVARS_FILE" | sed -E 's/.*=[[:space:]]*"([^"]+)".*/\1/')

echo "=== Step 1: Delete Kubernetes Ingresses (triggers ALB deletion) ==="
kubectl --context primary delete -k "${ROOT_DIR}/deploy/k8s/overlays/us-east-1" --ignore-not-found || true
kubectl --context secondary delete -k "${ROOT_DIR}/deploy/k8s/overlays/us-east-2" --ignore-not-found || true

echo "=== Step 2: Wait for ALBs to be deleted in both regions ==="
for REGION in us-east-1 us-east-2; do
  echo "Waiting for k8s ALBs in ${REGION} to disappear..."
  while true; do
    COUNT=$(aws elbv2 describe-load-balancers --region "$REGION" \
      --query "length(LoadBalancers[?starts_with(LoadBalancerName, 'k8s-default-failover')])" \
      --output text 2>/dev/null || echo "0")
    if [[ "$COUNT" == "0" ]]; then
      echo "  -> ${REGION}: 0 ALBs remaining."
      break
    fi
    echo "  -> ${REGION}: ${COUNT} ALB(s) still deleting, waiting 10s..."
    sleep 10
  done
done

echo "=== Step 3: Destroy dns/ Terraform stack ==="
if [[ -d "${ROOT_DIR}/dns/.terraform" ]]; then
  terraform -chdir="${ROOT_DIR}/dns" destroy -auto-approve \
    -var="domain_name=${DOMAIN_NAME}" \
    -var="primary_alb_hostname=placeholder" \
    -var="secondary_alb_hostname=placeholder"
fi

echo "=== Step 4: Destroy clusters/ Terraform stack ==="
terraform -chdir="${ROOT_DIR}/clusters" destroy -auto-approve

echo "=== Step 5: Final Verification ==="
for REGION in us-east-1 us-east-2; do
  CLUSTERS=$(aws eks list-clusters --region "$REGION" --query 'clusters' --output text)
  ALBS=$(aws elbv2 describe-load-balancers --region "$REGION" --query 'LoadBalancers[].LoadBalancerName' --output text)
  echo "${REGION} -> EKS clusters: [${CLUSTERS:-none}] | ALBs: [${ALBS:-none}]"
done

echo ""
echo "Teardown complete! Remember to log the DOWN time in spend-log.md."
