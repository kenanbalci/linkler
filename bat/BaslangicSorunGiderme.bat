@echo off
setlocal EnableExtensions
title Baslangic / Boot Sorun Giderme

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"
set "LOG=%MASAUSTU%\Baslangic_SorunGiderme_Log.txt"

:menu
cls
echo ==================================================================
echo               BASLANGIC / BOOT SORUN GIDERME
echo ==================================================================
echo.
echo  --- BILGI VE TANI ---
echo   [1]  Boot yapilandirmasini goster
echo   [2]  Kurtarma ortami durumu (reagentc /info)
echo   [3]  Bilgisayari en son ne uyandirdi
echo   [4]  Kritik boot olaylarini goster (cokme, ani kapanma, disk)
echo   [5]  Son 30 sistem olayini goster
echo   [6]  Tek tusla tani raporu olustur (.txt)
echo.
echo  --- ONARIM ---
echo   [7]  Windows goruntusunu onar (DISM)
echo   [8]  Sistem dosyalarini tara (sfc)
echo   [9]  Diski denetle (chkdsk C: /r - planlanir)

echo   [10] Kurtarma ortamini etkinlestir (reagentc /enable)
echo   [11] Explorer kabugunu yeniden baslat
echo.
echo  --- YEDEK ---
echo   [12] Boot yapilandirmasini yedekle (tarihli)
echo   [13] Boot yedegini geri yukle
echo.
echo  --- YENIDEN BASLATMA VE AYAR ---
echo   [14] Guvenli Mod'a yeniden baslat
echo   [15] Guvenli Mod'u kapat (normale don)
echo   [16] Kurtarma ortamina (WinRE) yeniden baslat
echo   [17] Sistem Geri Yukleme'yi ac
echo   [18] Yeni geri yukleme noktasi olustur
echo   [19] Hizli Baslangici ac/kapat
echo.
echo   [0]  Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto c_bootgoster
if "%secim%"=="2" goto c_reagentinfo
if "%secim%"=="3" goto c_lastwake
if "%secim%"=="4" goto c_kritik
if "%secim%"=="5" goto c_son30
if "%secim%"=="6" goto c_rapor
if "%secim%"=="7" goto c_dism
if "%secim%"=="8" goto c_sfc
if "%secim%"=="9" goto c_chkdsk
if "%secim%"=="10" goto c_reagenten
if "%secim%"=="11" goto c_explorer
if "%secim%"=="12" goto c_bcdyedek
if "%secim%"=="13" goto c_bcdgeri

if "%secim%"=="14" goto c_safemode
if "%secim%"=="15" goto c_safeoff
if "%secim%"=="16" goto c_winre
if "%secim%"=="17" goto c_restore
if "%secim%"=="18" goto c_rpoint
if "%secim%"=="19" goto c_faststartup
if "%secim%"=="0" exit /b
goto menu

:: ======================= BILGI VE TANI =======================
:c_bootgoster
bcdedit /enum active
goto bitti

:c_reagentinfo
reagentc /info
goto bitti

:c_lastwake
powercfg /lastwake
goto bitti

