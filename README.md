# Lab services auto-hébergés : reverse proxy, Cloudflare Tunnel et mTLS

Suite du lab [**ESXi + pfSense**](https://github.com/ordinotech/esxi-pfsense-lab). Sur le même socle (ESXi, pfSense, VM Ubuntu avec Docker et Portainer), ce lab ajoute une supervision (**Uptime Kuma**), des applications (**Nextcloud**, **Vaultwarden**), un reverse proxy **NPM Plus** avec certificats Let's Encrypt, un DNS local dans pfSense, une publication sans port ouvert par **Cloudflare Tunnel**, et une protection par **Cloudflare Access** et **mTLS** (certificat client).

## Objectif du labo

1. **Superviser** les services et prouver qu'une panne est détectée.
2. **Héberger des applications** avec une base de données isolée sur son propre réseau Docker.
3. **Centraliser l'accès** derrière un reverse proxy en HTTPS, avec des noms résolus localement par pfSense.
4. **Publier sans ouvrir de port** et protéger les applications par une authentification et un certificat client.

## Composants

| Rôle | Technologie | Détail |
|---|---|---|
| Socle | ESXi, pfSense CE, Ubuntu Server, Docker, Portainer CE | Mis en place dans le [lab précédent](https://github.com/ordinotech/esxi-pfsense-lab) |
| Supervision | Uptime Kuma 2 | Moniteurs HTTP, base SQLite |
| Applications | Nextcloud + MariaDB, Vaultwarden, WordPress, PairDrop | Stacks Portainer, volumes nommés |
| Reverse proxy | NPM Plus | Proxy Hosts, certificat wildcard Let's Encrypt (défi DNS Cloudflare) |
| DNS local | pfSense DNS Resolver | Host Overrides vers NPM Plus |
| Accès externe | Cloudflare Tunnel (`cloudflared`), Cloudflare Access | Aucun port ouvert, authentification par courriel |
| Authentification forte | mTLS, CA gérée par Cloudflare, règle WAF | Certificat client `.p12` sur Windows et iPhone |

## Étapes

| # | Page | Ce qu'on y apprend |
|---|---|---|
| 1 | [Supervision avec Uptime Kuma](docs/01-uptime-kuma.md) | Plan d'adressage, moniteurs HTTP, joindre un conteneur sans port publié |
| 2 | [Nextcloud et Vaultwarden](docs/02-nextcloud-vaultwarden.md) | Base isolée sur un réseau dédié, contexte sécurisé |
| 3 | [NPM Plus et DNS local](docs/03-npmplus-dns-local.md) | Reverse proxy, Host Overrides, domaines approuvés Nextcloud |
| 4 | [Certificats TLS](docs/04-certificats-tls.md) | Défi DNS-01, jeton d'API restreint, choix du wildcard |
| 5 | [Supervision et test de panne](docs/05-supervision-panne.md) | Détection d'une panne et du retour à la normale |
| 6 | [Cloudflare Tunnel et Access](docs/06-cloudflare-access.md) | Publication sans port ouvert, authentification Zero Trust |
| 7 | [mTLS par certificat client](docs/07-mtls.md) | CSR, CA Cloudflare, règle WAF, `.p12`, tests curl, navigateur et iPhone |
| + | [Difficultés rencontrées](docs/08-difficultes.md) | Volumes orphelins, domaines approuvés, DNS local qui contourne le mTLS |

Les fichiers de configuration sont dans [`configs/`](configs/).

## Ce que j'en retiens

- **Supprimer un stack ne supprime pas ses volumes** : une base réinitialisée « à neuf » peut garder ses anciens identifiants.
- Un **reverse proxy** règle le problème du port : un seul point d'entrée 80/443, un nom par service.
- Le défi **DNS-01** permet d'obtenir un vrai certificat pour un service qui n'est pas exposé sur Internet.
- Un même nom peut suivre **deux chemins** (DNS local ou public) : un contrôle appliqué chez Cloudflare (mTLS, WAF, Access) ne protège pas le chemin local.

## Pistes d'amélioration

- Un certificat par application plutôt qu'un wildcard, et des moniteurs sur les URL HTTPS publiques.
- Restreindre la règle NAT à une adresse source précise plutôt qu'à `*`.
- Remplacer les mots de passe par défaut, activer l'authentification forte et sauvegarder la configuration pfSense.
