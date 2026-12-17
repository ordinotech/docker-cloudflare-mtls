# Étape 1 : supervision avec Uptime Kuma

[← Sommaire](../README.md) · [Étape suivante →](02-nextcloud-vaultwarden.md)

## Objectif

Ajouter un outil de supervision qui vérifie chaque minute que les services répondent, et qui signale une panne dès qu'elle survient. Premiers services surveillés : PairDrop (déjà en place dans le [lab précédent](https://github.com/ordinotech/esxi-pfsense-lab)) et un WordPress déjà déployé en stack sur le même hôte.

## Plan d'adressage

Tous les services tournent sur la VM Ubuntu (`192.168.1.11`), chacun sur son port. Pas d'adresse IP dédiée par service.

| Service | Adresse et port | Remarque |
|---|---|---|
| Portainer | 192.168.1.11:9443 | Interface HTTPS |
| PairDrop | 192.168.1.11:3000 | Lab précédent |
| WordPress | `wp_app:80` (réseau Docker) | Aucun port publié sur l'hôte, joint par le nom du conteneur |
| Nextcloud | 192.168.1.11:8080 | [Étape 2](02-nextcloud-vaultwarden.md) |
| Vaultwarden | 192.168.1.11:8081 | [Étape 2](02-nextcloud-vaultwarden.md) |
| Uptime Kuma | 192.168.1.11:3001 | |
| NPM Plus | 192.168.1.11 : 80, 443 et 81 | 81 = administration ([étape 3](03-npmplus-dns-local.md)) |
| pfSense (DNS Resolver) | 192.168.1.1 | |

## Déroulé

1. Dans Portainer, nouveau stack `uptime-kuma` avec un volume nommé et le réseau externe `web` : [compose du stack](../configs/uptime-kuma-stack.yml).
2. Au premier accès sur `:3001`, choisir **SQLite** comme base et créer le compte administrateur.
   ![Premier accès à Uptime Kuma](../images/01-uptime-kuma/01-premier-acces.png)
3. **Joindre WordPress, qui ne publie aucun port.** Le stack `wordpress` (`wp_app` et `wp_db`) n'expose rien sur l'hôte. Le conteneur `uptime-kuma` est donc rattaché au réseau Docker de WordPress (`wp_web`) : il peut alors l'appeler par son nom.
   ![Stack wordpress sans port publié](../images/01-uptime-kuma/03-stack-wordpress-sans-port.png)
   ![uptime-kuma : volume nommé et réseaux web et wp_web](../images/01-uptime-kuma/02-conteneur-volume-reseaux.png)
4. Créer deux moniteurs **HTTP(s)** :
   - PairDrop : `http://192.168.1.11:3000/`
     ![Moniteur PairDrop](../images/01-uptime-kuma/04-moniteur-pairdrop.png)
   - WordPress : `http://wordpress/` (nom résolu par le DNS interne de Docker)
     ![Moniteur WordPress](../images/01-uptime-kuma/05-moniteur-wordpress.png)

## Résultat

Les deux moniteurs sont **Up**, avec le temps de réponse mesuré. Les premiers échecs en rouge correspondent aux essais d'URL avant d'avoir trouvé la bonne (`ENOTFOUND`, `ECONNREFUSED` sur le port 443).

![Tableau de bord : deux moniteurs Up](../images/01-uptime-kuma/06-tableau-de-bord.png)

Le test de panne est fait à l'[étape 5](05-supervision-panne.md), une fois tous les services en place.
