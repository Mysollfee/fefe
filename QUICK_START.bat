@echo off
color 0A
title Erafox Minecraft Hitbox Modifier - Quick Start

:menu
cls
echo.
echo  ========================================
echo    ERAFOX MINECRAFT HITBOX MODIFIER
echo  ========================================
echo.
echo  Current Status:
echo  ---------------

if exist "Loader.exe" (
    echo  [+] Loader: READY
) else (
    echo  [-] Loader: NOT BUILT
)

if exist "Driver.sys" (
    echo  [+] Driver: READY
) else (
    echo  [-] Driver: NOT BUILT
)

echo.
echo  ========================================
echo    MAIN MENU
echo  ========================================
echo.
echo  1. Build Everything (Recommended)
echo  2. Build Loader Only
echo  3. Build Driver Only
echo  4. Install Driver
echo  5. Run Loader
echo  6. Uninstall Driver
echo  7. View Setup Guide
echo  8. Check System Requirements
echo  9. Exit
echo.
echo  ========================================
echo.

choice /c 123456789 /n /m "  Select option: "

if errorlevel 9 exit /b 0
if errorlevel 8 goto :syscheck
if errorlevel 7 goto :guide
if errorlevel 6 goto :uninstall
if errorlevel 5 goto :run
if errorlevel 4 goto :install
if errorlevel 3 goto :build_driver
if errorlevel 2 goto :build_loader
if errorlevel 1 goto :build_all

:build_all
cls
echo.
echo  Building everything...
echo.
call BUILD_ALL.bat
pause
goto :menu

:build_loader
cls
echo.
echo  Building Loader...
echo.
call build_loader.bat
pause
goto :menu

:build_driver
cls
echo.
echo  Building Driver...
echo.
call build_driver.bat
pause
goto :menu

:install
cls
echo.
echo  Installing Driver...
echo.
call install_driver.bat
pause
goto :menu

:run
cls
if not exist "Loader.exe" (
    echo.
    echo  [-] Loader.exe not found!
    echo  [!] Build it first (option 1 or 2)
    echo.
    pause
    goto :menu
)
echo.
echo  Starting Loader...
echo.
call run.bat
goto :menu

:uninstall
cls
echo.
echo  Uninstalling Driver...
echo.
call uninstall_driver.bat
pause
goto :menu

:guide
cls
type SETUP_GUIDE.txt
echo.
pause
goto :menu

:syscheck
cls
echo.
echo  ========================================
echo    SYSTEM REQUIREMENTS CHECK
echo  ========================================
echo.
echo  Checking...
echo.

systeminfo | findstr /C:"OS Name" /C:"OS Version" /C:"System Type"
echo.

where cl.exe >nul 2>&1
if %errorlevel% equ 0 (
    echo  [+] MSVC Compiler: FOUND
) else (
    echo  [-] MSVC Compiler: NOT FOUND
)

where g++.exe >nul 2>&1
if %errorlevel% equ 0 (
    echo  [+] MinGW Compiler: FOUND
) else (
    echo  [-] MinGW Compiler: NOT FOUND
)

if exist "C:\Program Files (x86)\Windows Kits\10" (
    echo  [+] Windows Driver Kit: FOUND
) else (
    echo  [-] Windows Driver Kit: NOT FOUND
)

echo.
echo  ========================================
echo.
pause
goto :menu
