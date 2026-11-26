# Cours Complet : Docker, Docker Compose & Docker Swarm (Master 1 SI)

**Support de Cours Officiel Enrichi — Synthèse Intégrale des Supports Magistraux**  
**Niveau :** Master 1 — Systèmes d'Information & DevOps  
**Établissement :** CFA INSTA Paris  
**Enseignant Référent :** François Cardenas-Castro (*www.kontract.fr*)  
**Sources Pédagogiques :**  
* `cours_docker_1_intro.pdf` (40 diapositives — Introduction, Architecture, Réseaux, Volumes, Dockerfile, Inspection & TP)  
* `cours_docker_3_compose.pdf` (31 diapositives — Services, WordPress/MySQL/PhpMyAdmin, `.env`, Secrets, Healthcheck, Scaling, Profiles, Multifichiers & Homelab)  
* `cours_docker_3_swarm.pdf` (19 diapositives — Cluster Manager/Workers, Services, Tasks, Stacks, Réseau Overlay, Update/Rollback & Portainer)  
**Dernière mise à jour :** Novembre 2026

---

> [!NOTE]
> **Objet Pédagogique :** Ce manuel reprend fidèlement l'intégralité du programme dispensé en cours (les 90 diapositives des trois supports officiels), enrichi d'explications détaillées, de schémas d'architecture, des corrigés complets des travaux pratiques (Apache, MySQL persistant, WordPress + PhpMyAdmin sécurisé par secrets, Cluster Swarm + Redis + Portainer) et d'annales d'évaluation Master SI.

---

## 📑 Sommaire Général du Cours

