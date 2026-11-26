FROM python:3.14

#Crée le dossier /app dans le conteneur et s'y déplace
WORKDIR /app

# Création d'un groupe et d'un utilisateur 
RUN groupadd -r appgroup && useradd -r -g appgroup appuser

#Copie du dossier du projet (filtré par .dockerignore) en donnant les droits à appuser
COPY --chown=appuser:appgroup . .

# Bascule sur l'utilisateur non-root pour l'exécution
USER appuser

CMD ["python", "app.py"]
