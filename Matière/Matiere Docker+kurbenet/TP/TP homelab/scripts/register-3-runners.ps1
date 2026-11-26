param(
    [Parameter(Mandatory=$true)]
    [string]$GitLabUrl,

    [Parameter(Mandatory=$true)]
    [string]$RegistrationToken
)

# Liste des 3 runners avec leurs conteneurs et tags respectifs
$runners = @(
    @{ Container = "gitlab_runner_lint"; Tag = "runner-lint"; Desc = "runner-lint-syntaxe" },
    @{ Container = "gitlab_runner_security"; Tag = "runner-security"; Desc = "runner-security-audit" },
    @{ Container = "gitlab_runner_validate"; Tag = "runner-validate"; Desc = "runner-validate-compose" }
)

Write-Host "Enregistrement des 3 runners aupres de $GitLabUrl..."

foreach ($r in $runners) {
    $cName = $r.Container
    $tag = $r.Tag
    $desc = $r.Desc

    # Verification que le conteneur tourne sur la machine
    $isRunning = docker ps --filter "name=$cName" --filter "status=running" -q
    if (-not $isRunning) {
        Write-Host "Attention : le conteneur $cName n'est pas demarre. Etape ignoree."
        continue
    }

    Write-Host "Enregistrement de $cName avec le tag $tag..."
    docker exec -it $cName gitlab-runner register `
        --non-interactive `
        --url "$GitLabUrl" `
        --registration-token "$RegistrationToken" `
        --executor "docker" `
        --docker-image "docker:27-cli" `
        --description "$desc" `
        --tag-list "$tag,docker" `
        --docker-volumes "/var/run/docker.sock:/var/run/docker.sock"

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Runner $cName enregistre avec succes."
    } else {
        Write-Host "Erreur lors de l'enregistrement de $cName."
    }
}

Write-Host "Operation terminee."
