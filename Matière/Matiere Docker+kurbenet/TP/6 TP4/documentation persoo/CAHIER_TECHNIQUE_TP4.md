# 📘 CAHIER TECHNIQUE — TP4 DOCKER (`.dockerignore` & `USER`)

> **Formation :** Master 1 SI — CFA INSTA  
> **Module :** Virtualisation & Conteneurs (Docker / Kubernetes)  
> **Sujet du TP4 :** Sécurisation et optimisation d'une image Docker (`.dockerignore` et exécution non-root via `USER`)  
> **Support de soutenance Google Slides :** https://docs.google.com/presentation/d/1-xXp1ptzjF7tUwZVEH3-LUPy4pPBDL-BfkhVkg8lE1o/edit

---

## 📑 Sommaire

1. [Présentation et objectifs du projet](#1-présentation-et-objectifs-du-projet)
2. [Squelette (arborescence) du TP4](#2-squelette-arborescence-du-tp4)
3. [Rôle détaillé de chaque fichier](#3-rôle-détaillé-de-chaque-fichier)
4. [Prérequis et environnement technique](#4-prérequis-et-environnement-technique)
5. [Comment démarrer et exécuter le projet](#5-comment-démarrer-et-exécuter-le-projet)
6. [Vérification et audit de sécurité](#6-vérification-et-audit-de-sécurité)
7. [Architecture et choix techniques](#7-architecture-et-choix-techniques)
8. [Dépannage (erreurs fréquentes)](#8-dépannage-erreurs-fréquentes)

---

## 1. Présentation et objectifs du projet

Ce projet accompagne la présentation orale du TP4 (**durée < 10 minutes**). Il met en pratique deux bonnes pratiques indispensables en production avec Docker :

1. **Filtrer le contexte de build avec `.dockerignore`** :
   - Réduire la taille de l'image finale et accélérer les builds.
   - Empêcher la copie accidentelle de fichiers sensibles (`secret.env`, `.git/`, documentations) lors d'un `COPY . .`.
2. **Supprimer l'exécution `root` avec l'instruction `USER`** :
   - Appliquer le **principe du moindre privilège** en exécutant l'application sous un utilisateur système dédié (`appuser`, UID `999`) plutôt que `root` (UID `0`).
   - Transférer proprement la propriété des fichiers copiés grâce à `COPY --chown=appuser:appgroup`.

---

## 2. Squelette (arborescence) du TP4

```text
6 TP4/
├── .dockerignore                             # Règles d'exclusion du contexte de build Docker
├── app.py                                    # Script Python de vérification (utilisateur + fichiers copiés)
├── Dockerfile                                # Recette de construction de l'image sécurisée (non-root)
├── secret.env                                # Faux fichier de secrets local (doit être bloqué au build)
└── documentation persoo/                     # Supports personnels de documentation et de soutenance
    ├── CAHIER_TECHNIQUE_TP4.md               # Ce cahier technique (architecture, rôle des fichiers, lancement)
    ├── PRESENTATION_DOCKERIGNORE_USER.md     # Script oral slide par slide (12 slides) + antisèche questions
    └── SLIDES_DOCKERIGNORE_USER.html         # Version HTML hors-ligne des diapositives
```

---

## 3. Rôle détaillé de chaque fichier

### A. Fichiers racine (Exécution Docker)

| Fichier | Rôle technique | Est-il copié dans l'image ? |
| :--- | :--- | :---: |
| **`Dockerfile`** | Définit l'image de base (`python:3.14`), crée le groupe `appgroup` et l'utilisateur `appuser`, copie les fichiers avec `--chown`, bascule sur `USER appuser`, puis lance `app.py`. | ❌ Non *(exclu par `.dockerignore`)* |
| **`.dockerignore`** | Filtre le **contexte de build** envoyé au démon Docker avant toute instruction `COPY`. Bloque `secret.env`, `*.env`, `Dockerfile`, `.dockerignore` et le dossier de documentation. | ❌ Non *(exclu par `.dockerignore`)* |
| **`app.py`** | Application Python de démonstration. Interroge le système (`getpass.getuser()`, `os.getuid()`, `os.listdir("/app")`) pour prouver en direct que le conteneur tourne sans privilèges `root` et sans fuite de secrets. | ✅ Oui *(seul fichier présent dans `/app`)* |
| **`secret.env`** | Fichier factice contenant de faux identifiants (`DB_PASSWORD`, `API_KEY`). Sert de « piège témoin » pour prouver que `.dockerignore` bloque efficacement les fichiers sensibles. | ❌ Non *(bloqué par `.dockerignore`)* |

### B. Dossier `documentation persoo/`

| Fichier | Rôle |
| :--- | :--- |
| **`CAHIER_TECHNIQUE_TP4.md`** | Documentation technique complète du TP4 : squelette, explication des fichiers, procédure de lancement, audit et dépannage. |
| **`PRESENTATION_DOCKERIGNORE_USER.md`** | Guide de soutenance orale synchronisé avec les **12 diapositives Google Slides** (timing ~40 sec/slide, texte à dire et réponses aux questions pièges). |
| **`SLIDES_DOCKERIGNORE_USER.html`** | Support de secours ouvrable dans un navigateur sans connexion Internet. |

---

## 4. Prérequis et environnement technique

- **Système hôte :** Windows 10 / 11 avec PowerShell.
- **Moteur de conteneurs :** Docker Desktop démarré (backend WSL2 Linux).
- **Image de base utilisée :** `python:3.14` (image officielle Docker Hub).
- **Nom de l'image construite :** `demo-secu:1.0`.

Pour vérifier que Docker est bien actif avant de commencer :
```powershell
docker --version
docker ps
```

---

## 5. Comment démarrer et exécuter le projet

### Étape 1 : Se placer dans le dossier du TP4
```powershell
cd "C:\Users\alves\Desktop\Lycée, bts , formation, master\CFA-insta\Master SI\Master 1 SI\Matière\Matiere Docker+kurbenet\TP\6 TP4"
```

### Étape 2 : Construire l'image Docker
```powershell
docker build -t demo-secu:1.0 .
```
*Pendant le build, Docker lit `.dockerignore`, n'envoie que `app.py` dans le contexte de build (~1 Ko), crée `appuser`, et prépare l'image `demo-secu:1.0`.*

### Étape 3 : Lancer le conteneur de démonstration
```powershell
docker run --rm demo-secu:1.0
```
*(L'option `--rm` supprime automatiquement le conteneur dès la fin de l'exécution).*

### Résultat attendu en console
```text
==================================================
   DEMO SECURITE DOCKER : .dockerignore & USER    
==================================================

[1] Utilisateur executant le conteneur :
    -> Utilisateur : appuser (UID: 999)
    -> STATUT : SECURISE (Le conteneur ne tourne PAS en root) [OK]

[2] Fichiers presents dans /app apres COPY . . :
    -> ['app.py']
    -> secret.env present ? NON (Protege et bloque par .dockerignore) [OK]

==================================================
```

---

## 6. Vérification et audit de sécurité

Il est possible d'auditer l'image sans même exécuter `app.py`, grâce à 3 commandes rapides :

| Commande PowerShell | Résultat attendu | Preuve apportée |
| :--- | :--- | :--- |
| `docker run --rm demo-secu:1.0 whoami` | `appuser` | Le processus ne s'exécute pas en `root`. |
| `docker run --rm demo-secu:1.0 id -u` | `999` | L'identifiant utilisateur n'est pas `0` (`root`). |
| `docker run --rm demo-secu:1.0 ls -la /app` | `app.py` *(propriétaire `appuser`)* | `secret.env` et les docs ont été bloqués par `.dockerignore`, et les droits appartiennent bien à `appuser`. |

### Passer des secrets proprement (au lancement et non au build)
Pour fournir les variables de `secret.env` au conteneur **sans jamais les copier dans l'image** :
```powershell
docker run --rm --env-file secret.env demo-secu:1.0 env
```

---

## 7. Architecture et choix techniques

### Ordre des instructions dans `Dockerfile`
```dockerfile
FROM python:3.14
WORKDIR /app

# 1. Création de l'utilisateur système (nécessite root)
RUN groupadd -r appgroup && useradd -r -g appgroup appuser

# 2. Copie filtrée par .dockerignore avec attribution immédiate des droits
COPY --chown=appuser:appgroup . .

# 3. Bascule vers l'utilisateur non-root juste avant le lancement
USER appuser

CMD ["python", "app.py"]
```

- **Pourquoi `-r` sur `groupadd` et `useradd` ?** Crée un compte système léger (sans répertoire `/home` inutile et sans mot de passe).
- **Pourquoi `COPY --chown` ?** Sans `--chown`, les fichiers copiés appartiennent à `root`, ce qui empêcherait `appuser` d'écrire des fichiers temporaires ou des logs si besoin.
- **Pourquoi `USER appuser` à la fin ?** Si `USER` était placé avant `RUN apt-get` ou `RUN useradd`, le build échouerait avec `Permission denied`.

---

## 8. Dépannage (erreurs fréquentes)

| Erreur rencontrée | Cause | Solution |
| :--- | :--- | :--- |
| `open Dockerfile: no such file or directory` | Le terminal n'est pas dans le dossier `6 TP4`. | Faire `cd "...\TP\6 TP4"` avant `docker build`. |
| `open //./pipe/dockerDesktopLinuxEngine: The system cannot find the file specified` | Docker Desktop n'est pas démarré. | Lancer **Docker Desktop** et attendre que l'icône baleine soit verte. |
| `Permission denied` lors d'un `RUN apt-get` | L'instruction `USER` a été placée trop haut dans le `Dockerfile`. | Déplacer `USER appuser` après tous les `RUN` système, juste avant `CMD`. |
| Supprimer l'image pour nettoyer après le TP | Nettoyage de l'environnement local. | `docker rmi demo-secu:1.0` |
