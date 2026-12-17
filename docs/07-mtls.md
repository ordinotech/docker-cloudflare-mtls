# Étape 7 : authentification mTLS avec un certificat client

[← Étape précédente](06-cloudflare-access.md) · [Difficultés →](08-difficultes.md)

## Objectif

Ajouter un second facteur **lié à l'appareil** devant Nextcloud et Vaultwarden : seul un appareil qui possède un certificat client signé par ma CA peut même atteindre la page d'authentification. C'est le **mTLS** (TLS mutuel) : le serveur s'authentifie auprès du client, et le client auprès du serveur.

## Chaîne de contrôle

```mermaid
flowchart LR
    A["Appareil<br/>+ certificat client"] -- "TLS : présente le certificat" --> B{"Règle WAF<br/>certificat vérifié<br/>et non révoqué ?"}
    B -- non --> X["403 Bloqué"]
    B -- oui --> C["Cloudflare Access<br/>(courriel)"]
    C --> D["Nextcloud / Vaultwarden"]
```

## 1. Clé privée et demande de certificat

La clé privée est générée sur le serveur et n'en sort que dans le paquet `.p12` protégé par mot de passe. Seule la **CSR** est envoyée à Cloudflare. Commandes complètes : [script](../configs/mtls-client-cert.sh).

```bash
openssl req -new -newkey rsa:2048 -nodes -keyout client.key -out client.csr -subj '/CN=client-lab'
```

![Génération de la clé et de la CSR](../images/07-mtls/01-cle-et-csr.png)

## 2. Certificat signé par la CA gérée par Cloudflare

*SSL/TLS → Client Certificates → Create Certificate*, avec ma propre CSR. Le certificat est signé par la **CA gérée par Cloudflare** pour le compte. Le mTLS est ensuite activé sur les hôtes `nextcloud` et `vault`.

![Certificat client actif et hôtes mTLS](../images/07-mtls/02-certificat-client.png)

## 3. Règle WAF

Activer le mTLS ne bloque rien à lui seul : Cloudflare vérifie le certificat et expose le résultat. C'est une **règle personnalisée** qui décide :

```
(http.host in {"nextcloud.example.com" "vault.example.com"})
and (not cf.tls_client_auth.cert_verified or cf.tls_client_auth.cert_revoked)
→ Block
```

![Règle WAF](../images/07-mtls/03-regle-waf.png)
![Règle active](../images/07-mtls/04-regle-active.png)

## 4. Paquet PKCS#12

Navigateurs et téléphones importent un fichier `.p12` qui réunit certificat et clé, protégé par un mot de passe d'export.

```bash
openssl pkcs12 -export -out client.p12 -inkey client.key -in client.pem
```

![Export du .p12](../images/07-mtls/05-export-p12.png)

## Tests avec curl

Premier essai : **même réponse avec ou sans certificat**. Le serveur résout le nom par pfSense, qui renvoie l'adresse locale de NPM Plus : la requête ne passe jamais par Cloudflare, donc ni par la règle WAF.

![Avec le DNS local, le mTLS est contourné](../images/07-mtls/06-curl-dns-local.png)

En forçant la résolution publique avec **DNS over HTTPS**, la requête passe par Cloudflare :

```bash
curl -I --doh-url https://1.1.1.1/dns-query https://nextcloud.example.com/
curl -I --doh-url https://1.1.1.1/dns-query --cert client.pem --key client.key https://nextcloud.example.com/
```

| Requête | Réponse | Signification |
|---|---|---|
| Sans certificat | `403` | Bloquée par la règle WAF |
| Avec certificat | `302` vers Cloudflare Access | mTLS validé, place à l'authentification |

![Sans certificat 403, avec certificat 302](../images/07-mtls/07-curl-doh.png)

## Test dans un navigateur (Windows)

Import du `.p12` dans le magasin de certificats de l'utilisateur, puis visite du site : le navigateur propose le certificat, et on arrive sur Cloudflare Access.

![Import du .p12 (mot de passe masqué)](../images/07-mtls/08-import-p12-windows.png)
![Choix du certificat client](../images/07-mtls/09-choix-certificat.png)
![Accès accordé jusqu'à Cloudflare Access](../images/07-mtls/10-acces-accorde.png)

## Test sur téléphone (iPhone)

Sans le certificat, Cloudflare bloque l'accès :

![iPhone bloqué](../images/07-mtls/11-iphone-bloque.png)

Après installation du `.p12` comme profil, Safari présente le certificat, puis Cloudflare Access demande l'authentification :

![iPhone présente le certificat](../images/07-mtls/12-iphone-certificat.png)
![Cloudflare Access sur iPhone](../images/07-mtls/13-iphone-access.png)

Nextcloud et Vaultwarden sont atteints depuis le téléphone :

![Nextcloud sur iPhone](../images/07-mtls/14-iphone-nextcloud.png)
![Vaultwarden sur iPhone](../images/07-mtls/15-iphone-vaultwarden.png)
