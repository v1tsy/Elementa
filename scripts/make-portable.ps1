<#
Builds the portable Elementa ZIP (no installer).

Run from the repository root:
    powershell -ExecutionPolicy Bypass -File scripts\make-portable.ps1

Local test build without the license gate (never publish the result):
    powershell -ExecutionPolicy Bypass -File scripts\make-portable.ps1 -SkipLicenseCheck

Needs: Rust, the Tauri CLI, git, and (for the license gate)
    cargo install cargo-deny  --locked
    cargo install cargo-about --locked
#>
param([switch]$SkipLicenseCheck)

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $root

function Fail($msg) { Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }
function Step($msg) { Write-Host ""; Write-Host "== $msg" -ForegroundColor Cyan }

# --- tools ---
cargo tauri --version | Out-Null
if ($LASTEXITCODE -ne 0) { Fail 'The Tauri CLI is missing. Install it with: cargo install tauri-cli --version "^2" --locked' }

# --- version (from src-tauri\Cargo.toml) ---
$cargoToml = Get-Content 'src-tauri\Cargo.toml' -Raw
$vm = [regex]::Match($cargoToml, '(?m)^version\s*=\s*"([^"]+)"')
if (-not $vm.Success) { Fail 'Could not read the version from src-tauri\Cargo.toml' }
$version = $vm.Groups[1].Value
$name = "Elementa-$version-windows-x64-portable"

$dist = Join-Path $root 'dist'
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$stage = Join-Path $dist $name

# --- 1. element data must be unchanged ---
Step 'Checking the element table (118 elements, unchanged)'
$html = [IO.File]::ReadAllText((Join-Path $root 'ui\index.html'), [Text.Encoding]::UTF8)
$dm = [regex]::Match($html, 'const D=`([^`]*)`')
if (-not $dm.Success) { Fail 'Element table (const D) not found in ui\index.html' }
$data = $dm.Groups[1].Value.Replace("`r`n", "`n")
$rows = @($data.Trim() -split "`n")
if ($rows.Count -ne 118) { Fail "Expected 118 element rows, found $($rows.Count)" }
$sha = [Security.Cryptography.SHA256]::Create()
$hash = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($data))) -replace '-', '').ToLower()
$expected = (Get-Content 'scripts\elements.sha256' -Raw).Trim().ToLower()
if ($hash -ne $expected) { Fail "Element table differs from the recorded fingerprint.`n  expected $expected`n  found    $hash" }
Write-Host "OK: 118 rows, fingerprint $($hash.Substring(0,16))..."

# --- 2. no personal data / secrets in the repository ---
Step 'Checking for personal data and secrets'
if ($SkipLicenseCheck -and -not (Test-Path (Join-Path $root '.git'))) {
    Write-Host 'WARNING: not a git repository yet - hygiene check skipped (allowed for test builds only).' -ForegroundColor Yellow
} else {
    & (Join-Path $root 'scripts\check-hygiene.ps1')
    if ($LASTEXITCODE -ne 0) { Fail 'Hygiene check failed - fix the items above before building a release.' }
}

# --- 3. licenses ---
if ($SkipLicenseCheck) {
    Write-Host 'WARNING: license check skipped. Do NOT publish this build.' -ForegroundColor Yellow
    $name = "$name-TEST-ONLY"
    $stage = Join-Path $dist $name
} else {
    Step 'Checking dependency licenses (cargo-deny)'
    if (-not (Get-Command cargo-deny -ErrorAction SilentlyContinue)) { Fail 'cargo-deny is missing. Install it with: cargo install cargo-deny --locked' }
    if (-not (Get-Command cargo-about -ErrorAction SilentlyContinue)) { Fail 'cargo-about is missing. Install it with: cargo install cargo-about --locked' }
    Push-Location (Join-Path $root 'src-tauri')
    cargo deny check --config ..\deny.toml licenses
    $denyExit = $LASTEXITCODE
    Pop-Location
    if ($denyExit -ne 0) { Fail 'cargo-deny found a dependency license that is not on the allow-list (see above).' }

    Step 'Generating third-party license notices (cargo-about)'
    Push-Location (Join-Path $root 'src-tauri')
    cargo about generate --config ..\about.toml --output-file ..\dist\THIRD_PARTY_LICENSES.html ..\about.hbs
    $aboutExit = $LASTEXITCODE
    Pop-Location
    if ($aboutExit -ne 0 -or -not (Test-Path (Join-Path $dist 'THIRD_PARTY_LICENSES.html'))) { Fail 'cargo-about failed (see above).' }
}

# --- 4. build ---
Step 'Building the release executable (cargo tauri build)'
cargo tauri build
if ($LASTEXITCODE -ne 0) { Fail 'cargo tauri build failed.' }
$exe = Join-Path $root 'src-tauri\target\release\elementa.exe'
if (-not (Test-Path $exe)) { Fail "Executable not found: $exe" }

# --- 5. stage exactly the files that belong in the ZIP ---
Step 'Staging the portable folder'
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item $exe (Join-Path $stage 'Elementa.exe')
Copy-Item 'LICENSE' $stage
Copy-Item 'THIRD_PARTY_NOTICES.md' $stage
Copy-Item 'packaging\README.txt' $stage
$allowed = @('Elementa.exe', 'LICENSE', 'THIRD_PARTY_NOTICES.md', 'README.txt')
if (-not $SkipLicenseCheck) {
    Move-Item (Join-Path $dist 'THIRD_PARTY_LICENSES.html') $stage
    $allowed += 'THIRD_PARTY_LICENSES.html'
}
$found = @(Get-ChildItem $stage -Recurse -Force | ForEach-Object { $_.FullName.Substring($stage.Length + 1) })
$unexpected = @($found | Where-Object { $allowed -notcontains $_ })
$missing = @($allowed | Where-Object { $found -notcontains $_ })
if ($unexpected.Count -gt 0) { Fail "Unexpected files in the release folder: $($unexpected -join ', ')" }
if ($missing.Count -gt 0) { Fail "Missing files in the release folder: $($missing -join ', ')" }

# --- 6. zip + checksums ---
Step 'Creating the ZIP and checksums'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = Join-Path $dist "$name.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, [IO.Compression.CompressionLevel]::Optimal, $true)
$sums = @()
foreach ($f in @($zip, (Join-Path $stage 'Elementa.exe'))) {
    $h = (Get-FileHash $f -Algorithm SHA256).Hash.ToLower()
    $sums += "$h  $(Split-Path $f -Leaf)"
}
Set-Content -Path (Join-Path $dist 'SHA256SUMS.txt') -Value $sums -Encoding ascii

$za = [IO.Compression.ZipFile]::OpenRead($zip)
$entries = @($za.Entries | ForEach-Object { $_.FullName })
$za.Dispose()

Write-Host ""
Write-Host 'DONE' -ForegroundColor Green
Write-Host "ZIP:       $zip"
Write-Host 'Contents:'
$entries | ForEach-Object { Write-Host "  $_" }
Write-Host 'Checksums (also saved in dist\SHA256SUMS.txt):'
$sums | ForEach-Object { Write-Host "  $_" }
Write-Host ""
Write-Host "Portable app: $(Join-Path $stage 'Elementa.exe')" -ForegroundColor Green
if (-not $env:CI) { Start-Process explorer.exe $stage }
