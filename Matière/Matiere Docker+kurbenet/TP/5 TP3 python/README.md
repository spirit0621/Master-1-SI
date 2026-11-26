# 🐍 TP3 : Conteneurisation d'une Application Python (Dossier 5)

## 📌 Objectif
Créer et exécuter une image Docker personnalisée exécutant un script Python avec gestion de dépendances via `requirements.txt`.

---

## 📂 Fichiers du projet
* **`main.py`** : Script Python utilisant la bibliothèque `cowsay`.
* **`requirements.txt`** : Dépendance Python (`cowsay==6.1`).
* **`Dockerfile`** : Recette de construction de l'image.

---

## 🔍 Explication du `Dockerfile`
```dockerfile
FROM python:3.14
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
CMD ["python", "main.py"]
```

* `FROM python:3.14` : Image de base contenant l'interpréteur Python.
* `WORKDIR /app` : Création et sélection du répertoire de travail `/app`.
* `COPY . .` : Copie de tous les fichiers du dossier local dans `/app`.
* `RUN pip install -r requirements.txt` : Installation des dépendances lors du build.
* `CMD ["python", "main.py"]` : Lancement du script au démarrage.

---

## 🚀 Commandes à exécuter
```powershell
# 1. Construire l'image :
docker build -t tp3-python:1.0 .

# 2. Lancer le conteneur :
docker run --rm tp3-python:1.0
```
