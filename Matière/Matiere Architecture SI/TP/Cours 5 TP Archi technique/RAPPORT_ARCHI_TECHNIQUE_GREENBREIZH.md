# RAPPORT D'ARCHITECTURE TECHNIQUE — GREENBREIZH

**Étude de Cas : Conception de l'Architecture Technique & Déploiement Cloud / IoT**  
**Formation :** Master 1 Architecte des Systèmes d'Information (CFA INSTA Paris)  
**Auteur :** Consultant Architecte Technique & Infrastructure SI  
**Projet :** Plateforme SaaS GreenBreiZH — Efficacité Énergétique & Décarbonation Tertiaire  
**Version :** 1.0 (Livrable d'Architecture Officiel)  
**Date :** Novembre 2024  

---

> [!NOTE]
> **Objet du Document :** Ce dossier technique formalise l'architecture système, matérielle, logicielle, d'infrastructure et de sécurité de la plateforme **GreenBreiZH**. Conçu pour répondre aux exigences industrielles d'ingestion massive IoT temps réel, de haute disponibilité (SLA 99.95%), de résilience face aux sinistres (PCA/PRA) et de souveraineté des données, ce document couvre l'intégralité des 4 livrables majeurs stipulés par l'équipe pédagogique du CFA INSTA.

---

## Sommaire

* [1. Contexte Stratégique & Cadrage de l'Architecture Technique](#1-contexte-stratégique--cadrage-de-larchitecture-technique)
  * [1.1 Présentation du Projet GreenBreiZH & Enjeux Industriels](#11-présentation-du-projet-greenbreizh--enjeux-industriels)
  * [1.2 Exigences Non Fonctionnelles Critiques (SLA, Performance, Scalabilité)](#12-exigences-non-fonctionnelles-critiques-sla-performance-scalabilité)
  * [1.3 Principes Directeurs d'Architecture Technique (TOGAF & Cloud Native)](#13-principes-directeurs-darchitecture-technique-togaf--cloud-native)
* [2. Livrable 1 : Schéma d’Architecture Technique Globale](#2-livrable-1--schéma-darchitecture-technique-globale)
  * [2.1 Schéma Directeur des Composants Matériels et Logiciels](#21-schéma-directeur-des-composants-matériels-et-logiciels)
  * [2.2 Découpage en Couches & Interactions Inter-Composants](#22-découpage-en-couches--interactions-inter-composants)
  * [2.3 Matrice des Flux et Protocoles Réseau](#23-matrice-des-flux-et-protocoles-réseau)
* [3. Livrable 2 : Catalogue des Composants Techniques et Logiciels](#3-livrable-2--catalogue-des-composants-techniques-et-logiciels)
  * [3.1 Tableau de Synthèse du Catalogue des Composants](#31-tableau-de-synthèse-du-catalogue-des-composants)
  * [3.2 Technologies Frontend (Web & Mobile)](#32-technologies-frontend-web--mobile)
  * [3.3 Microservices Backend & Logique Applicative](#33-microservices-backend--logique-applicative)
  * [3.4 Persistance Polyglotte, Séries Temporelles & Stockage Fichiers](#34-persistance-polyglotte-séries-temporelles--stockage-fichiers)
  * [3.5 Conteneurisation, Orchestration & CI/CD GitOps](#35-conteneurisation-orchestration--cicd-gitops)
  * [3.6 Observabilité, Métriques, Logs & Traçabilité Distribuée](#36-observabilité-métriques-logs--traçabilité-distribuée)
  * [3.7 Sécurité Périmétrique, IAM & Gestion des Secrets](#37-sécurité-périmétrique-iam--gestion-des-secrets)
* [4. Livrable 3 : Diagramme de Déploiement & Topologie d'Infrastructure](#4-livrable-3--diagramme-de-déploiement--topologie-dinfrastructure)
  * [4.1 Diagramme de Déploiement Multi-Environnements](#41-diagramme-de-déploiement-multi-environnements)
  * [4.2 Topologie des Environnements (DEV, TEST/STAGING, PROD)](#42-topologie-des-environnements-dev-teststaging-prod)
  * [4.3 Dimensionnement Matériel et Spécifications des Nœuds](#43-dimensionnement-matériel-et-spécifications-des-nœuds)
  * [4.4 Architecture Réseau, Segmentation VLANs & Sécurité Périmétrique](#44-architecture-réseau-segmentation-vlans--sécurité-périmétrique)
  * [4.5 Orchestration Kubernetes, Haute Disponibilité & Tolérance aux Pannes](#45-orchestration-kubernetes-haute-disponibilité--tolérance-aux-pannes)
* [5. Livrable 4 : Modèle Logique et Physique de Données (MLD / MPD Technique)](#5-livrable-4--modèle-logique-et-physique-de-données-mld--mpd-technique)
  * [5.1 Schéma Relationnel PostgreSQL (Tables, Clés, Contraintes & Index)](#51-schéma-relationnel-postgresql-tables-clés-contraintes--index)
  * [5.2 Hypertables TimescaleDB & Optimisation Séries Temporelles IoT](#52-hypertables-timescaledb--optimisation-séries-temporelles-iot)
  * [5.3 Collections Documentaires MongoDB (Structure BSON & Stratégies d'Indexation)](#53-collections-documentaires-mongodb-structure-bson--stratégies-dindexation)
  * [5.4 Hiérarchie & Nomenclature du Stockage Objet MinIO / S3](#54-hiérarchie--nomenclature-du-stockage-objet-minio--s3)
  * [5.5 Politiques de Rétention, Compression & Cycle de Vie des Données](#55-politiques-de-rétention-compression--cycle-de-vie-des-données)
* [6. Livrable 5 : Plan de Sécurité et de Gestion des Accès](#6-livrable-5--plan-de-sécurité-et-de-gestion-des-accès)
  * [6.1 Architecture de Sécurité Zero Trust & Flux JWT](#61-architecture-de-sécurité-zero-trust--flux-jwt)
  * [6.2 Authentification & Autorisation (OIDC, Keycloak, JWT & RBAC)](#62-authentification--autorisation-oidc-keycloak-jwt--rbac)
  * [6.3 Protection des Données : Chiffrement at-Rest & in-Transit](#63-protection-des-données--chiffrement-at-rest--in-transit)
  * [6.4 Gestion des Secrets & Certificats avec HashiCorp Vault](#64-gestion-des-secrets--certificats-avec-hashicorp-vault)
  * [6.5 Surveillance, Auditabilité & SIEM (Wazuh & Falco)](#65-surveillance-auditabilité--siem-wazuh--falco)
  * [6.6 Plan de Continuité d'Activité (PCA) et Plan de Reprise après Sinistre (PRA)](#66-plan-de-continuité-dactivité-pca-et-plan-de-reprise-après-sinistre-pra)
* [7. Dimensionnement Prévisionnel, Calculs IoT & TCO Green IT](#7-dimensionnement-prévisionnel-calculs-iot--tco-green-it)
  * [7.1 Calculs Mathématiques de Volumétrie & Débits IoT](#71-calculs-mathématiques-de-volumétrie--débits-iot)
  * [7.2 Évaluation Budgétaire & TCO sur 3 Ans](#72-évaluation-budgétaire--tco-sur-3-ans)
  * [7.3 Démarche Green IT & Efficacité Énergétique du SI](#73-démarche-green-it--efficacité-énergétique-du-si)
* [8. Synthèse Globale & Feuille de Route de Déploiement](#8-synthèse-globale--feuille-de-route-de-déploiement)
  * [8.1 Matrice de Traçabilité des Exigences du Sujet](#81-matrice-de-traçabilité-des-exigences-du-sujet)
  * [8.2 Planning Prévisionnel de Déploiement par Phases](#82-planning-prévisionnel-de-déploiement-par-phases)

---
## 1. Contexte Stratégique & Cadrage de l'Architecture Technique

### 1.1 Présentation du Projet GreenBreiZH & Enjeux Industriels
GreenBreiZH conçoit et exploite une plateforme numérique B2B de management énergétique et de décarbonation destinée aux gestionnaires de grands parcs immobiliers tertiaires (immeubles de bureaux, sièges sociaux, centres commerciaux) et industriels. La solution a pour mission de collecter en continu les données télémétriques issues de dizaines de milliers de capteurs et compteurs communicants (électricité, gaz, eau, CVC, température, hygrométrie, qualité de l'air), de les analyser en temps réel grâce à des algorithmes d'intelligence artificielle, et de restituer des indicateurs de performance énergétique (KPIs) ainsi que des plans d'actions correctifs.

Dans un contexte réglementaire français et européen particulièrement contraignant (**Décret Tertiaire** imposant une réduction progressive des consommations d'au moins 40% d'ici 2030, 50% en 2040 et 60% en 2050 ; **Décret BACS** rendant obligatoire l'automatisation et le contrôle des bâtiments ; norme **ISO 50001** pour les systèmes de management de l'énergie), la disponibilité, l'intégrité et la précision des données énergétiques représentent un enjeu stratégique vital pour les clients de GreenBreiZH.

### 1.2 Exigences Non Fonctionnelles Critiques (SLA, Performance, Scalabilité)
L'architecture technique doit satisfaire à un cahier des charges strict, synthétisé dans le tableau ci-dessous :

| Exigence Non Fonctionnelle | Métrique Cible | Justification & Impact Technique |
| :--- | :--- | :--- |
| **Disponibilité Globale (SLA)** | **99.95 %** (hors maintenance planifiée) | Temps d'indisponibilité maximal toléré : < 4h23 par an. Implique une redondance N+1/N+2 à tous les étages (serveurs, réseau, BDD). |
| **Capacité d'Ingestion IoT** | **50 000 capteurs** (extensible à 500 000) | Fréquence de télémétrie : 1 relevé/minute. Débit moyen de 833 msg/s avec pics d'activité à 2 500 msg/s le matin. |
| **Latence de Bout en Bout** | **< 2.0 secondes** (IoT vers Dashboard) | Les dérives thermiques ou fuites de fluides frigorigènes doivent être visualisées quasi-instantanément sur les consoles opérateurs. |
| **Temps de Réponse API REST** | **< 250 ms** au 95ème percentile (p95) | Fluidité absolue de navigation pour les utilisateurs Web et Mobiles, y compris lors du chargement de courbes de charge annuelles. |
| **Objectif de Sauvegarde (RPO)** | **RPO = 0** (métadonnées) / **RPO ≤ 5 min** (IoT) | Aucune perte de données de configuration/utilisateurs autorisée. Tolérance de 5 min sur les flux IoT réinjectables via buffer local. |
| **Objectif de Reprise (RTO)** | **RTO ≤ 15 min** (crash nœud) / **≤ 30 min** (site) | Basculement automatique haute disponibilité (HA) et procédures de reprise après sinistre (PRA) industrialisées. |
| **Souveraineté & Conformité** | **RGPD & SecNumCloud / UE** | Hébergement localisé en France métropolitaine (ex. OVHcloud), conformité au droit européen et isolation multi-tenant stricte. |
| **Efficience Énergétique** | **PUE < 1.20** & Éco-conception logicielle | Alignement de l'infrastructure avec les valeurs environnementales de GreenBreiZH (Green IT, langages efficients Go/Rust). |

### 1.3 Principes Directeurs d'Architecture Technique (TOGAF & Cloud Native)
Conformément aux préconisations du standard **TOGAF 10** (Phase D : Architecture Technologique) et des principes de la **Cloud Native Computing Foundation (CNCF)**, notre conception repose sur cinq piliers immuables :
1. **Conteneurisation & Immuabilité :** Tout composant logiciel s'exécute sous forme d'image OCI (Docker) standardisée, versionnée et déployée sans modification d'environnement en environnement.
2. **Découplage Événementiel (Event-Driven Architecture) :** Les microservices d'ingestion et de traitement ne communiquent pas en couplage synchrone direct, mais via un bus d'événements distribué haute performance (**Apache Kafka**), éliminant les goulets d'étranglement et amortissant les pics de charge.
3. **Persistance Polyglotte Éco-Dimensionnée :** Abandon de la base de données relationnelle monolithique unique au profit d'un écosystème spécialisé : séries temporelles compressées (**TimescaleDB**), données relationnelles structurées (**PostgreSQL**), documents non structurés (**MongoDB**), cache ultra-rapide (**Redis**) et stockage d'objets (**MinIO / S3**).
4. **Sécurité Périmétrique & Zero Trust :** Aucun composant interne ne fait confiance à un autre par défaut. Tout échange réseau est systématiquement authentifié, chiffré (**mTLS**) et soumis à des jetons cryptographiques de courte durée (**JWT / OAuth2 / OIDC**).
5. **Infrastructure as Code (IaC) & GitOps :** Déclaration de 100 % de l'infrastructure via **Terraform** et synchronisation continue des clusters Kubernetes via **ArgoCD**, garantissant une auditabilité totale et une reproductibilité instantanée en cas de sinistre majeur.

## 2. Livrable 1 : Schéma d’Architecture Technique Globale

### 2.1 Schéma Directeur des Composants Matériels et Logiciels
Le schéma d'architecture technique ci-après synthétise les interactions matérielles, logicielles et protocolaires depuis les capteurs sur site jusqu'aux applications clientes et aux moteurs de stockage.

![Schéma d'Architecture Technique Globale GreenBreiZH](schema1_architecture_technique_globale.png)

### 2.2 Découpage en Couches & Interactions Inter-Composants

#### 1. Couche Canaux Utilisateurs & Collecte IoT (Edge Computing)
* **Capteurs & Compteurs Communicants :** Déployés sur les sites clients (compteurs électriques Schneider/Legrand, débitmètres eau/gaz à impulsions, capteurs ambiants de CO2, température et présence). Protocoles industriels locaux : **Modbus-RTU/TCP**, **BACnet/IP**, **M-Bus** et **LoRaWAN**.
* **Passerelles Edge Industrielles (IoT Gateways) :** Boîtiers durcis (ex. Advantech UNO / Raspberry Pi Compute Module 4 industriel sous Linux Yocto/Debian) exécutant un runtime léger K3s. La passerelle intègre un broker local **Eclipse Mosquitto** et un moteur de persistance tampon (**SQLite**) capable de stocker localement jusqu'à 72 heures de télémétrie en cas de rupture de la liaison WAN (principe du *Store-and-Forward*).
* **Applications Clientes (Web & Mobile) :** Application Web monopage (SPA/SSR) conçue sous **Next.js 14 / React 18** et application mobile native multiplateforme développée sous **Flutter 3**. Elles communiquent exclusivement avec l'API Gateway via des canaux HTTPS sécurisés (TLS 1.3).

#### 2. Couche Périmétrique & Ingress (DMZ)
* **Protection DDoS & DNS Anycast :** Bouclier frontal absorbant les attaques volumétriques réseau (couches L3/L4) et assurant la résolution DNS haute disponibilité.
* **Load Balancers Haute Disponibilité (Keepalived & HAProxy) :** Couple de répartiteurs de charge opérant en mode actif/passif avec basculement virtuel par protocole VRRP. Ils assurent la terminaison SSL/TLS 1.3 et distribuent le trafic entrant vers les contrôleurs d'entrée du cluster applicatif.
* **API Gateway Enterprise (Kong / Ingress Controller) :** Point d'entrée unique du système d'information. Elle centralise :
  * La validation cryptographique des jetons JWT (signature RSA-256) émis par Keycloak.
  * L'application de règles strictes de limitation de débit (*Rate Limiting*) par client et par adresse IP.
  * La gestion des en-têtes de sécurité (HSTS, CSP, X-Frame-Options, CORS).
  * Le routage dynamique vers les microservices sous-jacents.

#### 3. Couche Streaming & Découplage Événementiel (Apache Kafka & Mosquitto)
* **Broker MQTT Sécurisé (Mosquitto / EMQX) :** Reçoit les paquets de télémétrie IoT via le protocole MQTT over TLS (port 8883) avec authentification mutuelle par certificat client (mTLS X.509).
* **Cluster Apache Kafka (KRaft Mode) :** Constitué de 3 brokers hautement disponibles. Il sert de tampon d'ingestion élastique et garantit une persistance immuable des flux de données. Les messages entrants y sont publiés dans des topics partitionnés (`iot.telemetry.raw`, `iot.telemetry.validated`, `energy.alerts`), permettant une absorption sans perte de charge lors de pics d'activité.
* **Schema Registry (Confluent / Apicurio) :** Valide la conformité structurelle des trames IoT sérialisées au format binaire **Apache Avro**, bloquant toute tentative d'injection de payload malformé.

#### 4. Couche Orchestration Kubernetes (Microservices Métiers)
L'ensemble de la logique applicative est découpé en microservices autonomes, hautement disponibles et élastiques :
* **Ingestion & Validation Service (Go 1.22) :** Consomme les flux bruts depuis Kafka, valide les signatures, élimine les trames aberrantes et publie les données purifiées. Le choix de Go garantit une empreinte RAM minimale (< 40 Mo par pod) et une latence de traitement inférieure à 5 millisecondes.
* **Analytics & IA Forecasting Service (Python 3.11 / FastAPI / Prophet) :** Exécute les modèles d'apprentissage automatique pour la prédiction de la charge énergétique (J+1, J+7) et la détection statistique d'anomalies (Z-score glissant, Isolation Forest).
* **Notification & Real-Time Alerting Service (Node.js 20 LTS) :** Surveille les dépassements de seuils contractuels et pousse les alertes en temps réel vers les navigateurs via WebSockets sécurisés (WSS) et vers les mobiles via Firebase Cloud Messaging (FCM) / Apple Push Notification Service (APNs).
* **Billing, Tenants & Device Fleet Services (Java 21 / Spring Boot 3) :** Assurent la gestion du référentiel d'entreprise, la modélisation hiérarchique des bâtiments, la gestion des flottes de capteurs et la facturation SaaS.

#### 5. Couche Persistance Polyglotte & Stockage Distribué
* **PostgreSQL 16 (Données Relationnelles Métiers) :** Référentiel des utilisateurs, comptes clients, organisations, bâtiments, zones géographiques et règles tarifaires. Cluster répliqué avec basculement automatique géré par **Patroni**.
* **TimescaleDB 2.14 (Moteur Séries Temporelles) :** Extension relationnelle native pour PostgreSQL optimisée pour les flux chronologiques. Les tables de mesures (*hypertables*) sont automatiquement partitionnées par blocs temporels de 24 heures et compressées à plus de 90% via les algorithmes Gorilla et Delta-of-delta.
* **MongoDB 7.0 (Documents & Logs Non Structurés) :** Stockage des métadonnées hétérogènes de capteurs (spécifications techniques des constructeurs sous forme de documents JSON flexibles) et archivage des journaux d'audit de sécurité.
* **Redis 7.2 Cluster (Cache & Sessions en Mémoire) :** Cache distribué sous la milliseconde pour les sessions utilisateurs, les résultats d'agrégation d'énergie fréquemment consultés et les compteurs de rate-limiting.
* **MinIO Object Storage (Stockage d'Objets S3) :** Cluster de stockage compatible Amazon S3 hébergeant les rapports d'audit énergétique générés au format PDF, les factures dématérialisées et les archives de sauvegardes chiffrées (AES-256).

### 2.3 Matrice des Flux et Protocoles Réseau
Le tableau suivant détaille la cartographie complète des flux réseau inter-composants :

| N° | Source | Destination | Protocole / Port | Chiffrement | Description Fonctionnelle du Flux |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **F01** | Capteurs IoT sur site | Passerelle Edge Locale | Modbus, BACnet, LoRa | Local / AES-128 | Collecte physique des relevés de consommation |
| **F02** | Passerelle Edge Locale | Broker Mosquitto Ingress | MQTT over TLS (8883) | TLS 1.3 + mTLS X.509 | Envoi des trames de mesures périodiques compressées |
| **F03** | Mosquitto MQTT | Kafka Connect Source | TCP (9092) | mTLS interne | Transmission des trames IoT vers le bus de streaming |
| **F04** | Client Web / Mobile | API Gateway (Kong) | HTTPS / WSS (443) | TLS 1.3 (ECDHE-RSA) | Requêtes API REST, GraphQL et flux WebSockets |
| **F05** | API Gateway (Kong) | Keycloak IAM | HTTPS (8443) | TLS 1.3 interne | Vérification de signature et introspection de jetons JWT |
| **F06** | API Gateway (Kong) | Microservices K8s | HTTP/2 / gRPC (50051) | mTLS (Istio Service Mesh) | Routage interne sécurisé des requêtes applicatives |
| **F07** | Ingestion Service | Kafka Broker | TCP (9092) | SASL_SSL / SCRAM-512 | Consommation des trames brutes et republication |
| **F08** | Ingestion Service | TimescaleDB | SQL / TCP (5432) | TLS 1.3 certifié | Écriture par micro-lots des métriques temporelles |
| **F09** | Services Métiers | PostgreSQL Core | SQL / TCP (5432) | TLS 1.3 certifié | Transactions relationnelles ACID (bâtiments, comptes) |
| **F10** | Device Service | MongoDB Cluster | BSON / TCP (27017) | TLS 1.3 + Auth SCRAM | Lecture/écriture des configurations constructeurs |
| **F11** | Reporting Service | MinIO Object Storage | S3 API / HTTPS (9000) | TLS 1.3 + Signature AWSv4 | Dépôt et téléchargement des rapports PDF et exports |
| **F12** | Microservices | Redis Cluster | RESP / TCP (6379) | TLS 1.3 + AUTH Token | Lecture et écriture du cache mémoire distribué |
| **F13** | Prometheus | Endpoints `/metrics` | HTTP / TCP (9100/8080) | mTLS interne | Moissonnage régulier des métriques d'observabilité |

## 3. Livrable 2 : Catalogue des Composants Techniques et Logiciels

### 3.1 Tableau de Synthèse du Catalogue des Composants
Le tableau suivant répertorie de manière exhaustive les solutions matérielles et logicielles retenues, leurs versions cibles, leurs licences et leur positionnement dans l'écosystème GreenBreiZH :

| Domaine Technique | Composant / Technologie | Version | Licence / Type | Justification du Choix d'Architecture |
| :--- | :--- | :--- | :--- | :--- |
| **Frontend Web** | **Next.js / React** | 14.2 / 18.3 | MIT (Open Source) | Rendu hybride SSR/SSG pour des performances d'affichage optimales et fluidité des dashboards réactifs. |
| **Frontend Mobile** | **Flutter / Dart** | 3.22 / 3.4 | BSD-3 (Open Source) | Base de code unique iOS & Android, rendu graphique natif fluide à 60 fps, robustesse du mode déconnecté. |
| **Ingestion IoT** | **Go (Golang)** | 1.22 | BSD-style | Gestion native de la concurrence (Goroutines), consommation mémoire minimale (< 50 Mo), latence microseconde. |
| **Microservices Core** | **Java / Spring Boot** | 21 LTS / 3.3 | Apache 2.0 | Standard industriel incontournable, écosystème riche (Spring Security, Spring Data), robustesse transactionnelle. |
| **Moteur IA & Prédiction** | **Python / FastAPI** | 3.11 / 0.111 | MIT | Écosystème de Data Science inégalé (Pandas, Scikit-Learn, Prophet, PyTorch) exposé sous forme d'API asynchrone rapide. |
| **Streaming & Tampon** | **Apache Kafka (KRaft)** | 3.7 | Apache 2.0 | Débit exceptionnel (> 100k msg/s), partitionnement distribué, persistance sans perte et découplage absolu. |
| **Broker IoT Périmétrique** | **Eclipse Mosquitto** | 2.0.18 | EPL-2.0 / EDL-1.0 | Standard MQTT léger, idéal pour les liaisons cellulaires instables et sécurisé par certificats mTLS X.509. |
| **Base Séries Temporelles** | **TimescaleDB** | 2.14 | Timescale Lic. / PG | Maintient la puissance expressive du SQL tout en offrant un partitionnement automatique et une compression de 90%. |
| **Base Relationnelle** | **PostgreSQL** | 16.3 | PostgreSQL Lic. | Référence open source pour la cohérence ACID, robustesse des contraintes relationnelles et gestion multi-tenant. |
| **Base NoSQL Document** | **MongoDB** | 7.0 Enterprise | SSPL / Enterprise | Stockage sous forme de documents BSON flexibles des payloads de capteurs hétérogènes et des logs d'audit. |
| **Cache & Sessions** | **Redis Cluster** | 7.2 | BSD-3-Clause | Temps de réponse inférieur à la milliseconde en RAM pour le cache de requêtes, rate limiting et pub/sub léger. |
| **Stockage d'Objets** | **MinIO Distributed** | RELEASE.2024 | GNU AGPLv3 / Comm. | Stockage d'objets haute performance 100% compatible Amazon S3, chiffrement natif au repos et souveraineté totale. |
| **Conteneurisation** | **Containerd / Docker** | 1.7 / 26.1 | Apache 2.0 | Standard industriel OCI immuable, exécution sécurisée et légère des conteneurs applicatifs. |
| **Orchestration** | **Kubernetes (K8s)** | 1.29 | Apache 2.0 | Autoscaling horizontal (HPA), autoréparation (*self-healing*), rolling updates sans coupure et gestion déclarative. |
| **CI/CD & GitOps** | **GitLab CI & ArgoCD** | 17.0 / 2.11 | MIT / Apache 2.0 | Traçabilité absolue du code jusqu'au cluster de production, déploiements reproductibles et rollback instantané. |
| **Métriques & Alerting** | **Prometheus & Grafana** | 2.52 / 10.4 | Apache 2.0 / AGPLv3 | Standard de facto du monitoring Cloud Native, langage PromQL puissant, tableaux de bord interactifs unifiés. |
| **Logs & Traçabilité** | **Loki & Jaeger (OTel)** | 3.0 / 1.56 | AGPLv3 / Apache 2.0 | Indexation économique des logs corrélés aux métriques et traçabilité distribuée de bout en bout des requêtes. |
| **Gestion IAM & SSO** | **Keycloak** | 24.0 | Apache 2.0 | Serveur d'identité fédéré (OIDC, OAuth 2.0, SAML), support du MFA (FIDO2, TOTP) et gestion granulaire du RBAC. |
| **Passerelle d'API** | **Kong Gateway** | 3.6 | Apache 2.0 / Comm. | Haute performance basée sur OpenResty/Nginx, plugins d'authentification JWT, de rate-limiting et de métriques. |
| **Gestion des Secrets** | **HashiCorp Vault** | 1.16 | BSL / Enterprise | Coffre-fort numérique assurant la rotation dynamique des clés de chiffrement, certificats mTLS et mots de passe BDD. |
| **SIEM & Sécurité Runtime** | **Wazuh & Falco** | 4.8 / 0.37 | GPLv2 / Apache 2.0 | Détection d'intrusion au niveau hôte (HIDS), corrélation de logs de sécurité et surveillance des appels système eBPF. |

### 3.2 Technologies Frontend (Web & Mobile)
* **Application Web Institutionnelle & Dashboard Énergétique :** Développée en **TypeScript** avec **Next.js 14**. Ce choix technologique permet le rendu côté serveur (**SSR**) pour le portail public et les écrans d'authentification (garantissant un référencement et des performances optimales), associé à du rendu côté client (**SPA**) via **React 18** pour les consoles d'exploitation complexes. L'interface s'appuie sur la bibliothèque graphique **Apache ECharts** et **Chart.js** pour la visualisation fluide de millions de points de mesure (courbes de charge, heatmaps d'occupation, diagrammes de Sankey pour les flux thermiques).
* **Application Mobile Technicien & Exploitant :** Conçue sous **Flutter 3**. Le framework de Google compile directement en code machine ARM natif pour iOS et Android, garantissant une fluidité exemplaire à 60/120 images par seconde. Un moteur de stockage local chiffré (**SQLite / SQLCipher**) permet aux techniciens d'intervenir dans les sous-sols et chaufferies privées de réseau tout en consultant l'historique des équipements et en saisissant des rapports d'intervention.

### 3.3 Microservices Backend & Logique Applicative
* **Architecture Polyglotte Justifiée :** Contrairement à une approche monolithique monocolore, chaque microservice exploite la pile logicielle la plus adaptée à sa charge de travail (*Workload-optimized*) :
  * **Go (Microservice d'Ingestion) :** Traite des milliers de paquets par seconde avec une utilisation CPU dérisoire. L'absence de machine virtuelle lourde et la gestion de threads légers (Goroutines) divisent par quatre les coûts d'infrastructure par rapport à un socle Java équivalent.
  * **Java 21 LTS avec Spring Boot 3 (Microservices Référentiel, Facturation, Contrats) :** Bénéficie des optimisations des *Virtual Threads* (Projet Loom) pour traiter de forts volumes de requêtes I/O bloquantes tout en assurant une gouvernance stricte du typage métier et de la persistance transactionnelle ACID.
  * **Python 3.11 avec FastAPI & Uvicorn (Microservice Analytics / ML) :** Intègre directement les librairies de calcul scientifique (**Pandas**, **NumPy**, **Prophet**) pour modéliser les courbes de prédiction thermique en fonction des prévisions météorologiques locales (API Météo-France) sans surcoût de sérialisation inter-langages.
  * **Node.js 20 LTS (Microservice Alerting & Notifications) :** Architecture asynchrone basée sur une boucle d'événements unique (*Event Loop*), optimisée pour maintenir ouvertes des dizaines de milliers de connexions WebSockets persistantes sans écroulement mémoire.

### 3.4 Persistance Polyglotte, Séries Temporelles & Stockage Fichiers
* **Moteur Relationnel Hybride (PostgreSQL & TimescaleDB) :** Les données temporelles IoT ne sont pas stockées dans une base NoSQL distincte mal commode pour les jointures, mais dans une extension native de PostgreSQL (**TimescaleDB**). Cette approche permet de croiser en une seule requête SQL standard les mesures de consommation (kWh) avec les métadonnées de l'immeuble (surface en m², locataire, tarif contractuel d'acheminement), tout en bénéficiant de taux de compression atteignant 92% grâce aux algorithmes de compression par colonnes.
* **Base Orientée Documents (MongoDB) :** Les fabricants de capteurs (Schneider, Enless, Adeunis, Carlo Gavazzi) transmettent des configurations techniques hautement variables (registres Modbus spécifiques, tables d'étalonnage). MongoDB héberge ces schémas polymorphes sans nécessiter de fastidieuses migrations DDL relationnelles.
* **Stockage d'Objets Haute Durabilité (MinIO / S3) :** Les livrables contractuels (audits énergétiques officiels, attestations pour la plateforme OPERAT de l'ADEME, factures certifiées PDF/A-3) sont immuables et volumineux. Ils sont stockés sous forme d'objets immuables horodatés et chiffrés sur MinIO, libérant les bases de données transactionnelles de tout volume binaire lourd.

### 3.5 Conteneurisation, Orchestration & CI/CD GitOps
* **Conteneurisation Sécurisée :** Toutes les applications sont empaquetées dans des images de conteneurs minimales (**Chainguard / Wolfi** ou **Alpine Linux**) sans utilitaires système superflus (pas de curl, bash ni gestionnaire de paquets), réduisant la surface d'attaque et le score CVE à un niveau quasi nul.
* **Orchestration Kubernetes :** Kubernetes pilote le déploiement sur plusieurs zones de disponibilité (**Multi-AZ**). Le contrôleur **Horizontal Pod Autoscaler (HPA)** ajuste dynamiquement le nombre de réplicas en fonction de l'utilisation CPU/mémoire et de la profondeur de file d'attente Kafka (via l'opérateur **KEDA**).
* **Déploiement Continu GitOps (ArgoCD) :** Le dépôt Git constitue l'unique source de vérité (*Single Source of Truth*). Toute modification d'infrastructure ou de version applicative est validée par revue de code (Pull Request), testée par GitLab CI, puis synchronisée automatiquement sur le cluster par ArgoCD, interdisant toute modification manuelle directe (*No SSH in Production*).

### 3.6 Observabilité, Métriques, Logs & Traçabilité Distribuée
* **Collecte Unifiée des Métriques (Prometheus) :** Moissonne toutes les 15 secondes les points d'exposition `/metrics` des pods, des brokers Kafka et des moteurs de bases de données.
* **Corrélation Visuelle (Grafana) :** Restitue des tableaux de bord opérationnels unifiés (temps de réponse des API, taux d'erreur HTTP 5xx, consommation mémoire des nœuds, dérive des capteurs).
* **Centralisation Économique des Journaux (Grafana Loki & Promtail) :** Contrairement à une suite Elasticsearch lourde et coûteuse en mémoire, Loki indexe uniquement les métadonnées (labels) des conteneurs, réduisant l'empreinte disque de 80% tout en permettant une recherche ultra-rapide corrélée aux alertes métriques.
* **Traçabilité Distribuée (OpenTelemetry & Jaeger) :** Chaque requête HTTP ou message Kafka se voit assigner un identifiant de corrélation unique (`TraceID` et `SpanID`). Les équipes d'ingénierie peuvent ainsi visualiser l'arborescence complète d'exécution d'un appel traversant les différents microservices et identifier précisément le composant responsable d'une latence anormale.

### 3.7 Sécurité Périmétrique, IAM & Gestion des Secrets
* **Identity and Access Management (Keycloak) :** Centralise la gestion des identités avec support de l'authentification multifacteur (**MFA**) obligatoire pour les administrateurs et gestionnaires de parc. Keycloak délivre des jetons d'accès cryptographiques au format **JSON Web Token (JWT)** conformes à la spécification RFC 7519, signés numériquement par une clé asymétrique RSA-256 privée.
* **Coffre-fort Numérique (HashiCorp Vault) :** Interdit la présence de mots de passe, clés d'API ou certificats dans les fichiers de configuration ou les variables d'environnement. Les microservices s'authentifient auprès de Vault via leur compte de service Kubernetes natif et obtiennent des identifiants temporaires et révoqués automatiquement à expiration (*Dynamic Secrets*).

## 4. Livrable 3 : Diagramme de Déploiement & Topologie d'Infrastructure

### 4.1 Diagramme de Déploiement Multi-Environnements
Le schéma ci-dessous détaille l'infrastructure matérielle, les réseaux physiques et logiques, la répartition multi-environnements et l'implantation du cluster Kubernetes en haute disponibilité.

![Diagramme de Déploiement Kubernetes & Topologie Réseau](schema2_deploiement_kubernetes_reseau.png)

### 4.2 Topologie des Environnements (DEV, TEST/STAGING, PROD)
Afin d'assurer une étanchéité absolue et d'éviter tout incident en exploitation, le système d'information de GreenBreiZH est scindé en trois environnements rigoureusement isolés :

| Caractéristique | Environnement de Développement (DEV) | Environnement de Recette (TEST / STAGING) | Environnement de Production (PROD) |
| :--- | :--- | :--- | :--- |
| **Objectif Opérationnel** | Prototypage rapide, tests unitaires, validation des fonctionnalités en cours d'écriture. | Validation client, tests d'intégration continue, tests de charge k6 et tests de non-régression. | Exploitation commerciale, ingestion continue des données réelles de consommation des clients. |
| **Infrastructure** | Cluster Kubernetes mutualisé léger (**K3s**) ou machines virtuelles hébergées sur cloud privé. | Cluster Kubernetes managé dédié (**K8s**), architecture rigoureusement iso-production à échelle 1:2. | Cluster Kubernetes multi-nœuds haute disponibilité réparti sur **2 Datacenters géants (Multi-AZ)**. |
| **Bases de Données** | Conteneurisées dans le cluster, jeux de données fictifs synthétiques générés par scripts. | Bases dédiées managées, données réelles préalablement **anonymisées et pseudonymisées**. | Clusters Bare Metal dédiés haute performance avec stockage NVMe dédié et réplication synchrone. |
| **Flux IoT Entrants** | Simulateurs logiciels de trames Modbus/MQTT injectant des charges préenregistrées. | Plateforme de banc de test physique connectée à un pool de 200 capteurs réels de laboratoire. | Connexions réelles vers les 50 000 passerelles clientes via APN 4G/5G privé sécurisé et liaisons VPN. |
| **Fréquence Déploiement** | Déploiements continus automatisés à chaque commit validé sur la branche `develop`. | Déploiement automatique lors de la création d'un tag de version `release-candidate` (RC). | Déploiement contrôlé en production via stratégie **Canary / Blue-Green** supervisée par ArgoCD. |

### 4.3 Dimensionnement Matériel et Spécifications des Nœuds
Le dimensionnement de l'infrastructure de production repose sur une analyse prévisionnelle de charge pour 50 000 capteurs avec une marge de sécurité de 100% (capacité nominale d'absorption de 100 000 équipements sans extension matérielle) :

| Type de Nœud d'Infrastructure | Quantité | Rôle & Composants Hébergés | Spécifications CPU / vCPU | RAM Allouée | Stockage Disque & I/O | Bande Passante |
| :--- | :---: | :--- | :---: | :---: | :--- | :---: |
| **Edge & Load Balancers** | 2 | HAProxy, Keepalived, VRRP, WAF | 8 vCPU | 16 Go DDR4 | 2x 250 Go SSD RAID 1 | 10 Gbps public |
| **K8s Master Nodes (Control Plane)** | 3 | API Server, Controller Manager, Scheduler, etcd | 8 vCPU | 32 Go DDR4 | 2x 500 Go NVMe RAID 1 (faible latence etcd) | 2x 10 Gbps privé |
| **K8s Worker Nodes (App Tier)** | 6 | Microservices Go, Spring Boot, Python, Node, Kong | 16 vCPU (96 vCPU tot.) | 64 Go DDR4 (384 Go tot.) | 2x 1 To NVMe PCIe 4.0 (RAID 1 local) | 2x 10 Gbps privé |
| **Nœuds Kafka Streaming (KRaft)** | 3 | Brokers Apache Kafka, Schema Registry | 16 vCPU | 64 Go DDR4 | 2x 2 To NVMe dédiés (écriture séquentielle) | 2x 10 Gbps privé |
| **Nœuds PostgreSQL & TimescaleDB** | 3 (1 Master + 2 Standby) | Base relationnelle, Hypertables de séries temporelles | 32 vCPU | 128 Go DDR4 ECC | 4x 3.84 To NVMe U.2 en RAID 10 matériel | 2x 25 Gbps privé |
| **Nœuds MongoDB (ReplicaSet)** | 3 (Primary + 2 Secondary) | Documents BSON, payloads hétérogènes, logs d'audit | 16 vCPU | 64 Go DDR4 | 2x 2 To NVMe RAID 1 | 2x 10 Gbps privé |
| **Nœuds MinIO Object Storage** | 4 | Stockage d'objets S3 distribué (Erasure Coding 2+2) | 8 vCPU | 32 Go DDR4 | 4x 8 To HDD Entreprise SATA + Cache NVMe | 2x 10 Gbps privé |
| **Total Global Production** | **24 Serveurs** | **Haute Disponibilité Intégrale N+1 / N+2** | **384 vCPU** | **1 536 Go RAM** | **~65 To utiles sécurisés** | **Backbone 25 Gbps** |

### 4.4 Architecture Réseau, Segmentation VLANs & Sécurité Périmétrique
La topologie réseau met en œuvre une défense en profondeur stricte articulée autour de quatre zones logiques étanches (VLANs 802.1Q) isolées par des pare-feux logiciels et matériels :

* **VLAN 10 — Zone Périmétrique Publique (DMZ Ingress / 10.0.1.0/24) :**
  * Héberge les répartiteurs de charge frontaux (HAProxy) et l'API Gateway (Kong).
  * Seuls les ports **TCP 443** (HTTPS/WSS) et **TCP 8883** (MQTT over TLS) sont exposés sur l'extérieur. Tout autre trafic entrant est rejeté silencieusement (*DROP*).
  * Les adresses IP publiques sont filtrées par un pare-feu applicatif (**WAF**) bloquant les attaques courantes (injections SQL, XSS, requêtes malveillantes OWASP Top 10).
* **VLAN 20 — Zone Applicative Privée (K8s Worker Pool / 10.0.2.0/24) :**
  * Héberge l'ensemble des conteneurs applicatifs et microservices métiers.
  * Aucun accès direct depuis l'extérieur n'est autorisé. Les pods communiquent uniquement avec les passerelles d'entrée et les bases de données via des tunnels chiffrés **mTLS** orchestrés par le maillage de services (**Istio Service Mesh**).
  * Les sorties vers Internet sont strictement restreintes et transitent par un pool de passerelles NAT sécurisées avec filtrage par liste blanche de domaines (ex. météo, notifications push).
* **VLAN 30 — Zone Persistance & Stockage Sécurisé (Data Tier / 10.0.3.0/24) :**
  * Héberge les clusters de bases de données (PostgreSQL, TimescaleDB, MongoDB, Redis, MinIO).
  * Cette zone est totalement coupée d'Internet (aucune passerelle NAT, pas de routage public). Seules les adresses IP internes des nœuds applicatifs du VLAN 20 sont autorisées à initialiser des sessions TCP sur les ports stricts des moteurs de données (5432, 27017, 6379, 9000).
* **VLAN 40 — Zone de Management & Supervision Hors-Bande (Admin / 10.0.4.0/24) :**
  * Héberge les serveurs de supervision (Prometheus, Grafana, Loki), le SIEM Wazuh, les runners de déploiement GitLab CI et le serveur IAM Keycloak.
  * L'accès d'administration humaine est strictement assujetti à la connexion préalable via un **Bastion SSH / VPN WireGuard** durci avec authentification par clé cryptographique matérielle (YubiKey) et certificat éphémère.
* **Réseau Dédié IoT (APN Privé Sécurisé) :** Les passerelles sur site communiquent via des cartes SIM professionnelles connectées à un **Access Point Name (APN) 4G/5G privé d'opérateur**, routé directement vers l'infrastructure GreenBreiZH via un tunnel **IPSec VPN** chiffré sans jamais transiter par l'Internet public non contrôlé.

### 4.5 Orchestration Kubernetes, Haute Disponibilité & Tolérance aux Pannes
* **Répartition Géographique Multi-Datacenter (Multi-AZ) :** Les nœuds Kubernetes et les bases de données sont répartis équitablement entre deux datacenters physiquement distants de 40 km reliés par une liaison fibre noire dédiée (< 2 ms de latence). En cas de sinistre physique majeur détruisant l'un des datacenters (incendie, coupure électrique générale), l'ensemble du trafic est automatiquement basculé sur le site survivant sans interruption de service pour les utilisateurs.
* **Quorum etcd & Résilience du Plan de Contrôle :** Les 3 nœuds maîtres exécutent le consensus distribué **Raft**. Le cluster tolère la perte sèche d'un nœud maître sans aucune dégradation de gestion.
* **Auto-réparation et Politiques Anti-Affinité :** Des règles d'anti-affinité Kubernetes (`podAntiAffinity`) interdisent le placement de deux réplicas d'un même microservice sur le même serveur physique. En cas de défaillance matérielle d'une machine, le contrôleur Kubernetes réordonnance immédiatement les pods orphelins sur les nœuds sains en moins de 30 secondes.

## 5. Livrable 4 : Modèle Logique et Physique de Données (MLD / MPD Technique)

### 5.1 Schéma Relationnel PostgreSQL (Tables, Clés, Contraintes & Index)
Le référentiel d'entreprise et les données structurelles sont modélisés sous forme relationnelle dans PostgreSQL 16. La conception met en œuvre des identifiants non séquentiels universels (**UUIDv4**) pour garantir l'absence de collision en environnement distribué et empêcher toute tentative d'énumération non autorisée par URL.

```sql
-- Extension pour la génération native des UUIDv4
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Table des Organisations / Entreprises clientes (Multi-tenant)
CREATE TABLE organisations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom_legal VARCHAR(150) NOT NULL,
    numero_siret CHAR(14) NOT NULL UNIQUE,
    code_ape VARCHAR(5) NOT NULL,
    adresse_siege TEXT NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    date_adhesion TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    statut_abonnement VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    CONSTRAINT chk_org_statut CHECK (statut_abonnement IN ('ACTIF', 'SUSPENDU', 'RESILIE'))
);

-- Table des Sites et Bâtiments tertiaires
CREATE TABLE batiments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id UUID NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
    code_patrimoine VARCHAR(50) NOT NULL,
    libelle VARCHAR(150) NOT NULL,
    surface_shon_m2 NUMERIC(10,2) NOT NULL CHECK (surface_shon_m2 > 0),
    annee_construction INT NOT NULL CHECK (annee_construction BETWEEN 1800 AND 2100),
    categorie_usage VARCHAR(50) NOT NULL, -- 'BUREAU', 'COMMERCE', 'LOGISTIQUE'
    zone_climatique VARCHAR(10) NOT NULL, -- 'H1a', 'H1b', 'H2', etc.
    adresse TEXT NOT NULL,
    coordonnees_gps POINT NOT NULL,
    date_creation TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_batiment_code UNIQUE (organisation_id, code_patrimoine)
);

-- Table des Équipements et Capteurs communicants
CREATE TABLE capteurs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    batiment_id UUID NOT NULL REFERENCES batiments(id) ON DELETE CASCADE,
    identifiant_constructeur VARCHAR(100) NOT NULL,
    type_fluide VARCHAR(30) NOT NULL, -- 'ELECTRICITE', 'GAZ', 'EAU', 'CVC_THERMIQUE'
    unite_mesure VARCHAR(15) NOT NULL, -- 'kWh', 'm3', 'kW', 'degC'
    frequence_transmission_sec INT NOT NULL DEFAULT 60,
    protocole_communication VARCHAR(30) NOT NULL, -- 'MODBUS_TCP', 'BACNET', 'LORAWAN'
    adresse_ip_locale INET,
    date_mise_en_service DATE NOT NULL,
    statut_operationnel VARCHAR(20) NOT NULL DEFAULT 'OPERATIONNEL',
    cle_secrete_hmac_hash VARCHAR(255) NOT NULL,
    CONSTRAINT chk_capteur_statut CHECK (statut_operationnel IN ('OPERATIONNEL', 'EN_PANNE', 'CALIBRATION', 'DESACTIVE'))
);

-- Indexation d'optimisation
CREATE INDEX idx_batiments_org ON batiments(organisation_id);
CREATE INDEX idx_capteurs_batiment ON capteurs(batiment_id);
CREATE INDEX idx_capteurs_identifiant ON capteurs(identifiant_constructeur);
```

### 5.2 Hypertables TimescaleDB & Optimisation Séries Temporelles IoT
La table stockant les flux de télémétrie bruts constitue le cœur volumétrique du système. Elle est transformée en **Hypertable TimescaleDB** partitionnée en blocs de temps (*chunks*) étanches de 24 heures :

```sql
-- Création de la table de télémétrie optimisée pour TimescaleDB
CREATE TABLE telemetrie_mesures (
    horodatage TIMESTAMPTZ NOT NULL,
    capteur_id UUID NOT NULL,
    valeur_mesuree DOUBLE PRECISION NOT NULL,
    index_cumule DOUBLE PRECISION,
    qualite_signal_pct SMALLINT CHECK (qualite_signal_pct BETWEEN 0 AND 100),
    code_etat_capteur VARCHAR(10) DEFAULT 'OK',
    CONSTRAINT pk_telemetrie PRIMARY KEY (horodatage, capteur_id)
);

-- Transformation en Hypertable partitionnée par fenêtre d'un jour
SELECT create_hypertable('telemetrie_mesures', 'horodatage', chunk_time_interval => INTERVAL '1 day');

-- Définition de l'index composite temporel
CREATE INDEX idx_telemetrie_capteur_temps ON telemetrie_mesures (capteur_id, horodatage DESC);

-- Activation de la compression native par colonnes TimescaleDB
ALTER TABLE telemetrie_mesures SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'capteur_id',
    timescaledb.compress_orderby = 'horodatage DESC'
);

-- Politique de compression automatique après 7 jours de rétention
SELECT add_compression_policy('telemetrie_mesures', INTERVAL '7 days');

-- Vue matérialisée d'agrégation continue (Moyennes horaires précalculées)
CREATE MATERIALIZED VIEW synthese_horaire_consommation
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 hour', horodatage) AS heure_bucket,
    capteur_id,
    AVG(valeur_mesuree) AS moyenne_puissance,
    MAX(valeur_mesuree) AS pic_puissance,
    MIN(valeur_mesuree) AS talon_puissance,
    COUNT(*) AS nombre_echantillons
FROM telemetrie_mesures
GROUP BY heure_bucket, capteur_id;

-- Rafraîchissement automatique de la vue matérialisée
SELECT add_continuous_aggregate_policy('synthese_horaire_consommation',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '15 minutes',
    schedule_interval => INTERVAL '15 minutes');
```

> [!TIP]
> **Gain d'Efficacité Énergétique (Green IT) :** L'activation des agrégations continues et de la compression TimescaleDB divise par 8 le nombre d'I/O disque nécessaires lors de la consultation des graphiques annuels de consommation par les utilisateurs, réduisant considérablement la sollicitation CPU des serveurs de bases de données.

### 5.3 Collections Documentaires MongoDB (Structure BSON & Stratégies d'Indexation)
MongoDB prend en charge les données polymorphes et les pistes d'audit technique.

#### 1. Collection `equipement_configurations`
Stocke les spécifications techniques et les cartographies de registres propres à chaque modèle de capteur :
```json
{
  "_id": { "$oid": "66f4a8b19d4e21a001a1c4b2" },
  "constructeur": "Schneider Electric",
  "modele": "PowerTag Acti9 Link",
  "version_firmware": "v2.4.1",
  "protocoles_supportes": ["MODBUS_TCP", "ZIGBEE_GREEN_POWER"],
  "registres_modbus": [
    { "registre": 3001, "grandeur": "Tension_Phase1", "type": "FLOAT32", "facteur": 0.1, "unite": "V" },
    { "registre": 3003, "grandeur": "Courant_Phase1", "type": "FLOAT32", "facteur": 0.01, "unite": "A" },
    { "registre": 3005, "grandeur": "Puissance_Active_Totale", "type": "INT32", "facteur": 1.0, "unite": "W" },
    { "registre": 3007, "grandeur": "Energie_Active_Totale", "type": "INT64", "facteur": 1.0, "unite": "Wh" }
  ],
  "parametres_etalonnage": { "seuil_alarme_defaut": 15000, "frequence_echantillonnage_ms": 500 },
  "date_derniere_mise_a_jour": { "$date": "2024-10-15T08:30:00Z" }
}
```
* **Indexation MongoDB :** `db.equipement_configurations.createIndex({ "constructeur": 1, "modele": 1 }, { unique: true })`.

#### 2. Collection `journal_audit_securite`
Journalise de manière immuable toute action sensible réalisée sur le système (connexion, modification de seuils, export de données) :
```json
{
  "_id": { "$oid": "66f4ab4c9d4e21a001a1c4bc" },
  "timestamp": { "$date": "2024-11-12T14:23:45.120Z" },
  "utilisateur_id": "a5e8f421-39bc-4b9d-a411-92b189d20c54",
  "organisation_id": "b8d141e2-12af-45bc-9e12-84192bfa0100",
  "adresse_ip_source": "194.214.12.85",
  "action": "MODIFICATION_SEUIL_ALERTE",
  "ressource_cible": "capteur://92ba7412-f123-4567-89ab-cdef01234567",
  "details": {
    "ancien_seuil_kw": 250.0,
    "nouveau_seuil_kw": 210.0,
    "motif": "Optimisation décret tertiaire hiver 2024"
  },
  "statut_action": "SUCCES",
  "signature_hmac": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
}
```
* **Indexation d'Expiration (TTL) :** Un index TTL est configuré pour purger automatiquement les journaux après la durée légale de rétention : `db.journal_audit_securite.createIndex({ "timestamp": 1 }, { expireAfterSeconds: 31536000 })` (365 jours).

### 5.4 Hiérarchie & Nomenclature du Stockage Objet MinIO / S3
Le stockage d'objets MinIO est organisé selon une hiérarchie stricte par bucket et préfixes, garantissant une étanchéité multi-tenant absolue :

```text
minio-cluster-prod/
├── greenbreizh-rapports-officiels/ (Bucket avec Verrouillage d'Objet / Object Lock WORM)
│   └── tenants/
│       └── {organisation_id}/
│           └── batiments/
│               └── {batiment_id}/
│                   └── {annee}/
│                       ├── audit_energetique_annuel_{annee}.pdf
│                       └── declaration_ademe_operat_{annee}.xml
├── greenbreizh-facturation-saas/ (Chiffrement côté serveur SSE-S3 AES-256)
│   └── {annee}/
│       └── {mois}/
│           └── facture_{organisation_id}_{annee}_{mois}.pdf
├── greenbreizh-exports-donnees/ (Bucket à expiration automatique par cycle de vie : 7 jours)
│   └── temporaires/
│       └── export_telemetrie_{export_id}.csv.gz
└── greenbreizh-backups-systeme/ (Accès strictement restreint au VLAN 40 Admin)
    ├── postgres-wal/
    ├── mongodb-dumps/
    └── k8s-velero/
```

### 5.5 Politiques de Rétention, Compression & Cycle de Vie des Données
Pour concilier les exigences légales de conservation (Décret Tertiaire nécessitant un historique sur 10 ans pour le suivi des trajectoires de décarbonation) et les impératifs économiques et environnementaux de sobriété numérique, une politique de cycle de vie automatisée est appliquée :

| Palier Temporel | Granularité & Format de la Donnée | Moteur de Stockage | Stratégie d'Optimisation |
| :--- | :--- | :--- | :--- |
| **0 à 7 jours** (Temps Réel) | Données brutes haute fréquence (1 mesure/min) | TimescaleDB (NVMe actif) | Données non compressées pour des temps d'insertion sous la milliseconde. |
| **7 jours à 90 jours** (Opérationnel) | Données brutes compressées (Gorilla / Delta) | TimescaleDB (Hypertables compressées) | Compression par colonnes active (gain volumique de 90%). Accès transparent en SQL. |
| **90 jours à 3 ans** (Tactique) | Agrégations horaires & journalières précalculées | PostgreSQL (Vues matérialisées continues) | Les données brutes de plus de 90 jours sont purgées de la base chaude. Seules les moyennes sont conservées. |
| **3 ans à 10 ans** (Légal & Archivage) | Fichiers d'archives consolidées au format **Parquet** | MinIO Object Storage (Classe Glissant/Froid) | Format colonnaire compressé Snappy, interrogeable à la demande via moteur de requêtes SQL (ex. Trino/DuckDB). |

## 6. Livrable 5 : Plan de Sécurité et de Gestion des Accès

### 6.1 Architecture de Sécurité Zero Trust & Flux JWT
Le plan de sécurité de GreenBreiZH applique le paradigme **Zero Trust** (*Never Trust, Always Verify*). Aucun composant logiciel ni aucun réseau n'est considéré comme sûr par défaut.

![Architecture de Sécurité Zero Trust, Flux JWT & PCA/PRA](schema3_securite_jwt_et_pca_pra.png)

### 6.2 Authentification & Autorisation (OIDC, Keycloak, JWT & RBAC)

#### 1. Cinématique d'Authentification OpenID Connect (OIDC)
* **Utilisateurs Web et Mobile :** L'authentification s'appuie sur le standard **OAuth 2.0 / OIDC** via le flux d'autorisation sécurisé **Authorization Code Flow with PKCE (Proof Key for Code Exchange)**. Ce protocole interdit l'interception de codes d'autorisation sur les réseaux publics et mobiles.
* **Passerelles IoT & Processus Systèmes :** L'authentification machine-à-machine (M2M) exploite le flux **Client Credentials Flow** sécurisé par des certificats cryptographiques mutuels (**mTLS X.509**) délivrés par la PKI interne d'entreprise.

#### 2. Structure et Anatomie des Jetons JWT
À l'issue de l'authentification réussie sur Keycloak, un jeton d'accès au format **JWT (JSON Web Token)** signé numériquement par la clé privée asymétrique RSA-256 de Keycloak est délivré. L'API Gateway et les microservices vérifient cette signature en local grâce à la clé publique exposée sur le endpoint standard JWKS (`/.well-known/jwks.json`) sans surcharger le serveur d'authentification.

Exemple de payload JWT décodé circulant dans les en-têtes HTTP `Authorization: Bearer <token>` :
```json
{
  "iss": "https://auth.greenbreizh.bzh/realms/greenbreizh-prod",
  "sub": "a5e8f421-39bc-4b9d-a411-92b189d20c54",
  "aud": "greenbreizh-api-gateway",
  "exp": 1731427200,
  "nbf": 1731423600,
  "iat": 1731423600,
  "jti": "8f5d1e2a-43bc-4291-a1e0-798bca41d012",
  "organisation_id": "b8d141e2-12af-45bc-9e12-84192bfa0100",
  "email": "gestionnaire.energie@client-tertiaire.fr",
  "email_verified": true,
  "roles": [
    "GESTIONNAIRE_ENERGIE",
    "AUDITEUR_REFERENT"
  ],
  "permissions": [
    "batiment:read",
    "batiment:update",
    "telemetrie:read",
    "rapport:generate",
    "alerte:ack"
  ],
  "tenant_access": {
    "tier": "ENTERPRISE",
    "allowed_sites": ["BAT-PARIS-01", "BAT-RENNES-02"]
  }
}
```

#### 3. Matrice des Rôles & Habilitations (RBAC - Role-Based Access Control)
L'accès aux ressources applicatives est régi par une matrice de contrôle d'accès en fonction des profils professionnels :

| Rôle Utilisateur | Périmètre d'Accès Autorisé | Droits de Consultation (Read) | Droits d'Écriture (Create/Update) | Droits d'Administration (Delete/Manage) |
| :--- | :--- | :--- | :--- | :--- |
| **Super-Admin GreenBreiZH** | Système Global (Multi-Tenant) | Accès intégral à tous les tenants, métriques, journaux et paramètres d'infrastructure. | Déploiement de configurations, gestion des plans tarifaires et comptes administrateurs. | Révocation globale de certificats, accès aux consoles de gestion de crise et PRA. |
| **Gestionnaire Énergie Client** | Son Organisation (Multi-Sites) | Tableaux de bord de tous les bâtiments de son entreprise, historiques de consommation, factures. | Ajustement des seuils d'alertes, planification des consignes de température et rapports. | Création et désactivation des comptes utilisateurs rattachés à son organisation. |
| **Technicien Maintenance Site** | Bâtiments Assignés | Statut opérationnel des capteurs, diagnostics techniques, courbes de charge temps réel. | Acquittement d'alertes techniques, saisie de compte-rendu d'intervention et calibration. | Déclaration et appairage de nouveaux capteurs sur les passerelles Edge locales. |
| **Auditeur Énergétique Tiers** | Bâtiment sous Mandat d'Audit | Historique consolidé sur 3 ans, conformité Décret Tertiaire, consommations réelles et étalonnées. | Génération de rapports d'audit réglementaires et exports de séries de données brutes. | Aucun droit de modification sur les référentiels, paramètres ou utilisateurs. |
| **Occupant / Salarié Site** | Zone / Étage de Travail | Indicateurs éco-responsables de l'étage (température ambiante, qualité d'air, éco-gestes). | Saisie de ressenti thermique de confort via l'application mobile GreenBreiZH. | Aucun droit d'accès aux configurations techniques ni aux données globales de l'immeuble. |
| **Passerelle IoT Automatique** | Équipements de son Site | Demande de token OAuth via certificats mTLS X.509 d'équipement. | Publication exclusive de télémétrie sur le topic Kafka restreint à son identifiant matériel. | Aucun droit de lecture ni d'interrogation sur les bases de données ni l'API REST. |

### 6.3 Protection des Données : Chiffrement at-Rest & in-Transit

#### 1. Sécurisation des Données en Transit (Data-in-Transit)
* **TLS 1.3 Obligatoire :** Toute communication transitant par un réseau public ou interne est impérativement encapsulée dans une session **TLS 1.3** avec les suites cryptographiques les plus robustes à confidentialité persistante (*Forward Secrecy*), notamment `TLS_AES_256_GCM_SHA384` et `TLS_CHACHA20_POLY1305_SHA256`. Les protocoles obsolètes (SSLv3, TLS 1.0, TLS 1.1) sont désactivés au niveau de l'API Gateway.
* **Service Mesh mTLS (Istio) :** À l'intérieur du cluster Kubernetes, chaque pod est flanqué d'un proxy sidecar Envoy. Toutes les communications inter-services (de pod à pod) sont mutuellement chiffrées et authentifiées par mTLS avec des certificats X.509 à durée de vie ultra-courte (renouvelés toutes les 24 heures par Vault). Même en cas de compromission physique d'un conteneur, un attaquant ne peut écouter le trafic réseau interne.
* **Sécurité des En-têtes Web :** Application stricte du mécanisme **HSTS (HTTP Strict Transport Security)** avec une durée de conservation de 2 ans (`max-age=63072000; includeSubDomains; preload`) interdisant toute rétrogradation en clair.

#### 2. Sécurisation des Données au Repos (Data-at-Rest)
* **Chiffrement du Stockage Physique (OS / Nœuds) :** Les disques NVMe et volumes des serveurs sont chiffrés au niveau bloc via **Linux Unified Key Setup (LUKS)** avec l'algorithme **AES-XTS-PLAIN64** (clé 512 bits). La perte ou le vol physique d'un disque dur ne permet aucune extraction de données.
* **Chiffrement Transparent des Bases de Données (TDE) :** Les espaces de tables PostgreSQL et TimescaleDB sont protégés par chiffrement. Les attributs à haute sensibilité (clés secrètes HMAC des capteurs, coordonnées bancaires) sont préalablement chiffrés au niveau applicatif via l'extension **pgcrypto** (`pgp_sym_encrypt`) avant écriture sur disque.
* **Chiffrement des Objets S3 (MinIO) :** Le stockage MinIO applique le chiffrement natif côté serveur (**SSE-S3 / SSE-KMS**) avec une clé maîtresse gérée dans HashiCorp Vault.

### 6.4 Gestion des Secrets & Certificats avec HashiCorp Vault
* **Zéro Secret en Clair :** Aucun mot de passe de base de données, jeton d'API externe ou certificat n'est stocké dans les dépôts Git ou dans les manifests Kubernetes (interdiction des secrets K8s de base encodés en base64 non chiffrée).
* **Injection Dynamique par Sidecar :** Un agent **Vault Sidecar Injector** intercepte le démarrage des conteneurs applicatifs et injecte les identifiants temporaires directement en mémoire partagée sous forme de volume monté éphémère (`tmpfs`).
* **Rotation Continue des Secrets :** Les mots de passe d'accès aux bases PostgreSQL sont générés dynamiquement par le moteur *Database Secrets Engine* de Vault avec une durée de validité maximale de 8 heures, révoquant automatiquement tout identifiant non renouvelé.

### 6.5 Surveillance, Auditabilité & SIEM (Wazuh & Falco)
* **Surveillance Système en Temps Réel (Falco & eBPF) :** Déployé sur chaque nœud Kubernetes, **Falco** intercepte les appels système au niveau du noyau Linux via eBPF. Il déclenche immédiatement une alerte critique en cas de comportement anormal (tentative d'ouverture de shell dans un conteneur en production, écriture dans un répertoire binaire non autorisé `/usr/bin`, tentative d'élévation de privilèges).
* **Corrélation & SIEM Centralisé (Wazuh) :** Les journaux d'accès, les logs des pare-feux, les échecs d'authentification Keycloak et les événements Falco sont centralisés dans **Wazuh**. Un moteur de corrélation analyse les motifs suspects (ex. 5 tentatives d'authentification échouées suivies d'une réussite depuis une IP géographique inhabituelle) et commande dynamiquement à l'API Gateway de bloquer l'adresse IP source sur-le-champ via **CrowdSec**.

### 6.6 Plan de Continuité d'Activité (PCA) et Plan de Reprise après Sinistre (PRA)

#### 1. Engagements Contractuels de Résilience (RPO & RTO)
* **RPO (Recovery Point Objective) :**
  * Données de configuration, utilisateurs et contrats (PostgreSQL) : **RPO = 0** (aucune perte de données tolérée grâce à la réplication synchrone multi-site).
  * Données de télémétrie IoT : **RPO ≤ 5 minutes** (les passerelles sur site conservant les données en cache local SQLite, toute rupture réseau est comblée par réinjection automatique dès reconnexion).
* **RTO (Recovery Time Objective) :**
  * Défaillance d'un serveur ou nœud d'application : **RTO ≤ 2 minutes** (basculement automatique géré par Kubernetes et Patroni).
  * Perte totale d'un centre de données (Datacenter primaire détruit) : **RTO ≤ 30 minutes** (activation du site secondaire de secours).

#### 2. Stratégie de Sauvegarde Hybride 3-2-1
Le dispositif de sauvegarde respecte scrupuleusement la règle d'or industrielle 3-2-1 :

| Type de Données | Fréquence de Sauvegarde | Outil Technique | Rétention Locale (DC Principal) | Rétention Distante (Site de Secours) | Test de Restauration |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **PostgreSQL & TimescaleDB** | Continue (WAL archiving) + Snapshot quotidien | **pgBackRest** & WAL-G | 14 jours de points de reprise instantanés (PITR) | 90 jours chiffrés sur stockage immuable distant (S3) | Hebdomadaire (Automatisé dans environnement de TEST) |
| **MongoDB Document** | Quotidienne à 02h00 | **mongodump** compressé | 7 jours | 30 jours | Mensuel |
| **Stockage Objets (MinIO)** | Réplication active/active continue | MinIO Bucket Replication | Miroir temps réel | Versioning actif (conservation 10 ans rapports légaux) | Trimestriel |
| **État du Cluster Kubernetes** | Toutes les 6 heures | **Velero** (Sauvegarde manifests & Persistent Volumes) | 7 jours | 30 jours | Bimensuel |

#### 3. Procédure Opérationnelle de Basculement (Failover Runbook)
En cas de défaillance majeure du site primaire de production :
1. **Détection Automatique & Alerte :** Les sondes externes constatent la perte de connectivité du site principal pendant 60 secondes consécutives. Déclenchement d'une alerte critique PagerDuty vers l'équipe d'astreinte 24/7.
2. **Promulgation du Secondaire (Patroni) :** Les réplicas de bases de données situés sur le site secondaire constatent l'absence de nœud primaire et élisent automatiquement le réplica le plus avancé au statut de maître d'écriture.
3. **Redirection du Trafic DNS (Anycast / Cloudflare) :** L'adresse IP virtuelle de l'API Gateway est basculée par modification automatisée des enregistrements DNS Anycast vers les répartiteurs de charge du site de secours (délai de propagation DNS < 60 secondes).
4. **Montée en Charge Kubernetes :** Le contrôleur ArgoCD synchronise immédiatement les instances applicatives sur le cluster secondaire pour absorber l'intégralité du trafic de production.

## 7. Dimensionnement Prévisionnel, Calculs IoT & TCO Green IT

### 7.1 Calculs Mathématiques de Volumétrie & Débits IoT
Pour dimensionner avec exactitude le réseau, le cluster Kafka et les moteurs de persistance, nous établissons les calculs mathématiques pour le parc cible de **50 000 capteurs** :

#### 1. Fréquence et Débit de Messages
* Nombre de capteurs actifs : $$N = 50\,000$$
* Intervalle d'émission périodique : $$T = 60\text{ secondes}$$
* Débit moyen de messages entrants :
  $$\text{Débit}_{\text{moyen}} = \frac{N}{T} = \frac{50\,000}{60} \approx 833.33\text{ messages/seconde}$$
* Coefficient de pointe matinal (démarrage massif des installations CVC et éclairage à 08h00) : $$K_{\text{pointe}} = 3.0$$
* Débit de pointe maximal :
  $$\text{Débit}_{\text{pointe}} = 833.33 \times 3.0 = 2\,500\text{ messages/seconde}$$

#### 2. Débit Réseau et Bande Passante
* Taille moyenne d'un payload JSON de télémétrie brut : $$S = 512\text{ octets}$$
* Débit binaire moyen réseau :
  $$\text{Bande Passante}_{\text{moyenne}} = 833.33 \times 512 = 426\,665\text{ octets/s} \approx 426.67\text{ Ko/s} = 3.41\text{ Mbps}$$
* Débit binaire de pointe réseau :
  $$\text{Bande Passante}_{\text{pointe}} = 2\,500 \times 512 = 1\,280\,000\text{ octets/s} = 1.28\text{ Mo/s} = 10.24\text{ Mbps}$$
* *Conclusion Réseau :* Une liaison fibre symétrique de 100 Mbps à 1 Gbps est très largement surdimensionnée pour absorber les flux IoT avec un facteur de confort supérieur à 10x.

#### 3. Volumétrie de Stockage Quotidienne, Mensuelle et Annuelle
* Volume brut quotidien généré :
  $$\text{Volume}_{\text{jour}} = 50\,000 \times \left(\frac{86\,400}{60}\right) \times 512\text{ octets} = 72\,000\,000 \times 512 = 36\,864\,000\,000\text{ octets} \approx 36.86\text{ Go/jour}$$
* Volume brut mensuel (30 jours) :
  $$\text{Volume}_{\text{mois}} = 36.86 \times 30 \approx 1\,105.9\text{ Go/mois} \approx 1.11\text{ To/mois}$$
* Volume brut annuel :
  $$\text{Volume}_{\text{an}} = 36.86 \times 365.25 \approx 13\,463\text{ Go/an} \approx 13.46\text{ To/an}$$

#### 4. Impact de la Compression TimescaleDB (Gain de 90%)
* Avec le partitionnement par chunk et la compression en colonnes de TimescaleDB (taux de compression mesuré de 9.1:1 sur les métriques énergétiques) :
  $$\text{Volume Réel Compressé}_{\text{mois}} \approx \frac{1.11\text{ To}}{9.1} \approx 122\text{ Go/mois}$$
  $$\text{Volume Réel Compressé}_{\text{an}} \approx \frac{13.46\text{ To}}{9.1} \approx 1.48\text{ To/an}$$
* *Conclusion Stockage :* Un volume utile de 4 To NVMe dédié à la base TimescaleDB permet de conserver plus de 2 années d'historique haute fréquence en ligne sans saturation.

### 7.2 Évaluation Budgétaire & TCO sur 3 Ans
L'évaluation du coût global de possession (**TCO - Total Cost of Ownership**) compare une solution Cloud Souverain Dédié (OVHcloud Bare Metal / Hosted Private Cloud) à une approche sur Hyperscaler américain (AWS / Azure) :

| Poste de Dépense d'Infrastructure | Solution Retenue : Cloud Souverain (OVHcloud) | Solution Alternative : Hyperscaler US (AWS) | Écart & Justification Économique |
| :--- | :---: | :---: | :--- |
| **Serveurs Dédiés / Compute K8s** (24 nœuds HA) | 4 200 € / mois | 8 900 € / mois | Les instances réservées AWS sont plus de 2x plus onéreuses sur les configurations RAM/CPU élevées. |
| **Stockage NVMe Haute Performance** (40 To utiles) | 1 100 € / mois | 3 600 € / mois | Facturation prohibitive des IOPS provisionnés (EBS io2) sur AWS comparativement au NVMe natif. |
| **Trafic Réseau Sortant (Egress Bandwidth)** | **Inclus (0 €)** | 1 450 € / mois | Facturation de ~0.08 $/Go chez AWS sur les téléchargements de rapports et flux API. |
| **Licences Logicielles & Systèmes** | 0 € (100% Open Source / Linux) | 0 € (100% Open Source) | Utilisation exclusive de technologies open source libres de droits de licence commerciale. |
| **Support Entreprise 24/7 & Sécurité** | 1 500 € / mois | 2 800 € / mois | Support technique de niveau 3 avec temps de réponse garanti < 15 minutes. |
| **Total Mensuel Récurrent** | **6 800 € / mois** | **16 750 € / mois** | **Économie de ~59 % en faveur du Cloud Souverain** |
| **Coût Total sur 3 Ans (TCO)** | **244 800 €** | **603 000 €** | **Gain net de 358 200 € sur la durée du projet** |

### 7.3 Démarche Green IT & Efficacité Énergétique du SI
En tant que solution logicielle dédiée à la transition écologique, GreenBreiZH se doit d'appliquer une stricte exemplarité environnementale à sa propre infrastructure numérique :
1. **Refroidissement Écologique par Eau (Watercooling) :** Les centres de données d'OVHcloud sélectionnés (Gravelines et Roubaix) utilisent un système breveté de refroidissement liquide sans climatisation mécanique polluante, affichant un indice d'efficacité énergétique exceptionnel : **PUE (Power Usage Effectiveness) = 1.12** (la moyenne mondiale de l'industrie s'établissant à 1.58).
2. **Mesure de l'Empreinte Carbone Logicielle (Kepler) :** Déploiement de l'agent **Kepler (Kubernetes Efficient Power Level Exporter)** sur tous les nœuds de calcul. Exploitant eBPF, Kepler mesure en temps réel la consommation électrique en Watts de chaque conteneur et microservice, permettant aux développeurs de traquer et corriger les portions de code énergivores.
3. **Langages à Très Faible Empreinte Carbone :** Le choix de **Go** pour l'ingestion IoT et de **PostgreSQL/TimescaleDB** en C/C++ divise par 5 la consommation d'énergie computationnelle par rapport à des architectures en langages interprétés non optimisés (Python non compilé ou Ruby).

## 8. Synthèse Globale & Feuille de Route de Déploiement

### 8.1 Matrice de Traçabilité des Exigences du Sujet
Le tableau ci-dessous établit la conformité rigoureuse du présent document avec chaque attente de l'énoncé de l'étude de cas :

| N° | Livrable Attendu (`EDC_Archi_Technique.pdf`) | Composants et Chapitres Dédiés | Statut de Couverture |
| :---: | :--- | :--- | :---: |
| **1** | **Schéma d'Architecture Technique** (Frontend, microservices, BDD, IoT, stockage) | **Chapitre 2 (Figure 1)** : Schéma détaillé 5 couches, flux réseau, protocoles sécurisés, découplage Kafka. | **100 % Conforme** |
| **2** | **Catalogue des Composants Techniques** (Technologies, fonctions, choix justifiés) | **Chapitre 3** : Catalogue exhaustif de 21 composants matériels et logiciels avec versions et justifications d'architecture. | **100 % Conforme** |
| **3** | **Diagramme de Déploiement** (Infrastructure matérielle, K8s, environnements, dimensionnement) | **Chapitre 4 (Figure 2)** : Topologie multi-environnements, cluster K8s multi-AZ, matrice de dimensionnement des 24 serveurs. | **100 % Conforme** |
| **4** | **Modèle Logique et Physique (MLD/MPD)** (Tables, collections, attributs, relations) | **Chapitre 5** : Schéma relationnel PostgreSQL, DDL, Hypertables TimescaleDB, schémas BSON MongoDB et arborescence S3. | **100 % Conforme** |
| **5** | **Plan de Sécurité et Gestion des Accès** (JWT/RBAC, cryptage, surveillance, continuité PCA/PRA) | **Chapitre 6 (Figure 3)** : Cinématique OIDC, payload JWT, matrice RBAC, coffre Vault, SIEM Wazuh/Falco, stratégie 3-2-1 et runbook PRA. | **100 % Conforme** |

### 8.2 Planning Prévisionnel de Déploiement par Phases
La mise en œuvre industrielle de l'architecture technique s'articule autour d'une feuille de route structurée en 4 phases opérationnelles sur une durée de 8 mois :

```text
┌─────────────────────────────────────────────────────────────────────────────────────────────────┐
│               FEUILLE DE ROUTE DE DÉPLOIEMENT TECHNIQUE — GREENBREIZH (8 MOIS)                  │
├────────────────────┬────────────────────┬────────────────────┬──────────────────────────────────┤
│ Phase 1 (Mois 1-2) │ Phase 2 (Mois 3-4) │ Phase 3 (Mois 5-6) │ Phase 4 (Mois 7-8)               │
│ Socle Réseau & K8s │ Ingestion IoT & BDD│ Microservices & IAM│ IA, Tests & Mise en Production   │
├────────────────────┼────────────────────┼────────────────────┼──────────────────────────────────┤
│ • Déploiement IaaS │ • Cluster Kafka    │ • Portail Web Next │ • Déploiement Moteur IA Python   │
│   Terraform multi-AZ │   KRaft & Schemas  │   & App Mobile     │ • Tests de charge massifs k6     │
│ • Installation K8s │ • Déploiement BDD  │ • Intégration IAM  │ • Exercice de sinistre PRA       │
│   Control Plane    │   TimescaleDB & PG │   Keycloak & OIDC  │ • Certification de sécurité      │
│ • Configuration    │ • Microservice Go  │ • Maillage de      │   et audit de code               │
│   VLANs & Bastion  │   d'Ingestion IoT  │   Services Istio   │ • Bascule commerciale en         │
│ • Vault & Cert-Mgr │ • Passerelles test │ • Vault Secrets    │   production (Go-Live)           │
└────────────────────┴────────────────────┴────────────────────┴──────────────────────────────────┘
```

---
*Fin du Dossier d'Architecture Technique GreenBreiZH — CFA INSTA Paris 2024.*
