@echo off
setlocal EnableExtensions
title Ag Ayarlari - IP ve DNS

:: ================================================================
::   SABIT AYARLAR (kurum)
:: ================================================================
set "PREFIX=23"
set "GATEWAY=192.168.82.1"
set "DNS1=79.123.160.2"
set "DNS2="
:: ================================================================

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                     AG AYARLARI - IP ve DNS
echo ==================================================================
echo.
echo   Kurum ayarlari: Maske /23 (255.255.254.0)  Gateway %GATEWAY%
echo   Kurum DNS      : %DNS1% %DNS2%
echo.
echo   [1] Mevcut IP'yi sabitle (IP + gateway + maske + kurum DNS)
echo   [2] DNS degistir (secmeli)
echo   [3] Her seyi otomatige dondur (DHCP)
echo   [4] Mevcut ag ayarlarini goster

echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto ipsabitle
if "%secim%"=="2" goto dnsmenu
if "%secim%"=="3" goto otomatik
if "%secim%"=="4" goto goster
if "%secim%"=="0" exit /b
goto menu

:: ======================= IP SABITLEME =======================
:ipsabitle
echo.
powershell -NoProfile -Command "$g='%GATEWAY%'; $p=[int]'%PREFIX%'; $d1='%DNS1%'; $d2='%DNS2%'; $cfg = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1; if (-not $cfg) { Write-Host 'HATA: Aktif ag baglantisi bulunamadi.'; exit 1 }; $idx = $cfg.InterfaceIndex; $ip = $cfg.IPv4Address.IPAddress; Write-Host ('Ag karti        : ' + $cfg.InterfaceAlias); Write-Host ('Sabitlenecek IP : ' + $ip); Write-Host ('Ag gecidi       : ' + $g); Write-Host ('Maske           : /' + $p); Set-NetIPInterface -InterfaceIndex $idx -Dhcp Disabled -ErrorAction SilentlyContinue; Remove-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -Confirm:$false -ErrorAction SilentlyContinue; Remove-NetRoute -InterfaceIndex $idx -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue; try { New-NetIPAddress -InterfaceIndex $idx -IPAddress $ip -PrefixLength $p -DefaultGateway $g -ErrorAction Stop | Out-Null } catch { Write-Host ('HATA: IP ayarlanamadi - ' + $_.Exception.Message); exit 1 }; if ($d1) { if ($d2) { Set-DnsClientServerAddress -InterfaceIndex $idx -ServerAddresses ($d1,$d2) } else { Set-DnsClientServerAddress -InterfaceIndex $idx -ServerAddresses ($d1) }; Write-Host ('DNS             : ' + $d1 + ' ' + $d2) } else { Write-Host 'DNS             : degistirilmedi (DNS1 bos)' }; Write-Host ''; Write-Host 'IP basariyla sabitlendi.'"
goto bitti

:: ========================= DNS MENU =========================
:dnsmenu
cls
echo ==================================================================
echo                         DNS DEGISTIR
echo ==================================================================
echo.
echo   [1] Kurum DNS        %DNS1% %DNS2%
echo   [2] Cloudflare       1.1.1.1 / 1.0.0.1       Hiz ve gizlilik
echo   [3] Google           8.8.8.8 / 8.8.4.4       Filtresiz, kararli
echo   [4] Quad9            9.9.9.9 / 149.112.112.112  Zararli site engeli
echo   [5] AdGuard          94.140.14.14 / 94.140.15.15  Reklam engeli
echo   [6] OpenDNS          208.67.222.222 / 208.67.220.220  Filtrelenebilir
echo   ------------------------------------------------------------

echo   [7] Elle adres gir
echo   [8] DNS'i otomatige dondur (DHCP)
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
set "DNSA="
set "DNSB="
if "%secim%"=="1" ( set "DNSA=%DNS1%" & set "DNSB=%DNS2%" )
if "%secim%"=="2" ( set "DNSA=1.1.1.1" & set "DNSB=1.0.0.1" )
if "%secim%"=="3" ( set "DNSA=8.8.8.8" & set "DNSB=8.8.4.4" )
if "%secim%"=="4" ( set "DNSA=9.9.9.9" & set "DNSB=149.112.112.112" )
if "%secim%"=="5" ( set "DNSA=94.140.14.14" & set "DNSB=94.140.15.15" )
if "%secim%"=="6" ( set "DNSA=208.67.222.222" & set "DNSB=208.67.220.220" )
if "%secim%"=="7" goto dnselle
if "%secim%"=="8" goto dnsauto
if "%secim%"=="0" goto menu
if not defined DNSA goto dnsmenu
goto dnsuygula

:dnselle
set "DNSA="
set "DNSB="
set /p DNSA="Birincil DNS: "
if not defined DNSA goto dnsmenu
set /p DNSB="Ikincil DNS (bos gecilebilir): "
goto dnsuygula

:dnsuygula
echo.
echo DNS ayarlaniyor: %DNSA% %DNSB%

if defined DNSB (
    powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('%DNSA%','%DNSB%') }"
) else (
    powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('%DNSA%') }"
)
ipconfig /flushdns >nul
echo DNS ayarlandi.
goto bitti

:dnsauto
echo.
echo DNS otomatige (DHCP) aliniyor...
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses }"
ipconfig /flushdns >nul
echo DNS otomatik olarak alinacak sekilde ayarlandi.
goto bitti

:: ====================== OTOMATIGE DONDUR ======================
:otomatik
echo.
echo Tum ag ayarlari otomatige (DHCP) donduruluyor...
powershell -NoProfile -Command "$cfg = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1; if (-not $cfg) { Write-Host 'Aktif ag bulunamadi.'; exit 1 }; $idx = $cfg.InterfaceIndex; Remove-NetRoute -InterfaceIndex $idx -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue; Set-NetIPInterface -InterfaceIndex $idx -Dhcp Enabled; Set-DnsClientServerAddress -InterfaceIndex $idx -ResetServerAddresses; Restart-NetAdapter -InterfaceAlias $cfg.InterfaceAlias -Confirm:$false; Write-Host 'DHCP acildi, adres ve DNS yeniden alindi.'"
goto bitti

:: ========================== GOSTER ==========================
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
