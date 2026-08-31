# MediShop — Monitoring (Prometheus / Grafana) + SonarCloud

## Prometheus + Grafana (VM Front)

### Déploiement
Inclus dans le rôle Ansible `front` (`enable_monitoring: true`).

```bash
# 1. Ouvre les ports Grafana/Prometheus (admin_cidr only)
cd terraform && terraform apply

# 2. Inventaire + provision
cd .. && ./scripts/generate-inventory.sh
export GRAFANA_ADMIN_PASSWORD='un-mot-de-passe-fort'
cd ansible && ansible-playbook playbooks/provision.yml --limit front
```

### Accès
| Service | URL |
|---------|-----|
| Grafana | `http://FRONT_PUBLIC_IP:3001` (admin / ton mot de passe) |
| Prometheus | `http://FRONT_PUBLIC_IP:9090` |

Dashboard auto : **MediShop Front — Node** (CPU, RAM, disque, réseau).

Ports exposés **uniquement** depuis `admin_cidr` (même règle que SSH).

---

## SonarCloud (GitHub Actions)

Le job `sonar` tourne **avant** le build Docker.

### Setup SonarCloud
1. Crée un compte sur [sonarcloud.io](https://sonarcloud.io)
2. Crée une organisation + un projet (ex. `medishop`)
3. Génère un token

### Secrets GitHub à ajouter
| Secret | Description |
|--------|-------------|
| `SONAR_TOKEN` | Token SonarCloud |
| `SONAR_ORGANIZATION` | Clé de l’organisation SonarCloud |
| `SONAR_PROJECT_KEY` | Clé du projet (ex. `medishop`) |

Config locale : [`sonar-project.properties`](../sonar-project.properties)
