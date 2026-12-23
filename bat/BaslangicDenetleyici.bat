@echo off
setlocal EnableExtensions
title Supheli Baslangic Girdileri Denetleyicisi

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
echo             SUPHELI BASLANGIC GIRDILERI DENETLEYICISI
echo ==================================================================
echo.
echo   [1] Tum baslangic girdilerini tara
echo   [2] Gecerli kullanici baslangic kaydini denetle
echo   [3] Tum kullanicilar baslangic kaydini denetle
echo   [4] Baslangic klasorlerini tara
echo   [5] Dosyasi bulunmayan (eksik) yollari denetle
echo   [6] Supheli konumlardan calisanlari denetle
echo   [7] Tam baslangic guvenlik raporu olustur (.txt)
echo   [8] Gorev Yoneticisi'ni ac
echo   [9] Baslangic Uygulamalari ayarlarini ac
echo.
echo   [0] Cikis
echo.
set "secim="

set /p secim="Seciminiz: "
if "%secim%"=="1" goto tumu
if "%secim%"=="2" goto hkcu
if "%secim%"=="3" goto hklm
if "%secim%"=="4" goto klasor
if "%secim%"=="5" goto eksik
if "%secim%"=="6" goto supheli
if "%secim%"=="7" goto rapor
if "%secim%"=="8" start "" taskmgr & goto menu
if "%secim%"=="9" start "" ms-settings:startupapps & goto menu
if "%secim%"=="0" exit /b
goto menu

:tumu
echo.
powershell -NoProfile -Command "$rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'); $e=@(); foreach($p in $rp){ if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $e+=[pscustomobject]@{Ad=$_.Name;Konum=$p;Komut=[string]$_.Value} } } }; $ws=New-Object -ComObject WScript.Shell; foreach($f in @([Environment]::GetFolderPath('Startup'),[Environment]::GetFolderPath('CommonStartup'))){ if(Test-Path $f){ Get-ChildItem $f -File | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { $t=$_.FullName; if($_.Extension -eq '.lnk'){ try{$t=$ws.CreateShortcut($_.FullName).TargetPath}catch{} }; $e+=[pscustomobject]@{Ad=$_.Name;Konum='Baslangic Klasoru';Komut=$t} } } }; if($e){ $e | Format-Table Ad, Konum, Komut -AutoSize | Out-String -Width 320 | Write-Host; Write-Host ('Toplam girdi: ' + $e.Count) } else { Write-Host 'Baslangic girdisi bulunamadi.' }"
goto bitti

:hkcu
echo.
powershell -NoProfile -Command "$rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce'); foreach($p in $rp){ Write-Host ('--- ' + $p + ' ---'); if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { Write-Host ('  ' + $_.Name + ' = ' + $_.Value) } } }"
goto bitti

:hklm
echo.
powershell -NoProfile -Command "$rp=@('HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\RunOnce'); foreach($p in $rp){ Write-Host ('--- ' + $p + ' ---'); if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { Write-Host ('  ' + $_.Name + ' = ' + $_.Value) } } }"
goto bitti

:klasor
echo.
powershell -NoProfile -Command "$ws=New-Object -ComObject WScript.Shell; foreach($f in @([Environment]::GetFolderPath('Startup'),[Environment]::GetFolderPath('CommonStartup'))){ Write-Host ('--- ' + $f + ' ---'); if(Test-Path $f){ Get-ChildItem $f -File | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { $t=$_.FullName; if($_.Extension -eq '.lnk'){ try{$t=$ws.CreateShortcut($_.FullName).TargetPath}catch{} }; Write-Host ('  ' + $_.Name + '  ->  ' + $t) } } }"
goto bitti

:eksik
echo.
powershell -NoProfile -Command "function Exe($c){ $c=([string]$c).Trim(); if($c.StartsWith([char]34)){ $e=$c.IndexOf([char]34,1); if($e -gt 0){ return $c.Substring(1,$e-1) } }; return ($c -split ' ')[0] }; $rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'); $bad=@(); foreach($p in $rp){ if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $x=[Environment]::ExpandEnvironmentVariables((Exe $_.Value)); if($x -and -not (Test-Path $x)){ $bad+=[pscustomobject]@{Ad=$_.Name;Eksik_Yol=$x} } } } }; if($bad){ Write-Host 'Dosyasi bulunamayan girdiler (supheli olabilir):'; $bad | Format-Table -AutoSize | Out-String -Width 320 | Write-Host } else { Write-Host 'Tum girdilerin dosyalari mevcut.' }"
goto bitti

:supheli
echo.
powershell -NoProfile -Command "$susp='\\Temp\\|\\Downloads\\|\\Public\\|AppData\\Local\\Temp|\\\$Recycle'; $rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'); $hit=@(); foreach($p in $rp){ if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $v=[Environment]::ExpandEnvironmentVariables([string]$_.Value); if($v -match $susp){ $hit+=[pscustomobject]@{Ad=$_.Name;Komut=$v} } } } }; if($hit){ Write-Host 'Supheli konumdan calisan girdiler:'; $hit | Format-Table -AutoSize | Out-String -Width 320 | Write-Host; Write-Host 'Not: Bu konumlar (Temp, Downloads, Public) kotucul yazilimlarin sik kullandigi yerlerdir; ancak her zaman zararli olduklari anlamina gelmez.' } else { Write-Host 'Supheli konumdan calisan girdi bulunamadi.' }"
goto bitti

:rapor
set "R=%MASAUSTU%\Baslangic_Guvenlik_Raporu.txt"
set "R_PATH=%R%"
echo.
echo Rapor olusturuluyor...
powershell -NoProfile -Command "function Exe($c){ $c=([string]$c).Trim(); if($c.StartsWith([char]34)){ $e=$c.IndexOf([char]34,1); if($e -gt 0){ return $c.Substring(1,$e-1) } }; return ($c -split ' ')[0] }; $susp='\\Temp\\|\\Downloads\\|\\Public\\|AppData\\Local\\Temp|\\\$Recycle'; $rp=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'); $all=@(); foreach($p in $rp){ if(Test-Path $p){ (Get-ItemProperty $p).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { $all+=[pscustomobject]@{Ad=$_.Name;Konum=$p;Komut=[string]$_.Value} } } }; $o=New-Object System.Collections.Generic.List[string]; $o.Add('=== BASLANGIC GUVENLIK RAPORU ==='); $o.Add('Tarih: ' + (Get-Date)); $o.Add(''); $o.Add('--- TUM GIRDILER ---'); foreach($x in $all){ $o.Add(($x.Ad + ' | ' + $x.Konum + ' | ' + $x.Komut)) }; $o.Add(''); $o.Add('--- EKSIK DOSYALAR ---'); $m=$all | Where-Object { $xp=[Environment]::ExpandEnvironmentVariables((Exe $_.Komut)); $xp -and -not (Test-Path $xp) }; if($m){ foreach($x in $m){ $o.Add(($x.Ad + ' -> ' + (Exe $x.Komut))) } } else { $o.Add('Yok') }; $o.Add(''); $o.Add('--- SUPHELI KONUMLAR ---'); $s=$all | Where-Object { [Environment]::ExpandEnvironmentVariables($_.Komut) -match $susp }; if($s){ foreach($x in $s){ $o.Add(($x.Ad + ' -> ' + $x.Komut)) } } else { $o.Add('Yok') }; $o | Out-File -LiteralPath $env:R_PATH -Encoding utf8"
echo Rapor kaydedildi: %R%
start "" "%R%"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
