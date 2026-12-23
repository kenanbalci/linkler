@echo off
setlocal EnableExtensions
title TV Paylasim Kullanicisi

set "KULLANICI=xiaomi"
set "SIFRE=BURAYA_SIFRE_YAZIN"

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo              TV PAYLASIM KULLANICISI (%KULLANICI%)
echo ==================================================================
echo.
echo   [1] Kullaniciyi olustur (sadece ag erisimi)
echo   [2] Kullaniciyi kaldir
echo   [3] Durumu goster
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto olustur
if "%secim%"=="2" goto kaldir
if "%secim%"=="3" goto durum
if "%secim%"=="0" exit /b
goto menu

:olustur
echo.
echo [1/5] Kullanici olusturuluyor...
net user "%KULLANICI%" "%SIFRE%" /add /passwordchg:no /comment:"TV paylasim erisimi - sadece ag" 2>&1
if %errorlevel% neq 0 goto olustur_hata
echo [2/5] Sifre suresiz yapiliyor...
powershell -NoProfile -Command "Set-LocalUser -Name '%KULLANICI%' -PasswordNeverExpires $true"
echo [3/5] Kullanici standart (yonetici degil) olarak ayarlaniyor...
net localgroup Administrators "%KULLANICI%" /delete >nul 2>&1
echo [4/5] Oturum acma ekranindan gizleniyor...
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList" /v "%KULLANICI%" /t REG_DWORD /d 0 /f >nul
echo [5/5] Yerel ve uzak oturum acma engelleniyor (yalnizca ag erisimi)...
powershell -NoProfile -Command "$u='%KULLANICI%'; $sid='*'+((New-Object System.Security.Principal.NTAccount($u)).Translate([System.Security.Principal.SecurityIdentifier]).Value); $exp=\"$env:TEMP\secexp.inf\"; secedit /export /areas USER_RIGHTS /cfg $exp | Out-Null; $lines=Get-Content $exp; function Val($n){ $l=$lines | Where-Object { $_ -match (\"^\"+$n+\"\s*=\") }; if($l){ ($l -replace (\"^\"+$n+\"\s*=\s*\"),'') } else { '' } }; function AddSid($v,$s){ if([string]::IsNullOrWhiteSpace($v)){ $s } elseif($v -match [regex]::Escape($s)){ $v } else { $v+','+$s } }; $d1=AddSid (Val 'SeDenyInteractiveLogonRight') $sid; $d2=AddSid (Val 'SeDenyRemoteInteractiveLogonRight') $sid; $new=\"[Unicode]`r`nUnicode=yes`r`n[Version]`r`nsignature=`\"`$CHICAGO`$`\"`r`nRevision=1`r`n[Privilege Rights]`r`nSeDenyInteractiveLogonRight = $d1`r`nSeDenyRemoteInteractiveLogonRight = $d2`r`n\"; $imp=\"$env:TEMP\secimp.inf\"; Set-Content -Path $imp -Value $new -Encoding Unicode; secedit /configure /db \"$env:TEMP\sec.sdb\" /cfg $imp /areas USER_RIGHTS | Out-Null; Write-Host 'Erisim kisitlamasi uygulandi.'"
echo.
echo ------------------------------------------------------------------
echo Kullanici hazir.
echo   Kullanici adi : %KULLANICI%
echo   Sifre         : %SIFRE%
echo.
echo Bu kullanici bilgisayarda oturum acamaz, yalnizca ag uzerinden
echo paylasilan klasorlere erisebilir.
goto bitti

:olustur_hata
echo.
echo HATA: Kullanici olusturulamadi.
echo Sifre, kurum parola politikasina takilmis olabilir (ornegin
echo karmasiklik zorunlulugu). Boyle bir durumda daha guclu bir sifre
echo gerekir. Zaten varsa once [2] ile kaldirip tekrar deneyin.
goto bitti

:kaldir
echo.
set "onay="
set /p onay="%KULLANICI% kullanicisi silinsin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
net user "%KULLANICI%" /delete
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList" /v "%KULLANICI%" /f >nul 2>&1
echo Kullanici kaldirildi.
echo Not: Oturum acma engeli (deny) ayarlari kalmis olabilir; zararsizdir.
goto bitti

:durum
echo.
net user "%KULLANICI%" 2>nul
if %errorlevel% neq 0 echo %KULLANICI% kullanicisi bulunmuyor.
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
