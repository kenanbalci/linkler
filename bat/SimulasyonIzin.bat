@echo off
setlocal EnableExtensions

:: ================================================================
::   YAZILIM KLASORLERI - noktali virgul ile ayrilir
:: ================================================================
set "YAZILIMLAR=C:\GASSIM;C:\CHEMICAL TANKER;C:\LNG CARRIER;C:\LCHS"
:: ================================================================

set "KURULUM=C:\ProgramData\SimulasyonIzin"
set "LOG=%KURULUM%\son_calisma.log"

:: --- Bilgisayar acilisinda otomatik calisma ---
if /i "%~1"=="/otomatik" goto otomatik

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

title Simulasyon Yazilimi Izin
echo Izinler veriliyor, lutfen bekleyin...
echo.
call :uygula

if not exist "%KURULUM%" mkdir "%KURULUM%"
copy /y "%~f0" "%KURULUM%\SimulasyonIzin.bat" >nul
schtasks /create /tn "SimulasyonIzin" /tr "\"%KURULUM%\SimulasyonIzin.bat\" /otomatik" /sc onstart /delay 0001:00 /ru SYSTEM /rl HIGHEST /f >nul

echo.
echo Tamamlandi. Izinler artik her bilgisayar acilisinda otomatik verilecek.
echo Bu pencere 5 saniye icinde kapanacak.
timeout /t 5 >nul
exit /b

:: --- Acilista arka planda calisan bolum ---
:otomatik
if not exist "%KURULUM%" mkdir "%KURULUM%"
echo Calisma zamani: %date% %time% > "%LOG%"
call :uygula >> "%LOG%" 2>&1
exit /b 0

:: --- Tum izinleri veren bolum ---
:uygula
powershell -NoProfile -ExecutionPolicy Bypass -Command "$liste = @($env:YAZILIMLAR -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ }); $toplam = 0; foreach ($d in $liste) { if (-not (Test-Path -LiteralPath $d)) { Write-Host ('Klasor bulunamadi, atlandi: ' + $d); continue }; $ad = Split-Path $d -Leaf; $exe = @(Get-ChildItem -LiteralPath $d -Recurse -Filter *.exe -File -ErrorAction SilentlyContinue); Write-Host ($ad + ': ' + $exe.Count + ' program bulundu'); Get-ChildItem -LiteralPath $d -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue; foreach ($e in $exe) { $eski = Get-NetFirewallApplicationFilter -Program $e.FullName -ErrorAction SilentlyContinue | Get-NetFirewallRule -ErrorAction SilentlyContinue | Where-Object { $_.Action -eq 'Block' -or $_.Group -eq 'SimulasyonIzin' }; if ($eski) { $eski | Remove-NetFirewallRule }; New-NetFirewallRule -DisplayName ('SimIzin Gelen - ' + $ad + ' - ' + $e.Name) -Group 'SimulasyonIzin' -Direction Inbound -Program $e.FullName -Action Allow -Profile Any | Out-Null; New-NetFirewallRule -DisplayName ('SimIzin Giden - ' + $ad + ' - ' + $e.Name) -Group 'SimulasyonIzin' -Direction Outbound -Program $e.FullName -Action Allow -Profile Any | Out-Null }; try { Add-MpPreference -ExclusionPath $d -ErrorAction Stop; foreach ($e in $exe) { Add-MpPreference -ExclusionProcess $e.FullName -ErrorAction SilentlyContinue; Add-MpPreference -ControlledFolderAccessAllowedApplications $e.FullName -ErrorAction SilentlyContinue } } catch { Write-Host ('   Defender izni verilemedi - kurum politikasi engelliyor olabilir.') }; $toplam += $exe.Count }; Write-Host ''; Write-Host ('Toplam ' + $toplam + ' programa izin verildi.'); if ($toplam -eq 0) { exit 1 }"
exit /b
