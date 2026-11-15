# Étude de Cas : Architecture de Données pour GreenBreiZH

> **Établissement :** CFA INSTA – Paris 2ème
> **Formation :** Master 1 Architecte des Systèmes d'Information (Master SI)
> **Matière :** Architecture des Systèmes d'Information — Architecture de Données
> **Document de référence :** `EDC_Archi_Données.pdf` (Cours 4 TP)

---

## Sommaire

---

## 1. Contexte et Objectifs

GreenBreiZH est une société de services énergétiques spécialisée dans l'accompagnement des entreprises et des gestionnaires de grands immeubles commerciaux pour surveiller, analyser et optimiser leur consommation d'énergie. Pour répondre aux nouvelles exigences environnementales et renforcer l'efficacité énergétique de ses clients, GreenBreiZH déploie une plateforme SaaS collectant en temps réel des données issues de capteurs IoT afin de produire des recommandations IA personnalisées, des alertes de dépassement de seuil et des rapports de conformité réglementaire.

En tant qu'équipe d'architectes de données pour GreenBreiZH, notre mission consiste à concevoir et documenter l'architecture de données complète de la plateforme à travers les quatre livrables directeurs :

1. Le **Dictionnaire de Données** exhaustif des entités, attributs, types, formats, contraintes et relations.
2. Les **Modèles de Données (MCD et MLD)** lisibles et conformes aux normes relationnelles et séries temporelles.
3. Le **Document de Gouvernance et de Qualité des Données** (qualité, sécurité et conformité réglementaire).
4. Le **Catalogue des Données et Classification de la Sensibilité** (`Faible`, `Moyenne`, `Haute`, `Critique`) avec habilitations par rôle (`ADMINISTRATEUR`, `CLIENT`).

---

## 2. Livrable 1 : Dictionnaire de Données

> **Consigne (Sujet EDC) :**
> Créez un dictionnaire de données décrivant chaque entité de données utilisée par l'application. Pour chaque entité, précisez les attributs, leur type, leur format, ainsi que les contraintes associées (non nullité, unicité, etc.). Incluez les entités principales (`Utilisateur`, `Capteur`, `DonneeConsommation`, `Recommandation`, `Rapport`, `Notification`, `Zone`, ainsi que `Batiment`), les types et les relations.

*(Note : Les modèles relationnels et schémas associés sont synchronisés avec les 3 onglets du fichier Draw.io éditable : [`ARCHI_DONNEES_GREENBREIZH.drawio`](./ARCHI_DONNEES_GREENBREIZH.drawio)).*

### 2.1 Entité `Utilisateur` (PostgreSQL)

Représente les comptes accédant à la plateforme (`ADMINISTRATEUR` système GreenBreiZH ou `CLIENT` gestionnaire de bâtiments).

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_utilisateur` | `UUID` | `UUID v4` (36 car.) | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique de l'utilisateur |
| `nom` | `VARCHAR(100)` | Chaîne alphanumérique | `NOT NULL` | Nom de famille |
| `prenom` | `VARCHAR(100)` | Chaîne alphanumérique | `NOT NULL` | Prénom |
| `email` | `VARCHAR(255)` | Format e-mail (`RFC 5322`) | `NOT NULL`, `UNIQUE`, `CHECK` | Adresse e-mail de connexion et notification |
| `mot_de_passe_hash` | `VARCHAR(255)` | Hash `Argon2id` / `bcrypt` | `NOT NULL` | Empreinte chiffrée du mot de passe (jamais en clair) |
| `role` | `ENUM` | `ADMINISTRATEUR`, `CLIENT` | `NOT NULL` | Rôle RBAC déterminant les droits d'accès |
| `mfa_active` | `BOOLEAN` | `true` / `false` | `NOT NULL`, `DEFAULT TRUE` | Activation de l'authentification multifacteur |
| `date_creation` | `TIMESTAMPTZ` | `ISO-8601` (UTC) | `NOT NULL`, `DEFAULT NOW()` | Horodatage de création du compte |

### 2.2 Entité `Batiment` (PostgreSQL)

Représente un site ou immeuble commercial géré par un utilisateur client.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_batiment` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique du bâtiment |
| `nom_batiment` | `VARCHAR(150)` | Texte | `NOT NULL` | Nom usuel du site (ex. *Tour Armor*) |
| `adresse` | `VARCHAR(255)` | Adresse postale complète | `NOT NULL` | Localisation géographique du bâtiment |
| `surface_m2` | `DECIMAL(10,2)` | Nombre décimal positif | `NOT NULL`, `CHECK (> 0)` | Surface totale utilisée pour le calcul `kWh/m²` |
| `type_usage` | `VARCHAR(80)` | `BUREAUX`, `COMMERCE`, `ENTREPOT` | `NOT NULL` | Catégorie d'usage (référentiel Décret Tertiaire) |
| `id_utilisateur` | `UUID` | `UUID v4` | `FK -> Utilisateur`, `NOT NULL` | Référence vers le client propriétaire / gestionnaire |

