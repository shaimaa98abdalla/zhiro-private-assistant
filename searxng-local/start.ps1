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
  $secretBytes = New-Object byte[] 32
  [System.Security.Cryptography.RandomNumberGenerator]::Fill($secretBytes)
  $secret = [Convert]::ToHexString($secretBytes).ToLowerInvariant()

  $passwordBytes = New-Object byte[] 24
  [System.Security.Cryptography.RandomNumberGenerator]::Fill($passwordBytes)
  $password = [Convert]::ToHexString($passwordBytes).ToLowerInvariant()

  Write-Host "Generating a private password hash..."
  $hash = docker run --rm caddy:2-alpine caddy hash-password --plaintext $password
  if ($LASTEXITCODE -ne 0 -or -not $hash) {
    throw "Could not generate the Caddy password hash."
  }

  @(
    "SEARXNG_SECRET=$secret"
    "SEARXNG_AUTH_USER=zhiro"
    "SEARXNG_AUTH_HASH=$($hash.Trim())"
  ) | Set-Content -Path $envFile -Encoding ascii

  Write-Host ""
  Write-Host "IMPORTANT: Save this one-time password securely; it is needed for the Preview secret."
  Write-Host "ZHIRO_BASIC_AUTH=zhiro:$password"
  Write-Host "The password is not written in plaintext to the .env file."
  Write-Host ""
} else {
  Write-Host "Using the existing .env. If you lost its generated password, delete .env and run this script again."
}

docker compose up -d
if ($LASTEXITCODE -ne 0) {
  throw "Docker Compose failed to start."
}

Write-Host ""
Write-Host "SearXNG, the password-protecting proxy, and the temporary Cloudflare Tunnel are starting."
Write-Host "Wait for a https://...trycloudflare.com URL below. Keep this terminal and Docker Desktop running."
Write-Host "Copy the URL and append /search for the SEARXNG_URL Preview variable."
Write-Host "Then add the one-time ZHIRO_BASIC_AUTH value printed above as the SEARXNG_BASIC_AUTH Preview secret."
Write-Host ""
docker compose logs -f cloudflared
