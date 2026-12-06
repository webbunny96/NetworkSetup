
@echo off
chcp 65001 >nul
setlocal
title BUNNY Network Setup

echo ==========================================
echo       BUNNY NETWORK CONFIGURATION
echo ==========================================

:: Administrator check
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo.
echo [1/4] Starting network services...

for %%S in (FDResPub fdPHost SSDPSRV upnphost LanmanWorkstation) do (
    sc.exe config %%S start= auto >nul 2>&1
    net.exe start %%S >nul 2>&1
)

echo.
echo [2/4] Enabling firewall rules...

netsh advfirewall firewall set rule group="Network Discovery" new enable=Yes
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes

echo.
echo [3/4] Configuring credentials...

cmdkey /add:BUNNY-LAPTOP /user:a /pass:1111

echo.
echo [4/4] Connecting network folder...

net use Z: \\BUNNY-LAPTOP\Nabat /persistent:yes

if errorlevel 1 (
    echo [ERROR] Connection failed!
) else (
    echo [SUCCESS] Network folder connected!
    echo Drive: Z:
)

echo.
echo Configuration completed.
pause
