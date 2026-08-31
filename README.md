# MediShop — DevOps TP

Déploiement d'une application de gestion de tâches sur AWS avec Terraform, Ansible, Docker et GitHub Actions.

## Structure

```text
├── terraform/     # VPC, SG, 3 EC2 (Front / Back / DB)
├── ansible/       # Provisioning Docker, Nginx, Certbot, Postgres, monitoring
├── monitoring/    # Prometheus + Grafana + node_exporter (Front)
├── apps/
│   ├── front/     # Todo UI (Next.js) + Dockerfile
│   ├── back/      # Todo API (Express + Postgres) + Dockerfile
│   └── db/        # Postgres officiel (docker-compose)
├── scripts/       # Inventory Terraform → Ansible, deploy conteneur
├── sonar-project.properties
└── .github/workflows/deploy.yml
```

## 1. Infrastructure (Terraform)

```bash
cd terraform
# Mets à jour admin_cidr avec ton IP : curl -s https://checkip.amazonaws.com
terraform init
terraform apply
terraform output
```

Outputs : `front_public_ip`, `back_private_ip`, `db_private_ip`.

> Le NAT Gateway est facturé. Pense à `terraform destroy` après le TP.

## 2. Provisioning (Ansible)

```bash
chmod +x scripts/generate-inventory.sh scripts/deploy-container.sh scripts/run-container.sh
./scripts/generate-inventory.sh

export POSTGRES_PASSWORD='ton-mot-de-passe'
export GRAFANA_ADMIN_PASSWORD='ton-mot-de-passe-grafana'
cd ansible
ansible-playbook playbooks/provision.yml
```

Sur le Front, Ansible démarre aussi **Prometheus + Grafana + node_exporter**.

Pour activer HTTPS (domaine pointant vers le Front) :

```bash
export DOMAIN_NAME=ton-domaine.com
export CERTBOT_EMAIL=toi@example.com
# puis enable_certbot: true dans group_vars/all.yml
ansible-playbook playbooks/provision.yml --limit front
```

## 3. Images Docker

```bash
# Front
docker build -t $DOCKER_NAMESPACE/medishop-front:latest --target prod apps/front
docker push $DOCKER_NAMESPACE/medishop-front:latest

# Back
docker build -t $DOCKER_NAMESPACE/medishop-back:latest --target prod apps/back
docker push $DOCKER_NAMESPACE/medishop-back:latest
```

## 4. CI/CD (GitHub Actions)

Secrets requis dans le dépôt GitHub :

| Secret | Description |
|--------|-------------|
| `DOCKER_USERNAME` | Docker Hub user |
| `DOCKER_TOKEN` | Docker Hub token |
| `DOCKER_NAMESPACE` | Namespace Docker Hub |
| `SSH_PRIVATE_KEY` | Contenu de `id_rsa_ansible` |
| `FRONT_PUBLIC_IP` | IP publique Front |
| `BACK_PRIVATE_IP` | IP privée Back |
| `SONAR_TOKEN` | Token SonarCloud |
| `SONAR_ORGANIZATION` | Organisation SonarCloud |
| `SONAR_PROJECT_KEY` | Clé projet SonarCloud |

Push sur `main` → **SonarCloud** → build/push images → déploiement SSH.

## 5. Monitoring Front

| Service | URL |
|---------|-----|
| Grafana | `http://FRONT_PUBLIC_IP:3001` |
| Prometheus | `http://FRONT_PUBLIC_IP:9090` |

Détails : [docs/MONITORING-SONAR.md](docs/MONITORING-SONAR.md)

## Flux réseau

- Internet → Front `:80/:443` uniquement
- Admin SSH / Grafana `:3001` / Prometheus `:9090` → Front (`admin_cidr` uniquement)
- Front → Back `:3000`
- Back → DB `:5432`
- Back/DB inaccessibles depuis Internet

Guide réseau : [docs/RESEAU-SECURITE.md](docs/RESEAU-SECURITE.md)
