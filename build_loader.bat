@echo off
echo ========================================
echo   Erafox Loader Build Script
echo ========================================
echo.

REM Добавляем MinGW в PATH
set PATH=C:\msys64\mingw64\bin;%PATH%

REM Проверка компилятора
where g++.exe >nul 2>&1
if %errorlevel% equ 0 (
    echo [+] Using MinGW g++ compiler
    echo [*] Compiling Loader.cpp...
    g++ Loader.cpp -o Loader.exe -static -O2 -std=c++11
    goto :check_result
)

where cl.exe >nul 2>&1
if %errorlevel% equ 0 (
    echo [+] Using MSVC compiler
    cl.exe /nologo /O2 /MT /EHsc Loader.cpp /Fe:Loader.exe /link /SUBSYSTEM:CONSOLE
    goto :check_result
)

echo [-] No compiler found!
echo [!] Run setup_compiler.bat first
pause
exit /b 1

:check_result
if %errorlevel% neq 0 (
    echo [-] Compilation failed!
    pause
    exit /b 1
)

echo.
echo [+] Loader.exe created successfully!
echo.
echo ========================================
echo   Build Complete!
echo ========================================
echo.
pause
