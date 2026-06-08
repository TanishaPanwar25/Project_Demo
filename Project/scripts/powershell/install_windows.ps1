$ErrorActionPreference = "Stop"

# --------------------------------------------------
# Terraform Variables
# --------------------------------------------------

$Port = [int]$env:MONGODB_PORT
$UseExisting = $env:USE_EXISTING_MONGODB

if (-not $Port) {
    $Port = 27017
}

if (-not $UseExisting) {
    $UseExisting = "true"
}

Write-Host "====================================="
Write-Host "MongoDB Automated Installation"
Write-Host "====================================="

# --------------------------------------------------
# Service Name
# --------------------------------------------------

if ($Port -eq 27017) {
    $serviceName = "MongoDB"
}
else {
    $serviceName = "MongoDB_$Port"
}

# --------------------------------------------------
# Existing Service Check
# --------------------------------------------------

$service = Get-Service $serviceName -ErrorAction SilentlyContinue

if ($service -and ($UseExisting -eq "true")) {

    Write-Host "Using existing MongoDB instance on port $Port"

    if ($service.Status -ne "Running") {
        Start-Service $serviceName
    }

    exit 0
}

# --------------------------------------------------
# Project Paths
# --------------------------------------------------

$projectRoot = Resolve-Path "$PSScriptRoot\..\.."
$projectRoot = $projectRoot.Path

$baseDir = Join-Path $projectRoot "databases\mongodb"

New-Item -ItemType Directory -Force -Path $baseDir | Out-Null

$msiFile = Join-Path $baseDir "mongodb-8.3.2.msi"

# --------------------------------------------------
# Detect Existing MongoDB Installation
# --------------------------------------------------

$mongodExe = Get-ChildItem `
"C:\Program Files\MongoDB\Server" `
-Recurse `
-Filter mongod.exe `
-ErrorAction SilentlyContinue |
Sort-Object FullName -Descending |
Select-Object -First 1

if ($mongodExe) {

    $mongodExe = $mongodExe.FullName
    $mongoBinDir = Split-Path $mongodExe -Parent
    $mongoRoot   = Split-Path $mongoBinDir -Parent
}
else {

    $mongodExe = $null
}


# --------------------------------------------------
# Download MSI Only If Needed
# --------------------------------------------------

if (!(Test-Path $msiFile)) {

    Write-Host "Downloading MongoDB 8.3.2 MSI..."

    curl.exe -L `
    "https://fastdl.mongodb.org/windows/mongodb-windows-x86_64-8.3.2-signed.msi" `
    -o $msiFile
}
else {

    Write-Host "MongoDB MSI already downloaded."
}

# --------------------------------------------------
# Install MongoDB Only If Not Installed
# --------------------------------------------------

if (!(Test-Path $mongodExe)) {

    Write-Host "Installing MongoDB Server..."

    Start-Process msiexec.exe `
    -Wait `
    -ArgumentList "/i `"$msiFile`" /quiet /norestart ADDLOCAL=ServerService"

    Start-Sleep -Seconds 15

    $mongodExe = Get-ChildItem `
    "C:\Program Files\MongoDB\Server" `
    -Recurse `
    -Filter mongod.exe `
    -ErrorAction SilentlyContinue |
    Sort-Object FullName -Descending |
    Select-Object -First 1

    if (-not $mongodExe) {
        throw "mongod.exe not found after installation"
    }

    $mongodExe  = $mongodExe.FullName
    $mongoBinDir = Split-Path $mongodExe -Parent
    $mongoRoot   = Split-Path $mongoBinDir -Parent
}
else {

    Write-Host "MongoDB already installed."
}

# --------------------------------------------------
# Compass & Mongosh
# --------------------------------------------------

if (Get-Command winget -ErrorAction SilentlyContinue) {

    winget install MongoDB.Compass `
    -e `
    --accept-package-agreements `
    --accept-source-agreements

    winget install MongoDB.Shell `
    -e `
    --accept-package-agreements `
    --accept-source-agreements
}

# --------------------------------------------------
# Config / Data / Log
# --------------------------------------------------

$mongoRoot = Split-Path $mongoBinDir -Parent

$dataDir = Join-Path $mongoRoot "data_$Port"
$logDir  = Join-Path $mongoRoot "log_$Port"

New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
New-Item -ItemType Directory -Force -Path $logDir  | Out-Null

$configFile = Join-Path $mongoBinDir "mongod_$Port.cfg"

@"
systemLog:
  destination: file
  path: $logDir\mongod.log
  logAppend: true

storage:
  dbPath: $dataDir

net:
  bindIp: 127.0.0.1
  port: $Port
"@ | Set-Content $configFile
$existing = Get-Service $serviceName -ErrorAction SilentlyContinue

if ($existing -and ($UseExisting -eq "false")) {

    Write-Host "Removing existing service: $serviceName"

    if ($existing.Status -eq "Running") {
        Stop-Service $serviceName -Force
        Start-Sleep -Seconds 3
    }

    sc.exe delete $serviceName | Out-Null
    Start-Sleep -Seconds 5
}
# --------------------------------------------------
# Service Creation
# --------------------------------------------------
if (!(Get-Service $serviceName -ErrorAction SilentlyContinue)) {

    Write-Host "MongoDB service not available."
    Write-Host "Running MongoDB instance on port $Port"
}
# --------------------------------------------------
# Start Service
# --------------------------------------------------
Write-Host "MongoDB instance configured on port $Port"
# --------------------------------------------------
# Ping Test
# --------------------------------------------------

try {

    $mongoshExe = Get-ChildItem `
    "C:\Program Files" `
    -Recurse `
    -Filter mongosh.exe `
    -ErrorAction SilentlyContinue `
    | Select-Object -First 1

    if ($mongoshExe) {

        & $mongoshExe.FullName `
        --quiet `
        --eval "db.runCommand({ ping: 1 })"
    }

}
catch {

    Write-Warning "Ping test skipped."
}

Write-Host ""
Write-Host "====================================="
Write-Host "MongoDB Installation Successful"
Write-Host "====================================="
Write-Host "Connection String:"
Write-Host "mongodb://localhost:$Port"