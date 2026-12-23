@echo off
setlocal

:: ================================================================
::   KULLANILACAK DNS ADRESLERI - bu iki satiri degistirin
:: ================================================================
set "DNS1=8.8.8.8"
set "DNS2=8.8.4.4"
:: ================================================================

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo DNS ayarlaniyor: %DNS1% , %DNS2%
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ($env:DNS1, $env:DNS2) }"
ipconfig /flushdns >nul
echo.
echo DNS adresleri ayarlandi. Mevcut durum:
powershell -NoProfile -Command "Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses } | Format-Table InterfaceAlias, ServerAddresses -AutoSize"
pause
