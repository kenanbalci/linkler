@echo off
setlocal EnableExtensions
title Paylasim Sunucusu (uploadserver)

:: --- Yonetici olarak yeniden baslat (Python kurulumu icin gerekli) ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
cd /d "%~dp0"

:: --- Port (istenirse degistirin) ---
set "PORT=8000"

echo ============================================================
echo   PAYLASIM SUNUCUSU
echo ============================================================
echo.
echo Paylasilan klasor: %CD%
echo.

:: --- Python var mi? ---
call :pybul
if defined PYEXE goto python_var

echo Python bulunamadi. Otomatik kurulum deneniyor...
echo.
where winget >nul 2>&1
if %errorlevel% neq 0 goto winget_yok

echo Python kuruluyor (winget), lutfen bekleyin. Bu islem birkac dakika surebilir...

winget install -e --id Python.Python.3.12 --scope machine --silent --accept-package-agreements --accept-source-agreements
echo.
echo Kurulum tamamlandi, ortam degiskenleri yenileniyor...
call :pathyenile
call :pybul
if defined PYEXE goto python_var

echo.
echo Python kuruldu ancak bu oturumda taninmadi.
echo Lutfen bu dosyayi KAPATIP TEKRAR calistirin.
pause
exit /b

:python_var
echo Python bulundu: %PYEXE%
echo.

echo [1/3] Gerekli bilesen kontrol ediliyor...
%PYEXE% -c "import uploadserver" >nul 2>&1
if %errorlevel% neq 0 (
    echo     uploadserver kuruluyor, lutfen bekleyin...
    %PYEXE% -m pip install uploadserver
)

echo.
echo [2/3] Bu bilgisayarin IP adresleri:
ipconfig | findstr /i "IPv4"
echo.

echo [3/3] Sunucu baslatiliyor...
echo.
echo   Indirme sayfasi : http://[BU-BILGISAYARIN-IP]:%PORT%/

echo   Yukleme sayfasi : http://[BU-BILGISAYARIN-IP]:%PORT%/upload
echo.
echo   Ayni agdaki cihazlar tarayiciya yukaridaki IP ve portu yazarak
echo   dosya indirip yukleyebilir.
echo   Durdurmak icin bu pencereyi kapatin veya Ctrl+C yapin.
echo ------------------------------------------------------------
echo.
%PYEXE% -m uploadserver %PORT%
goto son

:winget_yok
echo.
echo HATA: Python kurulu degil ve otomatik kurulum araci (winget) bulunamadi.
echo Python'u su adresten elle kurabilirsiniz:
echo   https://www.python.org/downloads/
echo Kurulum sirasinda "Add Python to PATH" kutusunu isaretleyin.
echo.
pause
exit /b

:: ===================== YARDIMCI BOLUMLER =====================
:pybul
set "PYEXE="
where python >nul 2>&1 && set "PYEXE=python"
if not defined PYEXE (
    where py >nul 2>&1 && set "PYEXE=py"
)
exit /b

:pathyenile
for /f "usebackq tokens=2,*" %%A in (`reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul`) do set "MPATH=%%B"
for /f "usebackq tokens=2,*" %%A in (`reg query "HKCU\Environment" /v Path 2^>nul`) do set "UPATH=%%B"

set "PATH=%MPATH%;%UPATH%"
exit /b

:son
pause
