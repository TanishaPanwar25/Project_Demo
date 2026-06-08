@echo off
setlocal

if not exist "..\..\tools\terraform\terraform.exe" (
    echo Terraform is not installed.
    echo Run install_terraform.bat first.
    pause
    exit /b 1
)

cd /d "%~dp0..\..\terraform\mysql"

..\..\tools\terraform\terraform.exe init

..\..\tools\terraform\terraform.exe apply -auto-approve

pause