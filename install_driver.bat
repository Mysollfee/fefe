@echo off
echo ========================================
echo   Erafox Driver Installer
echo ========================================
echo.

REM Проверка прав администратора
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [-] This script requires Administrator privileges!
    echo [!] Right-click and select "Run as Administrator"
    pause
    exit /b 1
)

if not exist "Driver.sys" (
    echo [-] Driver.sys not found!
    echo [!] Run build_driver.bat first
    pause
    exit /b 1
)

echo [*] Choose installation method:
echo.
echo 1. Service Manager (requires test signing)
echo 2. kdmapper (no signature required)
echo 3. Enable test signing and reboot
echo 4. Exit
echo.
choice /c 1234 /n /m "Select option: "

if errorlevel 4 exit /b 0
if errorlevel 3 goto :testsigning
if errorlevel 2 goto :kdmapper
if errorlevel 1 goto :service

:service
echo.
echo [*] Installing via Service Manager...
echo.

REM Остановка существующего сервиса
sc query erafox >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Stopping existing service...
    sc stop erafox >nul 2>&1
    timeout /t 2 /nobreak >nul
    sc delete erafox >nul 2>&1
    timeout /t 1 /nobreak >nul
)

REM Создание сервиса
set DRIVER_PATH=%cd%\Driver.sys
echo [*] Creating service...
sc create erafox type= kernel binPath= "%DRIVER_PATH%" start= demand

if %errorlevel% neq 0 (
    echo [-] Failed to create service!
    pause
    exit /b 1
)

echo [*] Starting driver...
sc start erafox

if %errorlevel% neq 0 (
    echo [-] Failed to start driver!
    echo [!] Check if test signing is enabled
    echo [!] Run option 3 to enable test signing
    pause
    exit /b 1
)

echo.
echo [+] Driver installed and started successfully!
echo.
pause
exit /b 0

:kdmapper
echo.
echo [*] Using kdmapper...
echo.

if not exist "kdmapper.exe" (
    echo [-] kdmapper.exe not found!
    echo [!] Download from: https://github.com/TheCruZ/kdmapper/releases
    echo [!] Place kdmapper.exe in the same directory
    pause
    exit /b 1
)

echo [*] Loading driver with kdmapper...
kdmapper.exe Driver.sys

if %errorlevel% neq 0 (
    echo [-] kdmapper failed!
    pause
    exit /b 1
)

echo.
echo [+] Driver loaded successfully!
echo.
pause
exit /b 0

:testsigning
echo.
echo [*] Enabling test signing...
bcdedit /set testsigning on

if %errorlevel% neq 0 (
    echo [-] Failed to enable test signing!
    pause
    exit /b 1
)

echo.
echo [+] Test signing enabled!
echo [!] System will reboot in 10 seconds...
echo [!] Press Ctrl+C to cancel
timeout /t 10
shutdown /r /t 0
exit /b 0
