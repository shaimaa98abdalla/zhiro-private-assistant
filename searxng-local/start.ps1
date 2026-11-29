$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  throw "Docker Desktop is required. Install and start Docker Desktop, then run this script again."
}
docker info *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Docker Desktop is not running. Start it and run this script again."
}

$envFile = Join-Path $PSScriptRoot ".env"
if (-not (Test-Path $envFile)) {
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $secretBytes = New-Object byte[] 32
  $rng.GetBytes($secretBytes)
  $secret = [BitConverter]::ToString($secretBytes).Replace("-", "").ToLowerInvariant()

  $passwordBytes = New-Object byte[] 24
  $rng.GetBytes($passwordBytes)
  $password = [BitConverter]::ToString($passwordBytes).Replace("-", "").ToLowerInvariant()
  $rng.Dispose()

  Write-Host "Generating a private password hash..."
  $hash = docker run --rm caddy:2-alpine caddy hash-password --plaintext $password
  if ($LASTEXITCODE -ne 0 -or -not $hash) {
    throw "Could not generate the Caddy password hash."
  }

  @(
    "SEARXNG_SECRET=$secret"
    "SEARXNG_AUTH_USER=zhiro"
    "SEARXNG_AUTH_PASSWORD=$password"
    "SEARXNG_AUTH_HASH=$($hash.Trim().Replace('
  ) | Set-Content -Path $envFile -Encoding ascii
} else {
  Write-Host "Using the existing .env."
}

$envLines = Get-Content $envFile
$authLine = $envLines | Where-Object { $_ -match "^SEARXNG_AUTH_USER=" } | Select-Object -First 1
$passLine = $envLines | Where-Object { $_ -match "^SEARXNG_AUTH_PASSWORD=" } | Select-Object -First 1
if (-not $authLine -or -not $passLine) {
  throw "The .env file is missing the generated authentication values. Back it up, delete it, and run this script again."
}
$authUser = $authLine.Substring("SEARXNG_AUTH_USER=".Length)
$authPassword = $passLine.Substring("SEARXNG_AUTH_PASSWORD=".Length)
if (-not $authUser -or -not $authPassword) {
  throw "The .env file contains empty authentication values."
}
Write-Host ""
Write-Host "Preview secret value (copy it securely; do not share it in chat):"
Write-Host ("SEARXNG_BASIC_AUTH=" + $authUser + ":" + $authPassword)
Write-Host ""

docker compose up -d
if ($LASTEXITCODE -ne 0) {
  throw "Docker Compose failed to start."
}

Write-Host ""
Write-Host "SearXNG, the password-protecting proxy, and the temporary Cloudflare Tunnel are starting."
Write-Host "Wait for a https://...trycloudflare.com URL below. Keep this terminal and Docker Desktop running."
Write-Host "Copy the URL and append /search for the SEARXNG_URL Preview variable."
Write-Host "Add the one-time password value above as the SEARXNG_BASIC_AUTH Preview secret."
Write-Host ""
docker compose logs -f cloudflared
, '$'))"
  ) | Set-Content -Path $envFile -Encoding ascii
} else {
  Write-Host "Using the existing .env."
}

$envLines = Get-Content $envFile
$authLine = $envLines | Where-Object { $_ -match "^SEARXNG_AUTH_USER=" } | Select-Object -First 1
$passLine = $envLines | Where-Object { $_ -match "^SEARXNG_AUTH_PASSWORD=" } | Select-Object -First 1
if (-not $authLine -or -not $passLine) {
  throw "The .env file is missing the generated authentication values. Back it up, delete it, and run this script again."
}
$authUser = $authLine.Substring("SEARXNG_AUTH_USER=".Length)
$authPassword = $passLine.Substring("SEARXNG_AUTH_PASSWORD=".Length)
if (-not $authUser -or -not $authPassword) {
  throw "The .env file contains empty authentication values."
}
Write-Host ""
Write-Host "Preview secret value (copy it securely; do not share it in chat):"
Write-Host ("SEARXNG_BASIC_AUTH=" + $authUser + ":" + $authPassword)
Write-Host ""

docker compose up -d
if ($LASTEXITCODE -ne 0) {
  throw "Docker Compose failed to start."
}

Write-Host ""
Write-Host "SearXNG, the password-protecting proxy, and the temporary Cloudflare Tunnel are starting."
Write-Host "Wait for a https://...trycloudflare.com URL below. Keep this terminal and Docker Desktop running."
Write-Host "Copy the URL and append /search for the SEARXNG_URL Preview variable."
Write-Host "Add the one-time password value above as the SEARXNG_BASIC_AUTH Preview secret."
Write-Host ""
docker compose logs -f cloudflared
