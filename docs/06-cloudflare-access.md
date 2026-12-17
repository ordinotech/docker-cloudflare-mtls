# Étape 6 : publication par Cloudflare Tunnel et protection par Cloudflare Access

[← Étape précédente](05-supervision-panne.md) · [Étape suivante →](07-mtls.md)

## Objectif

Rendre les services joignables depuis Internet **sans ouvrir de port** sur pfSense (contrairement à la redirection de port du [lab précédent](https://github.com/ordinotech/esxi-pfsense-lab/blob/main/docs/06-port-forward.md)), et exiger une authentification avant d'atteindre les applications sensibles.

## Principe

```mermaid
flowchart LR
    U["Utilisateur sur Internet"] -- "HTTPS" --> CF["Cloudflare<br/>(Access + WAF)"]
    CF -- "connexion sortante<br/>déjà établie" --- CD["cloudflared<br/>(conteneur)"]
    CD --> APP["pairdrop, wp_app,<br/>nextcloud_app, uptime-kuma,<br/>vaultwarden"]
```

Le conteneur `cloudflared` ouvre une connexion **sortante** vers Cloudflare. Les requêtes publiques remontent par ce tunnel : aucune redirection de port, aucune adresse IP publique exposée. `cloudflared` est sur le réseau Docker `web`, il joint donc chaque service par son nom de conteneur.

## Routes du tunnel

Cinq applications publiées, chacune vers son conteneur : `http://pairdrop:3000`, `http://wp_app:80`, `http://nextcloud_app:80`, `http://uptime-kuma:3001`, `http://vaultwarden:80`.

![Routes publiques du tunnel](../images/06-cloudflare-access/01-routes-tunnel.png)

## Applications Cloudflare Access

Dans *Zero Trust → Access → Applications*, une application **self-hosted** par service à protéger (wordpress, vault, nextcloud, kuma), avec une politique qui n'autorise que des adresses courriel précises. PairDrop reste public.

![Applications Access](../images/06-cloudflare-access/02-applications-access.png)

Avant d'atteindre Nextcloud, le visiteur doit d'abord s'authentifier auprès de Cloudflare :

![Page d'authentification Cloudflare Access](../images/06-cloudflare-access/03-page-access.png)

Une fois authentifié, on arrive sur l'application. Ici, création du compte Vaultwarden et accès au coffre :

![Vaultwarden connecté](../images/06-cloudflare-access/04-vaultwarden-connecte.png)

## Double accès : LAN et Internet

Le même nom (`nextcloud.example.com`) mène à deux chemins différents :

| Depuis | Résolution | Chemin |
|---|---|---|
| Le LAN | pfSense répond `192.168.1.11` (Host Override) | Client → NPM Plus → conteneur |
| Internet | DNS public de Cloudflare | Client → Cloudflare (Access, WAF) → tunnel → conteneur |

C'est pratique, mais cela a une conséquence pour le mTLS : voir l'[étape suivante](07-mtls.md#tests-avec-curl).
