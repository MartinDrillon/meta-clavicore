# Setup Agent Manager — prépare un worktree Kilo pour MetaClavicore.
# Lancé depuis le worktree, avec WORKTREE_PATH et REPO_PATH fournis par Agent Manager.

$ErrorActionPreference = 'Stop'

$worktree = if ($env:WORKTREE_PATH) { (Resolve-Path -LiteralPath $env:WORKTREE_PATH).Path } else { $null }
$repo = if ($env:REPO_PATH) { (Resolve-Path -LiteralPath $env:REPO_PATH).Path } else { $null }

if (Test-Path -LiteralPath "clavicore") {
    git -C clavicore submodule update --init --recursive
    if (-not $env:PICO_SDK_PATH) {
        Write-Host "PICO_SDK_PATH non défini. Renseigne-le (voir clavicore/tests/build_clavier_windows.md : C:/Users/marti/.pico-sdk/sdk/2.3.1) avant de configurer CMake."
    }
    if ($worktree -and $repo -and $worktree -ne $repo) {
        Write-Host "Worktree détecté : les caches CMake de clavicore/build/ contiennent des chemins absolus. Reconfigure dans un dossier de build propre (ex. clavicore/build/clavier-worktree)."
    }
} elseif ($worktree -and $repo -and $worktree -ne $repo) {
    Write-Host "Info MetaClavicore : clavicore/ et zmk-config-itemMXdeux/ sont des clones Git indépendants ignorés par .gitignore racine ; ils ne sont pas dupliqués automatiquement dans un worktree racine."
}