### 2.3 Entité `Zone` (PostgreSQL)

Subdivision fonctionnelle ou géographique d'un bâtiment (étage, aile, plateau technique) portant un seuil d'alerte.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_zone` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique de la zone |
| `nom_zone` | `VARCHAR(120)` | Texte | `NOT NULL` | Libellé de la zone (ex. *Aile Nord - RDC*) |
| `etage` | `VARCHAR(30)` | Ex. `RDC`, `R+1`, `SS1` | `NULL` | Niveau ou étage |
| `surface_m2` | `DECIMAL(8,2)` | Nombre décimal positif | `NOT NULL`, `CHECK (> 0)` | Surface de la zone |
| `seuil_alerte_kw` | `DECIMAL(10,2)` | Nombre décimal `>= 0` | `NULL`, `CHECK (>= 0)` | Seuil de puissance maximal déclenchant une alerte |
| `id_batiment` | `UUID` | `UUID v4` | `FK -> Batiment`, `NOT NULL` | Bâtiment auquel appartient la zone |

### 2.4 Entité `Capteur` (PostgreSQL)

Équipement IoT physique installé dans une zone pour mesurer un flux énergétique donné.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_capteur` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant interne du capteur |
| `reference_serie` | `VARCHAR(64)` | Alphanumérique majuscule | `NOT NULL`, `UNIQUE` | Numéro de série matériel constructeur |
| `type_energie` | `ENUM` | `ELECTRICITE`, `GAZ`, `CHAUFFAGE`, `EAU` | `NOT NULL` | Type de fluide ou d'énergie mesuré |
| `unite_mesure` | `VARCHAR(16)` | `kWh`, `kW`, `m3` | `NOT NULL` | Unité de la grandeur collectée |
| `statut` | `ENUM` | `ACTIF`, `INACTIF`, `MAINTENANCE` | `NOT NULL`, `DEFAULT 'ACTIF'` | État opérationnel du capteur |
| `date_installation` | `DATE` | `YYYY-MM-DD` (`ISO-8601`) | `NOT NULL` | Date de mise en service dans la zone |
| `id_zone` | `UUID` | `UUID v4` | `FK -> Zone`, `NOT NULL` | Zone où est installé le capteur |

### 2.5 Entité `DonneeConsommation` (TimescaleDB — Séries Temporelles)

