# Difficultés rencontrées et solutions

[← Retour au sommaire](../README.md)

## 1. Nextcloud : accès refusé à la base après redéploiement

**Symptôme.** À la création du compte administrateur : `SQLSTATE[HY000] [1045] Access denied for user 'nextcloud'`.

**Cause.** Supprimer un stack dans Portainer **ne supprime pas ses volumes**. Le nouveau stack se rebranchait sur l'ancienne base, initialisée avec l'ancien mot de passe ; les variables `MYSQL_*` ne sont lues qu'à la toute première initialisation.

**Solution.** Supprimer les volumes `nextcloud_db` et `nextcloud_app`, puis redéployer.

## 2. Nextcloud répond 400 par son nom de domaine

**Cause.** Le nom n'est pas dans `trusted_domains`. **Solution.** L'ajouter avec `occ`, et déclarer le réseau Docker en `trusted_proxies` ([étape 3](03-npmplus-dns-local.md#nextcloud-derrière-le-proxy)).

## 3. Vaultwarden inutilisable en HTTP

L'interface web a besoin de l'API Web Crypto, réservée aux contextes sécurisés. Réglé en passant par NPM Plus et un certificat ([étape 4](04-certificats-tls.md)).

## 4. Uptime Kuma ne joint pas WordPress

WordPress ne publie aucun port. Rattacher `uptime-kuma` au réseau Docker de WordPress et viser le nom du conteneur ([étape 1](01-uptime-kuma.md)).

## 5. Le mTLS semble ne rien bloquer

**Symptôme.** `curl` obtient la même réponse avec ou sans certificat client.

**Cause.** Sur le LAN, pfSense résout le nom vers NPM Plus : la requête ne passe jamais par Cloudflare, où vivent le contrôle mTLS et la règle WAF.

**Solution.** Pour tester, forcer la résolution publique (`curl --doh-url https://1.1.1.1/dns-query`). Pour un vrai déploiement, appliquer aussi le mTLS sur le chemin local (NPM Plus sait exiger un certificat client) ou retirer les Host Overrides des services sensibles.
