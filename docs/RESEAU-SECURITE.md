# Réseau & Sécurité — Guide MediShop

Document de référence pour **comprendre** l’architecture réseau/sécurité du projet et **répondre** aux questions d’oral, de TP ou d’entretien.

Code source : `terraform/modules/network/` et `terraform/modules/security/`.

---

## 1. Objectif de sécurité du projet

Principe : **défense en profondeur** (plusieurs couches).

| Couche | Ce qu’elle protège |
|--------|-------------------|
| Subnets (public / privé) | Qui a une IP publique et qui non |
| Routes (IGW / NAT) | Comment le trafic sort / entre |
| Security Groups | Qui peut parler à qui, sur quels ports |
| SSH + clé + `admin_cidr` | Qui peut administrer les machines |
| Bastion (Front) | Accès SSH aux machines privées sans les exposer |

Règle d’or : **Back et DB ne sont jamais joignables depuis Internet.**

---

## 2. Concepts essentiels (à maîtriser)

### 2.1 VPC (Virtual Private Cloud)

Réseau privé isolé dans AWS. Chez nous : `10.0.0.0/16` (~65 000 IP).

Toutes les machines (Front, Back, DB) vivent **dans la même VPC** → elles peuvent communiquer entre elles si les Security Groups l’autorisent.

### 2.2 CIDR (notation réseau)

Format : `IP/masque`.

| CIDR | Signification |
|------|----------------|
| `10.0.0.0/16` | Tout le VPC |
| `10.0.1.0/24` | Subnet public (256 IP, ~254 utilisables) |
| `10.0.2.0/24` | Subnet privé |
| `0.0.0.0/0` | **Tout Internet** |
| `x.x.x.x/32` | **Une seule IP** (ex. ton IP admin pour SSH) |

### 2.3 Subnet public vs privé

| | Subnet **public** | Subnet **privé** |
|--|-------------------|------------------|
| Qui | Front | Back + DB |
| IP publique | Oui (`map_public_ip_on_launch`) | Non |
| Sortie Internet | Via **Internet Gateway (IGW)** | Via **NAT Gateway** |
| Entrée depuis Internet | Possible (si SG l’autorise) | **Impossible** (pas d’IP publique) |

**Important** : « subnet privé » ≠ « machine inaccessible ». Une machine privée peut toujours être atteinte **depuis l’intérieur du VPC** (Front → Back).

### 2.4 Internet Gateway (IGW)

Porte d’entrée/sortie du VPC vers Internet pour le subnet **public**.

Route table publique : `0.0.0.0/0 → IGW`.

### 2.5 NAT Gateway

Permet aux machines **privées** de **sortir** sur Internet (apt, docker pull) **sans** accepter d’entrée depuis Internet.

Route table privée : `0.0.0.0/0 → NAT`.

Le NAT est dans le subnet **public** et a une Elastic IP.

> Coût : le NAT Gateway est **facturé**. Penser à `terraform destroy` après le TP.

### 2.6 Security Group (SG)

Firewall **stateful** au niveau instance :

- **Ingress** = trafic entrant autorisé
- **Egress** = trafic sortant autorisé
- Stateful = si une connexion sortante est autorisée, la réponse entrante l’est automatiquement (et inversement)
- On autorise explicitement ; tout le reste est **refusé** (deny by default)
- On peut référencer un **autre SG** au lieu d’un CIDR → plus sûr (pas besoin de connaître l’IP)

### 2.7 Bastion (jump host)

Le Front sert de **bastion** : seule machine avec IP publique + SSH depuis ton IP admin.

Pour joindre Back/DB en SSH :

```bash
ssh -i id_rsa_ansible -J ubuntu@FRONT_PUBLIC_IP ubuntu@BACK_PRIVATE_IP
# équivalent Ansible : ProxyJump=ubuntu@FRONT_PUBLIC_IP
```

---

## 3. Architecture MediShop

