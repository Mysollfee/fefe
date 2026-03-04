@echo off
echo ========================================
echo   Erafox - Complete Build Script
echo ========================================
echo.

echo [1/2] Building Loader...
echo.
call build_loader.bat
if %errorlevel% neq 0 (
    echo [-] Loader build failed!
    pause
    exit /b 1
)

echo.
echo ========================================
echo.
echo [2/2] Building Driver...
echo.
echo [!] This requires Windows Driver Kit (WDK)
echo [!] If you don't have WDK, you can skip this step
echo.
choice /c YN /n /m "Build driver? (Y/N): "

if errorlevel 2 goto :skip_driver
if errorlevel 1 goto :build_driver

:build_driver
call build_driver.bat
if %errorlevel% neq 0 (
    echo [-] Driver build failed!
    echo [!] Make sure WDK is installed
    pause
    exit /b 1
)
goto :complete

:skip_driver
echo [!] Driver build skipped
echo.

:complete
echo.
echo ========================================
echo   Build Complete!
echo ========================================
echo.
echo Next steps:
echo 1. Install driver: run install_driver.bat as Administrator
echo 2. Start Minecraft
echo 3. Run loader: run.bat
echo.
pause
