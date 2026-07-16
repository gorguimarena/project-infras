# MediShop — DevOps TP

Déploiement d'une application de gestion de tâches sur AWS avec Terraform, Ansible, Docker et GitHub Actions.

## Structure

```text
├── terraform/     # VPC, SG, 3 EC2 (Front / Back / DB)
├── ansible/       # Provisioning Docker, Nginx, Certbot, Postgres
├── apps/
│   ├── front/     # Todo UI (Next.js) + Dockerfile
│   ├── back/      # Todo API (Express + Postgres) + Dockerfile
│   └── db/        # Postgres officiel (docker-compose)
├── scripts/       # Inventory Terraform → Ansible, deploy conteneur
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
chmod +x scripts/generate-inventory.sh scripts/deploy-container.sh
./scripts/generate-inventory.sh

cd ansible
ansible-playbook playbooks/provision.yml
```

Pour activer HTTPS (domaine pointant vers le Front) :

```bash
# dans group_vars/all.yml ou via env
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

Push sur `main` → build/push des images modifiées → déploiement SSH (Front direct, Back via ProxyJump).

## Flux réseau

- Internet → Front `:80/:443` uniquement
- Admin SSH → Front (IP admin `/32`)
- Front → Back `:3000`
- Back → DB `:5432`
- Back/DB inaccessibles depuis Internet