* [Partie 1 : Introduction à Docker & Conteneurisation (`cours_docker_1_intro.pdf`)](#partie-1--introduction-à-docker--conteneurisation)
  * [1.1 Virtualisation vs Conteneurisation](#11-virtualisation-vs-conteneurisation)
  * [1.2 Docker en bref : Origine, Utilité & Architecture](#12-docker-en-bref--origine-utilité--architecture)
  * [1.3 Composants Clés, Docker Desktop & Configuration `daemon.json`](#13-composants-clés-docker-desktop--configuration-daemonjson)
  * [1.4 Premières Commandes, Cycle de Vie & Ports](#14-premières-commandes-cycle-de-vie--ports)
  * [1.5 Persistance des Données : Volumes & Bind Mounts](#15-persistance-des-données--volumes--bind-mounts)
  * [1.6 Réseaux dans Docker (`bridge`, `host`, `none`, `macvlan`, `ipvlan`, `overlay`)](#16-réseaux-dans-docker-bridge-host-none-macvlan-ipvlan-overlay)
  * [1.7 Images & `Dockerfile` (Instructions, Cache & Multi-Stage Builds)](#17-images--dockerfile-instructions-cache--multi-stage-builds)
  * [1.8 Inspection, `stats`, Limitation des Ressources & `logs`](#18-inspection-stats-limitation-des-ressources--logs)
  * [1.9 Corrigés des TP du Module 1 (TP1 Apache & TP2 MySQL Persistant)](#19-corrigés-des-tp-du-module-1-tp1-apache--tp2-mysql-persistant)
* [Partie 2 : Docker Compose (`cours_docker_3_compose.pdf`)](#partie-2--docker-compose)
  * [2.1 Principes de Docker Compose & Format YAML](#21-principes-de-docker-compose--format-yaml)
  * [2.2 Les 3 Concepts Clés : Services, Réseaux, Volumes (`volume`, `bind`, `tmpfs`)](#22-les-3-concepts-clés--services-réseaux-volumes)
  * [2.3 TP1 — Stack WordPress + MySQL](#23-tp1--stack-wordpress--mysql)
  * [2.4 Sécuriser la Configuration : `.env` et `secrets` (`_FILE`)](#24-sécuriser-la-configuration--env-et-secrets-_file)
  * [2.5 Dépendances (`depends_on`), `healthcheck` & Politiques de Redémarrage](#25-dépendances-depends_on-healthcheck--politiques-de-redémarrage)
  * [2.6 TP2 — PhpMyAdmin, `profiles` & Scaling (`replicas` / `--scale`)](#26-tp2--phpmyadmin-profiles--scaling)
  * [2.7 Configurations Multi-Environnements (`include`, `merge`, `extends`)](#27-configurations-multi-environnements-include-merge-extends)
  * [2.8 TP3 — Architecture Projet Homelab](#28-tp3--architecture-projet-homelab)
* [Partie 3 : Docker Swarm & Orchestration (`cours_docker_3_swarm.pdf`)](#partie-3--docker-swarm--orchestration)
  * [3.1 Pourquoi Orchestrer ? & Introduction à Docker Swarm](#31-pourquoi-orchestrer--introduction-à-docker-swarm)
  * [3.2 Concepts Fondamentaux (Manager, Workers, Nodes, Services, Tasks, Stacks, Overlay)](#32-concepts-fondamentaux)
  * [3.3 TP1 — Créer un Cluster Swarm (3 VMs) & Déployer un Service](#33-tp1--créer-un-cluster-swarm--déployer-un-service)
  * [3.4 TP2 — Déployer une Stack sur Réseau Overlay & Tester le DNS](#34-tp2--déployer-une-stack-sur-réseau-overlay--tester-le-dns)
  * [3.5 TP3 à TP6 — Volumes, Rolling Updates, Rollback, Surveillance & Portainer](#35-tp3-à-tp6--volumes-mises-à-jour-rollback-surveillance--portainer)
  * [3.6 Passerelle : De Docker Swarm vers Kubernetes](#36-passerelle--de-docker-swarm-vers-kubernetes)
* [Partie 4 : Sécurité, Dépannage, Antisèche & Examens Master SI](#partie-4--sécurité-dépannage-antisèche--examens-master-si)
  * [4.1 Bonnes Pratiques DevSecOps & Codes de Sortie (`Exit Codes`)](#41-bonnes-pratiques-devsecops--codes-de-sortie-exit-codes)
  * [4.2 Antisèche Globale (Intro + Compose + Swarm)](#42-antisèche-globale-intro--compose--swarm)
  * [4.3 QCM & Cas Pratiques d'Examen (Corrigés)](#43-qcm--cas-pratiques-dexamen-corrigés)

---

## Partie 1 : Introduction à Docker & Conteneurisation
*(Source : `cours_docker_1_intro.pdf` — Slides 1 à 40)*

### 1.1 Virtualisation vs Conteneurisation

#### Qu'est-ce que la virtualisation ? (*Slides 3–4*)
La virtualisation consiste à créer plusieurs **machines virtuelles (VM)** sur une seule machine physique grâce à un **hyperviseur**, logiciel chargé de créer, isoler et allouer les ressources matérielles (CPU, RAM, disque) à chaque VM. Chaque VM fonctionne comme un ordinateur indépendant embarquant **son propre système d'exploitation complet (OS invité)** et ses applications.

On distingue **2 types d'hyperviseurs** :
* **Type 1 (« Bare Metal ») :** Fonctionne directement sur le matériel physique sans OS hôte intermédiaire (ex : VMware ESXi, Proxmox/KVM, Microsoft Hyper-V). Utilisé en datacenter.
* **Type 2 (« Hosted ») :** S'exécute comme une application sur un système d'exploitation hôte (ex : VirtualBox, VMware Workstation, UTM). Utilisé sur poste de travail.

#### Qu'est-ce que la conteneurisation ? (*Slide 5*)
La conteneurisation permet d'exécuter des **conteneurs**, c'est-à-dire un **groupe de processus qui partagent le même noyau de l'OS hôte**, tout en étant isolés les uns des autres sur trois axes :
1. **Les processus** (*PID namespace*)
2. **Le réseau** (*Network namespace*)
3. **Le système de fichiers** (*Mount namespace*)

> [!NOTE]
> **Et sous Windows / macOS ?** La conteneurisation vient historiquement du monde Linux (namespaces, cgroups). Aujourd'hui, Windows exécute des conteneurs Linux nativement grâce à **WSL2** (*Windows Subsystem for Linux*), qui fournit un véritable noyau Linux léger en arrière-plan.

#### Tableau Comparatif : Machine Virtuelle vs Conteneur Docker (*Slide 6*)

| Critère | Machine Virtuelle (VM) | Conteneur Docker |
| :--- | :--- | :--- |
| **Démarrage** | **Minutes** (démarrage complet de l'OS) | **Secondes** (simple processus isolé) |
| **Taille** | **X Go** (OS complet + applications) | **X Mo** (application + dépendances uniquement) |
| **Isolation** | **Complète** (noyau et matériel virtualisés) | **Processus, fichiers, réseau** (noyau partagé) |
| **Ressources** | **Allouées en bloc** (statiques) | **Partagées dynamiquement** (moins gourmandes) |
| **Densité** | **10–20 VM** par serveur physique | **Des centaines de conteneurs** par serveur |

```mermaid
flowchart LR
    subgraph VM["Virtualisation (Machines Virtuelles)"]
        direction TB
        VA["App 1 + Libs"] --> VOA["OS Invité 1"]
        VB["App 2 + Libs"] --> VOB["OS Invité 2"]
        VOA --> HYP["Hyperviseur (Type 1 / Type 2)"]
        VOB --> HYP
        HYP --> HW1["Matériel Physique"]
    end
    subgraph CONT["Conteneurisation (Docker)"]
        direction TB
        CA["App 1 + Libs"] --> DE["Docker Engine"]
        CB["App 2 + Libs"] --> DE
        DE --> OSK["Noyau OS Hôte (Linux / WSL2)"]
        OSK --> HW2["Matériel Physique"]
    end
```

---

### 1.2 Docker en bref : Origine, Utilité & Architecture

#### Docker en bref (*Slide 7*)
* Plateforme logicielle et bibliothèque permettant d'empaqueter et d'exécuter des applications dans des conteneurs.
* Développé par **Solomon Hykes** pour un projet interne de **dotCloud** (entreprise **française** proposant un PaaS).
* Publié en **open source en 2013** et développé en langage **Go**.

#### À quoi sert Docker ? (*Slide 8*)
* Regrouper et exécuter une application de manière isolée dans un conteneur.
* Partager des configurations d'environnement de travail identiques entre développeurs.
* Pousser les applications rapidement en environnements de test / CI-CD.
* Offrir une **alternative légère, viable et rentable** face aux machines virtuelles.
* Exécuter des environnements temporaires, des **microservices**, et garantir la **portabilité**.

#### Architecture Client-Serveur (*Slides 9–10*)
Docker repose sur une architecture **client-serveur** :
* Le **Docker Client (`docker`)** envoie les commandes via une **API REST** (socket UNIX/Windows ou interface réseau TCP).
* Le **Docker Daemon (`dockerd`)** reçoit ces requêtes et effectue le travail réel (construction d'images, exécution des conteneurs, gestion des réseaux et volumes).
* Le client et le démon peuvent tourner sur la même machine ou à distance. **Docker Compose** est lui aussi un client de l'API Docker.

```mermaid
flowchart LR
    CLI["Docker CLI (docker / docker compose)"] -->|"API REST (Socket / TCP)"| DAEMON["Docker Daemon (dockerd)"]
    DAEMON --> IMG["Images (OverlayFS)"]
    DAEMON --> CONT["Conteneurs (containerd + runc)"]
    DAEMON <-->|"pull / push"| HUB["Docker Hub / Registre"]
```

---

### 1.3 Composants Clés, Docker Desktop & Configuration `daemon.json`

#### Les composants Docker (*Slides 11–14*)
* **Docker Engine :** Cœur de la plateforme composé du démon (`dockerd`) et du client CLI (`docker`), appuyé sur `containerd` et `runc`.
* **Docker Images :** Archives immuables en couches contenant tout ce dont l'application a besoin pour tourner (code, bibliothèques, dépendances).
* **Docker Hub :** Registre public (et privé) permettant de stocker, partager et télécharger des images officielles (`nginx`, `mysql`, `ubuntu`, `wordpress`...).
* **Docker Desktop :** Interface graphique tout-en-un pour Windows/macOS/Linux intégrant Engine, Compose, WSL2/VM et gestion des conteneurs/volumes.
* **Docker Swarm :** Orchestrateur natif intégré à Docker pour piloter des clusters de machines (*voir Partie 3*).

#### Configuration du démon : `daemon.json` (*Slide 26*)
Le comportement global du démon Docker (registres privés non-TLS, pilote de logs, plage IP, DNS, limite de stockage) se configure dans un fichier JSON :

| Système d'exploitation | Chemin du fichier `daemon.json` |
| :--- | :--- |
| **Linux** | `/etc/docker/daemon.json` |
| **Windows** | `C:\ProgramData\docker\config\daemon.json` |
| **macOS** | `~/.docker/daemon.json` |

---

### 1.4 Premières Commandes, Cycle de Vie & Ports

#### Premiers pas et commandes de base (*Slides 15–19, 23, 31–32*)

```bash
# Tester l'installation
docker run hello-world

# Lancer Nginx au premier plan vs en arrière-plan (-d) avec publication de port (-p)
docker run nginx:latest
docker run -d --name mon-nginx -p 8080:80 nginx:latest
```

| Commande | Effet |
| :--- | :--- |
| `docker ps` | Lister les conteneurs en cours d'exécution |
| `docker ps -a` | Lister **tous** les conteneurs (actifs + stoppés) |
| `docker images` | Lister les images présentes localement |
| `docker pull <image>` | Télécharger une image sans l'exécuter |
| `docker stop <id>` | Arrêter **normalement** un conteneur (`SIGTERM`, puis `SIGKILL` après 10s) |
| `docker start <id>` | Redémarrer un conteneur arrêté |
| `docker kill <id>` | Arrêter **brutalement** un conteneur (`SIGKILL` immédiat) |
| `docker rm <id>` | Supprimer un conteneur (ajouter `-f` s'il tourne encore) |
| `docker rmi <id>` | Supprimer une image (aucun conteneur ne doit l'utiliser) |
| `docker exec -it <id> bash` | Entrer en shell interactif dans un conteneur actif (`sh` sur Alpine) |
| `docker top <id>` | Lister les processus tournant à l'intérieur d'un conteneur |
| `docker cp <id>:/src /dest` | Copier des fichiers entre un conteneur et l'hôte |

#### Colonnes affichées par `docker ps` (*Slide 31*)
* `CONTAINER ID` : Identifiant unique du conteneur.
* `IMAGE` : Image utilisée pour créer le conteneur.
* `COMMAND` : Commande de démarrage exécutée (`CMD` ou `ENTRYPOINT`).
* `CREATED` : Âge du conteneur.
* `STATUS` : État actuel (`Up ...`, `Exited (0) ...`).
* `PORTS` : Ports exposés et mappage éventuel vers l'hôte (`0.0.0.0:8080->80/tcp`).
* `NAMES` : Nom attribué (via `--name` ou généré aléatoirement).

> [!IMPORTANT]
> **Règle des ports `-p <port_hôte>:<port_conteneur>` :** Écrire `-p 8080` seul ne redirige pas vers le port `80` de Nginx ! Il faut impérativement écrire **`-p 8080:80`**.

---

### 1.5 Persistance des Données : Volumes & Bind Mounts

Un conteneur est par nature **stateless (éphémère)** : toutes les modifications effectuées dans sa couche interne disparaissent dès sa suppression (`docker rm`). (*Slide 20*)

#### 1. Les Volumes nommés (gérés par Docker)
```bash
docker volume create Cours23112026
docker volume ls
docker run -it --rm -v Cours23112026:/data ubuntu bash
```
* Stockés dans `/var/lib/docker/volumes/` (gérés par Docker, portables, recommandés pour les BDD).

#### 2. Les Bind Mounts (lien direct vers un dossier de l'hôte — *Slides 21–22*)
Associe un chemin précis de votre machine hôte à un répertoire dans le conteneur : permet de modifier du code/HTML sur votre PC et de voir le résultat immédiatement dans le conteneur.

```bash
# Sous Linux / macOS :
docker run -d -p 8080:80 -v "$PWD/www/:/usr/share/nginx/html" nginx:latest

# Sous Windows PowerShell (toujours mettre des guillemets si le chemin a des espaces !) :
docker run -d --name site-nginx -p 8080:80 -v "${PWD}:/usr/share/nginx/html:ro" nginx:alpine
```

---

### 1.6 Réseaux dans Docker (`bridge`, `host`, `none`, `macvlan`, `ipvlan`, `overlay`)
*(Slides 24–25)*

```bash
docker network ls
```

| Pilote (`Driver`) | Fonctionnement | Caractéristiques & Usage |
| :--- | :--- | :--- |
| **`bridge`** *(défaut)* | Réseau virtuel isolé interne sur l'hôte avec **NAT** vers l'extérieur. | Standard mono-hôte. Les réseaux `bridge` personnalisés (`docker network create`) offrent la résolution **DNS par nom** entre conteneurs. |
| **`host`** | Le conteneur partage directement la pile réseau de l'hôte (`--network host`). | Pas d'IP Docker distincte, pas de NAT, accès direct aux ports de l'hôte (Linux uniquement). |
| **`none`** | Désactive toute connectivité réseau (`--network none`). | Pas d'IP, pas de route (traitements isolés / sécurité stricte). |
| **`macvlan`** | Attribue au conteneur une **adresse MAC et IP propre** sur le réseau physique LAN. | Le conteneur apparaît comme une machine physique distincte sur le réseau d'entreprise. |
| **`ipvlan`** | Proche de `macvlan`, mais **sans créer d'adresse MAC** par conteneur. | **L2** (même sous-réseau) ou **L3** (routage entre sous-réseaux). Contourne les limites de switchs bloquant le multi-MAC. |
| **`overlay`** | Réseau virtuel distribué reliant des conteneurs situés sur **plusieurs machines** différentes. | Utilisé avec **Docker Swarm** (`docker network create -d overlay mon_overlay`). |

#### Exemples de création tirés du cours (*Slide 25*) :
```bash
# Macvlan
docker network create -d macvlan \
  --subnet=192.168.1.0/24 \
  --gateway=192.168.1.1 \
  -o parent=eth0 \
  mon_macvlan

# IPvlan L2
docker network create -d ipvlan \
  --subnet=192.168.1.0/24 \
  -o parent=eth0 \
  -o ipvlan-mode=l2 \
  mon_ipvlan_l2

# Overlay (Swarm)
docker network create -d overlay mon_overlay
```

---

### 1.7 Images & `Dockerfile` (Instructions, Cache & Multi-Stage Builds)
*(Slides 27–30)*

Un **`Dockerfile`** est la recette texte qui transforme votre code source et vos dépendances en une **image Docker** via `docker build -t nom-image:tag .`.

#### Exemple officiel du cours (*Slide 29*) :
```dockerfile
# Utiliser l'image de base Nginx
FROM nginx:1.27-alpine
# Copier le fichier index.html dans le répertoire du serveur web
COPY index.html /usr/share/nginx/html/index.html
```
Construction et exécution :
```bash
docker build -t mon-premier-serveur-web .
docker run -d -p 80:80 mon-premier-serveur-web
```

#### Instructions essentielles du `Dockerfile` (*Slide 30*)

| Instruction | Effet | Bonne pratique |
| :--- | :--- | :--- |
| **`FROM`** | Image parente de départ | Épingler une version (`python:3.12-slim`), éviter `:latest`. |
| **`WORKDIR`** | Change le répertoire de travail courant | Remplace `RUN cd ...`. |
| **`COPY`** | Copie des fichiers locaux dans l'image | Préférer à `ADD` ; copier d'abord `requirements.txt` / `package.json` pour préserver le **cache**. |
| **`RUN`** | Exécute une commande lors de la construction (*build*) | Chaîner avec `&&` et nettoyer les caches dans la même couche. |
| **`ENV`** | Définit une variable d'environnement persistante | Ne jamais y stocker de mots de passe en clair. |
| **`VOLUME`** | Déclare un point de montage de persistance | Ex : `/var/lib/mysql`. |
| **`EXPOSE`** | Indique le port écouté par le conteneur | Pure documentation (nécessite `-p` pour publier sur l'hôte). |
| **`CMD`** | Commande (ou arguments) par défaut au démarrage | Préférer la forme JSON `["exec", "arg"]` pour recevoir `SIGTERM`. |
| **`ENTRYPOINT`** | Exécutable fixe lancé au démarrage du conteneur | Se combine avec `CMD` (qui fournit les arguments par défaut). |

> [!TIP]
> **Optimisation avancée (`.dockerignore` & Multi-Stage Build) :** Placez un `.dockerignore` (`.git`, `.env`, `node_modules`) à côté du `Dockerfile`, et utilisez plusieurs `FROM ... AS builder` / `FROM ... AS runtime` pour ne copier que le résultat compilé dans l'image finale (réduction de taille jusqu'à 90 % + réduction des failles CVE).

---

### 1.8 Inspection, `stats`, Limitation des Ressources & `logs`
*(Slides 33–37)*

#### Inspection JSON (`docker inspect`) (*Slide 33*)
```bash
docker inspect <containerID>
```
Sections clés retournées :
* **`State`** : État (`running`, `exited`), PID principal, `ExitCode`, `OOMKilled`, derniers événements.
* **`Image`** : Empreinte SHA256 exacte de l'image.
* **`NetworkSettings`** : Adresse IP interne, passerelle, ports mappés.
* **`HostConfig`** : Politique de redémarrage, limites CPU/RAM, driver de logs.
* **`Mounts`** : Liste des volumes et bind mounts rattachés.
* **`Cmd` & `Entrypoint`** : Commande exacte lancée au démarrage.

#### Surveillance en temps réel (`docker stats`) (*Slide 34*)
`docker stats [containerID]` affiche en continu :
* `CPU %` (utilisation processeur)
* `MEM USAGE / LIMIT` (mémoire vive consommée / plafond)
* `NET I/O` (données réseau reçues et envoyées)
* `BLOCK I/O` (lectures/écritures disque)
* `PIDS` (nombre de processus actifs dans le conteneur)

#### Limitation des ressources (*Slide 35*)
Pour éviter qu'un conteneur ne sature toute la RAM ou tout le CPU du serveur hôte :
```bash
docker run -d -p 80:80 --cpus="0.5" mon-premier-serveur-web
docker run -d -p 80:80 --memory="512m" mon-premier-serveur-web
docker run -d -p 80:80 --pids-limit 50 mon-premier-serveur-web
```

#### Gestion des journaux (`docker logs`) (*Slides 36–37*)
```bash
docker logs a75dcb4d5420
docker logs -f --tail 100 --since 10m a75dcb4d5420
```
* `-f` : suit les logs en direct (*follow*)
* `--tail 100` : affiche uniquement les 100 dernières lignes
* `--since` : filtre depuis une date/durée donnée

---

### 1.9 Corrigés des TP du Module 1 (TP1 Apache & TP2 MySQL Persistant)
*(Slides 38–40)*

#### TP1 : Créer un serveur web Apache accessible sur le réseau local
1. Créer `index.html` :
   ```html
   <!DOCTYPE html>
   <html lang="fr">
   <head><meta charset="UTF-8"><title>TP1 Apache Docker</title></head>
   <body><h1>Serveur Apache conteneurisé — Master 1 SI</h1></body>
   </html>
   ```
2. Créer `Dockerfile` :
   ```dockerfile
   FROM httpd:2.4-alpine
   COPY index.html /usr/local/apache2/htdocs/index.html
   EXPOSE 80
   ```
3. Construire et lancer (port `80` exposé sur `0.0.0.0:80` pour que les autres participants accèdent via `http://<TON_IP>` ou `8080:80`) :
   ```bash
   docker build -t mon-apache:1.0 .
   docker run -d --name tp1-apache -p 80:80 mon-apache:1.0
   ```

#### TP2 : Conteneur MySQL avec script SQL initial et persistance
1. Créer `init.sql` (exécuté automatiquement au premier démarrage dans `/docker-entrypoint-initdb.d/`) :
   ```sql
   CREATE DATABASE IF NOT EXISTS ecole;
   USE ecole;
   CREATE TABLE IF NOT EXISTS etudiants (id INT AUTO_INCREMENT PRIMARY KEY, nom VARCHAR(100));
   INSERT INTO etudiants (nom) VALUES ('Alice'), ('Bob');
   ```
2. Créer `Dockerfile` :
   ```dockerfile
   FROM mysql:8.0
   ENV MYSQL_ROOT_PASSWORD=secret_tp
   COPY init.sql /docker-entrypoint-initdb.d/init.sql
   EXPOSE 3306
   ```
3. Construire et lancer avec un **volume nommé** pour que les `INSERT` survivent à l'arrêt et même à la recréation du conteneur :
   ```bash
   docker build -t mon-mysql-tp:1.0 .
   docker volume create mysql_tp_data
   docker run -d --name tp2-mysql -p 3306:3306 -v mysql_tp_data:/var/lib/mysql mon-mysql-tp:1.0
   ```
4. Tester la persistance :
   ```bash
   docker exec -it tp2-mysql mysql -u root -psecret_tp -e "INSERT INTO ecole.etudiants (nom) VALUES ('Charlie'); SELECT * FROM ecole.etudiants;"
   docker stop tp2-mysql && docker start tp2-mysql
   docker exec -it tp2-mysql mysql -u root -psecret_tp -e "SELECT * FROM ecole.etudiants;"
   ```

---

## Partie 2 : Docker Compose
*(Source : `cours_docker_3_compose.pdf` — Slides 1 à 31)*

### 2.1 Principes de Docker Compose & Format YAML
*(Slide 3)*

**Docker Compose** permet de décrire et de lancer une application **multi-conteneurs** en **une seule commande** (`docker compose up -d`) à partir d'un fichier déclaratif **YAML** (*YAML Ain't Markup Language*), versionnable dans Git et facile à partager.

* **Noms de fichiers reconnus (par ordre de priorité) :**
  * `compose.yaml` *(recommandé, spécification Compose V2 — 2021)*
  * `compose.yml`
  * `docker-compose.yaml`
  * `docker-compose.yml` *(historique V1 — 2013, toujours supporté)*
* **Vérifier la version installée :** `docker compose version` *(attention : la commande V1 avec tiret `docker-compose` est obsolète, utilisez `docker compose`)*.

---

### 2.2 Les 3 Concepts Clés : Services, Réseaux, Volumes
*(Slides 4–6)*

1. **Services (`services:`) :** Chaque service correspond à la « recette » d'un conteneur (image ou `build`, ports, variables d'environnement, volumes, dépendances `depends_on`, ressources, politique `restart`).
2. **Réseaux (`networks:`) :** Docker Compose crée automatiquement un réseau virtuel isolé pour le projet. Grâce à la **résolution DNS dynamique**, un service joint un autre service directement **par son nom** (ex : WordPress contacte l'hôte `mysql`).
3. **Volumes (`volumes:`) :** Découplent la persistance des données du cycle de vie éphémère des conteneurs (*Slide 6*) :

| Type | Description | Usage typique | Exemple |
| :--- | :--- | :--- | :--- |
| **Volume nommé** | Données gérées par Docker sur l'hôte | Bases de données, fichiers persistants | `db_data:/var/lib/mysql` |
| **Bind mount** | Lien direct avec un dossier de l'hôte (modification simultanée) | Code source, fichiers de config | `./src:/app` |
| **`tmpfs`** | Stockage directement en **mémoire vive (RAM)** (volatil) | Données temporaires et/ou sensibles | `type: tmpfs, target: /tmp` |

---

### 2.3 TP1 — Stack WordPress + MySQL
*(Slides 7–10)*

```yaml
services:
  wordpress:
    image: wordpress:latest
    ports:
      - "8080:80"
    environment:
      WORDPRESS_DB_HOST: mysql
      WORDPRESS_DB_USER: wordpress
      WORDPRESS_DB_PASSWORD: wordpress_password
      WORDPRESS_DB_NAME: wordpress
    depends_on:
      - mysql
    restart: unless-stopped

  mysql:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wordpress
      MYSQL_PASSWORD: wordpress_password
      MYSQL_ROOT_PASSWORD: root_secret_password
    volumes:
      - db_data:/var/lib/mysql
    restart: unless-stopped

volumes:
  db_data:
```
Commandes du TP :
```bash
docker compose up -d
docker ps
docker compose logs -f wordpress
```
Puis accéder à `http://localhost:8080`.

---

### 2.4 Sécuriser la Configuration : `.env` et `secrets` (`_FILE`)
*(Slides 11–14)*

#### Étape 1 : Sortir les mots de passe dans un fichier `.env` (*Slides 11–12*)
Écrire les mots de passe en clair dans `compose.yaml` est dangereux si le fichier est poussé sur Git, et peu souple en multi-environnement. On utilise donc un fichier `.env` (à ajouter impérativement au `.gitignore` !) :
```ini
# .env
MYSQL_ROOT_PASSWORD=super_secret_root
MYSQL_PASSWORD=wordpress_password
WORDPRESS_DB_PASSWORD=wordpress_password
```
Dans `compose.yaml`, on référence ces variables via `${NOM_VAR}`.

> [!WARNING]
> **Limite des variables d'environnement (`Slide 12–13`) :** Même avec un fichier `.env`, les variables injectées dans `environment:` restent lisibles en clair avec `docker inspect <conteneur_mysql> | grep "password"` ou parfois dans les logs !

#### Étape 2 : Utiliser les `secrets:` et la convention `_FILE` (*Slides 13–14*)
Un **secret** est monté dans le conteneur sous forme de **fichier en lecture seule** dans `/run/secrets/<nom_secret>` (Linux) ou `C:\ProgramData\Docker\secrets` (Windows), accessible uniquement aux services autorisés.

1. Créer un dossier `.secrets/` contenant `mysql_root_password.txt` et `mysql_password.txt`.
2. Adapter `compose.yaml` avec la convention **`_FILE`** supportée par les images officielles (`mysql`, `wordpress`, `postgres`, `phpmyadmin`) :

```yaml
services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wordpress
      MYSQL_ROOT_PASSWORD_FILE: /run/secrets/mysql_root_password
      MYSQL_PASSWORD_FILE: /run/secrets/mysql_password
    volumes:
      - db_data:/var/lib/mysql
    restart: unless-stopped
    secrets:
      - mysql_root_password
      - mysql_password

volumes:
  db_data:

secrets:
  mysql_root_password:
    file: ./.secrets/mysql_root_password.txt
  mysql_password:
    file: ./.secrets/mysql_password.txt
```

---

### 2.5 Dépendances (`depends_on`), `healthcheck` & Politiques de Redémarrage
*(Slides 15–18, 23)*

#### Le piège de `depends_on` seul (*Slides 15–16*)
La directive `depends_on: [mysql]` garantit que le conteneur `mysql` **démarre avant** `wordpress`, mais **pas que le serveur MySQL soit prêt à accepter des connexions** (si MySQL met 20s à s'initialiser, `wordpress` échoue à la connexion).

#### La solution : `healthcheck` + `condition: service_healthy` (*Slides 17–18*)
```yaml
services:
  wordpress:
    image: wordpress:latest
    depends_on:
      mysql:
        condition: service_healthy
    # ...

  mysql:
    image: mysql:8.0
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5
    # ...
```

#### Politiques de redémarrage (`restart:`) (*Slide 23*)

| Politique | Comportement |
| :--- | :--- |
| **`no`** | Ne redémarre jamais automatiquement |
| **`always`** | Redémarre systématiquement, même après un arrêt manuel (`docker stop`) ou reboot hôte |
| **`unless-stopped`** | Redémarre automatiquement, **sauf** si arrêté manuellement |
| **`on-failure`** | Redémarre uniquement si le conteneur s'est arrêté avec un code d'erreur (`!= 0`) |

---

### 2.6 TP2 — PhpMyAdmin, `profiles` & Scaling
*(Slides 19–22, 24–25)*

#### Ajouter PhpMyAdmin avec profil `debug` (*Slides 19–20, 24–25*)
Les **profils (`profiles:`)** permettent de déclarer des services optionnels (debug, admin, monitoring) qui ne démarrent pas par défaut lors d'un simple `docker compose up -d`.

```yaml
  phpmyadmin:
    image: phpmyadmin
    restart: unless-stopped
    profiles: ["debug"]
    ports:
      - "8081:80"
    environment:
      PMA_HOST: mysql
      PMA_USER: wordpress
      PMA_PASSWORD_FILE: /run/secrets/mysql_password
    secrets:
      - mysql_password
```
* Lancer sans PhpMyAdmin : `docker compose up -d`
* Lancer **avec** PhpMyAdmin : `docker compose --profile debug up -d`

#### Scaling (Mise à l'échelle horizontale locale) (*Slides 21–22*)
Pour lancer 3 instances d'un service web sans conflit de port hôte, on utilise une **plage de ports** (`8080-8082:80`) et `deploy.replicas` ou `--scale` :
```yaml
services:
  web:
    image: nginx:1-alpine
    deploy:
      replicas: 3
    ports:
      - "8080-8082:80"
    volumes:
      - ./html/:/usr/share/nginx/html
    restart: unless-stopped
```
Commande : `docker compose up -d --scale web=3` → crée `web-1` (8080), `web-2` (8081) et `web-3` (8082).

---

### 2.7 Configurations Multi-Environnements (`include`, `merge`, `extends`)
*(Slides 26–30)*

Docker Compose propose trois mécanismes pour découper et adapter des configurations selon les environnements (dev, staging, prod) :

1. **`include:` (*Slide 27*) :** Importe un autre fichier YAML complet dans le fichier principal :
   ```yaml
   include:
     - docker-compose.dev.yml
   services:
     wordpress:
       image: wordpress:latest
   ```
2. **Fusion (`merge`) via `-f` ou `compose.override.yml` (*Slides 28–29*) :**
   * `docker compose -f compose.yml -f compose.dev.yml up -d` fusionne les deux fichiers (le second complète ou surcharge les clés du premier, ex : ouvrir le port `3306:3306` de MySQL uniquement en dev).
   * Si un fichier s'appelle **`compose.override.yml`**, il est **fusionné automatiquement** lors d'un simple `docker compose up -d` (mais ignoré si on passe explicitement `-f compose.yml`).
3. **Héritage (`extends:`) (*Slide 30*) :** Permet à un service d'hériter des propriétés d'un service modèle défini dans un fichier partagé (`lib.yml`) :
   ```yaml
   # Dans compose.yml, sous le service souhaité :
   extends:
     file: lib.yml
     service: webservice
   ```

---

### 2.8 TP3 — Architecture Projet Homelab
*(Slide 31)*

Objectif du TP : concevoir un **homelab personnel multiservice** sécurisé et maintenable autour de Docker Compose :
* **Dashboard d'entrée :** `Homepage`, `Dashy`, `Homer` ou `Heimdall`.
* **Services applicatifs :** `Vaultwarden` (coffre-fort mots de passe), `n8n` (automatisation), `IT-Tools`, `BentoPDF`, `Pi-hole` (DNS bloqueur pub), `Jellyfin`, `Wiki.js`, `Draw.io`, `code-server` (VS Code web), `WireGuard`, `Open WebUI`, `Anytype`.
* **Aller plus loin (critères d'évaluation — sécurité, performance, choix techniques) :**
  * **Reverse Proxy HTTPS :** `Traefik` ou `Nginx` (+ réseau `internal: true` pour les BDD).
  * **Authentification centralisée (SSO / 2FA) :** `Authelia` ou `Tinyauth`.
  * **Monitoring & Alerting :** `Uptime Kuma` + `Prometheus` + `Grafana`.

---

## Partie 3 : Docker Swarm & Orchestration
*(Source : `cours_docker_3_swarm.pdf` — Slides 1 à 19, François Cardenas-Castro)*

### 3.1 Pourquoi Orchestrer ? & Introduction à Docker Swarm
*(Slides 2–3)*

Au-delà de quelques dizaines de conteneurs ou sur plusieurs serveurs physiques/VM, Docker seul ou Docker Compose ne suffit plus. Un **orchestrateur** permet :
* La **mise à l'échelle** sur un pool de ressources gérées globalement (start, stop, scaling).
* L'automatisation des **déploiements** et des **roll-backs** (retour arrière en cas de bug).
* La gestion des **liens réseau multi-hôtes** et de la haute disponibilité.

**Docker Swarm** est l'orchestrateur **intégré nativement** à Docker Engine : il transforme un groupe de machines exécutant Docker en un **cluster unique** piloté depuis une machine maître (**Manager**) qui répartit le travail sur des nœuds (**Workers**).

---

### 3.2 Concepts Fondamentaux
*(Slides 4–5)*

```mermaid
flowchart LR
    subgraph MGR["Swarm Manager"]
        SVC["Service : web (replicas: 3)"]
    end
    SVC -->|"Ordonnance Task 1"| N1["Node 1 : Task web.1 (nginx:latest)"]
    SVC -->|"Ordonnance Task 2"| N2["Node 2 : Task web.2 (nginx:latest)"]
    SVC -->|"Ordonnance Task 3"| N3["Node 3 : Task web.3 (nginx:latest)"]
```

* **Node (Nœud) :** Machine (VM ou serveur physique) membre du cluster (`Manager` qui gère l'état du cluster via Raft, ou `Worker` qui exécute les conteneurs).
* **Service :** Définition déclarative d'un groupe de conteneurs identiques (**replicas**). Dans Swarm, on déploie des **services**, pas des conteneurs isolés.
* **Task (Tâche) :** Unité d'exécution atomique correspondant à **une instance (conteneur)** d'un service sur un nœud.
* **Stack :** Ensemble de services liés décrits dans un fichier `compose.yaml` déployé sur le cluster.
* **Overlay :** Réseau virtuel chiffré (VXLAN) étendu sur tous les nœuds du cluster.

---

### 3.3 TP1 — Créer un Cluster Swarm & Déployer un Service
*(Slides 6–13)*

#### 1. Initialisation du cluster (sur 3 VMs Debian)
```bash
# Sur la VM Manager :
docker swarm init --advertise-addr <IP_MANAGER>

# Récupérer les jetons d'adhésion :
docker swarm join-token worker
docker swarm join-token manager

# Sur chaque VM Worker :
docker swarm join --token <TOKEN> <IP_MANAGER>:2377

# Vérifier les nœuds depuis le Manager :
docker node ls
```

#### 2. Déployer et mettre à l'échelle un service
```bash
# Créer un service Nginx avec 3 réplicas publié sur le port 80 (Routing Mesh)
docker service create --name web --replicas 3 -p 80:80 nginx

# Voir sur quels nœuds tournent les tâches :
docker service ps web

# Mettre à l'échelle à 5 réplicas instantanément :
docker service scale web=5
```
*(Grâce au **Routing Mesh** de Swarm, contacter le port `80` de n'importe quel nœud du cluster route la requête vers une tâche saine !)*

---

### 3.4 TP2 — Déployer une Stack sur Réseau Overlay & Tester le DNS
*(Slides 14–15)*

1. Créer un réseau overlay (ou le déclarer dans `compose.yaml`) :
   ```bash
   docker network create --driver overlay my_overlay_network
   ```
2. Écrire `compose.yaml` (notez `deploy.placement.constraints` et `attachable: true`) :
   ```yaml
   services:
     web:
       image: nginx
       deploy:
         replicas: 3
       ports:
         - "80:80"
       networks:
         - my_overlay_network

     redis:
       image: redis
       deploy:
         placement:
           constraints:
             - node.role == manager
       networks:
         - my_overlay_network

   networks:
     my_overlay_network:
       driver: overlay
       attachable: true
   ```
3. Déployer et inspecter la stack :
   ```bash
   docker stack deploy -c compose.yaml my_stack
   docker stack ls
   docker service ls
   docker stack ps my_stack
   ```
4. Tester la résolution DNS interne de `redis` depuis un conteneur temporaire (`attachable: true` permet à `docker run` de se brancher sur le réseau overlay) :
   ```bash
   docker run --rm -it --network my_stack_my_overlay_network alpine sh
   # Dans Alpine :
   apk add curl redis
   redis-cli -h redis ping   # Doit répondre : PONG
   ```

---

### 3.5 TP3 à TP6 — Volumes, Mises à Jour, Rollback, Surveillance & Portainer
*(Slides 16–19)*

#### TP3 : Partager un volume / dossier local dans une Stack (*Slide 16*)
```yaml
volumes:
  web_data:
    driver: local
    driver_opts:
      type: none
      device: /srv/web
      o: bind
```
*(Note : pour un vrai volume partagé entre plusieurs nœuds distants en production, on utilise un pilote réseau NFS/Ceph/GlusterFS ou un stockage cloud).*

#### TP4 : Mise à jour sans coupure & Rollback (*Slide 17*)
```bash
# Mettre à jour l'image du service progressivement :
docker service update --image nginx:1.23 my_stack_web

# Revenir instantanément à la version précédente en cas de problème :
docker service rollback my_stack_web
```

#### TP5 : Surveillance du cluster (*Slide 18*)
```bash
docker service logs my_stack_web --tail 50
docker stats $(docker ps -q)
docker service ps web_stack_web
```

#### TP6 : Déployer Portainer dans la stack (*Slide 19*)
**Portainer** fournit une interface Web d'administration pour visualiser les nœuds, stacks, services, volumes et logs du cluster Swarm (agent sur chaque nœud + serveur Portainer sur le manager avec montage du socket `/var/run/docker.sock` restreint au manager).

---

### 3.6 Passerelle : De Docker Swarm vers Kubernetes

Docker Swarm est idéal pour comprendre l'orchestration avec une courbe d'apprentissage douce. En entreprise à grande échelle, **Kubernetes (K8s)** s'est imposé comme le standard. Voici la correspondance directe :

| Concept Docker / Swarm | Équivalent Kubernetes |
| :--- | :--- |
| Conteneur / **Task** | **Pod** |
| **Service** (`replicas: 3`) | **`Deployment`** + **`ReplicaSet`** |
| Port publié / Routing Mesh | **`Service`** (`NodePort` / `LoadBalancer`) + **`Ingress`** |
| **Stack** (`compose.yaml`) | Manifestes YAML / Chart **Helm** |
| **Secret** / `.env` | **`Secret`** / **`ConfigMap`** |
| Contrainte `node.role == manager` | `nodeSelector` / `affinity` / `taints & tolerations` |

---

## Partie 4 : Sécurité, Dépannage, Antisèche & Examens Master SI

### 4.1 Bonnes Pratiques DevSecOps & Codes de Sortie (`Exit Codes`)

#### Les réflexes sécurité indispensables
1. **Ne jamais exécuter les conteneurs applicatifs en `root` :** déclarer `USER` dans le `Dockerfile`.
2. **Ne jamais stocker de mots de passe en clair** dans `Dockerfile` (`ENV`/`ARG`) ou `compose.yaml` : utiliser `.env` (hors Git) et mieux encore **`secrets:` + `_FILE`**.
3. **Épingler les tags d'images** (`mysql:8.0`, `nginx:1.27-alpine`) au lieu de `:latest` en production.
4. **Ne pas exposer les bases de données sur Internet :** en Compose/Swarm, les conteneurs communiquent par DNS sur un réseau interne sans publier `ports: "3306:3306"`.
5. **Limiter les ressources** (`--cpus`, `--memory`, `--pids-limit`) et activer `healthcheck`.

#### Codes de sortie (`Exit Codes`) les plus fréquents
| Code | Signification | Cause fréquente |
| :---: | :--- | :--- |
| **`0`** | Succès normal | Fin du batch ou service lancé en daemon au lieu du premier plan |
| **`1`** | Erreur applicative | Config manquante, exception → lire `docker logs` |
| **`125`** | Erreur `docker run` | Option invalide, conflit de nom |
| **`126`** | Non exécutable | Script sans `chmod +x` ou fins de ligne `CRLF` Windows |
| **`127`** | Commande introuvable | Exécutable absent du `$PATH` (ex : `bash` absent sur Alpine) |
| **`137`** | `SIGKILL` (`128+9`) | Dépassement mémoire (`OOMKilled: true`) ou timeout 10s après `docker stop` |
| **`143`** | `SIGTERM` (`128+15`) | Arrêt propre suite à `docker stop` |
| **`255`** | Arrêt brutal | Coupure brutale du démon/VM pendant l'exécution |

---

### 4.2 Antisèche Globale (Intro + Compose + Swarm)

```bash
# === INTRO & BASES ===
docker run -d --name web -p 8080:80 -v mon_vol:/data nginx:1.27-alpine
docker ps -a / docker images / docker rm -f <id> / docker rmi <id>
docker exec -it web sh
docker logs -f --tail 100 web
docker inspect web / docker stats / docker top web
docker build -t mon-app:1.0 .
docker system df / docker system prune

# === DOCKER COMPOSE V2 ===
docker compose up -d --build
docker compose --profile debug up -d
docker compose -f compose.yml -f compose.dev.yml up -d
docker compose up -d --scale web=3
docker compose ps / logs -f / exec mysql sh / down (-v pour purger volumes)

# === DOCKER SWARM ===
docker swarm init --advertise-addr <IP>
docker swarm join-token worker
docker node ls
docker service create --name web --replicas 3 -p 80:80 nginx
docker service scale web=5
docker stack deploy -c compose.yaml my_stack
docker stack ls / docker service ls / docker service ps my_stack_web
docker service update --image nginx:1.23 my_stack_web
docker service rollback my_stack_web
```

---

### 4.3 QCM & Cas Pratiques d'Examen (Corrigés)

#### QCM de Révision (12 Questions issues des 3 modules)

1. **Contrairement à une VM, qu'est-ce qu'un conteneur Docker partage avec la machine hôte ?**
   * A) La totalité de la RAM sans limite possible | B) Le noyau de l'OS | C) Un hyperviseur Type 1 | D) Le même port 80
2. **Où se trouve le fichier `daemon.json` sous Linux ?**
   * A) `/var/lib/docker/daemon.json` | B) `/etc/docker/daemon.json` | C) `/usr/share/docker.json` | D) `~/.docker/config.yml`
3. **Quel pilote réseau permet d'attribuer une adresse MAC et IP physique directe sur le LAN au conteneur ?**
   * A) `bridge` | B) `none` | C) `macvlan` | D) `overlay`
4. **Quelle différence distingue `ipvlan` de `macvlan` ?**
   * A) `ipvlan` ne crée pas de nouvelle adresse MAC par conteneur | B) `ipvlan` est réservé à Swarm | C) `ipvlan` coupe le réseau | D) Aucune
5. **Dans `docker run -p 8080:80 nginx`, que signifie `8080` ?**
   * A) Le port interne de Nginx | B) Le port exposé sur la machine hôte | C) La limite mémoire | D) Le PID du conteneur
6. **Pourquoi `depends_on: [mysql]` seul ne suffit-il pas toujours pour que WordPress démarre sans erreur ?**
   * A) Il ne crée pas de réseau | B) Il attend que le conteneur démarre, pas que MySQL soit prêt à répondre | C) Il supprime le volume | D) Il désactive `.env`
7. **Dans `compose.yaml`, où sont montés les `secrets` à l'intérieur d'un conteneur Linux ?**
   * A) `/etc/secrets/` | B) `/var/lib/docker/secrets/` | C) `/run/secrets/<nom>` | D) `/tmp/env`
8. **Quelle option permet de lancer des services optionnels (ex : `phpmyadmin`) uniquement à la demande ?**
   * A) `extends:` | B) `profiles:` + `--profile` | C) `replicas: 0` | D) `tmpfs:`
9. **Que fait automatiquement `compose.override.yml` lors d'un `docker compose up -d` sans `-f` ?**
   * A) Il est ignoré | B) Il remplace entièrement `compose.yaml` | C) Il est fusionné (`merge`) avec `compose.yaml` | D) Il déclenche une erreur YAML
10. **Dans Docker Swarm, comment appelle-t-on une instance (conteneur) d'un service placée sur un nœud ?**
    * A) Un Pod | B) Une Task (tâche) | C) Une Stack | D) Un Worker
