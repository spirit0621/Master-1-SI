# PLAN STRATEGIQUE ET CHECKLIST DE DEPLOIEMENT : HOMELAB DOCKER COMPOSE (TP3)

Formation : Master 1 SI — CFA INSTA
Module : Virtualisation et Conteneurisation (Docker et Kubernetes)
Etudiant : Victor ALVES
Dossier du projet : TP/TP homelab
Reference du sujet : Consignes officielles TP_final_docker.png
Thematique retenue : L'Infrastructure Souveraine DSI, Cybersecurite et CI/CD Distribue

---

## 1. Architecture Globale Multi-Machines

Pour repondre aux criteres d'evaluation en mode projet, securite et performance, l'infrastructure est repartie sur 3 environnements distincts :

### Machine 1 : Machine Homelab Applicatif (ce projet)

Heberge l'ensemble des conteneurs applicatifs et de supervision :

- Passerelle et Reverse Proxy : Nginx Proxy Manager (ports 80, 443, 81)
- Authentification centralisee : TinyAuth (port 3005)
- Dashboard central : Homepage (port 3000, socket en lecture seule)
- Administration et logs : Portainer CE (port 9000)
- Supervision de disponibilite : Uptime Kuma (port 3001)
- Supervision de metriques : Glances (port 61208)
- Documentation d'equipe : BookStack (port 6875) et base MariaDB isolee
- Coffre-fort de mots de passe : Vaultwarden (port 8088)
- Bureautique PDF locale : Stirling-PDF (port 8087)

### Machine 2 : Serveur GitLab Local (Gestion de code et CI/CD)

Heberge l'instance GitLab locale pour la gestion des depots Git, des tickets et de l'orchestration des pipelines d'integration continue.

### Machine 3 : Cluster de Build (3 GitLab Runners distants)

Machine dediee exclusivement a l'execution des pipelines CI/CD via un pool de 3 runners conteneurises :

- Runner 1 (tag: runner-lint) : dedie aux verifications de syntaxe YAML.
- Runner 2 (tag: runner-security) : dedie aux audits de securite et detection de secrets.
- Runner 3 (tag: runner-validate) : dedie a la validation des manifestes Docker Compose.
  Justification : isoler les builds sur une machine separee evite de saturer le processeur et la memoire de la machine Homelab en production.

---

## 2. Cartographie des Services du Homelab

| Service             | Port Interne | Port Hote Publie | URL Directe            | FQDN Local (Proxy)             |
| :------------------ | :----------: | :--------------: | :--------------------- | :----------------------------- |
| Nginx Proxy Manager |      81      |        81        | <http://localhost:81>    | <http://proxy.homelab.local>     |
| TinyAuth            |     3000     |       3005       | <http://localhost:3005>  | <http://auth.homelab.local>      |
| Homepage            |     3000     |       3000       | <http://localhost:3000>  | <http://homelab.local>           |
| Portainer CE        |     9000     |       9000       | <http://localhost:9000>  | <http://portainer.homelab.local> |
| Uptime Kuma         |     3001     |       3001       | <http://localhost:3001>  | <http://status.homelab.local>    |
| Glances             |    61208    |      61208      | <http://localhost:61208> | <http://metrics.homelab.local>   |
| BookStack           |      80      |       6875       | <http://localhost:6875>  | <http://docs.homelab.local>      |
| MariaDB             |     3306     |      Isole      | Reseau interne Docker  | Non expose                     |
| Vaultwarden         |      80      |       8088       | <http://localhost:8088>  | <http://vault.homelab.local>     |
| Stirling-PDF        |     8080     |       8087       | <http://localhost:8087>  | <http://pdf.homelab.local>       |

---

## 3. Architecture Reseau et Flux

```text
  [ Navigateur Client ]          [ Machine 2 : GitLab Local ]
            │                                 │
   Ports 80 / 443 / 81                        │ Declenche les jobs
            ▼                                 ▼
┌───────────────────────┐         ┌───────────────────────────────────────┐
│  Nginx Proxy Manager  │         │ Machine 3 : Machine de Build Dediee   │
│ (Routage et SSL)      │         │ ├── Runner 1 : syntaxe YAML           │
└───────────┬───────────┘         │ ├── Runner 2 : audit securite         │
            │                     │ └── Runner 3 : validation compose     │
            │                     └───────────────────────────────────────┘
  Reseau : homelab-net
            │
   ┌────────┴────────┬─────────────────┬─────────────────┐
   ▼                 ▼                 ▼                 ▼
Homepage          TinyAuth        Portainer CE      Uptime Kuma
(Dashboard)       (Auth SSO)      (Admin et Logs)   (Supervision)
   │                 │                 │                 │
   ├─────────────────┼─────────────────┼─────────────────┘
   ▼                 ▼                 ▼
Glances          Vaultwarden       Stirling-PDF
(Metriques)      (Mots de passe)   (Outils PDF)
   │
   ▼
BookStack ─── Reseau prive: db-net ─── MariaDB (Base isolee)
```

---

## 4. Arborescence du Projet

```text
TP homelab/
├── compose.yaml                # Declaration des 10 conteneurs applicatifs
├── .gitlab-ci.yml              # Pipeline CI/CD execute par les 3 runners
├── .env                        # Secrets locaux (ignore par git)
├── .env.example                # Fichier modele public
├── .dockerignore               # Protection contre les fuites
├── PLAN_TP.md                  # Plan synthetique a la racine
├── scripts/                    # Scripts d'automatisation
│   ├── run-ci-local.ps1        # Test rapide de conformite locale
│   └── deploy-3-runners.ps1    # Deploiement des 3 runners sur machine distante
├── Documentation Perso/
│   ├── PLAN_TP_HOMELAB.md      # Le present plan detaille
│   ├── CAHIER_INTEGRATION_CI.md# Documentation CI/CD distribue
│   └── TP_final_docker.png     # Sujet officiel
├── config/
│   └── homepage/               # Configuration du dashboard
│       ├── settings.yaml       # Titre, disposition et theme
│       ├── services.yaml       # Cartes et icones des services
│       └── widgets.yaml        # Widgets Docker et jauges systeme
└── data/                       # Volumes de persistance locaux
    ├── npm/                    # Certificats et base de Nginx Proxy Manager
    ├── tinyauth/               # Sessions TinyAuth
    ├── portainer/              # Configuration Portainer
    ├── uptime-kuma/            # Historique des sondes
    ├── bookstack/              # Documents et medias
    ├── mariadb/                # Base SQL de BookStack
    ├── vaultwarden/            # Coffre chiffre
    └── stirling-pdf/           # Fichiers de travail PDF
```

---

## 5. Checklist Detaillee par Phases

### Phase 1 : Preparation de l'Environnement et Secrets

- [X] Tache 1.1 : Creation du dossier config/homepage/ pour les fichiers YAML du dashboard.
- [X] Tache 1.2 : Creation des 9 repertoires de persistance dans data/ (npm, tinyauth, portainer, uptime-kuma, bookstack, mariadb, vaultwarden, stirling-pdf).
- [X] Tache 1.3 : Creation du fichier .dockerignore pour exclure les donnees sensibles et volumineuses.
- [X] Tache 1.4 : Creation du fichier .env personnalise et du modele .env.example.

---

### Phase 2 : Configuration GitLab Local et Cluster de 3 Runners

- [X] Tache 2.1 : Redaction du fichier .gitlab-ci.yml distribuant les jobs de validation sur les tags des runners.
  - Description : definir les stages lint, security, validate et smoke-test exploitables en parallele.
  - Pourquoi : structurer les etapes d'integration continue de facon modulaire.
- [X] Tache 2.2 : Preparation du fichier de deploiement de GitLab CE local (compose-gitlab-ce.yaml).
  - Description : creer le manifeste compose pour instancier GitLab Community Edition sur la Machine 2 avec persistance des donnees et optimisation memoire (puma et sidekiq).
  - Pourquoi : disposer d'une forge logicielle 100% privee, locale et souveraine sans dependance externe.
- [X] Tache 2.3 : Preparation du fichier de deploiement des 3 runners distants (compose-runners.yaml).
  - Description : creer le fichier compose pour la Machine 3 instanciant 3 conteneurs gitlab-runner distincts (runner-lint, runner-security, runner-validate) montant le socket Docker.
  - Pourquoi : isoler la charge de compilation et de test sur une machine de build dediee.
- [X] Tache 2.4 : Enregistrement des 3 runners aupres de l'instance GitLab locale (scripts/register-3-runners.ps1).
  - Description : executer le script PowerShell pour enregistrer les 3 runners avec leurs tags respectifs aupres de l'URL du GitLab local.
  - Pourquoi : lier automatiquement chaque conteneur runner a son role CI/CD.
- [X] Tache 2.5 : Creation du script de controle local scripts/run-ci-local.ps1.
  - Description : script PowerShell permettant de tester la conformite de la stack sur la machine locale sans attendre le runner distant.
  - Pourquoi : boucle de retour rapide avant de pousser les commits.

---

### Phase 3 : Redaction et Validation du compose.yaml du Homelab

- [ ] Tache 3.1 : Declaration des 2 reseaux virtuels homelab-net (bridge) et db-net (internal: true).
  - Description : etablir le cloisonnement reseau pour proteger la base de donnees.
- [ ] Tache 3.2 : Configuration de Nginx Proxy Manager (ports 80, 443, 81).
  - Description : mise en place du point d'entree unique et reverse proxy.
