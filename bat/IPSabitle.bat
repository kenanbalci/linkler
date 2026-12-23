@echo off
setlocal EnableExtensions
title IP Sabitleme

:: ================================================================
::   SABIT AYARLAR
:: ================================================================
set "PREFIX=23"
set "GATEWAY=192.168.82.1"
set "DNS1="
set "DNS2="
:: DNS1'i ogrenince yukariya yazin, ornek: set "DNS1=192.168.82.10"
:: ================================================================

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                        IP SABITLEME
echo ==================================================================
echo.
echo   Sabit ayarlar: Maske /23 (255.255.254.0)  Gateway %GATEWAY%
if defined DNS1 (echo   DNS: %DNS1% %DNS2%) else (echo   DNS: ayarlanmayacak - DNS1 bos)
echo.
echo   [1] Mevcut IP'yi sabitle
echo   [2] Otomatige dondur (DHCP)
echo   [3] Mevcut ag ayarlarini goster

echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto sabitle
if "%secim%"=="2" goto otomatik
if "%secim%"=="3" goto goster
if "%secim%"=="0" exit /b
goto menu

:sabitle
echo.
powershell -NoProfile -Command "$g='%GATEWAY%'; $p=[int]'%PREFIX%'; $d1='%DNS1%'; $d2='%DNS2%'; $cfg = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1; if (-not $cfg) { Write-Host 'HATA: Aktif ag baglantisi bulunamadi.'; exit 1 }; $idx = $cfg.InterfaceIndex; $ip = $cfg.IPv4Address.IPAddress; Write-Host ('Ag karti        : ' + $cfg.InterfaceAlias); Write-Host ('Sabitlenecek IP : ' + $ip); Write-Host ('Ag gecidi       : ' + $g); Write-Host ('Maske           : /' + $p); Set-NetIPInterface -InterfaceIndex $idx -Dhcp Disabled -ErrorAction SilentlyContinue; Remove-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -Confirm:$false -ErrorAction SilentlyContinue; Remove-NetRoute -InterfaceIndex $idx -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue; try { New-NetIPAddress -InterfaceIndex $idx -IPAddress $ip -PrefixLength $p -DefaultGateway $g -ErrorAction Stop | Out-Null } catch { Write-Host ('HATA: IP ayarlanamadi - ' + $_.Exception.Message); exit 1 }; if ($d1) { if ($d2) { Set-DnsClientServerAddress -InterfaceIndex $idx -ServerAddresses ($d1,$d2) } else { Set-DnsClientServerAddress -InterfaceIndex $idx -ServerAddresses ($d1) }; Write-Host ('DNS             : ' + $d1 + ' ' + $d2) } else { Write-Host 'DNS             : degistirilmedi (DNS1 bos)' }; Write-Host ''; Write-Host 'IP basariyla sabitlendi.'"
goto bitti

:otomatik
echo.
echo Ag ayarlari otomatige (DHCP) donduruluyor...
powershell -NoProfile -Command "$cfg = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1; if (-not $cfg) { Write-Host 'Aktif ag bulunamadi.'; exit 1 }; $idx = $cfg.InterfaceIndex; Remove-NetRoute -InterfaceIndex $idx -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue; Set-NetIPInterface -InterfaceIndex $idx -Dhcp Enabled; Set-DnsClientServerAddress -InterfaceIndex $idx -ResetServerAddresses; Restart-NetAdapter -InterfaceAlias $cfg.InterfaceAlias -Confirm:$false; Write-Host 'DHCP acildi, adres yeniden alindi.'"
goto bitti

:goster
echo.
powershell -NoProfile -Command "Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | Format-List InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul

goto menu
