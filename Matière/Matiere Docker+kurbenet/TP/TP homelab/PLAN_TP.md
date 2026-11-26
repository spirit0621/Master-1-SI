# PLAN STRATEGIQUE : HOMELAB DOCKER COMPOSE (TP3)

Document detaille complet : Documentation Perso/PLAN_TP_HOMELAB.md
Cahier CI/CD distribue : Documentation Perso/CAHIER_INTEGRATION_CI.md

Formation : Master 1 SI — CFA INSTA
Module : Virtualisation et Conteneurisation (Docker et Kubernetes)
Etudiant : Victor ALVES
Dossier du projet : TP/TP homelab
Reference du sujet : Consignes officielles TP_final_docker.png
Thematique retenue : L'Infrastructure Souveraine DSI, Cybersecurite et CI/CD Distribue

---

## 1. Architecture Distribuee Multi-Machines

- Machine 1 : Homelab Applicatif (notre machine)
  Heberge les 10 conteneurs de production : Nginx Proxy Manager, TinyAuth, Homepage, Portainer CE, Uptime Kuma, Glances, BookStack, MariaDB, Vaultwarden, Stirling-PDF.
- Machine 2 : Serveur GitLab Local
  Heberge l'instance GitLab locale pour le stockage du code et l'orchestration des pipelines.
- Machine 3 : Machine de Build Dediee (3 GitLab Runners)
  Heberge un cluster de 3 runners conteneurises pour executer en parallele les etapes du pipeline sans surcharger la machine Homelab :
  * Runner 1 (tag: runner-lint)
  * Runner 2 (tag: runner-security)
  * Runner 3 (tag: runner-validate)

---

## 2. Cartographie des Services du Homelab

| Service | Port Interne | Port Hote Publie | URL Directe | FQDN Local (Proxy) |
| :--- | :---: | :---: | :--- | :--- |
| Nginx Proxy Manager | 81 | 81 | http://localhost:81 | http://proxy.homelab.local |
| TinyAuth | 3000 | 3005 | http://localhost:3005 | http://auth.homelab.local |
| Homepage | 3000 | 3000 | http://localhost:3000 | http://homelab.local |
| Portainer CE | 9000 | 9000 | http://localhost:9000 | http://portainer.homelab.local |
| Uptime Kuma | 3001 | 3001 | http://localhost:3001 | http://status.homelab.local |
| Glances | 61208 | 61208 | http://localhost:61208 | http://metrics.homelab.local |
| BookStack | 80 | 6875 | http://localhost:6875 | http://docs.homelab.local |
| MariaDB | 3306 | Isole | Reseau interne Docker | Non expose |
| Vaultwarden | 80 | 8088 | http://localhost:8088 | http://vault.homelab.local |
| Stirling-PDF | 8080 | 8087 | http://localhost:8087 | http://pdf.homelab.local |

---

## 3. Architecture Reseau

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

## 4. Bilan d'Avancement des Phases

- Phase 1 : Preparation de l'environnement et secrets (Taches 1.1 a 1.4 terminees).
- Phase 2 : Configuration GitLab local et cluster de 3 runners (Taches 2.1, 2.2, 2.3 et 2.5 terminees, Tache 2.4 prete).
- Phase 3 : Redaction et validation du compose.yaml du Homelab (10 conteneurs).
- Phase 4 : Configuration visuelle du dashboard Homepage.
- Phase 5 : Deploiement et initialisation fonctionnelle des services.
- Phase 6 : Noms de domaine locaux et securisation.
- Phase 7 : Soutenance orale (scenario chronometre de 8 minutes).
