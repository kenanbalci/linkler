@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Format Sonrasi Otomatik Kurulum

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: ================================================================
::   UYGULAMA LISTESI - istediginizi ekleyip cikarabilirsiniz
::   Ad ve winget kimligi (ID) ciftler halinde
:: ================================================================
set "APP[1]=Google Chrome"           & set "ID[1]=Google.Chrome"
set "APP[2]=Mozilla Firefox"         & set "ID[2]=Mozilla.Firefox"
set "APP[3]=LibreOffice"             & set "ID[3]=TheDocumentFoundation.LibreOffice"
set "APP[4]=Adobe Acrobat Reader"    & set "ID[4]=Adobe.Acrobat.Reader.64-bit"
set "APP[5]=VLC Media Player"        & set "ID[5]=VideoLAN.VLC"
set "APP[6]=7-Zip"                   & set "ID[6]=7zip.7zip"
set "APP[7]=WinRAR"                  & set "ID[7]=RARLab.WinRAR"
set "APP[8]=Notepad++"               & set "ID[8]=Notepad++.Notepad++"
set "APP[9]=Zoom"                    & set "ID[9]=Zoom.Zoom"
set "APP[10]=Telegram"               & set "ID[10]=Telegram.TelegramDesktop"
set "APP[11]=Google Drive"           & set "ID[11]=Google.GoogleDrive"
set "APP[12]=Spotify"                & set "ID[12]=Spotify.Spotify"
set "APP[13]=Paint.NET"              & set "ID[13]=dotPDN.PaintDotNet"
set "APP[14]=VS Code"                & set "ID[14]=Microsoft.VisualStudioCode"
set "APP[15]=Java JRE"               & set "ID[15]=Oracle.JavaRuntimeEnvironment"
set "APP[16]=K-Lite Mega Codec Pack" & set "ID[16]=CodecGuide.K-LiteCodecPack.Mega"
set "APP[17]=BS.Player"              & set "ID[17]=Webteh.BSplayer"
set "COUNT=17"
:: ================================================================

where winget >nul 2>&1
if %errorlevel% neq 0 goto winget_yok

:menu
cls
echo ==================================================================
echo                FORMAT SONRASI OTOMATIK KURULUM
echo ==================================================================
echo.
for /L %%i in (1,1,%COUNT%) do echo   [%%i] !APP[%%i]!
echo.
echo   [A] Tum uygulamalari yukle
echo   [D] Windows Turkce dil paketini yukle ve varsayilan yap
echo   [0] Cikis
echo.
echo   Birden fazla secmek icin numaralari bosluklu yazin (ornek: 1 3 5)
echo.
set "sec="
set /p sec="Seciminiz: "
if /i "%sec%"=="0" exit /b
if /i "%sec%"=="D" goto dilpaketi
if /i "%sec%"=="A" goto tumu
if not defined sec goto menu
for %%T in (%sec%) do (
    if defined ID[%%T] (call :kur "!ID[%%T]!" "!APP[%%T]!") else (echo   Gecersiz numara: %%T)
)
goto bitti

:tumu
for /L %%i in (1,1,%COUNT%) do call :kur "!ID[%%i]!" "!APP[%%i]!"
goto bitti

:kur
echo.
echo === Yukleniyor: %~2 ===
winget install -e --id %~1 --silent --accept-package-agreements --accept-source-agreements
if %errorlevel% equ 0 (echo   Tamam: %~2) else (echo   Not: %~2 zaten yuklu olabilir veya kurulamadi.)
exit /b

:dilpaketi
echo.
echo Windows Turkce dil paketi yukleniyor (internet gerekir, birkac dakika)...
powershell -NoProfile -Command "try { Install-Language tr-TR -ErrorAction Stop; Set-SystemPreferredUILanguage tr-TR; Set-WinUILanguageOverride -Language tr-TR; Write-Host 'Turkce dil paketi yuklendi ve varsayilan yapildi.' } catch { Write-Host ('Otomatik yuklenemedi: ' + $_.Exception.Message); Write-Host 'Windows 10 ise: Ayarlar - Saat ve Dil - Dil bolumunden elle ekleyin.' }"
echo.
echo Degisikligin tam etkili olmasi icin oturumu kapatip acin ya da yeniden baslatin.
goto bitti

:winget_yok
echo.
echo HATA: Bu bilgisayarda winget bulunamadi.
echo Cozum: Microsoft Store'dan "Uygulama Yukleyicisi" (App Installer)
echo uygulamasini guncelleyin ya da guncel bir Windows 10/11 kullanin.
echo.
pause
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Islem tamamlandi. Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu