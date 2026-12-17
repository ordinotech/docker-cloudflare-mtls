#!/bin/sh
# 1. Clé privée + demande de signature (CSR). La clé ne quitte jamais le serveur.
openssl req -new -newkey rsa:2048 -nodes -keyout client.key -out client.csr -subj '/CN=client-lab'

# 2. Coller client.csr dans Cloudflare (SSL/TLS > Client Certificates > Create),
#    puis enregistrer le certificat signé dans client.pem.

# 3. Paquet PKCS#12 pour les navigateurs et le téléphone (mot de passe demandé).
openssl pkcs12 -export -out client.p12 -inkey client.key -in client.pem

# 4. Tests en forçant la résolution publique (DoH) pour passer par Cloudflare.
curl -I --doh-url https://1.1.1.1/dns-query https://nextcloud.example.com/
curl -I --doh-url https://1.1.1.1/dns-query --cert client.pem --key client.key https://nextcloud.example.com/
