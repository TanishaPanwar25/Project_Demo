@echo off

sc query MongoDB | find "RUNNING" >nul

if %errorlevel% neq 0 (
    echo Starting MongoDB service...
    net start MongoDB
)

echo Opening mongosh...
mongosh

pause