# Monitoring MediShop Front (Prometheus + Grafana + node_exporter)

Déployé automatiquement par Ansible sur la VM Front dans `/opt/medishop/monitoring`.

## Accès (après terraform apply + ansible)

| Service | URL | Auth |
|---------|-----|------|
| Grafana | `http://FRONT_PUBLIC_IP:3001` | admin / (mot de passe Ansible) |
| Prometheus | `http://FRONT_PUBLIC_IP:9090` | — |

Ports ouverts **uniquement** depuis `admin_cidr` (ton IP).

## Login Grafana par défaut

- user : `admin`
- password : défini via `GRAFANA_ADMIN_PASSWORD` / group_vars (défaut `admin` — à changer)

Le dashboard **MediShop Front — Node** (CPU, RAM, disque, réseau) est provisionné automatiquement.
