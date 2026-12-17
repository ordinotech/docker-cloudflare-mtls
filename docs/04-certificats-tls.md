# Étape 4 : certificats TLS gérés par NPM Plus

[← Étape précédente](03-npmplus-dns-local.md) · [Étape suivante →](05-supervision-panne.md)

## Objectif

Passer tous les services en **HTTPS** avec un vrai certificat Let's Encrypt, même s'ils ne sont joignables que depuis le LAN.

## Pourquoi un défi DNS

Let's Encrypt doit vérifier que je contrôle le domaine. Le défi HTTP-01 exigerait que Let's Encrypt joigne NPM Plus sur le port 80 depuis Internet, ce qui n'est pas le cas ici. Le défi **DNS-01** contourne le problème : NPM Plus crée lui-même un enregistrement TXT temporaire dans la zone Cloudflare, par l'API.

## Jeton d'API Cloudflare

Jeton dédié, limité à **une seule zone** et aux deux permissions nécessaires :

| Permission | Accès |
|---|---|
| Zone → DNS | Edit |
| Zone → Zone | Read |

![Création du jeton : DNS Edit et Zone Read](../images/04-certificats-tls/01-jeton-api-cloudflare.png)

> La valeur du jeton n'apparaît nulle part dans ce dépôt. Elle n'est saisie que dans NPM Plus.

## Choix : un certificat wildcard

Un seul certificat `*.example.com`, validé par le DNS de Cloudflare.

![Certificat wildcard émis par Certbot via Cloudflare](../images/04-certificats-tls/02-certificat-wildcard.png)

En production, je ferais **un certificat par application** : si la clé d'un wildcard est volée, tous les sous-domaines sont compromis d'un coup, alors qu'avec des certificats séparés on ne révoque que celui qui est touché. Le wildcard reste raisonnable ici :

- les cinq services tournent sur le même serveur, derrière le **même** NPM Plus qui détient de toute façon toutes les clés : séparer les certificats ne réduirait pas vraiment la surface d'attaque ;
- un seul renouvellement à surveiller ;
- les noms des sous-domaines ne sont pas publiés dans les journaux de transparence des certificats (Certificate Transparency).

## Application aux Proxy Hosts

Onglet **TLS** de chaque Proxy Host : choisir le certificat wildcard et activer **Force HTTPS**.

![Onglet TLS d'un Proxy Host](../images/04-certificats-tls/03-onglet-tls.png)
![Les cinq Proxy Hosts avec Certbot](../images/04-certificats-tls/04-proxy-hosts-certbot.png)

## Résultat

![Uptime Kuma en HTTPS](../images/04-certificats-tls/05-kuma-https.png)

Vaultwarden, qui exigeait un contexte sécurisé, fonctionne enfin :

![Vaultwarden en HTTPS](../images/04-certificats-tls/06-vaultwarden-https.png)
