@echo off
setlocal EnableExtensions
title Windows Otomatik Onarim

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"
set "LOG=%MASAUSTU%\Otomatik_Onarim_Log.txt"

cls
echo ==================================================================
echo                    WINDOWS OTOMATIK ONARIM
echo ==================================================================
echo.
echo Bu islem su adimlari sirayla otomatik yapar:
echo   1) Geri yukleme noktasi olusturur
echo   2) DISM ile Windows goruntusunu kontrol eder ve onarir
echo   3) SFC ile sistem dosyalarini onarir
echo   4) Bilesen deposunu temizler
echo   5) Gecici dosyalari temizler
echo   6) DNS onbellegini temizler
echo.
echo Toplam sure donanima gore 20-40 dakika olabilir.
echo Bitince CHKDSK ve diger istege bagli adimlar ayrica sorulur.
echo.
set "basla="
set /p basla="Onarim baslatilsin mi? (E/H): "

if /i not "%basla%"=="E" exit /b

echo === OTOMATIK ONARIM GUNLUGU === > "%LOG%"
call :log "Onarim baslatildi"

:: ---------- 1) Geri yukleme noktasi ----------
cls
echo [1/6] Geri yukleme noktasi olusturuluyor...
powershell -NoProfile -Command "try { Checkpoint-Computer -Description 'Otomatik Onarim Oncesi' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; Write-Host '   Olusturuldu.' } catch { Write-Host '   Olusturulamadi (24 saatte bir olusur veya Sistem Korumasi kapali).' }"
call :log "Adim 1: Geri yukleme noktasi denendi"

:: ---------- 2) DISM ----------
echo.
echo [2/6] Windows goruntusu kontrol ediliyor ve onariliyor...
echo    - CheckHealth
DISM /Online /Cleanup-Image /CheckHealth
echo    - ScanHealth (biraz surebilir)
DISM /Online /Cleanup-Image /ScanHealth
echo    - RestoreHealth (en uzun adim, internet gerekebilir)
DISM /Online /Cleanup-Image /RestoreHealth
call :log "Adim 2: DISM CheckHealth/ScanHealth/RestoreHealth tamamlandi (cikis kodu %errorlevel%)"

:: ---------- 3) SFC ----------
echo.
echo [3/6] Sistem dosyalari taraniyor ve onariliyor (sfc)...
sfc /scannow
call :log "Adim 3: SFC tamamlandi (cikis kodu %errorlevel%)"

:: ---------- 4) Bilesen deposu ----------
echo.
echo [4/6] Bilesen deposu temizleniyor...
DISM /Online /Cleanup-Image /StartComponentCleanup

call :log "Adim 4: Bilesen temizligi tamamlandi (cikis kodu %errorlevel%)"

:: ---------- 5) Gecici dosyalar ----------
echo.
echo [5/6] Gecici dosyalar temizleniyor...
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%G in ("%TEMP%\*") do rd /s /q "%%G" >nul 2>&1
del /q /f /s "%windir%\Temp\*" >nul 2>&1
for /d %%G in ("%windir%\Temp\*") do rd /s /q "%%G" >nul 2>&1
echo    Temizlendi.
call :log "Adim 5: Gecici dosyalar temizlendi"

:: ---------- 6) DNS ----------
echo.
echo [6/6] DNS onbellegi temizleniyor...
ipconfig /flushdns >nul
echo    Temizlendi.
call :log "Adim 6: DNS onbellegi temizlendi"

echo.
echo ==================================================================
echo   ANA ONARIM TAMAMLANDI
echo   Ayrinti kayitlari: CBS.log (SFC) ve DISM.log sistemde tutulur.
echo   Ozet gunlugu: %LOG%
echo ==================================================================
call :log "Ana onarim tamamlandi"
echo.

:: ---------- Istege bagli ekstralar ----------
set "c1="
set /p c1="Disk hata taramasi (CHKDSK) bir sonraki acilista planlansin mi? (E/H): "
if /i "%c1%"=="E" (

    echo Y| chkdsk C: /r
    call :log "CHKDSK bir sonraki acilista planlandi"
    echo    Planlandi. Yeniden baslatinca calisacak.
)

echo.
set "c2="
set /p c2="Store ve yerlesik uygulamalar yeniden kaydedilsin mi? (sorun varsa, E/H): "
if /i "%c2%"=="E" (
    echo Yeniden kaydediliyor, biraz surebilir...
    powershell -NoProfile -Command "Get-AppxPackage -AllUsers | ForEach-Object { try { Add-AppxPackage -DisableDevelopmentMode -Register ($_.InstallLocation + '\AppXManifest.xml') -ErrorAction SilentlyContinue } catch {} }; Write-Host '   Tamamlandi.'"
    call :log "Store/yerlesik uygulamalar yeniden kaydedildi"
)

echo.
set "c3="
set /p c3="Windows Update takiliyorsa bilesenleri sifirlansin mi? (E/H): "
if /i "%c3%"=="E" (
    net stop wuauserv >nul 2>&1
    net stop bits >nul 2>&1
    net stop cryptSvc >nul 2>&1
    if exist "%windir%\SoftwareDistribution.old" rd /s /q "%windir%\SoftwareDistribution.old"
    ren "%windir%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
    net start cryptSvc >nul 2>&1
    net start bits >nul 2>&1
    net start wuauserv >nul 2>&1
    call :log "Windows Update bilesenleri sifirlandi"
    echo    Sifirlandi.
)

echo.
echo ------------------------------------------------------------------

echo Tum islemler bitti. Onerilen: bilgisayari yeniden baslatin.
echo (CHKDSK planladiysaniz onarim yeniden baslatmada calisacak.)
call :log "Oturum sonu"
echo.
set "yb="
set /p yb="Simdi yeniden baslatilsin mi? (E/H): "
if /i "%yb%"=="E" shutdown /r /t 5
pause
exit /b

:log
echo [%date% %time%] %~1>> "%LOG%"
exit /b
