# 🐝 PLAN COMPLET : TP1 DOCKER SWARM — CRÉATION D'UN CLUSTER ET DÉPLOIEMENT D'UN SERVICE

**Formation :** Master 1 SI — CFA INSTA
**Module :** Virtualisation & Conteneurisation (Docker & Kubernetes)
**Support de cours de référence :** `cours_docker_3_swarm.pdf`
**Auteur :** Victor ALVES

---

## 📑 Sommaire

1. [Concepts fondamentaux de Docker Swarm](#1-concepts-fondamentaux-de-docker-swarm)
2. [Topologie &amp; Préparation de l&#39;environnement](#2-topologie--préparation-de-lenvironnement)
3. [Étape 1 : Initialisation du Swarm sur le Manager](#3-étape-1--initialisation-du-swarm-sur-le-manager)
4. [Étape 2 : Raccordement des Nœuds Workers](#4-étape-2--raccordement-des-nœuds-workers)
5. [Étape 3 : Déploiement du premier Service (`web`)](#5-étape-3--déploiement-du-premier-service-web)
6. [Étape 4 : Inspection et compréhension de l&#39;état désiré](#6-étape-4--inspection-et-compréhension-de-létat-désiré)
7. [Étape 5 : Mise à l&#39;échelle (`scale`) et Résilience (Self-Healing)](#7-étape-5--mise-à-léchelle-scale-et-résilience-self-healing)
8. [Tableau récapitulatif des commandes indispensables](#8-tableau-récapitulatif-des-commandes-indispensables)

---

## 1. Concepts fondamentaux de Docker Swarm

Avant de lancer les commandes, voici les notions théoriques indispensables pour la soutenance :

* **Qu'est-ce que Docker Swarm ?**C'est l'outil d'**orchestration natif** intégré au moteur Docker. Il transforme un ensemble de machines Docker isolées en un **seul et unique cluster virtuel haute disponibilité**.
* **Le Manager Node (Cerveau) :**Maintient l'état du cluster via l'algorithme de consensus **Raft**. C'est lui qui reçoit les ordres (`docker service create`), planifie la répartition des conteneurs et surveille la santé des machines.
* **Le Worker Node (Ouvrier) :**Exécute les tâches (conteneurs) assignées par le Manager. Il ne prend aucune décision d'ordonnancement.
* **Service vs Conteneur :**Dans Swarm, on ne lance plus des conteneurs individuels avec `docker run`. On déclare un **Service** décrivant l'**état désiré** (ex: *"Je veux 3 répliques d'un serveur Nginx"*). Swarm veille 24/7 à maintenir exactement 3 conteneurs en vie.
* **Le Routing Mesh (Réseau maillé Ingress) :**
  Chaque nœud du cluster écoute sur le port publié (ex: port 80). Même si un nœud ne possède aucun conteneur Nginx localement, il redirige automatiquement la requête vers un nœud qui l'héberge !

---

## 2. Topologie & Préparation de l'environnement

Le TP prévoit idéalement un cluster de **3 machines** :

* **Nœud 1 (Manager) :** `manager1` (ex: `192.168.1.10`)
* **Nœud 2 (Worker 1) :** `worker1` (ex: `192.168.1.11`)
* **Nœud 3 (Worker 2) :** `worker2` (ex: `192.168.1.12`)

### 💡 Deux manières de réaliser le TP

#### Option A : Multi-machines (Recommandée pour la démo finale)

Utilisation de 3 machines virtuelles Debian (VirtualBox, UTM, VMware ou cloud) connectées sur le même réseau en mode Accès par Pont (Bridged) ou Réseau Interne / Host-Only.

#### Option B : Nœud Manager Unique (Idéale pour valider immédiatement)

Si vous travaillez directement sur votre machine locale avec Docker Desktop, vous pouvez initialiser le Swarm sur votre machine hôte (`docker swarm init`). Votre machine devient alors Manager et Worker à la fois, ce qui permet de tester **100% des commandes de services, scaling et rolling updates** sans attendre la création de 3 VMs !

---

## 3. Étape 1 : Initialisation du Swarm sur le Manager

Sur la machine désignée comme **Manager**, on active le mode Swarm :

```bash
# Initialiser le cluster :
docker swarm init --advertise-addr <IP_MANAGER>
```

*(Exemple : `docker swarm init --advertise-addr 192.168.1.10`)*

### 🔍 Ce qui se passe en coulisses

1. Docker génère un certificat TLS d'autorité (CA) pour chiffrer les échanges du cluster.
2. Docker crée le réseau virtuel multi-hôtes `ingress` (Overlay network).
3. Docker affiche le token secret permettant aux workers de rejoindre le cluster :

   ```text
   docker swarm join --token SWMTKN-1-49nj1cm... 192.168.1.10:2377
   ```

> 📌 **Ports réseau utilisés par Swarm :**
> • **TCP 2377** : Gestion du cluster (communication Manager $\leftrightarrow$ Workers)
> • **TCP/UDP 7946** : Communication entre les nœuds (découverte de services)
> • **UDP 4789** : Trafic du réseau Overlay (Routing Mesh)

---

## 4. Étape 2 : Raccordement des Nœuds Workers

Sur chacune des machines **Worker** (`worker1`, `worker2`), exécutez la commande fournie par le Manager :

```bash
docker swarm join --token <TOKEN_FOURNI> <IP_MANAGER>:2377
```

*(Si vous avez perdu le token sur le Manager, tapez `docker swarm join-token worker` pour le réafficher).*

### 👁️ Vérification depuis le Manager

Revenez sur le **Manager** et listez tous les nœuds connectés :

```bash
docker node ls
```

**Sortie attendue :**

```text
ID                            HOSTNAME   STATUS    AVAILABILITY   MANAGER STATUS   ENGINE VERSION
v93m7... *                    manager1   Ready     Active         Leader           26.1.1
y82n1...                      worker1    Ready     Active                          26.1.1
k41p8...                      worker2    Ready     Active                          26.1.1
```

*Le symbole `*` indique sur quel nœud vous êtes actuellement connecté.*

---

## 5. Étape 3 : Déploiement du premier Service (`web`)

On déploie un service web Nginx hautement disponible avec **3 répliques** (une instance par machine) :

```bash
docker service create --name web --replicas 3 -p 80:80 nginx
```

### 🧩 Décorticage de la commande

* `docker service create` : Déclare un nouveau service managé dans le cluster.
* `--name web` : Nom unique du service.
* `--replicas 3` : Spécifie que nous voulons 3 instances actives réparties sur le cluster.
* `-p 80:80` : Expose le port 80 du conteneur sur le port 80 de **tous les nœuds du cluster** grâce au Routing Mesh.
* `nginx` : Image Docker officielle utilisée.

---

## 6. Étape 4 : Inspection et compréhension de l'état désiré

### 1. Voir la liste des services

```bash
docker service ls
```

```text
ID             NAME      MODE         REPLICAS   IMAGE          PORTS
9u2kz8...      web       replicated   3/3        nginx:latest   *:80->80/tcp
```

> `3/3` signifie : 3 instances souhaitées, 3 instances réellement en cours d'exécution.

### 2. Voir où tournent les répliques sur le cluster

```bash
docker service ps web
```

```text
ID             NAME      IMAGE          NODE       DESIRED STATE   CURRENT STATE
x1a2b...       web.1     nginx:latest   manager1   Running         Running 1 minute ago
y3c4d...       web.2     nginx:latest   worker1    Running         Running 1 minute ago
z5e6f...       web.3     nginx:latest   worker2    Running         Running 1 minute ago
```

> Swarm a automatiquement équilibré la charge en plaçant 1 conteneur sur chaque machine !

### 3. Vérifier directement sur un nœud ouvrier

Connectez-vous sur `worker1` et faites :

```bash
docker ps
```

Vous verrez le conteneur physique `web.2....` qui tourne localement.

---

## 7. Étape 5 : Mise à l'échelle (`scale`) et Résilience (Self-Healing)

### A. Scaler le service à 5 répliques

Depuis le Manager, augmentez la puissance de votre service :

```bash
docker service scale web=5
```

Vérifiez immédiatement :

```bash
docker service ps web
```

Swarm a créé instantanément 2 nouvelles répliques et les a distribuées sur les nœuds les moins chargés.

### B. Démonstration de l'auto-réparation (Self-Healing)

C'est le moment fort de votre démonstration pour le jury !

1. Allez sur `worker1`.
2. Tuez brutalement le conteneur Nginx avec `docker rm -f <ID_CONTENEUR>`.
3. Retournez sur le **Manager** et tapez `docker service ps web`.
4. **Constat :** Swarm a détecté la panne en quelques fractions de seconde et a recréé automatiquement un nouveau conteneur pour respecter l'état désiré (toujours 5 répliques) !

---

## 8. Tableau récapitulatif des commandes indispensables

| Rôle | Commande | Description |
| :---------------- | :--------------------------------------------------------------- | :---------------------------------------------------- |
| **Manager** | `docker swarm init --advertise-addr <IP>` | Initialise le cluster Swarm |
| **Manager** | `docker swarm join-token worker` | Affiche la commande/token pour ajouter un worker |
| **Manager** | `docker node ls` | Liste tous les serveurs du cluster |
| **Worker** | `docker swarm join --token <T> <IP>:2377` | Raccorde la machine au cluster |
| **Manager** | `docker service create --name web --replicas 3 -p 80:80 nginx` | Crée un service avec 3 répliques |
| **Manager** | `docker service ls` | Liste les services du cluster |
| **Manager** | `docker service ps web` | Montre l'emplacement exact de chaque tâche/réplique |
| **Manager** | `docker service scale web=5` | Monte le service à 5 répliques |
| **Manager** | `docker service rm web` | Supprime le service |
| **Nœud** | `docker swarm leave` | Quitte le cluster (ajouter `-f` si manager) |
