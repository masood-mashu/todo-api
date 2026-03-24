$ErrorActionPreference = "Stop"
$baseUrl = "http://localhost:3000"
$startedByScript = $false
$serverProcess = $null

function Is-PortListening {
  param([int]$Port)
  $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
  return [bool]$conn
}

function Wait-ForHealth {
  param(
    [string]$Url,
    [int]$Retries = 30,
    [int]$DelayMs = 300
  )

  for ($i = 0; $i -lt $Retries; $i++) {
    try {
      $health = Invoke-RestMethod -Method Get -Uri "$Url/health"
      if ($health.status -eq "OK") {
        return $true
      }
    } catch {
      Start-Sleep -Milliseconds $DelayMs
    }
  }

  return $false
}

try {
  if (-not (Is-PortListening -Port 3000)) {
    Write-Host "Starting API server for smoke tests..." -ForegroundColor Cyan
    $serverProcess = Start-Process -FilePath "node" -ArgumentList "src/server.js" -PassThru
    $startedByScript = $true
  } else {
    Write-Host "Using already-running API server on port 3000..." -ForegroundColor Yellow
  }

  if (-not (Wait-ForHealth -Url $baseUrl)) {
    Write-Host "Server did not become healthy in time." -ForegroundColor Red
    exit 1
  }

  & powershell -ExecutionPolicy Bypass -File "$PSScriptRoot/smoke-test.ps1"
  exit $LASTEXITCODE
}
finally {
  if ($startedByScript -and $serverProcess -and -not $serverProcess.HasExited) {
    Write-Host "Stopping temporary API server..." -ForegroundColor Cyan
    Stop-Process -Id $serverProcess.Id -Force -ErrorAction SilentlyContinue
  }
}
