#!/bin/sh
# À lancer dans le conteneur nextcloud_app (console Portainer ou docker exec).
# Autorise le nom de domaine et déclare le réseau Docker comme proxy de confiance.
su -s /bin/bash www-data -c "php occ config:system:get trusted_domains"
su -s /bin/bash www-data -c "php occ config:system:set trusted_domains 1 --value=nextcloud.example.com"
su -s /bin/bash www-data -c "php occ config:system:set trusted_proxies 0 --value=172.18.0.0/16"
su -s /bin/bash www-data -c "php occ config:system:set overwrite.cli.url --value=http://nextcloud.example.com"
