# Étape 5 : supervision complète et test de panne

[← Étape précédente](04-certificats-tls.md) · [Étape suivante →](06-cloudflare-access.md)

## Objectif

Surveiller les nouveaux services, puis provoquer une vraie panne pour vérifier qu'elle est détectée et que le retour à la normale l'est aussi.

## Nouveaux moniteurs

Nextcloud (`http://192.168.1.11:8080/`) et Vaultwarden (`http://192.168.1.11:8081/`) :

![Moniteur Nextcloud](../images/05-supervision-panne/01-moniteur-nextcloud.png)
![Moniteur Vaultwarden](../images/05-supervision-panne/02-moniteur-vaultwarden.png)
![Les quatre moniteurs Up](../images/05-supervision-panne/03-quatre-moniteurs.png)

## Test de panne

1. Arrêter le conteneur `pairdrop` dans Portainer (état *exited*). On voit aussi les autres stacks actifs, dont `vaultwarden` et `npmplus`.
   ![Conteneur pairdrop arrêté](../images/05-supervision-panne/04-pairdrop-arrete.png)
2. Au contrôle suivant (moins d'une minute), PairDrop passe **Down** : `connect ECONNREFUSED 192.168.1.11:3000`. Une notification s'affiche.
   ![Panne détectée](../images/05-supervision-panne/05-panne-detectee.png)
3. Redémarrer le conteneur : PairDrop revient **Up** tout seul, et l'événement est journalisé.
   ![Retour à Up](../images/05-supervision-panne/06-retour-up.png)

## Limite

Les moniteurs visent les ports internes : ils prouvent que les conteneurs répondent, pas que la chaîne complète (DNS, NPM Plus, certificat) fonctionne. Ajouter des moniteurs sur les URL HTTPS publiques, avec alerte d'expiration du certificat, compléterait la supervision.