11. **Quel driver réseau est indispensable pour relier des conteneurs répartis sur plusieurs nœuds Swarm ?**
    * A) `bridge` | B) `host` | C) `overlay` | D) `tmpfs`
12. **Quelle commande annule une mise à jour défaillante d'un service Swarm ?**
    * A) `docker service undo` | B) `docker service rollback <service>` | C) `docker stack revert` | D) `docker compose down`

> [!TIP]
> **Corrigé du QCM :** **1-B** | **2-B** | **3-C** | **4-A** | **5-B** | **6-B** | **7-C** | **8-B** | **9-C** | **10-B** | **11-C** | **12-B**

---

#### Cas Pratique d'Examen : Sécuriser & Fiabiliser un `compose.yaml` WordPress/MySQL

**Sujet :** Vous auditez un `compose.yaml` contenant :
- Mots de passe en clair dans `environment:`
- `wordpress` démarre avant que MySQL soit prêt (`depends_on: [mysql]` simple)
- `phpmyadmin` tourne en permanence sur le port 8081 alors qu'on ne l'utilise qu'en debug

**Corrigé attendu :**
1. Déplacer les mots de passe dans `.secrets/*.txt` et utiliser la directive top-level `secrets:` + variables `*_FILE` (`/run/secrets/...`).
2. Ajouter un `healthcheck:` sur `mysql` (`mysqladmin ping -h localhost`) et `condition: service_healthy` sous `depends_on:` dans `wordpress`.
3. Ajouter `profiles: ["debug"]` sur le service `phpmyadmin` afin qu'il ne démarre qu'avec `docker compose --profile debug up -d`.
