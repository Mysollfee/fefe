@echo off
echo ========================================
echo   Compiler Setup
echo ========================================
echo.
echo Found compilers:
echo.
echo [1] MinGW g++: C:\msys64\mingw64\bin\g++.exe
echo [2] MSVC (VS 2022): F:\visual\VC\Tools\MSVC\14.39.33519\bin\Hostx64\x64\cl.exe
echo [3] MSVC (VS 2019): F:\visual\VC\Tools\MSVC\14.30.30705\bin\HostX64\x64\cl.exe
echo.
echo ========================================
echo.

REM Добавляем MinGW в PATH
set PATH=C:\msys64\mingw64\bin;%PATH%

REM Проверяем доступность
g++ --version >nul 2>&1
if %errorlevel% equ 0 (
    echo [+] MinGW g++ is ready!
    echo.
    g++ --version
) else (
    echo [-] MinGW not accessible
)

echo.
echo ========================================
echo   Ready to build!
echo ========================================
echo.
pause
