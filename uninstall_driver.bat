@echo off
echo ========================================
echo   Erafox Driver Uninstaller
echo ========================================
echo.

REM Проверка прав администратора
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [-] This script requires Administrator privileges!
    pause
    exit /b 1
)

echo [*] Stopping driver...
sc stop erafox >nul 2>&1

if %errorlevel% equ 0 (
    echo [+] Driver stopped
) else (
    echo [!] Driver not running or already stopped
)

timeout /t 2 /nobreak >nul

echo [*] Deleting service...
sc delete erafox >nul 2>&1

if %errorlevel% equ 0 (
    echo [+] Service deleted
) else (
    echo [!] Service not found or already deleted
)

echo.
echo [+] Uninstall complete!
echo.
pause
