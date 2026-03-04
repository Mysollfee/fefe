@echo off
color 0A
title Erafox Minecraft Hitbox - Quick Start

cls
echo.
echo  ==========================================
echo    ERAFOX MINECRAFT HITBOX MODIFIER
echo    Quick Start Guide
echo  ==========================================
echo.
echo  Status:
echo  [+] Loader.exe: READY
echo  [-] Driver.sys: Need to build or download
echo.
echo  ==========================================
echo    CHOOSE YOUR PATH
echo  ==========================================
echo.
echo  1. I have WDK - Build driver myself
echo  2. I don't have WDK - Use pre-built driver
echo  3. Skip driver - Just test loader
echo  4. Exit
echo.
echo  ==========================================
echo.

choice /c 1234 /n /m "  Select option: "

if errorlevel 4 exit /b 0
if errorlevel 3 goto :test_loader
if errorlevel 2 goto :prebuilt
if errorlevel 1 goto :build_driver

:build_driver
cls
echo.
echo  Building driver with WDK...
echo.
call build_driver.bat
if %errorlevel% neq 0 (
    echo.
    echo  [-] Build failed!
    echo  [!] Make sure WDK is installed
    pause
    goto :menu
)
goto :install_menu

:prebuilt
cls
echo.
echo  ==========================================
echo    PRE-BUILT DRIVER OPTION
echo  ==========================================
echo.
echo  You need to download pre-built Driver.sys
echo.
echo  Options:
echo  1. Download from trusted source
echo  2. Ask someone with WDK to build it
echo  3. Use kdmapper with unsigned driver
echo.
echo  Once you have Driver.sys, place it in:
echo  %cd%
echo.
echo  Then run install_driver.bat
echo.
pause
exit /b 0

:test_loader
cls
echo.
echo  ==========================================
echo    TESTING LOADER (No driver)
echo  ==========================================
echo.
echo  You can test the loader interface without
echo  the driver, but it won't actually work.
echo.
echo  Press any key to start Loader.exe...
pause >nul
Loader.exe
exit /b 0

:install_menu
cls
echo.
echo  ==========================================
echo    DRIVER INSTALLATION
echo  ==========================================
echo.
echo  Driver built successfully!
echo.
echo  Next: Install the driver
echo.
echo  1. Install now (requires Admin)
echo  2. Install later
echo.

choice /c 12 /n /m "  Select option: "

if errorlevel 2 goto :manual_steps
if errorlevel 1 goto :install_now

:install_now
echo.
echo  [*] Starting installation...
echo  [!] You need Administrator privileges
echo.
pause
call install_driver.bat
goto :usage_guide

:manual_steps
cls
echo.
echo  ==========================================
echo    MANUAL INSTALLATION STEPS
echo  ==========================================
echo.
echo  1. Right-click install_driver.bat
echo  2. Select "Run as Administrator"
echo  3. Choose installation method:
echo     - Option 2: kdmapper (recommended)
echo     - Option 1: Service Manager (needs test signing)
echo.
pause
goto :usage_guide

:usage_guide
cls
echo.
echo  ==========================================
echo    HOW TO USE
echo  ==========================================
echo.
echo  STEP 1: Find LocalPlayer Address
echo  ---------------------------------
echo  1. Start Minecraft Java Edition
echo  2. Open Cheat Engine
echo  3. Attach to javaw.exe
echo  4. Search for float: 0.6
echo  5. Move in game, search again
echo  6. Find stable address
echo  7. Subtract 0x60 to get Entity base
echo.
echo  STEP 2: Run Loader
echo  ------------------
echo  1. Run: run.bat (or Loader.exe)
echo  2. Enter LocalPlayer address
echo  3. Use arrow keys:
echo     UP   - Increase hitbox
echo     DOWN - Decrease hitbox
echo     LEFT - Reset to default
echo     ESC  - Exit
echo.
echo  ==========================================
echo.
echo  Press any key to exit...
pause >nul
exit /b 0