:c_kritik
echo Kritik boot olaylari (son 40):
echo   41=ani yeniden baslatma  1001=cokme(BSOD)  6008=beklenmedik kapanma  7/11/51=disk
echo.
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,1001,6008,7,11,51} -MaxEvents 40 -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, ProviderName, @{n='Mesaj';e={ (($_.Message -split \"`r`n\")[0]) }} | Format-Table -AutoSize | Out-String -Width 320 | Write-Host; if (-not $?) { } "
goto bitti

:c_son30
wevtutil qe System /c:30 /rd:true /f:text
goto bitti

:c_rapor
set "R=%MASAUSTU%\Boot_Tani_Raporu.txt"
> "%R%" echo === BOOT TANI RAPORU ===
>> "%R%" echo Tarih: %date% %time%
>> "%R%" echo.
>> "%R%" echo --- KURTARMA ORTAMI ---
>> "%R%" reagentc /info
>> "%R%" echo.
>> "%R%" echo --- SON UYANMA ---
>> "%R%" powercfg /lastwake
>> "%R%" echo.
>> "%R%" echo --- BOOT YAPILANDIRMASI ---
>> "%R%" bcdedit /enum active
>> "%R%" echo.
>> "%R%" echo --- KRITIK OLAYLAR ---
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,1001,6008,7,11,51} -MaxEvents 40 -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, ProviderName, @{n='Mesaj';e={ (($_.Message -split \"`r`n\")[0]) }} | Format-Table -AutoSize | Out-String -Width 320" >> "%R%"
>> "%R%" echo --- DISK SAGLIGI ---
powershell -NoProfile -Command "Get-PhysicalDisk | Format-Table FriendlyName, MediaType, HealthStatus, OperationalStatus -AutoSize | Out-String -Width 200" >> "%R%"
echo Rapor olusturuldu: %R%
call :log "Tani raporu olusturuldu"
start "" "%R%"
goto bitti

:: =========================== ONARIM ===========================
:c_dism
echo Cevrimici onarim yapiliyor (Windows acilmiyorsa WinRE'den:
echo DISM /Image:C:\ /Cleanup-Image /RestoreHealth)
echo.
DISM /Online /Cleanup-Image /RestoreHealth
call :log "DISM RestoreHealth calistirildi"
goto bitti

:c_sfc
echo Tarama yapiliyor (Windows acilmiyorsa WinRE'den:
echo sfc /scannow /offbootdir=C:\ /offwindir=C:\Windows)
echo.
sfc /scannow
call :log "sfc /scannow calistirildi"
goto bitti

:c_chkdsk
echo C: kullanimda oldugundan denetim yeniden baslatmada yapilir.
set "onay="
set /p onay="Bir sonraki acilista disk denetimi planlansin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
echo Y| chkdsk C: /r
call :log "chkdsk C: /r planlandi"
echo Planlandi. Yeniden baslatinca denetim calisacak.
goto bitti

:c_reagenten
reagentc /enable
call :log "reagentc /enable"
goto bitti

:c_explorer
echo Explorer yeniden baslatiliyor...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto bitti

:: ============================ YEDEK ============================
:c_bcdyedek

for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmm"`) do set "TARIH=%%T"
set "BY=%MASAUSTU%\BCD_Yedek_%TARIH%"
bcdedit /export "%BY%"
if %errorlevel% equ 0 (echo Yedeklendi: %BY% & call :log "BCD yedeklendi: %BY%") else (echo Yedekleme basarisiz.)
goto bitti

:c_bcdgeri
echo Geri yuklenecek BCD yedek dosyasinin tam yolunu yazin.
echo Ornek: %MASAUSTU%\BCD_Yedek_2026-12-10_1530
set "BY="
set /p BY="Dosya: "
if not defined BY goto menu
set BY=%BY:"=%
if not exist "%BY%" goto bcdyok
set "onay="
set /p onay="Boot yapilandirmasi bu yedekle degistirilecek. Emin misiniz? (E/H): "
if /i not "%onay%"=="E" goto menu
bcdedit /import "%BY%"
call :log "BCD geri yuklendi: %BY%"
goto bitti

:bcdyok
echo Dosya bulunamadi.
goto bitti

:: ==================== YENIDEN BASLATMA / AYAR ====================
:c_safemode
echo   [1] Guvenli Mod (normal)
echo   [2] Guvenli Mod + Ag (internet erisimli)
echo   [0] Geri
set "sm="
set /p sm="Seciminiz: "

if "%sm%"=="1" bcdedit /set {current} safeboot minimal
if "%sm%"=="2" bcdedit /set {current} safeboot network
if "%sm%"=="0" goto menu
if not "%sm%"=="1" if not "%sm%"=="2" goto menu
echo.
echo UYARI: Bilgisayar Guvenli Mod'da acilacak ve siz "Guvenli Mod'u kapat"
echo        secenegini calistirana kadar her acilista Guvenli Mod'da kalacak.
set "onay="
set /p onay="Simdi yeniden baslatilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
call :log "Guvenli Mod'a yeniden baslatildi"
shutdown /r /t 3
goto bitti

:c_safeoff
bcdedit /deletevalue {current} safeboot >nul 2>&1
echo Guvenli Mod kapatildi. Bilgisayar normal acilacak.
call :log "Guvenli Mod kapatildi"
set "onay="
set /p onay="Simdi yeniden baslatilsin mi? (E/H): "
if /i "%onay%"=="E" shutdown /r /t 3
goto bitti

:c_winre
echo Bilgisayar kurtarma ortamina (WinRE) yeniden baslatilacak.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
reagentc /boottore
call :log "WinRE'ye yeniden baslatildi"
shutdown /r /t 3
goto bitti

:c_restore
start "" rstrui.exe
echo Sistem Geri Yukleme penceresi acildi.
goto bitti

:c_rpoint
powershell -NoProfile -Command "Checkpoint-Computer -Description 'Manuel - Sorun Giderme' -RestorePointType MODIFY_SETTINGS"
if %errorlevel% equ 0 (echo Geri yukleme noktasi olusturuldu. & call :log "Geri yukleme noktasi olusturuldu") else (echo Olusturulamadi - Sistem Korumasi kapali olabilir.)
goto bitti

:c_faststartup
powershell -NoProfile -Command "$p='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'; $v=(Get-ItemProperty $p -Name HiberbootEnabled -ErrorAction SilentlyContinue).HiberbootEnabled; if ($v -eq 1) { Set-ItemProperty $p -Name HiberbootEnabled -Value 0; Write-Host 'Hizli Baslangic KAPATILDI.' } else { Set-ItemProperty $p -Name HiberbootEnabled -Value 1; Write-Host 'Hizli Baslangic ACILDI.' }"
call :log "Hizli Baslangic degistirildi"
goto bitti

:: ========================== YARDIMCI ==========================
:log
echo [%date% %time%] %~1>> "%LOG%"
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
