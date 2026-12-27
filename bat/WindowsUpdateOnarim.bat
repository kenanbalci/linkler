@echo off
setlocal EnableExtensions
title Windows Update Onarim

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                     WINDOWS UPDATE ONARIM
echo ==================================================================
echo.
echo   [1] Windows Update bilesenlerini TAM sifirla ve onar
echo   [2] Sadece guncelleme onbellegini temizle (daha hafif)
echo   [3] Sistem dosyalarini onar (DISM + SFC)
echo   [4] Guncellemeyi yeniden aramaya zorla
echo   [5] Bir KB'yi Microsoft Update Catalog'da ac (elle indirme)
echo   [6] Disk alanini kontrol et
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto tamsifirla
if "%secim%"=="2" goto onbellek
if "%secim%"=="3" goto sistem
if "%secim%"=="4" goto aramazorla
if "%secim%"=="5" goto katalog
if "%secim%"=="6" goto disk
if "%secim%"=="0" exit /b
goto menu

:tamsifirla
echo.
echo Windows Update bilesenleri sifirlaniyor...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptSvc >nul 2>&1
net stop msiserver >nul 2>&1
if exist "%windir%\SoftwareDistribution.old" rd /s /q "%windir%\SoftwareDistribution.old"
if exist "%windir%\System32\catroot2.old" rd /s /q "%windir%\System32\catroot2.old"
ren "%windir%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
ren "%windir%\System32\catroot2" catroot2.old >nul 2>&1
net start cryptSvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start msiserver >nul 2>&1
echo Bilesenler sifirlandi.
echo Simdi guncelleme yeniden aratiliyor...
usoclient StartScan >nul 2>&1
start "" ms-settings:windowsupdate
echo.
echo Ayarlar penceresinde "Guncellemeleri denetle" diyip tekrar deneyin.
goto bitti

:onbellek
echo.
echo Guncelleme onbellegi temizleniyor...
net stop wuauserv >nul 2>&1
del /q /f /s "%windir%\SoftwareDistribution\Download\*" >nul 2>&1
net start wuauserv >nul 2>&1
echo Temizlendi. Guncellemeyi tekrar deneyin.
start "" ms-settings:windowsupdate
goto bitti

:sistem
echo.
echo Sistem dosyalari onariliyor (uzun surebilir)...
echo [1/2] DISM RestoreHealth...
DISM /Online /Cleanup-Image /RestoreHealth
echo [2/2] SFC...
sfc /scannow
echo.
echo Onarim bitti. Guncellemeyi tekrar deneyin.
goto bitti

:aramazorla
echo.
usoclient StartScan >nul 2>&1
start "" ms-settings:windowsupdate
echo Guncelleme aramasý tetiklendi. Ayarlar penceresinden kontrol edin.
goto bitti

:katalog
echo.
set "kb="
set /p kb="KB numarasini yazin (ornek KB5143899): "
if not defined kb goto menu
start "" "https://www.catalog.update.microsoft.com/Search.aspx?q=%kb%"
echo.
echo Acilan sayfada bilgisayariniza uygun surumu (x64 / ARM64) indirip
echo .msu dosyasina cift tiklayarak elle kurabilirsiniz.
goto bitti

:disk
echo.
powershell -NoProfile -Command "Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, @{n='Bos(GB)';e={[math]::Round($_.SizeRemaining/1GB,1)}}, @{n='Boyut(GB)';e={[math]::Round($_.Size/1GB)}} | Format-Table -AutoSize | Out-String -Width 120 | Write-Host; Write-Host 'C: surucusunde en az 10-20 GB bos alan onerilir; az ise guncelleme basarisiz olabilir.'"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu