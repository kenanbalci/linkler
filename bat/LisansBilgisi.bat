@echo off
setlocal EnableExtensions
title Lisans Bilgisi ve Aktivasyon

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                LISANS BILGISI VE AKTIVASYON
echo ==================================================================
echo.
echo   [1] Lisans bilgilerini goster (Windows + Office)
echo   [2] Lisans raporunu Masaustune kaydet (yedek)
echo   [3] Windows urun anahtarini gir ve etkinlestir
echo   [4] Office urun anahtarini gir ve etkinlestir
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto goster
if "%secim%"=="2" goto kaydet
if "%secim%"=="3" goto winrestore
if "%secim%"=="4" goto officerestore
if "%secim%"=="0" exit /b
goto menu

:goster
set "RAPORDOSYA="
call :rapor
goto bitti

:kaydet
set "RAPORDOSYA=%USERPROFILE%\Desktop\Lisans_Raporu.txt"
call :rapor
goto bitti

:: ==================== RAPOR OLUSTURMA ====================
:rapor
echo.
powershell -NoProfile -Command "$out = New-Object System.Collections.Generic.List[string]; function Ekle($s){ $out.Add([string]$s); Write-Host $s }; Ekle('=== LISANS RAPORU ==='); Ekle('Tarih: ' + (Get-Date)); Ekle(''); $os = Get-CimInstance Win32_OperatingSystem; Ekle('Windows Surumu : ' + $os.Caption + ' (' + $os.Version + ')'); try { $oem = (Get-CimInstance -ClassName SoftwareLicensingService).OA3xOriginalProductKey } catch { $oem = '' }; if ($oem) { Ekle('OEM Anahtari (BIOS): ' + $oem) } else { Ekle('OEM Anahtari (BIOS): yok / dijital lisans') }; function Get-WinKey { $p='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; $id=(Get-ItemProperty $p -ErrorAction SilentlyContinue).DigitalProductId; if(-not $id){return ''}; $k=$id[52..66]; $c='BCDFGHJKMPQRTVWXY2346789'; $w8=[math]::Floor($k[14]/6) -band 1; $k[14]=($k[14] -band 0xF7) -bor (($w8 -band 2)*4); $r=''; $last=0; for($i=24;$i -ge 0;$i--){ $cur=0; for($j=14;$j -ge 0;$j--){ $cur=$cur*256 -bxor $k[$j]; $k[$j]=[math]::Floor($cur/24); $cur=$cur%24; $last=$cur }; $r=$c[$cur]+$r }; if($last -eq 0){$r='N'+$r.Substring(1)}else{$r=$r.Substring(1,$last)+'N'+$r.Substring($last+1)}; $f=''; for($i=0;$i -lt 25;$i+=5){$f+=$r.Substring($i,5)+'-'}; $f.TrimEnd('-') }; try { $wk = Get-WinKey } catch { $wk='' }; if ($wk) { Ekle('Kurulu Windows Anahtari: ' + $wk); Ekle('   (dijital lisanslarda gercek anahtar yerine genel anahtar gorunebilir)') }; $act = Get-CimInstance SoftwareLicensingProduct -Filter 'PartialProductKey is not null' | Where-Object { $_.Name -like 'Windows*' }; foreach($a in $act){ $d = switch($a.LicenseStatus){1{'Etkin'}0{'Etkin degil'}default{'Kod '+$a.LicenseStatus}}; Ekle('Aktivasyon: ' + $d + ' (son 5 hane: ' + $a.PartialProductKey + ')') }; Ekle(''); Ekle('--- Office ---'); $pp=@('C:\Program Files\Microsoft Office\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office16\ospp.vbs','C:\Program Files\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files\Microsoft Office\Office15\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office15\ospp.vbs') | Where-Object { Test-Path $_ } | Select-Object -First 1; if($pp){ $r = cscript //nologo $pp /dstatus 2>$null; foreach($l in $r){ if($l -match 'LICENSE NAME|LICENSE STATUS|Last 5'){ Ekle($l.Trim()) } } } else { Ekle('Office bulunamadi veya surumu desteklenmiyor.') }; Ekle(''); Ekle('NOT: Ucuncu taraf uygulamalarin lisanslari bu ara?la alinamaz.'); if ($env:RAPORDOSYA) { $out | Out-File -LiteralPath $env:RAPORDOSYA -Encoding utf8; Write-Host ''; Write-Host ('Rapor kaydedildi: ' + $env:RAPORDOSYA) }"
exit /b

:: ==================== WINDOWS GERI YUKLEME ====================
:winrestore
echo.
set "KEY="
set /p KEY="Windows urun anahtarini girin (XXXXX-XXXXX-XXXXX-XXXXX-XXXXX): "
if not defined KEY goto menu
echo.
echo Anahtar uygulaniyor...
cscript //nologo "%windir%\System32\slmgr.vbs" /ipk %KEY%
echo Etkinlestiriliyor...
cscript //nologo "%windir%\System32\slmgr.vbs" /ato
goto bitti

:: ==================== OFFICE GERI YUKLEME ====================
:officerestore
echo.
set "KEY="
set /p KEY="Office urun anahtarini girin: "
if not defined KEY goto menu
echo.
powershell -NoProfile -Command "$p=@('C:\Program Files\Microsoft Office\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office16\ospp.vbs','C:\Program Files\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\root\Office16\ospp.vbs') | Where-Object { Test-Path $_ } | Select-Object -First 1; if(-not $p){ Write-Host 'Office bulunamadi.'; exit 1 }; Write-Host 'Anahtar uygulaniyor...'; cscript //nologo $p ('/inpkey:' + $env:KEY); Write-Host 'Etkinlestiriliyor...'; cscript //nologo $p /act"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
