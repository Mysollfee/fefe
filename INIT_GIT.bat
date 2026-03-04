@echo off
echo ========================================
echo   Initialize Git Repository
echo ========================================
echo.

REM Проверка наличия Git
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [-] Git not installed!
    echo.
    echo Please install Git:
    echo 1. Download: https://git-scm.com/download/win
    echo 2. Or use GitHub Desktop: https://desktop.github.com/
    echo.
    echo After installation, run this script again.
    pause
    exit /b 1
)

echo [+] Git found!
echo.

REM Инициализация репозитория
echo [*] Initializing Git repository...
git init

if %errorlevel% neq 0 (
    echo [-] Failed to initialize repository!
    pause
    exit /b 1
)

echo [+] Repository initialized!
echo.

REM Добавление всех файлов
echo [*] Adding files...
git add .

echo [+] Files added!
echo.

REM Первый коммит
echo [*] Creating initial commit...
git commit -m "Initial commit: Erafox Minecraft Hitbox Modifier"

echo [+] Commit created!
echo.

echo ========================================
echo   Repository Ready!
echo ========================================
echo.
echo Next steps:
echo 1. Create repository on GitHub.com
echo 2. Copy the repository URL
echo 3. Run: git remote add origin URL
echo 4. Run: git push -u origin main
echo.
pause
