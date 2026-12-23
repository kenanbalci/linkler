@echo off
setlocal EnableExtensions
title Windows Defender Kapat / Ac

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                 WINDOWS DEFENDER KAPAT / AC
echo ==================================================================
echo.
echo   ONEMLI: Once "Kurcalama Korumasi" (Tamper Protection) elle
echo   kapatilmalidir. Aksi halde bu islem etkisiz kalir.
echo   Windows Guvenligi - Virus ve tehdit korumasi - Ayarlari yonet
echo.
echo   [1] Defender'i kapat
echo   [2] Defender'i tekrar ac
echo   [3] Durumu goster
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto kapat
if "%secim%"=="2" goto ac
if "%secim%"=="3" goto durum

if "%secim%"=="0" exit /b
goto menu

:: =========================== KAPAT ===========================
:kapat
echo.
echo [1/4] Grup Ilkesi ayarlari yaziliyor...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableAntiSpyware /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableOnAccessProtection /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableScanOnRealtimeEnable /t REG_DWORD /d 1 /f >nul

echo [2/4] Anlik koruma ayarlari kapatiliyor...
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $true -ErrorAction SilentlyContinue; Set-MpPreference -DisableBehaviorMonitoring $true -ErrorAction SilentlyContinue; Set-MpPreference -DisableIOAVProtection $true -ErrorAction SilentlyContinue; Set-MpPreference -DisableScriptScanning $true -ErrorAction SilentlyContinue; Set-MpPreference -MAPSReporting 0 -ErrorAction SilentlyContinue; Set-MpPreference -SubmitSamplesConsent 2 -ErrorAction SilentlyContinue"

echo [3/4] Zamanlanmis Defender gorevleri kapatiliyor...
for %%T in ("Windows Defender Cache Maintenance" "Windows Defender Cleanup" "Windows Defender Scheduled Scan" "Windows Defender Verification") do schtasks /Change /TN "Microsoft\Windows\Windows Defender\%%~T" /Disable >nul 2>&1

echo [4/4] Kontrol ediliyor...
powershell -NoProfile -Command "$r = (Get-MpComputerStatus).RealTimeProtectionEnabled; if ($r) { Write-Host 'UYARI: Anlik koruma hala acik. Kurcalama Korumasi kapali mi?' } else { Write-Host 'Anlik koruma kapatildi.' }"
echo.
echo Degisikliklerin tamamen gecerli olmasi icin bilgisayari yeniden baslatin.
goto bitti

:: ============================ AC ============================
:ac
echo.
echo Defender tekrar aciliyor...
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /f >nul 2>&1
powershell -NoProfile -Command "Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction SilentlyContinue; Set-MpPreference -DisableBehaviorMonitoring $false -ErrorAction SilentlyContinue; Set-MpPreference -DisableIOAVProtection $false -ErrorAction SilentlyContinue; Set-MpPreference -DisableScriptScanning $false -ErrorAction SilentlyContinue"
for %%T in ("Windows Defender Cache Maintenance" "Windows Defender Cleanup" "Windows Defender Scheduled Scan" "Windows Defender Verification") do schtasks /Change /TN "Microsoft\Windows\Windows Defender\%%~T" /Enable >nul 2>&1

echo Defender yeniden etkinlestirildi. Bilgisayari yeniden baslatin.
echo Kurcalama Korumasi'ni da elle tekrar acabilirsiniz.
goto bitti

:: =========================== DURUM ===========================
:durum
echo.
powershell -NoProfile -Command "$s = Get-MpComputerStatus; 'Anlik koruma     : ' + $s.RealTimeProtectionEnabled; 'Davranis izleme   : ' + $s.BehaviorMonitorEnabled; 'Kurcalama Korumasi: ' + $s.IsTamperProtected"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
