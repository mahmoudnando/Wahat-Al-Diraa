@echo off
setlocal

set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend\Wa7at_ElDr3yah_API.exe"
set "APP=%ROOT%app\wahat_al_diraa.exe"
set "ASPNETCORE_ENVIRONMENT=Portable"
set "ASPNETCORE_URLS=http://127.0.0.1:5086"
set "Database__DataDirectory=%LOCALAPPDATA%\WahatAlDiraa"

if not exist "%Database__DataDirectory%" mkdir "%Database__DataDirectory%"

powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:5086/api/Auth/login' -Method Post -ContentType 'application/json' -Body '{\"email\":\"owner@wahat.local\",\"password\":\"Owner@123\"}' -TimeoutSec 1 | Out-Null; exit 0 } catch { exit 1 }" >nul 2>nul
if errorlevel 1 (
  start "Wahat Al Diraa Backend" /min "%BACKEND%"
  timeout /t 4 /nobreak >nul
)

start "" "%APP%"
