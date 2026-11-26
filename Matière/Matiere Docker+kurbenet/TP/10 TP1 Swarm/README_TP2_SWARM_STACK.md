# 🚀 DOCKER SWARM — TP2 : DÉPLOIEMENT D'UNE STACK MULTI-SERVICES

**Formation :** Master 1 SI — CFA INSTA
**Module :** Virtualisation & Conteneurisation (Docker & Kubernetes)
**Étudiant :** Victor ALVES
**Dossier :** `TP/10 TP1 Swarm`

---

## 🎯 1. Objectifs du TP2

* Créer un réseau virtuel multi-hôtes (**Overlay Network**).
* Écrire un fichier d'orchestration **`compose.yaml`** adapté à Docker Swarm avec des contraintes de placement (`placement.constraints`) et des répliques (`deploy.replicas`).
* Déployer l'ensemble sous forme d'une **Stack** unique avec `docker stack deploy`.
* Inspecter l'état et vérifier la communication inter-services via le réseau Overlay.

---

## 📄 2. Le fichier `compose.yaml` utilisé

```yaml
services:
  web:
    image: nginx:latest
    ports:
      - "80:80"
    networks:
      - my_overlay_network
    deploy:
      replicas: 3

  redis:
    image: redis
    networks:
      - my_overlay_network
    deploy:
      placement:
        constraints:
          - node.role == manager

networks:
  my_overlay_network:
    driver: overlay
    attachable: true
```

### 🔍 Explication des directives clés

* `deploy.replicas: 3` : Swarm maintient 3 instances actives du service Web Nginx.
* `placement.constraints: - node.role == manager` : Force le conteneur Redis à ne s'exécuter que sur un nœud Manager (utile pour isoler des composants critiques ou d'administration).
* `driver: overlay` + `attachable: true` : Permet au réseau de s'étendre sur tous les nœuds du cluster Swarm, et permet à des conteneurs temporaires (`docker run --network ...`) de s'y brancher pour tester les services.

---

## 🛠️ 3. Commandes d'exécution et résultats

### Étape 1 : Création du réseau Overlay

```powershell
docker network create --driver overlay my_overlay_network
```

### Étape 2 : Déploiement de la Stack

```powershell
docker stack deploy -c compose.yaml my_stack
```

### Étape 3 : Commandes d'audit et de vérification

```powershell
# 1. Lister les services créés par la stack :
docker service ls

# Résultat validé :
# ID             NAME             MODE         REPLICAS   IMAGE          PORTS
# ityhjctz3mjt   my_stack_redis   replicated   1/1        redis:latest   
# vtr7i4cpuoh0   my_stack_web     replicated   3/3        nginx:latest   *:80->80/tcp

# 2. Lister les stacks actives dans le cluster :
docker stack ls

# Résultat validé :
# NAME       SERVICES
# my_stack   2

# 3. Voir les tâches (conteneurs) détaillées de la stack :
docker stack ps my_stack

# Résultat validé :
# ID             NAME               IMAGE          NODE             DESIRED STATE   CURRENT STATE
# fkgh6wce2iul   my_stack_redis.1   redis:latest   docker-desktop   Running         Running
# eciy6w3d069l   my_stack_web.1     nginx:latest   docker-desktop   Running         Running
# vt2fm46nv0sj   my_stack_web.2     nginx:latest   docker-desktop   Running         Running
# migjm8gg1dra   my_stack_web.3     nginx:latest   docker-desktop   Running         Running
```

---

## 🧪 4. Test de visibilité de Redis dans le réseau Overlay

Pour tester que Redis répond bien aux autres conteneurs à travers le réseau Swarm, on lance un conteneur temporaire qui exécute `redis-cli ping` :

```powershell
docker run --rm --network my_stack_my_overlay_network redis redis-cli -h my_stack_redis ping
```

**Sortie obtenue :**

```text
PONG
```

> Le `PONG` confirme que la résolution DNS interne de Docker Swarm et le routage sur le réseau Overlay fonctionnent parfaitement !

---

## 🧹 5. Nettoyage de la Stack (quand le TP est terminé)

```powershell
docker stack rm my_stack
```

*(Supprime proprement tous les services et le réseau créés par la stack).*
