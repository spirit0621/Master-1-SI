# 1. Image officielle MySQL 8.0
FROM mysql:8.0

# 2. Mot de passe root pour initialiser MySQL au 1er démarrage
ENV MYSQL_ROOT_PASSWORD=root
ENV MYSQL_DATABASE=Master1_db
ENV MYSQL_USER=master
ENV MYSQL_PASSWORD=root


# 3. Script SQL exécuté automatiquement au 1er démarrage
COPY ./init.sql /docker-entrypoint-initdb.d/init.sql

# 4. Port standard de MySQL
EXPOSE 3306


