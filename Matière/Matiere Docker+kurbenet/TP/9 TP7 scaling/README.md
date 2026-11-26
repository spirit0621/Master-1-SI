# 📈 TP7 : Scaling Horizontal avec Docker Compose (Dossier 9)

## 📌 Objectif du TP
Apprendre à **mettre à l'échelle (scaler)** un service Web dans Docker Compose afin de répartir la charge sur plusieurs conteneurs applicatifs identiques reliés à la même base de données.

---

## 🧠 Concepts fondamentaux du Scaling Docker

1. **Pas de `container_name:` fixe** :
   * Si un nom fixe est renseigné, Docker ne peut pas créer plusieurs instances sans entrer en conflit de nom.
   * En le supprimant, Docker génère automatiquement : `scaling-wordpress-1`, `scaling-wordpress-2`, `scaling-wordpress-3`.

2. **Plage de ports dynamique (`8080-8082:80`)** :
   * 3 conteneurs ne peuvent pas écouter simultanément sur le même port de la machine hôte.
   * La notation `8080-8082:80` attribue le port 8080 à la réplique 1, 8081 à la réplique 2, et 8082 à la réplique 3.

3. **Ce qu'on scale vs ce qu'on ne scale pas** :
   * ✅ **On scale WordPress** : Conteneurs applicatifs sans état persistant (stateless au niveau code), partageant le même volume `wp_data` et la même base.
   * ❌ **On ne scale pas MySQL** : La base de données nécessite une réplication dédiée pour éviter toute corruption de données.

---

## 🌐 URLs d'accès aux répliques
* **WordPress Instance 1** : [http://localhost:8080](http://localhost:8080)
* **WordPress Instance 2** : [http://localhost:8081](http://localhost:8081)
* **WordPress Instance 3** : [http://localhost:8082](http://localhost:8082)
* **phpMyAdmin** : [http://localhost:8085](http://localhost:8085) *(Identifiant : `victor` / `Salade.062001`)*

---

## 🚀 Commandes d'exploitation du Scaling

```powershell
# 1. Se placer dans le dossier du TP7 :
cd "9 TP7 scaling"

# 2. Lancer la stack directement avec 3 répliques WordPress :
docker compose up -d --scale wordpress=3

# 3. Vérifier que les 3 répliques tournent :
docker compose ps

# 4. Monter à 5 répliques :
docker compose up -d --scale wordpress=5

# 5. Redescendre à 1 seule instance :
docker compose up -d --scale wordpress=1

# 6. Arrêter la stack :
docker compose down
```
