#!/usr/bin/env bash
# Déploiement idempotent d'un conteneur (premier run + updates + rollback basique)
set -euo pipefail

IMAGE="${1:?image required}"
NAME="${2:?container name required}"
PORT_MAP="${3:?port map required e.g. 3000:3000}"
ENV_FILE="${4:-}"
EXTRA_ARGS="${5:-}"

PREVIOUS_ID=""

echo "== Deploy container =="
echo "IMAGE=${IMAGE}"
echo "NAME=${NAME}"
echo "PORT_MAP=${PORT_MAP}"
echo "ENV_FILE=${ENV_FILE:-<none>}"

# Petite validation : évite le cas où DOCKER_NAMESPACE est vide et que l'image devient
# "/medishop-back:latest" (Docker => "invalid reference format").
if [[ "${IMAGE}" == /* ]]; then
  echo "ERROR: Invalid IMAGE reference (${IMAGE}). DOCKER_NAMESPACE is likely empty (image starts with '/')."
  exit 2
fi
if [[ "${IMAGE}" != *:* ]]; then
  echo "ERROR: Invalid IMAGE reference (${IMAGE}). Expected format: <repo>:<tag>."
  exit 2
fi
if [[ "${IMAGE}" =~ [[:space:]] ]]; then
  echo "ERROR: Invalid IMAGE reference (${IMAGE}). Contains whitespace."
  exit 2
fi

if docker ps -a --format '{{.Names}}' | grep -qx "${NAME}"; then
  # .Config.Image garde la référence (repo:tag) utilisée au démarrage
  PREVIOUS_ID="$(docker inspect --format '{{.Config.Image}}' "${NAME}" 2>/dev/null || true)"
  docker stop "${NAME}" || true
  docker rm "${NAME}" || true
fi

docker pull "${IMAGE}"

RUN_CMD=(docker run -d --name "${NAME}" --restart unless-stopped -p "${PORT_MAP}")
if [[ -n "${ENV_FILE}" && -f "${ENV_FILE}" ]]; then
  RUN_CMD+=(--env-file "${ENV_FILE}")
fi
# shellcheck disable=SC2206
if [[ -n "${EXTRA_ARGS}" ]]; then
  RUN_CMD+=(${EXTRA_ARGS})
fi
RUN_CMD+=("${IMAGE}")

if ! "${RUN_CMD[@]}"; then
  echo "Échec du démarrage — tentative de rollback..."
  if [[ -n "${PREVIOUS_ID}" ]]; then
    ROLLBACK=(docker run -d --name "${NAME}" --restart unless-stopped -p "${PORT_MAP}")
    if [[ -n "${ENV_FILE}" && -f "${ENV_FILE}" ]]; then
      ROLLBACK+=(--env-file "${ENV_FILE}")
    fi
    if [[ -n "${EXTRA_ARGS}" ]]; then
      # shellcheck disable=SC2206
      ROLLBACK+=(${EXTRA_ARGS})
    fi
    ROLLBACK+=("${PREVIOUS_ID}")
    "${ROLLBACK[@]}"
  fi
  exit 1
fi

echo "Conteneur ${NAME} démarré avec ${IMAGE}"
