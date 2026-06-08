$baseDir = (Resolve-Path "..\..\databases\mysql\server").Path
$dataDir = (Resolve-Path "..\..\databases\mysql\data").Path

Start-Process `
-FilePath "$baseDir\bin\mysqld.exe" `
-ArgumentList "--port=3307 --basedir=$baseDir --datadir=$dataDir"

Start-Sleep -Seconds 10

Write-Host "MySQL Started Successfully"