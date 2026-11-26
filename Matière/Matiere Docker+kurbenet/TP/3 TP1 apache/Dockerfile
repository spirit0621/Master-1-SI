# 1. Image de base Debian légère (Ubuntu fonctionne aussi)
FROM debian:bookworm-slim

# 2. Installer Apache2 et nettoyer le cache apt dans la même couche
RUN apt-get update && apt-get install -y --no-install-recommends apache2 \
    && rm -rf /var/lib/apt/lists/*

# 3. Documenter le port 8080 exposé par Apache
EXPOSE 8080

# 4. Lancer Apache au PREMIER PLAN (obligatoire pour que le conteneur reste actif)
CMD ["apache2ctl", "-D", "FOREGROUND"]
