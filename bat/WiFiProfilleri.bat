@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Wi-Fi Profilleri Yedekle / Geri Yukle

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"

:menu
cls
echo ==================================================================
echo             WI-FI PROFILLERI YEDEKLE / GERI YUKLE
echo ==================================================================
echo.
echo   [1] Wi-Fi profillerini disa aktar (XML - tasinabilir)
echo   [2] Profilleri secerek iceri aktar
echo   [3] Kayitli aglari listele
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto disa
if "%secim%"=="2" goto iceri
if "%secim%"=="3" goto liste
if "%secim%"=="0" exit /b
goto menu

:disa
set "HEDEF=%MASAUSTU%\WiFi_Profilleri"
if not exist "%HEDEF%" mkdir "%HEDEF%"
echo.
echo Profiller disa aktariliyor...
netsh wlan export profile key=clear folder="%HEDEF%" >nul 2>&1
echo.
echo Profiller kaydedildi: %HEDEF%
echo Bu klasoru USB bellege kopyalayip diger bilgisayarda [2] ile yukleyin.
echo DIKKAT: XML dosyalari sifreleri acik metin icerir.
start "" "%HEDEF%"
goto bitti

:iceri
echo.
echo Acilan pencereden XML profillerin bulundugu klasoru secin...
set "SECILEN="
for /f "usebackq delims=" %%K in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $o = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Wi-Fi profil (XML) klasorunu secin'; if ($f.ShowDialog($o) -eq 'OK') { $f.SelectedPath }"`) do set "SECILEN=%%K"
if not defined SECILEN goto secilmedi
dir /b "%SECILEN%\*.xml" >nul 2>&1
if %errorlevel% neq 0 goto xmlyok

echo.
echo Bulunan profiller:
echo.
set /a N=0
for %%F in ("%SECILEN%\*.xml") do (
    set /a N+=1
    set "FILE[!N!]=%%F"
    set "AD="
    for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "([xml](Get-Content '%%~fF' -Raw -Encoding UTF8)).WLANProfile.name"`) do set "AD=%%A"

    if not defined AD set "AD=%%~nF"
    echo   [!N!] !AD!
)
echo.
echo Yuklenecek numaralari bosluklu yazin (ornek: 1 3 5)
echo Tumunu yuklemek icin A yazin.
set "sec="
set /p sec="Seciminiz: "
if not defined sec goto menu
echo.

if /i "%sec%"=="A" (
    for /L %%i in (1,1,%N%) do call :ekle %%i
    goto iceri_son
)
for %%T in (%sec%) do (
    if defined FILE[%%T] (call :ekle %%T) else (echo   Gecersiz numara: %%T)
)

:iceri_son
echo.
echo Islem tamamlandi. Yuklu aglar [3] ile kontrol edilebilir.
goto bitti

:ekle
set "DOSYA=!FILE[%~1]!"
netsh wlan add profile filename="!DOSYA!" user=all >nul 2>&1 && echo   Eklendi: %~1 || echo   Eklenemedi: %~1
exit /b

:secilmedi
echo Klasor secilmedi.
goto bitti

:xmlyok
echo HATA: Secilen klasorde Wi-Fi profili (.xml) bulunamadi.
goto bitti

:liste
echo.
netsh wlan show profiles
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
