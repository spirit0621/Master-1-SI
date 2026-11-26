# 🎤 PRÉSENTATION : `.dockerignore` & `USER` — MASTER 1 SI
> **Sujet :** Bonnes pratiques de performance et de sécurité dans un Dockerfile (`.dockerignore` et instruction `USER`)  
> **Format :** 12 diapositives visuelles (fond blanc, texte noir — optimisé projecteur)  
> **Durée totale ciblée :** ~8 minutes (~40 sec/slide) + 2 minutes de questions = **10 min pile**  
> **Support Google Slides :** https://docs.google.com/presentation/d/1-xXp1ptzjF7tUwZVEH3-LUPy4pPBDL-BfkhVkg8lE1o/edit  
> **Auteur :** Master 1 SI — CFA INSTA

---

## ⏱️ RÉTROPLANNING MINUTE PAR MINUTE (12 SLIDES)

| Slide | Timing | Titre de la diapositive | Visuel affiché |
| :---: | :--- | :--- | :--- |
| **1** | **00:00 - 00:40** | **Couverture : `.dockerignore` & `USER`** | Conteneur + 2 boucliers (Performance / Sécurité) |
| **2** | **00:40 - 01:20** | **Le contexte de build** | Schéma Dossier local ➔ Contexte ➔ Démon Docker |
| **3** | **01:20 - 02:05** | **1. Pourquoi utiliser `.dockerignore` ?** | Comparatif Sans (650 Mo + fuite) vs Avec (5 Mo) |
| **4** | **02:05 - 02:45** | **Contenu d'un fichier `.dockerignore`** | Fenêtre `.dockerignore` + 3 bénéfices clés |
| **5** | **02:45 - 03:20** | **La syntaxe en 4 lignes** | 4 cartes (`node_modules/`, `*.log`, `!README.md`, `#`) |
| **6** | **03:20 - 04:05** | **2. Instruction `USER` : stop au `root`** | Schéma d'isolation `root` (UID 0) vs `appuser` (UID 999) |
| **7** | **04:05 - 04:50** | **Implémenter `USER` en 3 étapes** | `Dockerfile` coloré + 3 étapes (`useradd`, `--chown`, `USER`) |
| **8** | **04:50 - 05:30** | **Piège : l'ordre de `USER`** | Mauvais ordre (`Permission denied`) vs Bon ordre (`Build OK`) |
| **9** | **05:30 - 06:10** | **Et les secrets alors ?** | `COPY .env` (danger) vs `docker run --env-file .env` |
| **10** | **06:10 - 07:00** | **Démonstration en direct** | Exécution `docker run --rm demo-secu:1.0` |
| **11** | **07:00 - 07:40** | **Comment vérifier ?** | 3 commandes : `whoami`, `ls /app`, `id -u` |
| **12** | **07:40 - 08:20** | **À retenir : merci pour votre attention !** | 2 cartes Règle n°1 & Règle n°2 (+ Questions jusqu'à 10:00) |

---

## 📝 SCRIPT ORAL SLIDE PAR SLIDE (CE QU'IL FAUT DIRE)

### Slide 1 — Couverture (00:00 - 00:40)
> *"Bonjour à tous. Aujourd'hui, je vais vous présenter deux fonctionnalités essentielles de Docker qui font la différence entre un simple conteneur de TP et un conteneur prêt pour la production : le fichier **`.dockerignore`** et l'instruction **`USER`**.*  
> *L'un agit sur la **performance et la protection des fichiers**, l'autre sur la **sécurité d'exécution**."*

---

### Slide 2 — Le contexte de build (00:40 - 01:20)
> *"Pour comprendre `.dockerignore`, il faut voir ce qui se passe quand on tape `docker build .`.*  
> *Avant même de lire la première ligne du Dockerfile, le client Docker emballe tout le dossier courant — c'est le **contexte de build** — et l'envoie au démon Docker.*  
> *Si rien ne filtre ce dossier, tout part dans le tuyau : le code, mais aussi `node_modules`, `.git`, et même vos fichiers de mots de passe comme `secret.env`."*

---

### Slide 3 — Pourquoi utiliser `.dockerignore` ? (01:20 - 02:05)
> *"Voici la différence concrète lors d'un `COPY . .` :*  
> - ***Sans `.dockerignore`** : on peut se retrouver avec une image de 650 Mo, un build lent, un cache cassé à chaque modification, et surtout une **fuite de `secret.env`** directement gravé dans l'image.*  
> - ***Avec `.dockerignore`** : le fichier agit comme un filtre bouclier. Seul le code utile (`app.py`, 5 Mo) entre dans l'image. Zéro secret embarqué."*

---

### Slide 4 — Contenu d'un fichier `.dockerignore` (02:05 - 02:45)
> *"En pratique, on place un fichier `.dockerignore` à la racine du projet.*  
> *On y met 3 catégories de fichiers :*  
> 1. *Les dossiers lourds (`node_modules/`, `venv/`) pour alléger l'image.*  
> 2. *L'historique `.git/` pour préserver le cache de build.*  
> 3. *Et surtout les **secrets** (`.env`, `*.pem`) pour éviter toute fuite."*

---

### Slide 5 — La syntaxe en 4 lignes (02:45 - 03:20)
> *"La syntaxe est très simple, c'est exactement la même que `.gitignore` :*  
> - *Un slash final (`node_modules/`) ignore tout un dossier.*  
> - *Une étoile (`*.log`) ignore tous les fichiers d'une extension.*  
> - *Le point d'exclamation (`!README.md`) crée une exception pour garder un fichier précis.*  
> - *Le dièse (`#`) sert aux commentaires."*

---

### Slide 6 — Instruction `USER` : stop au `root` par défaut (03:20 - 04:05)
> *"Passons au deuxième pilier : l'instruction **`USER`**.*  
> *Par défaut, Docker lance tous les processus dans le conteneur en tant que **`root` (UID 0)**.*  
> *Le problème, c'est que le conteneur partage le noyau Linux du serveur hôte. Si un attaquant exploite une faille dans votre application web et accède à un volume monté ou réussit une évasion, il est `root` sur le serveur !*  
> *Avec `USER appuser` (UID 999), on applique le **principe du moindre privilège** : les droits sont limités et l'hôte est protégé."*

---

### Slide 7 — Implémenter `USER` en 3 étapes (04:05 - 04:50)
> *"Voici comment on l'écrit proprement dans un `Dockerfile`, en 3 étapes :*  
> 1. ***Création** : pendant qu'on est encore `root`, on crée un groupe et un utilisateur système (`groupadd` / `useradd`).*  
> 2. ***Propriété** : on copie les fichiers avec `COPY --chown=appuser:appgroup . .` pour qu'`appuser` puisse les lire.*  
> 3. ***Bascule** : juste avant `CMD`, on écrit `USER appuser`. À partir de là, le conteneur ne tourne plus en `root`."*

---

### Slide 8 — Piège : l'ordre de `USER` (04:50 - 05:30)
> *"Attention au piège classique : **l'ordre des lignes**.*  
> *Si vous mettez `USER appuser` en haut du Dockerfile, juste avant un `RUN apt-get install`, le build plante avec `Permission denied`, car `apt-get` a besoin des droits `root`.*  
> *On garde donc toujours `root` pour les installations, et on place `USER` en dernier, juste avant `CMD`."*

---

### Slide 9 — Et les secrets alors ? (05:30 - 06:10)
> *"Une question revient souvent : si j'exclus `.env` avec `.dockerignore`, comment mon application récupère-t-elle ses mots de passe ?*  
> *La règle est simple : **jamais au build** (sinon le secret est gravé dans l'image et visible par tous).*  
> *On les injecte **au lancement** avec `docker run --env-file .env`. Les variables vivent uniquement en mémoire du conteneur."*

---

### Slide 10 — Démonstration en direct (06:10 - 07:00)
*(Dans PowerShell, directement dans le dossier `TP\6 TP4`)*

```powershell
# 1. Construire l'image (optionnel si déjà construite)
docker build -t demo-secu:1.0 .

# 2. Lancer la démonstration
docker run --rm demo-secu:1.0
```

> *"Je lance notre conteneur de démo. Mon dossier local contient bien un fichier `secret.env`.*  
> *Le script affiche deux preuves immédiates :*  
> 1. *L'utilisateur courant est **`appuser` (UID 999)** — donc non-root.*  
> 2. *Dans `/app`, seul `app.py` est présent : **`secret.env` a bien été bloqué** par `.dockerignore`."*

---

### Slide 11 — Comment vérifier ? (07:00 - 07:40)
*(3 commandes rapides testables en direct dans PowerShell)*

```powershell
docker run --rm demo-secu:1.0 whoami   # ➜ appuser
docker run --rm demo-secu:1.0 ls /app  # ➜ app.py
docker run --rm demo-secu:1.0 id -u    # ➜ 999 (et non 0)
```

> *"Même sans script Python, on peut auditer n'importe quelle image en 3 commandes : `whoami` confirme `appuser`, `ls /app` vérifie qu'aucun fichier sensible n'a fui, et `id -u` renvoie `999` au lieu de `0`."*

---

### Slide 12 — À retenir & Questions (07:40 - 10:00)
> *"En conclusion, deux réflexes qui prennent 30 secondes mais sécurisent tous vos projets :*  
> - ***Règle n°1 : `.dockerignore`** systématique dès qu'on utilise `COPY . .` (image légère, cache rapide, zéro fuite).*  
> - ***Règle n°2 : `USER appuser`** en fin de Dockerfile (fin du `root` par défaut, moindre privilège).*  
>
> *Merci pour votre attention, je suis disponible pour vos questions !"*

---

## 🛡️ ANTISÈCHE : QUESTIONS PIÈGES DU PROFESSEUR

### Q1 : *"Si j'exclus `.env` dans `.dockerignore`, comment passer mes mots de passe au conteneur ?"*
* **Réponse :** Au moment du lancement (`runtime`) avec `docker run --env-file .env` ou `-e VAR=valeur`, ou via Docker Secrets / Kubernetes Secrets. Jamais au build.

### Q2 : *"Que se passe-t-il si je mets `USER appuser` au tout début du Dockerfile ?"*
* **Réponse :** Les commandes système (`apt-get`, `yum`, `useradd`) échouent avec `Permission denied`. `USER` se place après les installations système, juste avant `CMD` / `ENTRYPOINT`.

### Q3 : *"Doit-on exclure `Dockerfile` et `.dockerignore` dans `.dockerignore` ?"*
* **Réponse :** Oui, Docker lit quand même le `Dockerfile` pour construire l'image, mais cela empêche `COPY . .` de les copier inutilement à l'intérieur du conteneur final.

### Q4 : *"Pourquoi utiliser `COPY --chown=appuser:appgroup` ?"*
* **Réponse :** Par défaut, `COPY` copie les fichiers en tant que `root`. Sans `--chown`, si `appuser` doit écrire dans un dossier (logs, cache, SQLite), il aura une erreur de permission.
