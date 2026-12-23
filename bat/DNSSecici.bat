@echo off
setlocal EnableDelayedExpansion
title DNS Secici

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                          DNS SECICI
echo ==================================================================
echo.
echo   Saglayici           Birincil / Ikincil      Ozellik
echo   ------------------------------------------------------------
echo   [1] Cloudflare       1.1.1.1 / 1.0.0.1       Hiz ve gizlilik
echo   [2] Google           8.8.8.8 / 8.8.4.4       Filtresiz, kararli
echo   [3] Quad9            9.9.9.9 / 149.112.112.112  Zararli site engeli
echo   [4] AdGuard          94.140.14.14 / 94.140.15.15  Reklam engeli
echo   [5] OpenDNS          208.67.222.222 / 208.67.220.220  Filtrelenebilir
echo   ------------------------------------------------------------
echo   [6] Otomatik al (DHCP - modemden/kurumdan)
echo   [7] Elle adres gir
echo   [8] Mevcut DNS ayarlarini goster
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "

set "DNS1="
set "DNS2="
set "AD="
if "%secim%"=="1" ( set "AD=Cloudflare" & set "DNS1=1.1.1.1" & set "DNS2=1.0.0.1" )
if "%secim%"=="2" ( set "AD=Google" & set "DNS1=8.8.8.8" & set "DNS2=8.8.4.4" )
if "%secim%"=="3" ( set "AD=Quad9" & set "DNS1=9.9.9.9" & set "DNS2=149.112.112.112" )
if "%secim%"=="4" ( set "AD=AdGuard" & set "DNS1=94.140.14.14" & set "DNS2=94.140.15.15" )
if "%secim%"=="5" ( set "AD=OpenDNS" & set "DNS1=208.67.222.222" & set "DNS2=208.67.220.220" )
if "%secim%"=="6" goto otomatik
if "%secim%"=="7" goto elle
if "%secim%"=="8" goto goster
if "%secim%"=="0" exit /b
if not defined DNS1 goto menu
goto uygula

:elle
set "DNS1="
set "DNS2="
set /p DNS1="Birincil DNS: "
if not defined DNS1 goto menu
set /p DNS2="Ikincil DNS (bos gecilebilir): "
set "AD=Elle girilen"
goto uygula

:uygula
echo.
echo %AD% uygulaniyor: %DNS1% %DNS2%
if defined DNS2 (
    powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('%DNS1%','%DNS2%') }"
) else (
    powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('%DNS1%') }"

)
ipconfig /flushdns >nul
echo DNS ayarlandi.
goto bitti

:otomatik
echo.
echo DNS otomatige (DHCP) aliniyor...
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses }"
ipconfig /flushdns >nul
echo DNS otomatik olarak alinacak sekilde ayarlandi.
goto bitti

:goster
echo.
powershell -NoProfile -Command "Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses } | Format-Table InterfaceAlias, ServerAddresses -AutoSize"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