```text
Internet
   │
   │  :80 / :443 (tout le monde)
   │  :22 (admin_cidr /32 uniquement)
   ▼
┌─────────────────────────────────────────────────────────────┐
│  VPC 10.0.0.0/16                                            │
│                                                             │
│  ┌─ Subnet public 10.0.1.0/24 ── IGW ──────────────────┐   │
│  │                                                      │   │
│  │   [ Front EC2 ]  SG-front                            │   │
│  │   IP publique + IP privée                            │   │
│  │   Nginx :80/:443 → proxy vers Back                   │   │
│  │   Bastion SSH                                        │   │
│  │                                                      │   │
│  │              NAT Gateway                             │   │
│  └──────────────────┬───────────────────────────────────┘   │
│                     │ sortie Internet privée                │
│  ┌─ Subnet privé 10.0.2.0/24 ──────────────────────────┐   │
│  │                                                      │   │
│  │   [ Back EC2 ]  SG-back                              │   │
│  │   IP privée seulement                                │   │
│  │   API :3000  ←── Front SG uniquement                 │   │
│  │   SSH :22    ←── Front SG (bastion)                  │   │
│  │         │                                            │   │
│  │         │ :5432                                      │   │
│  │         ▼                                            │   │
│  │   [ DB EC2 ]  SG-db                                  │   │
│  │   IP privée seulement                                │   │
│  │   Postgres :5432 ←── Back SG uniquement              │   │
│  │   SSH :22        ←── Front SG (bastion)              │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### Placement des instances

| Instance | Subnet | IP publique | Rôle |
|----------|--------|-------------|------|
| Front | public `10.0.1.0/24` | Oui | UI + reverse proxy + bastion |
| Back | privé `10.0.2.0/24` | Non | API Express |
| DB | privé `10.0.2.0/24` | Non | PostgreSQL |

---

## 4. Security Groups — règles détaillées

Fichier : `terraform/modules/security/main.tf`.

### 4.1 SG Front

| Direction | Port | Source / Dest | Pourquoi |
|-----------|------|---------------|----------|
| Ingress | 80 | `0.0.0.0/0` | HTTP public |
| Ingress | 443 | `0.0.0.0/0` | HTTPS public |
| Ingress | 22 | `admin_cidr` (/32) | SSH admin uniquement |
| Egress | all | `0.0.0.0/0` | apt, docker, joindre Back |

**Ce qui est refusé** : SSH depuis le reste d’Internet, tout port autre que 80/443/22.

### 4.2 SG Back

| Direction | Port | Source | Pourquoi |
|-----------|------|--------|----------|
| Ingress | 3000 | **SG Front** | Seul le Front appelle l’API |
| Ingress | 22 | **SG Front** | SSH via bastion / Ansible |
| Egress | all | `0.0.0.0/0` | apt, docker pull (via NAT), joindre DB |

**Ce qui est refusé** : accès Internet direct entrant, DB → Back, un autre client VPC hors Front.

### 4.3 SG DB

| Direction | Port | Source | Pourquoi |
|-----------|------|--------|----------|
| Ingress | 5432 | **SG Back** | Seul le Back parle à Postgres |
| Ingress | 22 | **SG Front** | SSH via bastion / Ansible |
| Egress | all | `0.0.0.0/0` | apt, docker pull (via NAT) |

**Ce qui est refusé** : Front → DB en :5432, Internet → DB, Back → DB en SSH (sauf via Front).

### 4.4 Pourquoi référencer un SG et pas un CIDR ?

```hcl
security_groups = [aws_security_group.front.id]
# plutôt que :
# cidr_blocks = ["10.0.1.0/24"]
```

- Si l’IP privée du Front change → la règle reste valide
- On autorise **l’identité** (les instances du SG Front), pas un bloc d’IP
- Plus précis et plus maintenable

---

## 5. Flux de trafic (à raconter à l’oral)

### 5.1 Utilisateur ouvre l’app

```text
Navigateur → Internet → IGW → Front:80/443 (Nginx)
                              → proxy HTTP → Back:3000 (réseau privé)
                                            → Postgres:5432
