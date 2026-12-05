<#
Checks that nothing personal or secret is about to be committed or shipped.
Run from anywhere:  powershell -ExecutionPolicy Bypass -File scripts\check-hygiene.ps1
Requires the folder to be a git repository (run "git init" first), because it checks
exactly the files that "git add ." would include (git's ignore rules respected).
Exit code 0 = clean, 1 = problem found.
#>
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root

if (-not (Test-Path '.git') -or -not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host 'ERROR: this folder is not a git repository yet. Run: git init -b main' -ForegroundColor Red
    exit 1
}

$files = @(git ls-files --cached --others --exclude-standard)
$problems = @()

# 1. File names / folders that must never be published
$badPath = '(^|/)(Elementa-Data|Vitsy-Data|backup|backups)(/|$)|(^|/)\.env(\.|$)|\.(pem|key|pfx|p12|elementa|vitsy|bak)$|progress[^/]*\.json$'
foreach ($f in $files) {
    if ($f -match $badPath) { $problems += "Forbidden file or folder: $f" }
}

# 2. Content that looks like exported progress, secrets or personal paths
$rules = @(
    @{ name = 'exported progress data';        rx = '"Qd"\s*:' },
    @{ name = 'private key block';             rx = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
    @{ name = 'GitHub token';                  rx = 'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}' },
    @{ name = 'AWS access key';                rx = 'AKIA[0-9A-Z]{16}' },
    @{ name = 'personal Windows user path';    rx = '[A-Za-z]:\\Users\\[^\\\s]+' }
)
$skipExt = '\.(png|ico|exe|zip|woff2?)$'
foreach ($f in $files) {
    if ($f -match $skipExt) { continue }
    if ($f -eq 'scripts/check-hygiene.ps1') { continue }
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { continue }
    $text = Get-Content -LiteralPath $f -Raw -ErrorAction SilentlyContinue
    if (-not $text) { continue }
    foreach ($r in $rules) {
        if ($text -match $r.rx) { $problems += "Possible $($r.name) in: $f" }
    }
}

if ($problems.Count -gt 0) {
    Write-Host 'Hygiene check FAILED:' -ForegroundColor Red
    $problems | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}
Write-Host "Hygiene check passed ($($files.Count) files examined)." -ForegroundColor Green
exit 0
