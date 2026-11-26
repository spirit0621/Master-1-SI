# 🐙 TP5 : Orchestration Multi-Conteneurs avec Docker Compose (Dossier 7)

## 📌 Objectif
Déployer et orchestrer une architecture 3-tiers complète avec **Docker Compose** :
1. **WordPress** (CMS Web)
2. **MySQL 8.0** (Base de données relationnelle)
3. **phpMyAdmin** (Interface Web d'administration SQL)
4. Mise en œuvre d'une sonde **Healthcheck** et du **Scaling horizontal** des conteneurs.

---

## 📂 Structure du projet
```text
7 TP5 Docker compose/
└── wordpress/
    └── compose.yaml
```

---

## 🔑 Identifiants configurés
* **Base de données MySQL** :
  * Utilisateur : `victor`
  * Mot de passe : `Salade.062001`
  * Nom de la base : `wordpress`
  * Root password : `Salade.062001`
* **Compte Administrateur WordPress** :
  * Identifiant : `victor`
  * Mot de passe : `Salade.062001`
  * Email : `alvesfernandes594@gmail.com`

---

## 🌐 Ports et URLs d'accès
| Service | Port externe | URL d'accès | Rôle |
| :--- | :--- | :--- | :--- |
| **WordPress** (Réplique 1) | `8080` | [http://localhost:8080](http://localhost:8080) | Site Web principal |
| **WordPress** (Réplique 2) | `8081` | [http://localhost:8081](http://localhost:8081) | Deuxième instance (Scaling) |
| **WordPress** (Réplique 3) | `8082` | [http://localhost:8082](http://localhost:8082) | Troisième instance (Scaling) |
| **phpMyAdmin** | `8085` | [http://localhost:8085](http://localhost:8085) | Administration visuelle SQL |
| **MySQL** | `3306` | Interne (`db:3306`) | Moteur de données |

---

## 🩺 Le Healthcheck (Attente intelligente de MySQL)
Au lieu d'un `sleep 20`, le `compose.yaml` intègre une sonde de santé :
```yaml
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-u", "root", "-pSalade.062001"]
      interval: 5s
      timeout: 5s
      retries: 10
      start_period: 10s
```
WordPress et phpMyAdmin attendent que MySQL soit validé `healthy` avant de démarrer :
```yaml
    depends_on:
      db:
        condition: service_healthy
```

---

## 🚀 Commandes utiles

```powershell
# 1. Se placer dans le dossier :
cd wordpress

# 2. Démarrer la stack :
docker compose up -d

# 3. Scaler à 3 instances WordPress :
docker compose up -d --scale wordpress=3

# 4. Vérifier l'état et la santé des conteneurs :
docker compose ps

# 5. Arrêter la stack sans perdre les données :
docker compose down

# ⚠️ Arrêter ET supprimer les volumes (remise à zéro complète) :
docker compose down -v
```