Enregistre chaque mesure horodatée transmise par les capteurs IoT. Stockée en hypertable partitionnée par le temps.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_donnee` | `BIGINT` / `UUID` | Entier 64 bits / `UUID` | `PK` (composite avec `horodatage`) | Identifiant de la mesure |
| `horodatage` | `TIMESTAMPTZ` | `YYYY-MM-DDTHH:MM:SSZ` | `PK`, `NOT NULL` | Timestamp UTC exact de la mesure IoT |
| `valeur` | `DECIMAL(12,4)` | Décimal `>= 0` | `NOT NULL`, `CHECK (>= 0)` | Index ou consommation mesurée dans l'unité du capteur |
| `puissance_kw` | `DECIMAL(10,3)` | Décimal `>= 0` | `NULL`, `CHECK (>= 0)` | Puissance instantanée appelée (pour contrôle de seuil) |
| `qualite_flag` | `ENUM` | `VALIDE`, `ESTIMEE`, `ANOMALIE` | `NOT NULL`, `DEFAULT 'VALIDE'` | Indicateur issu du contrôle qualité à l'ingestion |
| `id_capteur` | `UUID` | `UUID v4` | `FK -> Capteur`, `NOT NULL`, `UNIQUE(id_capteur, horodatage)` | Capteur émetteur (unicité anti-doublon) |

### 2.6 Entité `Recommandation` (PostgreSQL)

Action d'optimisation énergétique générée par le moteur IA pour une zone donnée.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_recommandation` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique de la recommandation |
| `titre` | `VARCHAR(180)` | Texte court | `NOT NULL` | Intitulé synthétique de l'action proposée |
| `description` | `TEXT` | Texte structuré | `NOT NULL` | Détail de l'anomalie détectée et consigne conseillée |
| `categorie` | `ENUM` | `HVAC`, `ECLAIRAGE`, `TARIF`, `EQUIPEMENT` | `NOT NULL` | Domaine technique concerné |
| `economie_estimee_kwh` | `DECIMAL(10,2)` | Décimal `>= 0` | `NOT NULL`, `CHECK (>= 0)` | Gain énergétique mensuel estimé |
| `economie_estimee_eur` | `DECIMAL(10,2)` | Décimal `>= 0` | `NOT NULL`, `CHECK (>= 0)` | Gain financier mensuel estimé en euros |
| `reduction_co2_kg` | `DECIMAL(10,2)` | Décimal `>= 0` | `NOT NULL`, `CHECK (>= 0)` | Empreinte carbone évitée (`kgCO2`) |
| `priorite` | `ENUM` | `HAUTE`, `MOYENNE`, `BASSE` | `NOT NULL` | Niveau d'impact |
| `statut` | `ENUM` | `EN_ATTENTE`, `APPLIQUEE`, `REPORTEE`, `IGNOREE` | `NOT NULL`, `DEFAULT 'EN_ATTENTE'` | Suivi de la décision du client |
| `date_generation` | `TIMESTAMPTZ` | `ISO-8601` | `NOT NULL` | Date de création par l'IA |
| `id_zone` | `UUID` | `UUID v4` | `FK -> Zone`, `NOT NULL` | Zone ciblée par la recommandation |

### 2.7 Entité `Rapport` (PostgreSQL + Stockage Objets S3)

Bilan officiel de conformité réglementaire (Décret Tertiaire / `OPERAT`, norme `ISO 50001`) généré pour un bâtiment.

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_rapport` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique du rapport |
| `titre` | `VARCHAR(200)` | Texte | `NOT NULL` | Titre du bilan réglementaire |
| `referentiel` | `ENUM` | `DECRET_TERTIAIRE`, `ISO_50001` | `NOT NULL` | Norme ou cadre légal appliqué |
| `periode_debut` | `DATE` | `YYYY-MM-DD` | `NOT NULL` | Début de la période auditée |
| `periode_fin` | `DATE` | `YYYY-MM-DD` | `NOT NULL`, `CHECK (>= periode_debut)` | Fin de la période auditée |
| `conso_totale_kwh` | `DECIMAL(14,2)` | Décimal `>= 0` | `NOT NULL`, `CHECK (>= 0)` | Consommation consolidée sur la période |
| `ratio_kwh_m2` | `DECIMAL(8,2)` | Décimal `>= 0` | `NOT NULL` | Indicateur réglementaire rapporté à la surface |
| `emissions_co2_tonnes` | `DECIMAL(10,3)` | Décimal `>= 0` | `NOT NULL` | Tonnes équivalent `CO2` émises |
| `statut_validation` | `ENUM` | `BROUILLON`, `VALIDE`, `TRANSMIS` | `NOT NULL` | État du workflow de certification |
| `chemin_pdf_s3` | `VARCHAR(512)` | URI `s3://.../*.pdf` | `NOT NULL`, `UNIQUE` | Emplacement chiffré du fichier PDF archivé |
| `date_generation` | `TIMESTAMPTZ` | `ISO-8601` | `NOT NULL` | Horodatage de génération |
| `id_batiment` | `UUID` | `UUID v4` | `FK -> Batiment`, `NOT NULL` | Bâtiment audité |
| `id_utilisateur` | `UUID` | `UUID v4` | `FK -> Utilisateur`, `NOT NULL` | Utilisateur responsable / destinataire du rapport |

