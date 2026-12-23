@echo off
setlocal EnableExtensions
title Kayitli Wi-Fi Sifreleri

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"

set "WTMP=%TEMP%\wifi_export"
if exist "%WTMP%" rd /s /q "%WTMP%"
mkdir "%WTMP%"
netsh wlan export profile key=clear folder="%WTMP%" >nul 2>&1

powershell -NoProfile -Command "$r = Get-ChildItem '%WTMP%' -Filter *.xml | ForEach-Object { [xml]$x = Get-Content $_.FullName -Raw -Encoding UTF8; [pscustomobject]@{ Ag = $x.WLANProfile.name; Sifre = $x.WLANProfile.MSM.security.sharedKey.keyMaterial } }; if ($r) { $r | Format-Table Ag, Sifre -AutoSize | Out-String -Width 200 | Write-Host; $r | Format-Table Ag, Sifre -AutoSize | Out-File -Encoding utf8 '%MASAUSTU%\WiFi_Sifreleri.txt'; Write-Host ''; Write-Host 'Liste Masaustune kaydedildi: WiFi_Sifreleri.txt'; Write-Host 'DIKKAT: Bu dosya sifreleri acik metin olarak icerir.' } else { Write-Host 'Kayitli Wi-Fi agi bulunamadi.' }"

rd /s /q "%WTMP%"
echo.
pause