- [ ] Tache 3.3 : Configuration de TinyAuth (port 3005).
  - Description : conteneur d'authentification legere pour la protection d'acces.
- [ ] Tache 3.4 : Configuration de Homepage (port 3000, socket en :ro).
  - Description : dashboard statique avec widgets Docker connectes en lecture seule.
- [ ] Tache 3.5 : Configuration de Portainer CE (port 9000).
  - Description : administration graphique des conteneurs et consultation des logs.
- [ ] Tache 3.6 : Configuration d'Uptime Kuma (port 3001).
  - Description : supervision 24/7 des temps de reponse et page de statut.
- [ ] Tache 3.7 : Configuration de Glances (port 61208).
  - Description : monitoring des ressources systeme (CPU, RAM, Disque, Reseau).
- [ ] Tache 3.8 : Configuration de BookStack (port 6875) et MariaDB (interne 3306).
  - Description : wiki documentaire d'entreprise connecte a sa base isolee.
- [ ] Tache 3.9 : Configuration de Vaultwarden (port 8088).
  - Description : gestionnaire de mots de passe chiffre Zero-Knowledge.
- [ ] Tache 3.10 : Configuration de Stirling-PDF (port 8087).
  - Description : manipulation documentaire PDF 100% locale sans fuite externe.
- [ ] Tache 3.11 : Validation formelle du compose via docker compose config.
  - Description : verifier la validite de la syntaxe et des liaisons.

---

### Phase 4 : Configuration Visuelle du Dashboard (Homepage)

- [ ] Tache 4.1 : Redaction de config/homepage/settings.yaml (titre sobre, theme dark, disposition en colonnes).
- [ ] Tache 4.2 : Redaction de config/homepage/services.yaml organisant les tuiles en 3 poles :
  - Pole Administration, Proxy et Auth : Portainer CE, Nginx Proxy Manager, TinyAuth.
  - Pole Supervision : Uptime Kuma, Glances.
  - Pole Productivite et Securite : BookStack, Vaultwarden, Stirling-PDF.
- [ ] Tache 4.3 : Redaction de config/homepage/widgets.yaml (widgets memoire, CPU et conteneurs actifs).

---

### Phase 5 : Deploiement et Initialisation Fonctionnelle

- [ ] Tache 5.1 : Lancement de la stack Homelab via docker compose up -d.
- [ ] Tache 5.2 : Verification du statut Up des 10 conteneurs via docker compose ps.
- [ ] Tache 5.3 : Initialisation des interfaces web :
  - Dashboard Homepage (<http://localhost:3000>)
  - Portainer CE (<http://localhost:9000>)
  - Uptime Kuma avec configuration des sondes (<http://localhost:3001>)
  - Glances pour la verification des metriques (<http://localhost:61208>)
  - BookStack et creation d'un livre de test (<http://localhost:6875>)
  - Vaultwarden et ajout d'un secret de demonstration (<http://localhost:8088>)
  - Stirling-PDF et test d'une fonctionnalite (<http://localhost:8087>)
  - Nginx Proxy Manager et initialisation du compte admin (<http://localhost:81>)

---

### Phase 6 : Noms de Domaine Locaux et Securisation

- [ ] Tache 6.1 : Ajout des FQDN locaux dans C:\Windows\System32\drivers\etc\hosts :
  homelab.local, proxy.homelab.local, auth.homelab.local, portainer.homelab.local, status.homelab.local, metrics.homelab.local, docs.homelab.local, vault.homelab.local, pdf.homelab.local.
- [ ] Tache 6.2 : Creation des Proxy Hosts dans Nginx Proxy Manager routant chaque FQDN vers son conteneur respectif.
- [ ] Tache 6.3 : Protection d'un sous-domaine via TinyAuth pour valider l'authentification centrale.

---

### Phase 7 : Soutenance Orale (Scenario Chronometre de 8 minutes)

- [ ] Tache 7.1 : Introduction (1 min 30) : presentation du besoin DSI Souveraine, de la demarche mode projet et de l'architecture distribuee (GitLab local + 3 runners distants + Homelab).
- [ ] Tache 7.2 : Demonstration metier (2 min) : visite guidee de Homepage, BookStack et Stirling-PDF.
- [ ] Tache 7.3 : Demonstration securite et administration (2 min) : Portainer CE, Vaultwarden Zero-Knowledge et Nginx Proxy Manager avec TinyAuth.
- [ ] Tache 7.4 : Simulation d'incident en direct (1 min 30) : coupure d'un service (docker compose stop stirling-pdf), alerte rouge sur Uptime Kuma, relance et retour au vert.
- [ ] Tache 7.5 : Bilan performance sous Glances et conclusion (1 min) : constatation de la faible consommation memoire (< 1 Go) et ouverture vers Kubernetes.