```

### 5.2 Admin SSH sur Front

```text
Toi (admin_cidr) → Front:22
```

Si ton IP change → mettre à jour `admin_cidr` dans `terraform.tfvars` puis `terraform apply`.

### 5.3 Ansible / CI déploie sur Back ou DB

```text
CI/Admin → SSH Front:22 → ProxyJump → Back:22 ou DB:22
```

Les SG Back/DB n’acceptent SSH **que** depuis le SG Front.

### 5.4 Back fait `apt update` / `docker pull`

```text
Back → route privée → NAT Gateway → IGW → Internet
Réponse revient via NAT (stateful) — pas d’ouverture ingress Internet.
```

---

## 6. Matrice « Qui peut joindre qui ? »

| Source → Dest | Front | Back | DB | Internet |
|---------------|-------|------|-----|----------|
| Internet | :80/:443 oui ; :22 non* | non | non | — |
| Admin (ton IP) | :22 oui | via bastion | via bastion | — |
| Front | — | :3000 + :22 | :22 seulement | oui (egress) |
| Back | (réponses) | — | :5432 | oui via NAT |
| DB | (réponses) | (réponses) | — | oui via NAT |

\*sauf si l’IP source = `admin_cidr`.

---

## 7. Questions types & réponses modèles

### Q1 — Pourquoi Back et DB sont en subnet privé ?

> Pour qu’ils n’aient **pas d’IP publique**. Même avec un SG mal configuré, Internet ne peut pas les adresser directement. Le Front (public) est le seul point d’entrée.

### Q2 — Différence entre subnet privé et Security Group ?

> Le **subnet** contrôle le routage et l’exposition (IP publique ou non). Le **SG** filtre les ports et les sources au niveau instance. Les deux sont complémentaires : subnet = isolation réseau, SG = firewall applicatif.

### Q3 — À quoi sert le NAT Gateway ?

> Permettre aux instances privées de **sortir** sur Internet (mises à jour, images Docker) **sans** ouvrir d’entrée depuis Internet. Sans NAT, Back/DB ne pourraient pas faire `apt` / `docker pull`.

### Q4 — Pourquoi SSH sur Back/DB depuis le SG Front et pas depuis `admin_cidr` ?

> Back/DB n’ont pas d’IP publique : ton IP Internet ne peut pas les joindre directement. On passe par le Front (bastion). Le SG autorise donc SSH depuis le Front, pas depuis Internet.

### Q5 — Pourquoi `admin_cidr` en `/32` ?

> `/32` = une seule IP. On limite SSH au poste de l’admin. `0.0.0.0/0` sur le port 22 serait une faille critique (bruteforce mondial).

### Q6 — Le Front peut-il se connecter à la DB en :5432 ?

> **Non.** Le SG DB n’autorise :5432 que depuis le **SG Back**. Le Front n’a accès SSH (:22) pour l’admin, pas au port Postgres. Séparation des rôles.

### Q7 — Qu’est-ce qu’un Security Group « stateful » ?

> Si tu autorises une requête sortante, la réponse entrante est automatiquement acceptée (et inversement). Tu n’as pas à ouvrir manuellement le port de retour.

### Q8 — Différence Security Group / Network ACL ?

| | Security Group | NACL |
|--|----------------|------|
| Niveau | Instance (ENI) | Subnet |
| Stateful | Oui | Non (stateless) |
| Règles | Allow seulement | Allow + Deny |
| Dans ce projet | Utilisé | Non utilisé |

### Q9 — Pourquoi egress `0.0.0.0/0` partout ?

> Simplification TP : apt, DNS, Docker Hub, Certbot. En production on restreindrait (HTTPS sortant, dépôts connus, etc.).

### Q10 — Comment Ansible atteint le Back sans IP publique ?

> `ProxyJump` (option `-J`) : SSH ouvre d’abord une session sur le Front, puis un tunnel vers l’IP privée du Back. Côté AWS, le paquet arrive au Back **depuis le Front**, donc le SG Back l’accepte.

### Q11 — Que se passe-t-il si on oublie le NAT ?

> Back/DB ne peuvent plus télécharger paquets/images. L’app peut encore tourner en local, mais provisioning Ansible (`apt`, `docker pull`) échoue.

### Q12 — IGW vs NAT — résumé une phrase ?

> **IGW** = entrée/sortie Internet pour le public. **NAT** = sortie seule pour le privé.

### Q13 — Pourquoi pas mettre Back dans le subnet public avec un SG strict ?

> Défense en profondeur : même si quelqu’un ouvre par erreur le SG sur `0.0.0.0/0`, sans IP publique la machine reste injoignable depuis Internet. Deux couches > une seule.

### Q14 — Qu’est-ce que `map_public_ip_on_launch` ?

> Sur le subnet public : chaque nouvelle instance reçoit automatiquement une IP publique. Sur le privé : désactivé → pas d’IP publique.

### Q15 — Ports du projet — à citer de mémoire ?

| Service | Port | Ouvert depuis |
|---------|------|---------------|
| HTTP | 80 | Internet → Front |
| HTTPS | 443 | Internet → Front |
| SSH | 22 | Admin → Front ; Front → Back/DB |
| API | 3000 | Front → Back |
| Postgres | 5432 | Back → DB |

---

## 8. Checklist orale (30 secondes)

1. VPC `10.0.0.0/16` avec 1 subnet public + 1 privé  
2. Front public (IGW) ; Back/DB privés (NAT pour sortir)  
3. SG en chaîne : Internet → Front → Back → DB  
4. SSH admin limité à mon IP `/32` sur le Front  
5. Back/DB SSH uniquement via bastion (SG Front)  
6. Références SG-à-SG, pas d’IP hardcodées pour le trafic interne  

---

## 9. Améliorations « niveau prod » (bonus oral)

Si on te demande « comment sécuriser davantage » :

1. Restreindre l’egress (plus de `0.0.0.0/0` sortant)
2. Séparer Back et DB dans des subnets privés distincts + SG plus fins
3. Mettre la DB en **RDS** (pas EC2) dans un subnet isolé
4. Ajouter un **ALB** devant le Front + WAF
5. Désactiver SSH public : Session Manager (SSM) à la place du bastion
6. Chiffrer disques (EBS) + secrets dans SSM/Secrets Manager
7. Multi-AZ pour haute dispo
8. VPC Flow Logs + alertes CloudWatch
9. NACL en complément des SG
10. Certificats TLS (Certbot déjà prévu côté Ansible)

---

## 10. Fichiers à connaître

| Fichier | Contenu |
|---------|---------|
| `terraform/modules/network/main.tf` | VPC, subnets, IGW, NAT, route tables |
| `terraform/modules/security/main.tf` | Key pair + 3 Security Groups |
| `terraform/modules/ec2/main.tf` | Placement Front/Back/DB |
| `terraform/terraform.tfvars` | CIDR, ports, `admin_cidr` |
| `scripts/generate-inventory.sh` | Inventory Ansible + ProxyJump |

---

## 11. Commandes utiles pour vérifier

```bash
# Ton IP publique (pour admin_cidr)
curl -s https://checkip.amazonaws.com

# Voir les outputs Terraform
cd terraform && terraform output

# SSH Front
ssh -i id_rsa_ansible ubuntu@$(terraform -chdir=terraform output -raw front_public_ip)

# SSH Back via bastion
ssh -i id_rsa_ansible -J ubuntu@FRONT_IP ubuntu@BACK_PRIVATE_IP

# Tester depuis Front que Back:3000 répond (après deploy)
curl http://BACK_PRIVATE_IP:3000
```

Sur la console AWS : **VPC → Security Groups** pour relire les règles ingress/egress en live.
