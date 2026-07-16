---
# PostgreSQL officiel — déployé sur l'instance DB via Ansible
# Les secrets (POSTGRES_PASSWORD) sont injectés par variables d'environnement,
# jamais en dur dans une image custom.

image: postgres:16-alpine
container_name: medishop-db
port: 5432
