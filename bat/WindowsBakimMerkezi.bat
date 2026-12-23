@echo off
title Windows Bakim Merkezi

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                     WINDOWS BAKIM MERKEZI
echo ==================================================================
echo.
echo  --- SISTEM ONARIMI ---
echo   [1]  DISM CheckHealth        (Hizli saglik kontrolu)
echo   [2]  DISM ScanHealth         (Detayli tarama)
echo   [3]  DISM RestoreHealth      (Windows goruntusunu onar)
echo   [4]  SFC /scannow            (Sistem dosyalarini onar)
echo   [5]  CHKDSK taramasi         (Diskte hata kontrolu, salt okunur)
echo.
echo  --- TEMIZLIK ---
echo   [6]  Bilesen deposunu analiz et (WinSxS)
echo   [7]  Bilesen deposu standart temizlik
echo   [8]  Bilesen deposu derin temizlik (/ResetBase)
echo   [9]  Gecici dosyalari temizle (Temp)
echo   [10] Disk Temizleme aracini ac (cleanmgr)
echo.
echo  --- GUNCELLEME VE GUVENLIK ---
echo   [11] Winget ile tum uygulamalari guncelle

echo   [12] Windows Update bilesenlerini sifirla
echo   [13] Defender imza guncelleme + hizli tarama
echo   [14] Microsoft Store onbellegini sifirla
echo.
echo  --- AG ---
echo   [15] DNS onbellegini temizle
echo   [16] Ag ayarlarini tamamen sifirla (yeniden baslatma gerekir)
echo.
echo  --- PERFORMANS VE BILGI ---
echo   [17] Surucuyu optimize et (SSD: TRIM / HDD: birlestirme)
echo   [18] Sistem geri yukleme noktasi olustur
echo   [19] Sistem bilgisi
echo   [20] Pil raporu olustur (dizustu, Masaustune kaydeder)
echo.
echo   [99] TAM BAKIM (18 - 3 - 4 - 7 - 9 - 11 sirayla)
echo   [0]  Cikis
echo.
set "secim="
set /p secim="Seciminiz: "

if "%secim%"=="1"  goto checkhealth
if "%secim%"=="2"  goto scanhealth
if "%secim%"=="3"  goto restorehealth
if "%secim%"=="4"  goto sfc
if "%secim%"=="5"  goto chkdsk
if "%secim%"=="6"  goto analiz
if "%secim%"=="7"  goto temizlik
if "%secim%"=="8"  goto derin
if "%secim%"=="9"  goto temp
if "%secim%"=="10" goto cleanmgr
if "%secim%"=="11" goto winget
if "%secim%"=="12" goto wureset

if "%secim%"=="13" goto defender
if "%secim%"=="14" goto wsreset
if "%secim%"=="15" goto dns
if "%secim%"=="16" goto netreset
if "%secim%"=="17" goto optimize
if "%secim%"=="18" goto restorepoint
if "%secim%"=="19" goto sysinfo
if "%secim%"=="20" goto battery
if "%secim%"=="99" goto tam
if "%secim%"=="0"  exit /b
echo Gecersiz secim.
timeout /t 2 >nul
goto menu

:: ======================= SISTEM ONARIMI =======================
:checkhealth
DISM /Online /Cleanup-Image /CheckHealth
goto bitti

:scanhealth
echo Detayli tarama uzun surebilir...
DISM /Online /Cleanup-Image /ScanHealth
goto bitti

:restorehealth
echo Onarim uzun surebilir, internet baglantisi gereklidir...
DISM /Online /Cleanup-Image /RestoreHealth
goto bitti

:sfc
sfc /scannow
goto bitti

:chkdsk
chkdsk C: /scan
goto bitti

:: ========================== TEMIZLIK ==========================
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

:temp
call :tempclean
goto bitti

:cleanmgr
start "" cleanmgr /d C:
goto bitti

:: =================== GUNCELLEME VE GUVENLIK ===================
:winget

winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:wureset
echo Windows Update hizmetleri durdurulup onbellegi sifirlanacak.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
net stop wuauserv
net stop cryptSvc
net stop bits
net stop msiserver
if exist "%windir%\SoftwareDistribution.old" rd /s /q "%windir%\SoftwareDistribution.old"
if exist "%windir%\System32\catroot2.old" rd /s /q "%windir%\System32\catroot2.old"
ren "%windir%\SoftwareDistribution" SoftwareDistribution.old
ren "%windir%\System32\catroot2" catroot2.old
net start wuauserv
net start cryptSvc
net start bits
net start msiserver
echo Windows Update bilesenleri sifirlandi.
goto bitti

:defender
echo Virus tanimlari guncelleniyor...
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -SignatureUpdate
echo Hizli tarama baslatiliyor...
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -Scan -ScanType 1
goto bitti

:wsreset
start "" wsreset.exe

goto bitti

:: ============================= AG =============================
:dns
ipconfig /flushdns
goto bitti

:netreset
echo UYARI: Ag baglantisi kisa sureligine kesilecek ve
echo        islemin tamamlanmasi icin yeniden baslatma gerekecek.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
ipconfig /flushdns
ipconfig /release
ipconfig /renew
netsh winsock reset
netsh int ip reset
echo Lutfen bilgisayari yeniden baslatin.
goto bitti

:: ===================== PERFORMANS VE BILGI ====================
:optimize
defrag C: /O /U
goto bitti

:restorepoint
call :rpoint
goto bitti

:sysinfo
systeminfo

goto bitti

:battery
powercfg /batteryreport /output "%USERPROFILE%\Desktop\pil-raporu.html"
echo Rapor Masaustune kaydedildi: pil-raporu.html
goto bitti

:: ========================== TAM BAKIM =========================
:tam
echo Tam bakim 30-60 dakika surebilir.
set "onay="
set /p onay="Baslatilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
echo.
echo [1/6] Geri yukleme noktasi olusturuluyor...
call :rpoint
echo.
echo [2/6] Windows goruntusu onariliyor...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo [3/6] Sistem dosyalari taraniyor...
sfc /scannow
echo.
echo [4/6] Bilesen deposu temizleniyor...
DISM /Online /Cleanup-Image /StartComponentCleanup
echo.
echo [5/6] Gecici dosyalar temizleniyor...
call :tempclean
echo.
echo [6/6] Uygulamalar guncelleniyor...
winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:: ======================= YARDIMCI BOLUMLER ====================
:tempclean
echo Gecici dosyalar siliniyor (kullanimdaki dosyalar atlanir)...
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1
del /q /f /s "%windir%\Temp\*" >nul 2>&1
for /d %%D in ("%windir%\Temp\*") do rd /s /q "%%D" >nul 2>&1
echo Gecici dosyalar temizlendi.
exit /b

:rpoint
powershell -NoProfile -Command "Checkpoint-Computer -Description 'Bakim Oncesi' -RestorePointType MODIFY_SETTINGS"
if %errorlevel% neq 0 echo Not: Geri yukleme noktasi olusturulamadi (Sistem Korumasi kapali olabilir).
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Islem tamamlandi. Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