### 2.8 Entité `Notification` (PostgreSQL)

Alerte ou message envoyé en temps réel à un utilisateur (dépassement de seuil, anomalie IA, rapport prêt, capteur hors ligne).

| Attribut | Type SQL | Format / Domaine | Contraintes | Description |
|---|---|---|---|---|
| `id_notification` | `UUID` | `UUID v4` | `PK`, `NOT NULL`, `UNIQUE` | Identifiant unique de la notification |
| `type_alerte` | `ENUM` | `DEPASSEMENT_SEUIL`, `ANOMALIE_IA`, `RAPPORT_PRET`, `CAPTEUR_HORS_LIGNE` | `NOT NULL` | Catégorie d'événement déclencheur |
| `niveau` | `ENUM` | `INFO`, `WARNING`, `CRITIQUE` | `NOT NULL` | Gravité de l'alerte |
| `canal` | `ENUM` | `PUSH`, `SMS`, `EMAIL` | `NOT NULL` | Canal d'acheminement utilisé |
| `message` | `TEXT` | Texte | `NOT NULL` | Contenu détaillé de l'alerte |
| `est_lue` | `BOOLEAN` | `true` / `false` | `NOT NULL`, `DEFAULT FALSE` | Statut d'acquittement / lecture |
| `date_envoi` | `TIMESTAMPTZ` | `ISO-8601` | `NOT NULL` | Horodatage d'émission |
| `id_utilisateur` | `UUID` | `UUID v4` | `FK -> Utilisateur`, `NOT NULL` | Destinataire de la notification |
| `id_zone` | `UUID` | `UUID v4` | `FK -> Zone`, `NULL` | Zone concernée (si applicable) |

---

## 3. Livrable 2 : Modèle Conceptuel de Données (MCD) & MLD

> **Consigne (Sujet EDC) :**
> Développez un Modèle Conceptuel de Données (MCD) représentant les principales entités et les relations entre elles (`Utilisateur`, `Capteur`, `DonneeConsommation`, `Recommandation`, `Rapport`, `Notification`, `Zone`, `Batiment`) avec les cardinalités, ainsi que le Modèle Logique de Données (MLD) lisible et conforme aux normes relationnelles.

### 3.1 Modèle Conceptuel de Données (MCD Merise)

![Modèle Conceptuel de Données (MCD) GreenBreiZH](tp4_diag_mcd.png)

### 3.2 Synthèse des Relations et Cardinalités du MCD

