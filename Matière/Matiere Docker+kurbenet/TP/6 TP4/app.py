#Importe le module système Python (pour lister les fichiers et lire l'UID Linux).
import os
#Importe le module permettant de récupérer le nom de l'utilisateur courant.
import getpass

# Verification de l'utilisateur courant (instruction USER)
#Récupère le nom de l'utilisateur qui exécute le script (ici appuser).
user = getpass.getuser()
#Récupère l'identifiant numérique (UID) de l'utilisateur. S'il n'existe pas, il met "N/A".
uid = os.getuid() if hasattr(os, "getuid") else "N/A"
print(f"Utilisateur executant le conteneur :")
print(f"Utilisateur : {user} (UID: {uid})")
if user != "root":
    print("STATUT : SECURISE (Le conteneur ne tourne pas en root)\n")
else:
    print("STATUT : DANGER (Tourne en root)\n")

# Verification des fichiers copies (.dockerignore)
files = os.listdir("/app")
print(f"Fichiers présents dans /app après COPY:")
print(f"{files}")
if "secret.env" not in files:
    print("secret.env présent: NON (Protégé et bloqué par .dockerignore)")
else:
    print("secret.env présent: OUI (Fuite de secret !)")

