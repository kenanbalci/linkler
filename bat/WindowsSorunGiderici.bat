@echo off
setlocal EnableExtensions
title Windows OS Sorun Giderici

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"

:menu
cls
echo ==================================================================
echo                   WINDOWS OS SORUN GIDERICI
echo ==================================================================
echo.
echo   [1] Dosya Gezgini'ni yeniden baslat
echo   [2] Simge onbellegini yeniden olustur
echo   [3] Son hata raporu olustur (.txt)
echo   [4] Baslangic uygulamalari raporu olustur (.txt)
echo   [5] Onemli Windows hizmetlerini denetle
echo   [6] Windows surum ve derleme bilgisini goster
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto explorer
if "%secim%"=="2" goto simge

if "%secim%"=="3" goto hata
if "%secim%"=="4" goto baslangic
if "%secim%"=="5" goto hizmet
if "%secim%"=="6" goto surum
if "%secim%"=="0" exit /b
goto menu

:explorer
echo.
echo Dosya Gezgini yeniden baslatiliyor...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 1 >nul
start explorer.exe
echo Tamamlandi.
goto bitti

:simge
echo.
echo Simge onbellegi yeniden olusturuluyor...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 1 >nul
del /a /q "%LOCALAPPDATA%\IconCache.db" >nul 2>&1
del /a /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
del /a /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
start explorer.exe
echo Tamamlandi. Simgeler yenilendi.
goto bitti

:hata
set "R=%MASAUSTU%\Son_Hata_Raporu.txt"
set "R_PATH=%R%"
echo.

echo Son hatalar toplaniyor...
powershell -NoProfile -Command "$r=Get-WinEvent -FilterHashtable @{LogName='System','Application'; Level=1,2} -MaxEvents 40 -ErrorAction SilentlyContinue | Select-Object TimeCreated, LevelDisplayName, Id, ProviderName, @{n='Mesaj';e={ (($_.Message -split \"`r`n\")[0]) }}; if($r){ $r | Format-Table -AutoSize | Out-String -Width 320 | Write-Host; $r | Format-Table -AutoSize | Out-String -Width 400 | Out-File -LiteralPath $env:R_PATH -Encoding utf8 } else { 'Son kayitli kritik/hata olayi bulunamadi.' | Out-File -LiteralPath $env:R_PATH -Encoding utf8 }"
echo.
echo Rapor kaydedildi: %R%
goto bitti

:baslangic
set "R=%MASAUSTU%\Baslangic_Uygulamalari_Raporu.txt"
set "R_PATH=%R%"
echo.
echo Baslangic uygulamalari toplaniyor...
powershell -NoProfile -Command "$e=@(); $rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'); foreach($p in $rp){ if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $e+=[pscustomobject]@{Ad=$_.Name;Konum=$p;Komut=[string]$_.Value} } } }; $ws=New-Object -ComObject WScript.Shell; foreach($f in @([Environment]::GetFolderPath('Startup'),[Environment]::GetFolderPath('CommonStartup'))){ if(Test-Path $f){ Get-ChildItem $f -File | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { $t=$_.FullName; if($_.Extension -eq '.lnk'){ try{$t=$ws.CreateShortcut($_.FullName).TargetPath}catch{} }; $e+=[pscustomobject]@{Ad=$_.Name;Konum='Baslangic Klasoru';Komut=$t} } } }; if($e){ $e | Format-Table Ad, Konum, Komut -AutoSize | Out-String -Width 320 | Write-Host; $e | Format-Table Ad, Konum, Komut -AutoSize | Out-String -Width 400 | Out-File -LiteralPath $env:R_PATH -Encoding utf8 } else { 'Baslangic girdisi bulunamadi.' | Out-File -LiteralPath $env:R_PATH -Encoding utf8 }"
echo.
echo Rapor kaydedildi: %R%
goto bitti

:hizmet
echo.
echo Onemli Windows hizmetlerinin durumu:
echo.
powershell -NoProfile -Command "$svc='wuauserv','BITS','WinDefend','wscsvc','Spooler','Dhcp','Dnscache','LanmanServer','LanmanWorkstation','Audiosrv','Themes','SamSs','EventLog','Schedule','WSearch'; Get-Service -Name $svc -ErrorAction SilentlyContinue | Select-Object @{n='Hizmet';e={$_.DisplayName}}, Status, StartType | Format-Table -AutoSize | Out-String -Width 200 | Write-Host; Write-Host 'Durmus (Stopped) olup normalde calismasi gereken bir hizmet varsa sorun kaynagi olabilir.'"
goto bitti

:surum
echo.
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; $r=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; Write-Host ('Isletim Sistemi : ' + $o.Caption); Write-Host ('Surum (Version) : ' + $r.DisplayVersion); Write-Host ('Derleme (Build) : ' + $r.CurrentBuild + '.' + $r.UBR); Write-Host ('Mimari          : ' + $o.OSArchitecture); Write-Host ('Kurulum tarihi  : ' + $o.InstallDate); Write-Host ('Bilgisayar adi  : ' + $env:COMPUTERNAME)"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.

pause >nul
goto menu