| Association | Entité A (Cardinalité) | Entité B (Cardinalité) | Justification métier |
|---|---|---|---|
| **Gère** | `Utilisateur` (`0,N`) | `Batiment` (`1,1`) | Un client gère de 0 à N bâtiments ; chaque bâtiment est rattaché à un gestionnaire principal. |
| **Contient** | `Batiment` (`1,N`) | `Zone` (`1,1`) | Un bâtiment comporte au moins une zone ; une zone appartient à un seul bâtiment. |
| **Équipe** | `Zone` (`0,N`) | `Capteur` (`1,1`) | Une zone héberge 0 à N capteurs IoT ; chaque capteur est posé dans une seule zone. |
| **Mesure** | `Capteur` (`0,N`) | `DonneeConsommation` (`1,1`) | Un capteur émet 0 à N relevés ; chaque relevé provient d'un capteur unique. |
| **Concerne** | `Zone` (`0,N`) | `Recommandation` (`1,1`) | Une zone reçoit 0 à N recommandations IA ; chaque recommandation cible une zone précise. |
| **Génère** | `Batiment` (`0,N`) | `Rapport` (`1,1`) | Un bâtiment dispose de 0 à N rapports annuels/mensuels ; un rapport porte sur un bâtiment. |
| **Valide / Consulte** | `Utilisateur` (`0,N`) | `Rapport` (`1,1`) | Un utilisateur génère/valide 0 à N rapports ; chaque rapport est rattaché à un responsable. |
| **Reçoit** | `Utilisateur` (`0,N`) | `Notification` (`1,1`) | Un utilisateur reçoit 0 à N alertes ; chaque notification a un destinataire identifié. |
| **Déclenche** | `Zone` (`0,N`) | `Notification` (`0,1`) | Le dépassement de seuil d'une zone peut déclencher une notification ciblée. |

### 3.3 Modèle Logique de Données (MLD Relationnel & TimescaleDB)

![Modèle Logique de Données (MLD) GreenBreiZH](tp4_diag_mld.png)

* **Choix d'architecture de persistance hybride :**
  * **PostgreSQL** héberge les 7 tables relationnelles transactionnelles (`UTILISATEUR`, `BATIMENT`, `ZONE`, `CAPTEUR`, `RECOMMANDATION`, `RAPPORT`, `NOTIFICATION`) en 3e Forme Normale (3NF) avec intégrité référentielle stricte (`PK` / `FK`).
  * **TimescaleDB** (extension séries temporelles de PostgreSQL) héberge `DONNEE_CONSO` partitionnée par intervalles de temps (`horodatage`) pour absorber des millions de relevés IoT par jour tout en permettant les jointures SQL directes avec `CAPTEUR` et `ZONE`.
  * **Stockage Objets (S3 / Blob)** conserve les fichiers binaires PDF des rapports certifiés référencés par `chemin_pdf_s3`.

---

## 4. Livrable 3 : Document de Gouvernance et de Qualité des Données

