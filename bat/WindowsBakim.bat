@echo off
title Windows Bakim Araci

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ============================================================
echo                 WINDOWS BAKIM ARACI
echo ============================================================
echo.
echo   --- DISM: Saglik Kontrolu ve Onarim ---
echo   [1] CheckHealth      (Hizli saglik kontrolu)
echo   [2] ScanHealth       (Detayli tarama)
echo   [3] RestoreHealth    (Windows goruntusunu onar)
echo.
echo   --- DISM: Bilesen Deposu (WinSxS) ---
echo   [4] AnalyzeComponentStore  (Depoyu analiz et)
echo   [5] StartComponentCleanup  (Standart temizlik)
echo   [6] StartComponentCleanup /ResetBase  (Derin temizlik)
echo.
echo   --- Diger ---
echo   [7] SFC /scannow     (Sistem dosyalarini tara ve onar)
echo   [8] Winget upgrade   (Tum uygulamalari guncelle)
echo.
echo   [9] TAM BAKIM  (3 + 7 + 5 + 8 sirayla)
echo   [0] Cikis

echo.
set "secim="
set /p secim="Seciminiz: "

if "%secim%"=="1" goto check
if "%secim%"=="2" goto scan
if "%secim%"=="3" goto restore
if "%secim%"=="4" goto analiz
if "%secim%"=="5" goto temizlik
if "%secim%"=="6" goto derin
if "%secim%"=="7" goto sfc
if "%secim%"=="8" goto winget
if "%secim%"=="9" goto tam
if "%secim%"=="0" exit /b
echo Gecersiz secim.
timeout /t 2 >nul
goto menu

:check
DISM /Online /Cleanup-Image /CheckHealth
goto bitti

:scan
echo Detayli tarama uzun surebilir...
DISM /Online /Cleanup-Image /ScanHealth
goto bitti

:restore
echo Onarim uzun surebilir, internet baglantisi gereklidir...
DISM /Online /Cleanup-Image /RestoreHealth
goto bitti

:analiz
DISM /Online /Cleanup-Image /AnalyzeComponentStore
goto bitti

:temizlik
DISM /Online /Cleanup-Image /StartComponentCleanup
goto bitti

:derin
echo UYARI: Bu islemden sonra yuklu guncellemeler kaldirilamaz.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase
goto bitti

:sfc
sfc /scannow
goto bitti

:winget
winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:tam
echo [1/4] Windows goruntusu onariliyor...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo [2/4] Sistem dosyalari taraniyor...
sfc /scannow
echo.
echo [3/4] Bilesen deposu temizleniyor...

DISM /Online /Cleanup-Image /StartComponentCleanup
echo.
echo [4/4] Uygulamalar guncelleniyor...
winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:bitti
echo.
echo ------------------------------------------------------------
echo Islem tamamlandi. Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
