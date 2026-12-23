@echo off
setlocal EnableExtensions
title Akilli Uygulama Denetimi Kapat

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Akilli Uygulama Denetimi (Smart App Control) durumu kontrol ediliyor...
echo.
powershell -NoProfile -Command "$v=(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -Name VerifiedAndReputablePolicyState -ErrorAction SilentlyContinue).VerifiedAndReputablePolicyState; $d = switch ($v) { 0 {'Kapali'} 1 {'Acik'} 2 {'Degerlendirme modu'} default {'Yok / desteklenmiyor'} }; Write-Host ('Mevcut durum: ' + $d); if ($v -eq $null) { exit 3 }; if ($v -eq 0) { exit 3 }"
if %errorlevel% neq 0 goto zaten

echo.
echo UYARI: Akilli Uygulama Denetimi bir kez kapatilinca YALNIZCA Windows
echo        sifirlanarak tekrar acilabilir. Bu islem GERI ALINAMAZ.
echo.
set "onay="
set /p onay="Kapatilsin mi? (E/H): "
if /i not "%onay%"=="E" goto son

reg add "HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy" /v VerifiedAndReputablePolicyState /t REG_DWORD /d 0 /f >nul
echo.
echo Akilli Uygulama Denetimi kapatildi. Degisikligin gecerli olmasi icin
echo bilgisayari YENIDEN BASLATIN.
goto son

:zaten
echo.
echo Yapilacak islem yok: ya zaten kapali ya da bu bilgisayarda bu ozellik yok.

:son
echo.
pause
