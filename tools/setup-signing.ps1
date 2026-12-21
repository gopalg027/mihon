# Run once on your own PC. Requires JDK keytool and authenticated GitHub CLI.
# A private PKCS12 keystore is stored outside the source checkout.
param([string]$Repository = "gopalg027/mihon")

$ErrorActionPreference = "Stop"
if (-not (Get-Command keytool -ErrorAction SilentlyContinue)) { throw "Install Java 21 or add your JDK's bin folder to PATH (keytool is required)." }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw "Install GitHub CLI and run gh auth login." }
gh auth status
if ($LASTEXITCODE -ne 0) { throw "Sign in using gh auth login first." }

$dir = Join-Path $env:LOCALAPPDATA "MihonLabSigning"
$store = Join-Path $dir "mihon-lab.p12"
$passFile = Join-Path $dir "password.txt"
$existing = gh secret list --repo $Repository
if ($LASTEXITCODE -ne 0) { throw "Cannot list repository secrets; check repository access." }
if ((-not (Test-Path $store)) -and ($existing -match "MIHON_LAB_SIGNING_KEY|MIHON_LAB_SIGNING_PASSWORD")) {
    throw "Signing secrets already exist but your local key is missing. Recover the original key; do not rotate it casually."
}
if ((Test-Path $store) -xor (Test-Path $passFile)) { throw "Signing files are incomplete. Recover both from backup first." }
New-Item -ItemType Directory -Force -Path $dir | Out-Null
if (-not (Test-Path $store)) {
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $bytes = New-Object byte[] 32
    $rng.GetBytes($bytes)
    $rng.Dispose()
    $password = [BitConverter]::ToString($bytes).Replace("-", "").ToLowerInvariant()
    $env:MIHON_LAB_KEY_PASSWORD = $password
    try {
        keytool -genkeypair -storetype PKCS12 -keystore $store -alias mihonlab -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=Mihon Lab" -storepass:env MIHON_LAB_KEY_PASSWORD -keypass:env MIHON_LAB_KEY_PASSWORD
        if ($LASTEXITCODE -ne 0) { throw "Key generation failed." }
        [IO.File]::WriteAllText($passFile, $password)
    } finally {
        Remove-Item Env:MIHON_LAB_KEY_PASSWORD -ErrorAction SilentlyContinue
    }
}
[Convert]::ToBase64String([IO.File]::ReadAllBytes($store)) | gh secret set MIHON_LAB_SIGNING_KEY --repo $Repository
if ($LASTEXITCODE -ne 0) { throw "Could not set signing key secret." }
[IO.File]::ReadAllText($passFile) | gh secret set MIHON_LAB_SIGNING_PASSWORD --repo $Repository
if ($LASTEXITCODE -ne 0) { throw "Could not set signing password secret." }
Write-Host "Signing is configured. Store an encrypted backup of $dir. Never commit or upload these files."
