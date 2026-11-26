param(
    [string]$GitLabUrl = "https://gitlab.com",
    [string]$RegistrationToken = ""
)

# Verification de la presence du token
if (-not $RegistrationToken) {
    Write-Host "Usage: .\register-gitlab-runner.ps1 -RegistrationToken <VOTRE_TOKEN>"
    Write-Host "Le token se trouve dans GitLab: Settings > CI/CD > Runners"
    exit 1
}

# Verification que le conteneur du runner tourne
$containerRunning = docker ps --filter "name=homelab_gitlab_runner" --filter "status=running" -q
if (-not $containerRunning) {
    Write-Host "Erreur : le conteneur homelab_gitlab_runner n'est pas demarre."
    Write-Host "Lancez d'abord la stack avec : docker compose up -d"
    exit 1
}

Write-Host "Enregistrement du runner aupres de $GitLabUrl..."

# Commande d'enregistrement non interactive
docker exec -it homelab_gitlab_runner gitlab-runner register `
    --non-interactive `
    --url "$GitLabUrl" `
    --registration-token "$RegistrationToken" `
    --executor "docker" `
    --docker-image "docker:27-cli" `
    --description "runner-homelab-local" `
    --tag-list "homelab-docker,docker,ci" `
    --docker-volumes "/var/run/docker.sock:/var/run/docker.sock"

if ($LASTEXITCODE -eq 0) {
    Write-Host "Runner enregistre avec succes."
} else {
    Write-Host "Erreur lors de l'enregistrement du runner."
}
