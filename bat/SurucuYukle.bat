@echo off
setlocal EnableExtensions
title Format Sonrasi Surucu Yukleme

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                 FORMAT SONRASI SURUCU YUKLEME
echo ==================================================================
echo.
echo   [1] Yedekten yukle  (format oncesi alinan surucu yedeginden)
echo   [2] Eksik surucusu olan aygitlari listele
echo   [3] Windows Update ile surucu ara ve indir  (internet gerekir)
echo   [4] Bilgisayar marka/model bilgisini goster
echo.
echo   [0] Cikis
echo.
echo   Not: Yontem [1] internetsiz calisir ve en guvenilir olandir.
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto yedek
if "%secim%"=="2" goto eksik
if "%secim%"=="3" goto wupdate
if "%secim%"=="4" goto marka
if "%secim%"=="0" exit /b

goto menu

:: ===================== YEDEKTEN YUKLE =====================
:yedek
echo.
echo Acilan pencereden surucu yedeginin bulundugu klasoru secin...
set "SECILEN="
for /f "usebackq delims=" %%K in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $o = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Surucu yedeginin bulundugu klasoru secin'; if ($f.ShowDialog($o) -eq 'OK') { $f.SelectedPath }"`) do set "SECILEN=%%K"
if not defined SECILEN goto secilmedi
dir /s /b "%SECILEN%\*.inf" >nul 2>&1
if %errorlevel% neq 0 goto infyok
echo.
echo Secilen klasor: %SECILEN%
echo Suruculer yukleniyor, lutfen bekleyin...
echo.
pnputil /add-driver "%SECILEN%\*.inf" /subdirs /install
set "SONUC=%errorlevel%"
echo.
if "%SONUC%"=="0" echo Suruculer basariyla yuklendi.
if "%SONUC%"=="3010" echo Suruculer yuklendi. Bilgisayari yeniden baslatin.
goto bitti

:secilmedi
echo Klasor secilmedi.
goto bitti

:infyok
echo HATA: Secilen klasorde surucu dosyasi (.inf) bulunamadi.
goto bitti

:: =================== EKSIK SURUCULER ===================
:eksik

echo.
echo Surucusu eksik veya hatali aygitlar:
echo.
powershell -NoProfile -Command "Get-PnpDevice | Where-Object { $_.Status -ne 'OK' } | Sort-Object Class | Format-Table FriendlyName, Class, Status, InstanceId -AutoSize | Out-String -Width 300 | Write-Host; $n = (Get-PnpDevice | Where-Object { $_.Status -ne 'OK' }).Count; if (-not $n) { Write-Host 'Tum aygitlar duzgun calisiyor, eksik surucu yok.' }"
goto bitti

:: =================== WINDOWS UPDATE ===================
:wupdate
echo.
echo Windows Update uzerinden surucu araniyor (internet gereklidir)...
echo.
powershell -NoProfile -Command "try { $Session = New-Object -ComObject Microsoft.Update.Session; $Searcher = $Session.CreateUpdateSearcher(); $Searcher.ServerSelection = 2; $Result = $Searcher.Search(\"IsInstalled=0 and Type='Driver'\"); if ($Result.Updates.Count -eq 0) { Write-Host 'Yeni surucu bulunamadi.'; exit 0 }; $coll = New-Object -ComObject Microsoft.Update.UpdateColl; foreach ($u in $Result.Updates) { Write-Host ('Bulundu: ' + $u.Title); $coll.Add($u) | Out-Null }; Write-Host 'Indiriliyor...'; $dl = $Session.CreateUpdateDownloader(); $dl.Updates = $coll; $dl.Download() | Out-Null; Write-Host 'Yukleniyor...'; $inst = $Session.CreateUpdateInstaller(); $inst.Updates = $coll; $r = $inst.Install(); if ($r.RebootRequired) { Write-Host 'Tamamlandi. Yeniden baslatma gerekiyor.' } else { Write-Host 'Tamamlandi.' } } catch { Write-Host ('HATA: ' + $_.Exception.Message); Write-Host 'Internet baglantisini kontrol edin.' }"
goto bitti

:: ===================== MARKA/MODEL =====================
:marka
echo.
powershell -NoProfile -Command "$c = Get-CimInstance Win32_ComputerSystem; $b = Get-CimInstance Win32_BIOS; 'Uretici      : ' + $c.Manufacturer; 'Model        : ' + $c.Model; 'Seri No      : ' + $b.SerialNumber; 'Anakart      : ' + (Get-CimInstance Win32_BaseBoard).Product"
echo.
echo Bu bilgilerle ureticinin resmi destek sayfasindan surucu indirebilirsiniz.
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
