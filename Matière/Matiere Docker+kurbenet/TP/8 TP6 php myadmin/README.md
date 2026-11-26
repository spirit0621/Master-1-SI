# 🗄️ TP6 : Intégration de phpMyAdmin dans Docker Compose (Dossier 8)

## 📌 Objectif du TP

Étendre la stack Docker Compose WordPress + MySQL en ajoutant une interface graphique d'administration de base de données : **phpMyAdmin**.

---

## 🏗️ Architecture du projet

La stack est composée de **3 services interconnectés** sur le même réseau virtuel Docker :

1. **`db`** : Serveur de base de données MySQL 8.0 avec volume persistant `db_data` et sonde **Healthcheck**.
2. **`wordpress`** : CMS Web PHP/Apache relié à MySQL sur le port `8080`.
3. **`phpmyadmin`** : Client Web SQL relié à `db:3306` et exposé sur le port `8081`.

---

## 🔑 Identifiants & Accès

* **URL phpMyAdmin** : [http://localhost:8081](http://localhost:8081)
  * **Serveur** : `db` *(rempli automatiquement par `PMA_HOST: db`)*
  * **Utilisateur** : `victor` *(ou `root`)*
  * **Mot de passe** : `Salade.062001`
* **URL WordPress** : [http://localhost:8080](http://localhost:8080)
  * **Identifiant admin** : `victor`
  * **Mot de passe** : `Salade.062001`
  * **Email** : `alvesfernandes594@gmail.com`

---

## 🔍 Explication de la configuration `compose.yaml`

```yaml
  phpmyadmin:
    image: phpmyadmin/phpmyadmin:latest
    container_name: pma_wordpress
    restart: always
    ports:
      - "8081:80"            # Port 8081 sur la machine hôte vers port 80 interne
    environment:
      PMA_HOST: db           # Nom du service MySQL dans le réseau Compose
      PMA_PORT: 3306         # Port d'écoute de MySQL
    depends_on:
      db:
        condition: service_healthy  # Attend que MySQL soit totalement prêt
```

---

## 🚀 Commandes d'exécution

```powershell
# 1. Se placer dans le dossier du TP6 :
cd "8 TP6 php myadmin"

# 2. Démarrer la stack :
docker compose up -d

# 3. Vérifier les 3 conteneurs :
docker compose ps

# 4. Arrêter proprement la stack :
docker compose down
```
