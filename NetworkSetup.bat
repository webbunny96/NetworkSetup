
@echo off
chcp 65001 >nul
title BUNNY Network Setup

echo ==========================================
echo       BUNNY NETWORK CONFIGURATION
echo ==========================================
echo.

:: Перевірка прав адміністратора
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo [1/4] Starting network services...

:: Мережеве виявлення
for %%S in (
    FDResPub
    fdPHost
    SSDPSRV
    upnphost
    LanmanWorkstation
    LanmanServer
) do (
    sc config %%S start= auto >nul 2>&1
    net start %%S >nul 2>&1
)

echo [2/4] Enabling firewall rules...

:: Увімкнення мережевого виявлення
netsh advfirewall firewall set rule group="Network Discovery" new enable=Yes >nul 2>&1

:: Увімкнення спільного доступу до файлів
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes >nul 2>&1

echo [3/4] Configuring network credentials...

:: Видалення попереднього підключення
net use \\BUNNY-LAPTOP\Nabat /delete /y >nul 2>&1

:: Збереження облікових даних
cmdkey /add:BUNNY-LAPTOP /user:a /pass:1111

echo [4/4] Connecting network folder...

:: Підключення мережевої папки
net use Z: \\BUNNY-LAPTOP\Nabat /persistent:yes

if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] Network folder connected!
    echo Location: Z:
    echo Path: \\BUNNY-LAPTOP\Nabat
) else (
    echo.
    echo [ERROR] Could not connect network folder.
    echo Check network connection and permissions.
)

echo.
echo ==========================================
echo Configuration completed.
echo ==========================================
pause
