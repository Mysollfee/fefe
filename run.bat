@echo off
echo ========================================
echo   Erafox Minecraft Hitbox Modifier
echo ========================================
echo.

if not exist "Loader.exe" (
    echo [-] Loader.exe not found!
    echo [!] Run build_loader.bat first
    pause
    exit /b 1
)

echo [*] Starting loader...
echo.
Loader.exe

pause
