@echo off
echo ========================================
echo   Erafox Driver Build Script
echo ========================================
echo.

REM Установка переменных для Visual Studio на F:
set VSINSTALLDIR=F:\visual\
set VCINSTALLDIR=F:\visual\VC\
set VCToolsVersion=14.39.33519
set VCToolsInstallDir=F:\visual\VC\Tools\MSVC\%VCToolsVersion%\

REM Добавляем компилятор в PATH
set PATH=%VCToolsInstallDir%bin\Hostx64\x64;%PATH%

REM Проверка наличия WDK
if not exist "C:\Program Files (x86)\Windows Kits\10\Include" (
    echo [!] Windows Driver Kit not found!
    echo [!] Download from: https://docs.microsoft.com/en-us/windows-hardware/drivers/download-the-wdk
    pause
    exit /b 1
)

echo [*] Checking for Visual Studio...
where cl.exe >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Visual Studio compiler not found
    echo [!] Trying to use F:\visual\...
    if not exist "%VCToolsInstallDir%bin\Hostx64\x64\cl.exe" (
        echo [-] Compiler not found at F:\visual\
        pause
        exit /b 1
    )
)

echo [+] Visual Studio found!
echo.

REM Создание директории для сборки
if not exist "build" mkdir build
cd build

echo [*] Compiling Driver.cpp...
echo.

cl.exe /c /nologo /W3 /WX- /diagnostics:column /O2 /Oi /D NDEBUG ^
    /D _WIN64 /D _AMD64_ /D AMD64 /D _KERNEL_MODE=1 ^
    /Gm- /EHsc /MT /GS /fp:precise /Zc:wchar_t /Zc:forScope /Zc:inline ^
    /Fo"Driver.obj" /Fd"Driver.pdb" ^
    /external:W3 /Gd /TC /FC /errorReport:prompt ^
    /kernel /driver ^
    /I"C:\Program Files (x86)\Windows Kits\10\Include\10.0.22621.0\km" ^
    /I"C:\Program Files (x86)\Windows Kits\10\Include\10.0.22621.0\shared" ^
    ..\Driver.cpp

if %errorlevel% neq 0 (
    echo [-] Compilation failed!
    cd ..
    pause
    exit /b 1
)

echo [+] Compilation successful!
echo.
echo [*] Linking...

link.exe /ERRORREPORT:PROMPT /OUT:"Driver.sys" /NOLOGO ^
    /LIBPATH:"C:\Program Files (x86)\Windows Kits\10\Lib\10.0.22621.0\km\x64" ^
    ntoskrnl.lib hal.lib wdmsec.lib ^
    /MANIFEST:NO /Driver /SUBSYSTEM:NATIVE /ENTRY:"DriverEntry" ^
    /OPT:REF /OPT:ICF /INCREMENTAL:NO /RELEASE ^
    Driver.obj

if %errorlevel% neq 0 (
    echo [-] Linking failed!
    cd ..
    pause
    exit /b 1
)

echo [+] Linking successful!
echo.
echo [+] Driver.sys created in build\ directory
echo.

cd ..
copy build\Driver.sys . >nul 2>&1

echo ========================================
echo   Build Complete!
echo ========================================
echo.
echo Driver location: %cd%\Driver.sys
echo.
pause