> **Consigne (Sujet EDC) :**
> Rédigez un document de gouvernance des données abordant la **qualité des données** (validation, détection d'anomalies, cohérence), la **sécurité des données** (gestion des accès, protection des données sensibles, chiffrement, RBAC) et la **conformité réglementaire**.

![Architecture de Gouvernance, Qualité et Sécurité des Données](tp4_diag_gouv.png)

### 4.1 Politique de Qualité des Données

Pour garantir des tableaux de bord fiables, des modèles IA pertinents et des bilans légaux opposables :

1. **Validation stricte à l'ingestion (Schema & Contraintes) :**
   * Chaque trame JSON envoyée par une passerelle IoT est contrôlée (présence de `id_capteur`, `horodatage` UTC valide, `valeur >= 0`, cohérence de l'unité avec le référentiel `Capteur`). Les trames malformées sont isolées en file de quarantaine (*Dead Letter Queue*).
2. **Déduplication et intégrité temporelle :**
   * Contrainte d'unicité sur `(id_capteur, horodatage)` pour éliminer les doublons réseau lors des reconnexions de passerelles.
   * Rejet ou marquage des horodatages futurs (dérive d'horloge > 5 minutes).
3. **Détection automatique des anomalies et valeurs aberrantes :**
   * **Contrôle de cohérence physique :** comparaison aux capacités maximales du compteur (ex. puissance appelée supérieure à la puissance souscrite × 2) et contrôle de monotonie sur les index cumulés.
   * **Détection statistique (*Z-score* / écart-type glissant) :** toute variation brutale inhabituelle ou série de valeurs strictement figées (capteur bloqué) passe `qualite_flag` à `ANOMALIE` et génère une notification technique.
4. **Gestion des trous de données (Complétude) :**
   * En cas de coupure temporaire d'un capteur, le service ETL peut produire une valeur interpolée marquée `qualite_flag = 'ESTIMEE'` afin de préserver la continuité des courbes tout en conservant la traçabilité exacte pour les audits.
5. **Indicateurs de suivi (KPIs Qualité) :** Taux de complétude (> 99,5 %), fraîcheur des données (< 60 secondes), taux d'anomalies par bâtiment et lignage complet (*Data Lineage*) jusqu'au rapport PDF.

### 4.2 Stratégie de Sécurité des Données

1. **Contrôle d'accès basé sur les rôles (RBAC) & Cloisonnement Multi-Tenant :**
   * Attribution stricte selon le principe du **moindre privilège** entre `ADMINISTRATEUR` et `CLIENT`.
   * Mise en place de politiques **RLS (*Row-Level Security*)** dans PostgreSQL : un `CLIENT` ne peut requêter que les bâtiments, zones, consommations, recommandations, notifications et rapports rattachés à son `id_utilisateur`.
2. **Authentification forte :**
   * Jetons `JWT` signés à durée de vie courte (`OAuth2 / OIDC`) via l'`API Gateway`, mots de passe hachés en **`Argon2id`** et **MFA obligatoire** (`mfa_active = TRUE`) pour tout compte `ADMINISTRATEUR` et recommandé pour les clients.
3. **Chiffrement de bout en bout :**
   * **En transit :** chiffrement **`TLS 1.3`** sur l'ensemble des flux (passerelles IoT `MQTTS`, appels API `HTTPS/WSS`, connexions inter-bases).
   * **Au repos :** chiffrement **`AES-256`** sur les volumes PostgreSQL, TimescaleDB, les sauvegardes et les buckets S3 hébergeant les rapports PDF (avec gestion des clés via KMS).
4. **Traçabilité, Audit & Résilience :**
   * Journalisation immuable de tous les accès aux entités critiques (`Utilisateur`, `Rapport`, modifications de configuration `Capteur` / seuils).
   * Sauvegardes chiffrées quotidiennes avec réplication inter-zones (RPO ≤ 15 min, RTO ≤ 1 h) et tests réguliers de restauration.

### 4.3 Conformité Réglementaire

1. **Protection des données personnelles (RGPD) :**
   * **Minimisation :** seules les données strictement nécessaires à l'authentification et aux alertes (`nom`, `prenom`, `email`, rôle) sont collectées.
   * **Droits des personnes :** mécanismes automatisés d'export (portabilité) et de suppression/anonymisation des données personnelles à la clôture d'un contrat (*droit à l'oubli*).
   * **Hébergement :** stockage exclusif dans des datacenters situés dans l'Union Européenne.
2. **Réglementation énergétique & environnementale (Décret Tertiaire / OPERAT & ISO 50001) :**
   * Conservation probante et horodatée des relevés agrégés et des rapports PDF certifiés pendant **10 ans minimum** pour répondre aux contrôles du Décret Tertiaire (plateforme `OPERAT`).
   * Distinction stricte entre données brutes mesurées (`VALIDE`) et données estimées (`ESTIMEE`) pour garantir la transparence lors des audits `ISO 50001`.

---

## 5. Livrable 4 : Catalogue des Données et Classification de la Sensibilité

> **Consigne (Sujet EDC) :**
> Répertoriez les principales entités de données, attribuez une classification de sensibilité (**Faible**, **Moyenne**, **Haute**, **Critique**), indiquez les rôles autorisés (`ADMINISTRATEUR`, `CLIENT`) et justifiez chaque classification.

### 5.1 Tableau Récapitulatif de Classification et Habilitations

| Entité | Données principales | Sensibilité | Rôles autorisés & Droits | Justification de la classification |
|---|---|---|---|---|
| **`Utilisateur`** | Identité, `email`, `mot_de_passe_hash`, `role`, état MFA | **Critique** | **`ADMINISTRATEUR`** : Lecture / Création / Désactivation (sans accès au mot de passe en clair)<br>**`CLIENT`** : Lecture / Modification de son propre profil uniquement | Contient des **données personnelles (RGPD)** et les secrets d'authentification. Une compromission permettrait une usurpation d'identité ou une élévation de privilèges. |
| **`Rapport`** | Bilans légaux `kWh/m²`, `CO2`, conformité Décret Tertiaire, PDF S3 | **Critique** | **`ADMINISTRATEUR`** : Lecture / Support technique / Archivage<br>**`CLIENT`** : Génération, Lecture et Téléchargement de ses propres rapports | Documents officiels à valeur juridique et financière (déclarations `OPERAT`, audits `ISO 50001`, données stratégiques RSE). Toute altération invaliderait la conformité. |
| **`DonneeConsommation`** | Courbes de charge temps réel (`horodatage`, `valeur`, `puissance_kw`) | **Haute** | **`ADMINISTRATEUR`** : Lecture technique (qualité / maintenance) & Purge<br>**`CLIENT`** : Lecture seule sur ses bâtiments | Révèle précisément l'activité opérationnelle, les horaires d'occupation et les habitudes d'un site commercial (risque d'espionnage industriel ou ciblage d'intrusion physique). |
| **`Notification`** | Alertes de dépassement, anomalies IA, destinataires, canaux SMS/e-mail | **Haute** | **`ADMINISTRATEUR`** : Supervision globale & Logs d'envoi<br>**`CLIENT`** : Lecture et Acquittement (`est_lue`) de ses alertes | Signale des incidents critiques de sécurité énergétique ou des vulnérabilités techniques en temps réel et contient des coordonnées de contact. |
| **`Batiment`** | Nom du site, adresse postale, surface `m²`, type d'usage | **Moyenne** | **`ADMINISTRATEUR`** : Création / Modification / Suppression<br>**`CLIENT`** : Lecture / Mise à jour des métadonnées de ses sites | Informations patrimoniales d'entreprise nécessaires aux calculs réglementaires, exposant la localisation et la taille des actifs immobiliers. |
| **`Capteur`** | Numéro de série matériel, type d'énergie, statut, date d'installation | **Moyenne** | **`ADMINISTRATEUR`** : CRUD complet (enrôlement, calibration, maintenance)<br>**`CLIENT`** : Lecture seule sur l'inventaire de ses sites | Donnée technique d'infrastructure IoT ; sa modification non autorisée fausserait la collecte ou couperait la télémétrie. |
| **`Recommandation`** | Conseils IA d'optimisation, gains estimés (`€`, `kWh`, `CO2`), statut | **Moyenne** | **`ADMINISTRATEUR`** : Lecture technique / Audit des modèles IA<br>**`CLIENT`** : Lecture et Changement de statut (`APPLIQUEE` / `REPORTEE`) | Reflète les pistes d'économies et faiblesses énergétiques d'un bâtiment ; confidentiel vis-à-vis des concurrents du client. |
| **`Zone`** | Libellé de zone, étage, surface, seuil d'alerte configuré | **Faible** | **`ADMINISTRATEUR`** : CRUD complet<br>**`CLIENT`** : Lecture et Paramétrage de `seuil_alerte_kw` sur ses zones | Métadonnées descriptives de découpage interne sans donnée personnelle ni secret d'authentification ; risque limité hors contexte client. |

### 5.2 Règles transverses de cohérence entre Classification et Accès
* **Principe de cloisonnement :** Le rôle `CLIENT` n'accède **jamais** aux données d'un autre client ni aux paramètres techniques d'administration système des capteurs (`reference_serie`, statut interne).
* **Principe de séparation des tâches :** Le rôle `ADMINISTRATEUR` gère l'infrastructure (`Capteur`, `Zone`, création de comptes `Utilisateur`) et la qualité technique, mais ne modifie pas arbitrairement les décisions métier du client (`statut` des recommandations) ni les chiffres bruts de consommation (`DonneeConsommation` en append-only).
