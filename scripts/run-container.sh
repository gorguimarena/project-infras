#!/usr/bin/env bash
# Déploie Front + Back sur les EC2 via SSH (bastion = Front).
# Usage:
#   export DOCKER_NAMESPACE=ton-user-dockerhub
#   ./scripts/run-container.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SSH_CFG="${ROOT_DIR}/ansible/inventory/ssh.cfg"
DEPLOY_SCRIPT="${ROOT_DIR}/scripts/deploy-container.sh"

cd "${ROOT_DIR}"

if [[ -z "${DOCKER_NAMESPACE:-}" ]]; then
  echo "ERROR: DOCKER_NAMESPACE is empty."
  echo "Example: export DOCKER_NAMESPACE=ton-user-dockerhub"
  exit 1
fi

if [[ ! -f "${SSH_CFG}" ]]; then
  echo "ERROR: ${SSH_CFG} not found. Run ./scripts/generate-inventory.sh first."
  exit 1
fi

if [[ ! -f "${DEPLOY_SCRIPT}" ]]; then
  echo "ERROR: ${DEPLOY_SCRIPT} not found."
  exit 1
fi

BACK_IMAGE="${DOCKER_NAMESPACE}/medishop-back:latest"
FRONT_IMAGE="${DOCKER_NAMESPACE}/medishop-front:latest"

echo "== Deploy Back (${BACK_IMAGE}) =="
scp -F "${SSH_CFG}" "${DEPLOY_SCRIPT}" medishop-back:/tmp/deploy-container.sh
ssh -F "${SSH_CFG}" medishop-back \
  "chmod +x /tmp/deploy-container.sh && /tmp/deploy-container.sh '${BACK_IMAGE}' medishop-back 3000:3000 /opt/medishop/back/.env"

echo "== Deploy Front (${FRONT_IMAGE}) =="
scp -F "${SSH_CFG}" "${DEPLOY_SCRIPT}" medishop-front:/tmp/deploy-container.sh
ssh -F "${SSH_CFG}" medishop-front \
  "chmod +x /tmp/deploy-container.sh && /tmp/deploy-container.sh '${FRONT_IMAGE}' medishop-front 3000:3000"

echo
echo "OK — apps déployées."
echo "Ouvre: http://$(terraform -chdir="${ROOT_DIR}/terraform" output -raw front_public_ip 2>/dev/null || echo FRONT_IP)"
