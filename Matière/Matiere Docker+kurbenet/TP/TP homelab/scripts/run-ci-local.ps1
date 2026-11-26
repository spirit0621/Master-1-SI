$ErrorActionPreference = "Stop"

Write-Host "Verification locale du pipeline CI/CD..."

# Etape 1 : Lint YAML et structure des fichiers
Write-Host "1. Verification de la presence des fichiers..."
$requiredFiles = @(".dockerignore", ".env.example", ".gitlab-ci.yml", "compose.yaml", "config/homepage/services.yaml", "config/homepage/settings.yaml", "config/homepage/widgets.yaml")
foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        Write-Error "Fichier manquant : $file"
        exit 1
    }
}
Write-Host "Tous les fichiers requis sont presents."

# Etape 2 : Audit de securite (.env et secrets)
Write-Host "2. Verification de l'absence de fuite du fichier .env dans Git..."
$trackedEnv = git ls-files .env
if ($trackedEnv) {
    Write-Error "Le fichier .env est suivi par Git."
    exit 1
}

$composeText = Get-Content "compose.yaml" -Raw
if ($composeText -match "privileged:\s*true") {
    Write-Error "Mode privileged detecte dans compose.yaml."
    exit 1
}
if ($composeText -notmatch "internal:\s*true") {
    Write-Error "Le reseau db-net n'est pas configure en internal: true."
    exit 1
}
Write-Host "Audit de securite valide."

# Etape 3 : Validation syntaxique Docker Compose
Write-Host "3. Validation de la configuration Docker Compose..."
docker compose --env-file .env.example config -q
if ($LASTEXITCODE -ne 0) {
    Write-Error "La validation docker compose config a echoue."
    exit 1
}

$services = docker compose --env-file .env.example config --services
$count = ($services | Measure-Object).Count
Write-Host "Nombre de services detectes dans compose.yaml : $count"
if ($count -lt 10) {
    Write-Error "Moins de 10 services detectes dans compose.yaml."
    exit 1
}

Write-Host "Tous les tests locaux du pipeline CI/CD ont reussi."