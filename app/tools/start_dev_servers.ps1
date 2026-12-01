param(
  [int]$DataPort = 8080,
  [int]$WebPort = 8081,
  [string]$WebDir = "build/web"
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dataScript = Join-Path $root 'tools/serve_public_data.py'
$webScript = Join-Path $root 'tools/serve_web.py'
if (!(Test-Path $dataScript)) { throw "Missing $dataScript" }
if (!(Test-Path $webScript)) { throw "Missing $webScript" }

function Test-PortFree([int]$Port) {
  $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
  return -not $conn
}
foreach ($p in @($DataPort,$WebPort)) {
  if (-not (Test-PortFree $p)) { throw "Port $p is already in use" }
}

$dataOut = Join-Path $env:TEMP "arabic-news-data-$DataPort.out.log"
$dataErr = Join-Path $env:TEMP "arabic-news-data-$DataPort.err.log"
$webOut  = Join-Path $env:TEMP "arabic-news-web-$WebPort.out.log"
$webErr  = Join-Path $env:TEMP "arabic-news-web-$WebPort.err.log"

$data = Start-Process -FilePath python -ArgumentList @('-u', $dataScript, "$DataPort") -WorkingDirectory $root -PassThru -RedirectStandardOutput $dataOut -RedirectStandardError $dataErr
$web  = Start-Process -FilePath python -ArgumentList @('-u', $webScript, "$WebPort", $WebDir) -WorkingDirectory $root -PassThru -RedirectStandardOutput $webOut -RedirectStandardError $webErr

Write-Output "DATA_PID=$($data.Id) DATA_URL=http://127.0.0.1:$DataPort/latest.json"
Write-Output "WEB_PID=$($web.Id)  WEB_URL=http://127.0.0.1:$WebPort/index.html"
Write-Output "DATA_LOG=$dataOut"; Write-Output "DATA_ERR=$dataErr"
Write-Output "WEB_LOG=$webOut"; Write-Output "WEB_ERR=$webErr"
Write-Output "Stop with: Stop-Process -Id $($data.Id),$($web.Id)"
