param(
    [Parameter(Position = 0)]
    [string]$Message = ("Update: {0}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss")),

    [switch]$StageAll
)

$ErrorActionPreference = "Continue"

function Exit-WithError {
    param([string]$Text)
    Write-Host "Error: $Text" -ForegroundColor Red
    exit 1
}

Write-Host "--- Sync start ---"

$insideRepo = git rev-parse --is-inside-work-tree 2>$null
if ($LASTEXITCODE -ne 0 -or $insideRepo -ne "true") {
    Exit-WithError "not inside a Git repository."
}

git remote get-url origin 1>$null 2>$null
if ($LASTEXITCODE -ne 0) {
    Exit-WithError "remote 'origin' is not configured."
}

$currentBranch = (git branch --show-current 2>$null).Trim()
if ([string]::IsNullOrWhiteSpace($currentBranch)) {
    Exit-WithError "could not determine current branch."
}

Write-Host "Branch: $currentBranch"

if ($StageAll) {
    git add -A
} else {
    git add -u
}
if ($LASTEXITCODE -ne 0) {
    Exit-WithError "failed to stage changes."
}

git diff --cached --quiet
$hasNoStagedChanges = ($LASTEXITCODE -eq 0)
if ($hasNoStagedChanges) {
    Write-Host "No staged changes to commit."
    if (-not $StageAll) {
        $untracked = git ls-files --others --exclude-standard
        if ($untracked) {
            Write-Host "Untracked files exist but were not staged."
            Write-Host "Run with -StageAll to include them."
        }
    }
    Write-Host "--- Sync complete (no commit) ---"
    exit 0
}

git commit -m $Message
if ($LASTEXITCODE -ne 0) {
    Exit-WithError "commit failed."
}

git push origin $currentBranch
if ($LASTEXITCODE -ne 0) {
    Exit-WithError "push failed."
}

Write-Host "--- Sync complete ---"
