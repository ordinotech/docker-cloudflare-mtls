# Étape 3 : reverse proxy NPM Plus et DNS local dans pfSense

[← Étape précédente](02-nextcloud-vaultwarden.md) · [Étape suivante →](04-certificats-tls.md)

## Objectif

Dans le lab précédent, PairDrop n'était joignable qu'en précisant `:3000`, parce qu'un enregistrement DNS ne porte pas de port ([rappel](https://github.com/ordinotech/esxi-pfsense-lab/blob/main/docs/05-dns-et-client-windows.md#pourquoi-3000-est-indispensable)). La solution est un **reverse proxy** : un seul point d'entrée sur 80/443 qui aiguille chaque nom vers le bon conteneur.

```mermaid
flowchart LR
    C["Client du LAN"] -- "1. nextcloud.example.com ?" --> P["pfSense<br/>DNS Resolver"]
    P -- "2. 192.168.1.11" --> C
    C -- "3. HTTPS :443<br/>Host: nextcloud.example.com" --> N["NPM Plus<br/>192.168.1.11"]
    N -- "4. :8080" --> NC["nextcloud_app"]
    N -. ":3000" .-> PD["pairdrop"]
    N -. "wp_app:80 (réseau web)" .-> WP["wp_app"]
    N -. ":3001 / :8081" .-> O["uptime-kuma, vaultwarden"]
```

## NPM Plus

[Compose du stack](../configs/npmplus-stack.yml). NPM Plus (fork de Nginx Proxy Manager) publie 80 et 443 pour le trafic, et 81 pour son administration.

![Interface d'administration NPM Plus](../images/03-npmplus-dns-local/01-npmplus-admin.png)

Un **Proxy Host** par service. Deux façons d'indiquer la cible :

- par **adresse et port de l'hôte**, ex. PairDrop vers `http://192.168.1.11:3000` ;
  ![Proxy Host PairDrop](../images/03-npmplus-dns-local/02-proxy-host-pairdrop.png)
- par **nom de conteneur**, quand NPM Plus et le service partagent un réseau Docker. WordPress n'a aucun port publié : il est joint par `wp_app:80` sur le réseau `web`.
  ![Proxy Host WordPress](../images/03-npmplus-dns-local/03-proxy-host-wordpress.png)

Les cinq Proxy Hosts (kuma, nextcloud, pairdrop, vault, wordpress) sont en ligne :

![Liste des Proxy Hosts](../images/03-npmplus-dns-local/04-liste-proxy-hosts.png)

## Entrées DNS locales dans pfSense

*Services → DNS Resolver → Host Overrides* : une entrée par sous-domaine, toutes vers NPM Plus (`192.168.1.11`). Depuis le LAN, les noms se résolvent localement, sans sortir sur Internet.

![Host Overrides](../images/03-npmplus-dns-local/05-host-overrides.png)

Vérification avec `nslookup` en interrogeant pfSense (`192.168.1.1`) :

![nslookup via pfSense et premier curl en 400](../images/03-npmplus-dns-local/06-nslookup-curl-400.png)

La résolution fonctionne aussi depuis un conteneur :

![nslookup depuis un conteneur busybox](../images/03-npmplus-dns-local/09-nslookup-depuis-conteneur.png)

## Nextcloud derrière le proxy

Le premier `curl` renvoyait **400 Bad Request** : Nextcloud refuse tout nom qui n'est pas dans ses domaines approuvés. Correction avec `occ`, dans le conteneur ([script](../configs/nextcloud-occ.sh)) :

```bash
su -s /bin/bash www-data -c "php occ config:system:set trusted_domains 1 --value=nextcloud.example.com"
su -s /bin/bash www-data -c "php occ config:system:set trusted_proxies 0 --value=172.18.0.0/16"
su -s /bin/bash www-data -c "php occ config:system:set overwrite.cli.url --value=http://nextcloud.example.com"
```

`trusted_proxies` déclare le sous-réseau Docker `web` comme proxy de confiance : Nextcloud lit alors l'adresse réelle du client dans les en-têtes transmis par NPM Plus.

![Nextcloud par son nom de domaine](../images/03-npmplus-dns-local/07-nextcloud-par-nom.png)
![Uptime Kuma par son nom de domaine](../images/03-npmplus-dns-local/08-kuma-par-nom.png)
