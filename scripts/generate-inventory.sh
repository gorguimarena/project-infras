#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"
INV_DIR="${ROOT_DIR}/ansible/inventory"
OUT_FILE="${INV_DIR}/hosts.yml"
SSH_CFG="${INV_DIR}/ssh.cfg"
KEY_FILE="${ROOT_DIR}/id_rsa_ansible"

FRONT_IP="$(terraform -chdir="${TF_DIR}" output -raw front_public_ip)"
BACK_IP="$(terraform -chdir="${TF_DIR}" output -raw back_private_ip)"
DB_IP="$(terraform -chdir="${TF_DIR}" output -raw db_private_ip)"

mkdir -p "${INV_DIR}"

cat > "${SSH_CFG}" <<EOF
Host medishop-front ${FRONT_IP}
  HostName ${FRONT_IP}
  User ubuntu
  IdentityFile ${KEY_FILE}
  IdentitiesOnly yes
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null

Host medishop-back ${BACK_IP}
  HostName ${BACK_IP}
  User ubuntu
  IdentityFile ${KEY_FILE}
  IdentitiesOnly yes
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null
  ProxyCommand ssh -F ${SSH_CFG} -W %h:%p medishop-front

Host medishop-db ${DB_IP}
  HostName ${DB_IP}
  User ubuntu
  IdentityFile ${KEY_FILE}
  IdentitiesOnly yes
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null
  ProxyCommand ssh -F ${SSH_CFG} -W %h:%p medishop-front
EOF

chmod 600 "${SSH_CFG}"

cat > "${OUT_FILE}" <<EOF
all:
  vars:
    ansible_user: ubuntu
    ansible_ssh_private_key_file: ${KEY_FILE}
    ansible_python_interpreter: /usr/bin/python3
    ansible_ssh_common_args: "-F ${SSH_CFG}"
    front_bastion_ip: ${FRONT_IP}

  children:
    front:
      hosts:
        medishop-front:
          ansible_host: ${FRONT_IP}

    back:
      hosts:
        medishop-back:
          ansible_host: ${BACK_IP}

    db:
      hosts:
        medishop-db:
          ansible_host: ${DB_IP}
EOF

echo "Inventory écrit dans ${OUT_FILE}"
echo "SSH config  : ${SSH_CFG}"
echo "  front: ${FRONT_IP}"
echo "  back:  ${BACK_IP}"
echo "  db:    ${DB_IP}"

