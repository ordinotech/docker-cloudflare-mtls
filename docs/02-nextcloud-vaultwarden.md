# Étape 2 : Nextcloud et Vaultwarden en stacks Portainer

[← Étape précédente](01-uptime-kuma.md) · [Étape suivante →](03-npmplus-dns-local.md)

## Objectif

Héberger deux vraies applications : **Nextcloud** (stockage de fichiers) et **Vaultwarden** (gestionnaire de mots de passe compatible Bitwarden), chacune dans son stack Portainer.

## Nextcloud

[Compose du stack](../configs/nextcloud-stack.yml). Choix de conception :

- La base **MariaDB** vit sur un réseau dédié `db_nextcloud`. Elle n'est **pas** sur `web` : seul le conteneur applicatif peut la joindre.
- Le conteneur `nextcloud_app` est branché sur les deux réseaux (`web` pour le reverse proxy, `db_nextcloud` pour la base).
- Deux volumes nommés : données de la base et fichiers de l'application.

![Stack nextcloud : nextcloud_app (8080:80) et nextcloud_db](../images/02-nextcloud-vaultwarden/01-stack-nextcloud.png)

Le premier déploiement a échoué avec `SQLSTATE[HY000] [1045] Access denied` (voir [Difficultés](08-difficultes.md#1-nextcloud--accès-refusé-à-la-base-après-redéploiement)).

![Erreur 1045 à la création du compte administrateur](../images/02-nextcloud-vaultwarden/02-erreur-sqlstate-1045.png)

Après correction, Nextcloud fonctionne sur `192.168.1.11:8080` :

![Nextcloud fonctionnel](../images/02-nextcloud-vaultwarden/03-nextcloud-fonctionnel.png)

## Vaultwarden

[Compose du stack](../configs/vaultwarden-stack.yml). Deux variables importantes :

| Variable | Rôle |
|---|---|
| `DOMAIN` | URL publique HTTPS du coffre, utilisée dans les liens et par les clients |
| `EXPERIMENTAL_CLIENT_FEATURE_FLAGS=mutual-tls` | Permet aux clients Bitwarden de présenter un certificat client (utile pour le [mTLS](07-mtls.md)) |

En HTTP sur l'adresse IP, l'interface refuse de fonctionner : l'API Web Crypto du navigateur n'est disponible que dans un **contexte sécurisé** (HTTPS). C'est réglé à l'[étape 4](04-certificats-tls.md).

![Vaultwarden en HTTP : HTTPS requis](../images/02-nextcloud-vaultwarden/04-vaultwarden-http.png)
