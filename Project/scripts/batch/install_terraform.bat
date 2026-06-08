@echo off
setlocal

if not exist "..\..\tools\terraform" (
    mkdir "..\..\tools\terraform"
)

if exist "..\..\tools\terraform\terraform.exe" (
    echo Terraform already installed. Skipping download...
) else (
    echo Downloading Terraform...

    powershell -Command "Invoke-WebRequest -Uri 'https://releases.hashicorp.com/terraform/1.13.0/terraform_1.13.0_windows_amd64.zip' -OutFile '..\..\tools\terraform.zip'"

    echo Extracting Terraform...

    powershell -Command "Expand-Archive '..\..\tools\terraform.zip' -DestinationPath '..\..\tools\terraform' -Force"

    del "..\..\tools\terraform.zip"

    echo Terraform Installed Successfully.
)

pause