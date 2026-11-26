# Cours Simplifié : Docker, Compose & Swarm (L'Essentiel)

**Fiche de Révision Rapide — Master 1 SI (CFA INSTA)**  
**Basé sur les 3 supports officiels :** `cours_docker_1_intro.pdf` • `cours_docker_3_compose.pdf` • `cours_docker_3_swarm.pdf`  
*(Pour tous les détails, TP complets et annales, voir [COURS_COMPLET_DOCKER.md](./COURS_COMPLET_DOCKER.md).)*

---

## 1. Introduction & Bases Docker (`cours_docker_1_intro.pdf`)

### VM vs Conteneur
* **VM (Hyperviseur Type 1 Bare Metal / Type 2 Hosted) :** Embarque un **OS complet** → démarre en minutes, pèse plusieurs Go, 10–20 par serveur.
* **Conteneur Docker :** Partage le **noyau Linux** de l'hôte (ou via **WSL2** sous Windows) et isole processus, réseau et fichiers → démarre en **secondes**, pèse quelques **Mo**, centaines par serveur.
* **Architecture Client-Serveur :** Le CLI (`docker`) parle au Daemon (`dockerd`) via une **API REST** (configuré dans `daemon.json` : `/etc/docker/daemon.json` sous Linux, `C:\ProgramData\docker\config\daemon.json` sous Windows).

### Commandes Essentielles
```powershell
docker run -d --name mon-nginx -p 8080:80 nginx:1.27-alpine   # -d = arrière-plan, -p PC:conteneur
docker ps / docker ps -a                                       # Actifs / Tous (y compris arrêtés)
docker images                                                  # Images locales
docker exec -it mon-nginx sh                                   # Ouvrir un shell dans le conteneur
docker logs -f --tail 100 mon-nginx                            # Suivre les logs en direct
docker inspect mon-nginx                                       # Métadonnées JSON (State, Mounts, Network...)
docker stats                                                   # CPU, RAM, Net I/O, Block I/O, PIDS en direct
docker stop mon-nginx / docker kill mon-nginx                  # Arrêt propre (SIGTERM) / brutal (SIGKILL)
docker rm -f mon-nginx / docker rmi <id_image>                 # Supprimer conteneur / image
```

### Persistance & Réseaux
* **Volume nommé** *(persistant, géré par Docker)* : `docker volume create Cours23112026` → `-v Cours23112026:/data`
* **Bind mount** *(dossier du PC lié en direct)* : `-v "${PWD}:/usr/share/nginx/html:ro"` *(toujours mettre `"` s'il y a des espaces)*
* **`tmpfs`** : écriture en **RAM** uniquement (volatil, données temporaires/sensibles).
* **6 Pilotes Réseau :**
  * `bridge` *(défaut, isolé avec NAT)* | `host` *(partage le réseau de l'hôte)* | `none` *(aucun réseau)*
  * `macvlan` *(IP + MAC propre sur le LAN)* | `ipvlan` L2/L3 *(IP LAN sans nouvelle MAC)* | `overlay` *(multi-nœuds Swarm)*

### Le `Dockerfile` en 9 instructions
```dockerfile
FROM nginx:1.27-alpine                             # Image de base
WORKDIR /usr/share/nginx/html                      # Dossier courant
COPY index.html .                                  # Copie depuis ton PC
RUN apk add --no-cache curl                        # Commande exécutée au build
ENV APP_ENV=prod                                   # Variable d'environnement
EXPOSE 80                                          # Documentation du port
VOLUME ["/data"]                                   # Point de montage
CMD ["nginx", "-g", "daemon off;"]                 # Commande par défaut (ou ENTRYPOINT)
```
> Construction : `docker build -t mon-site:1.0 .` • Limiter les ressources : `--cpus="0.5" --memory="512m" --pids-limit 50`

---

## 2. Docker Compose (`cours_docker_3_compose.pdf`)

Permet de lancer plusieurs conteneurs liés en **1 commande** via un fichier **`compose.yaml`** (ou `docker-compose.yml`). Les services communiquent entre eux **par leur nom** grâce au DNS interne.

### Points Clés à Retenir
1. **`.env` (à mettre dans `.gitignore`) :** Sort les mots de passe du YAML (`${MYSQL_PASSWORD}`), mais reste visible via `docker inspect`.
2. **`secrets:` + `_FILE` (Sécurité Pro) :** Monte les mots de passe en fichiers dans `/run/secrets/<nom>` (ex: `MYSQL_PASSWORD_FILE: /run/secrets/mysql_password`).
3. **`depends_on` + `healthcheck` :** `depends_on` seul n'attend pas que MySQL soit prêt ! Il faut combiner `healthcheck` (`mysqladmin ping`) + `condition: service_healthy`.
4. **`restart:` :** `no` | `always` | `unless-stopped` | `on-failure`.
5. **`profiles: ["debug"]` :** Démarre les services optionnels (ex : `phpmyadmin`) uniquement avec `docker compose --profile debug up -d`.
6. **Scaling :** `deploy: replicas: 3` + plage de ports `"8080-8082:80"` + `docker compose up -d --scale web=3`.
7. **Multifichiers :** `include:` (importer un YAML), `merge` (`-f compose.yml -f compose.dev.yml` ou `compose.override.yml` auto-chargé), `extends:` (hériter d'un service dans `lib.yml`).

### Commandes Compose
```powershell
docker compose up -d                    # Construire et lancer toute la stack
docker compose --profile debug up -d    # Inclure les services optionnels (ex: phpmyadmin)
docker compose ps / logs -f             # État et journaux
docker compose down                     # Stopper & supprimer (ajoute -v pour supprimer les volumes)
```

---

## 3. Docker Swarm (`cours_docker_3_swarm.pdf`)

Orchestrateur natif de Docker pour gérer un **cluster de plusieurs machines** (**Manager** qui pilote + **Workers** qui exécutent).

### Vocabulaire Clé
* **Node :** Machine du cluster (`Manager` ou `Worker`).
* **Service :** Groupe de conteneurs identiques (**replicas**).
* **Task :** Une instance (1 conteneur) d'un service sur un nœud.
* **Stack :** Application complète (`compose.yaml`) déployée sur le cluster.
* **Overlay :** Réseau virtuel reliant les conteneurs sur tous les nœuds.

### Commandes Swarm Essentielles
```bash
# Initialiser le cluster & ajouter des nœuds
docker swarm init --advertise-addr <IP_MANAGER>
docker swarm join-token worker
docker swarm join --token <TOKEN> <IP_MANAGER>:2377
docker node ls

# Gérer un service et une stack
docker service create --name web --replicas 3 -p 80:80 nginx
docker service scale web=5
docker stack deploy -c compose.yaml my_stack
docker service ls / docker stack ls / docker service ps my_stack_web

# Mise à jour, rollback & surveillance
docker service update --image nginx:1.23 my_stack_web
docker service rollback my_stack_web
docker service logs my_stack_web --tail 50
```

---

## 4. Les 5 Pièges Classiques à Éviter

1. **Espace dans `-v monvol :/data`** → erreur `invalid reference format`. Toujours coller : `-v monvol:/data`.
2. **Chemin Windows avec espaces sans guillemets** → toujours écrire `-v "${PWD}:/chemin"` ou `"C:\...\:/chemin"`.
3. **`-p 8080` seul sur Nginx** → il faut **`-p 8080:80`** (`<PC>:<conteneur>`).
4. **Conflit `--name`** → supprimer l'ancien avant : `docker rm -f <nom>`.
5. **`docker rmi` bloqué** → supprimer d'abord le conteneur qui utilise l'image (`docker rm <id>`).
