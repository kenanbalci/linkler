@echo off
setlocal EnableExtensions
title Surucu Yonetimi

set "VARSAYILAN=C:\drivers_yedekleme"

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                        SURUCU YONETIMI
echo ==================================================================
echo.
echo  --- FORMAT ONCESI ---
echo   [1] Suruculeri yedekle (cihaz adlariyla duzenlenmis)
echo.
echo  --- FORMAT SONRASI ---
echo   [2] Yedekten yukle / geri yukle
echo   [3] Eksik surucusu olan aygitlari listele
echo   [4] Windows Update ile surucu ara ve indir (internet gerekir)
echo   [5] Bilgisayar marka/model bilgisini goster
echo.
echo   [0] Cikis
echo.
echo   Not: Yedekten yukleme internetsiz calisir ve en guvenilir olandir.
echo.
set "secim="

set /p secim="Seciminiz: "
if "%secim%"=="1" goto yedek_menu
if "%secim%"=="2" goto geri
if "%secim%"=="3" goto eksik
if "%secim%"=="4" goto wupdate
if "%secim%"=="5" goto marka
if "%secim%"=="0" exit /b
goto menu

:: ======================= 1. YEDEKLEME =======================
:yedek_menu
cls
echo ========================= SURUCU YEDEKLEME =========================
echo.
echo   [1] Klasor secme penceresini ac
echo   [2] Varsayilan konum: %VARSAYILAN%
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto yedek_sec
if "%secim%"=="2" goto yedek_varsayilan
if "%secim%"=="0" goto menu
goto yedek_menu

:yedek_sec
set "ACIKLAMA=Suruculerin yedeklenecegi klasoru secin"
call :klasorsec
if not defined SECILEN goto secilmedi_yedek
set "HEDEF=%SECILEN%"
goto yedek_basla

:yedek_varsayilan
set "HEDEF=%VARSAYILAN%"
goto yedek_basla

:yedek_basla
if "%HEDEF:~-1%"=="\" set "HEDEF=%HEDEF:~0,-1%"
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmm"`) do set "TARIH=%%T"
set "HEDEF=%HEDEF%\Surucu_Yedegi_%TARIH%"
mkdir "%HEDEF%" 2>nul
if not exist "%HEDEF%\" goto klasor_hata
echo.
echo Hedef: %HEDEF%
echo.
echo [1/2] Suruculer yedekleniyor, lutfen bekleyin...
echo.
dism /online /export-driver /destination:"%HEDEF%"
if %errorlevel% neq 0 goto yedek_hata
echo.
echo [2/2] Klasorler cihaz adlarina gore duzenleniyor...
echo.
powershell -NoProfile -Command "$h = $env:HEDEF; $bad = [IO.Path]::GetInvalidFileNameChars(); function Temiz($t) { $t = [string]$t; foreach ($c in $bad) { $t = $t.Replace([string]$c, '_') }; $t = $t.Trim().TrimEnd('.'); if ($t.Length -gt 70) { $t = $t.Substring(0,70).Trim() }; if (-not $t) { $t = 'Bilinmeyen' }; $t }; function Deger($satirlar, $desen) { $m = $satirlar | Select-String -Pattern $desen | Select-Object -First 1; if ($m) { $m.Matches[0].Groups[1].Value.Split(';')[0].Trim().Trim([char]34).Trim() } else { '' } }; $sinifTR = @{ Display = 'Ekran kartlari'; Net = 'Ag bagdastiricilari'; Media = 'Ses ve video'; Bluetooth = 'Bluetooth'; USB = 'USB denetleyicileri'; System = 'Sistem aygitlari'; HDC = 'Depolama denetleyicileri'; SCSIAdapter = 'Depolama denetleyicileri'; DiskDrive = 'Disk suruculeri'; Image = 'Kamera ve tarayicilar'; Printer = 'Yazicilar'; HIDClass = 'Giris aygitlari'; Keyboard = 'Klavyeler'; Mouse = 'Fare ve isaretleme'; Monitor = 'Monitorler'; Firmware = 'Bellenim'; SoftwareComponent = 'Yazilim bilesenleri' }; $oemHash = @{}; Get-ChildItem -Path (Join-Path $env:windir 'INF') -Filter 'oem*.inf' | ForEach-Object { $oemHash[(Get-FileHash -LiteralPath $_.FullName -Algorithm MD5).Hash] = $_.Name.ToLower() }; $cihaz = @{}; Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.InfName -and $_.DeviceName } | ForEach-Object { $n = $_.InfName.ToLower(); if (-not $cihaz.ContainsKey($n)) { $cihaz[$n] = $_ } }; $liste = foreach ($kl in @(Get-ChildItem -LiteralPath $h -Directory)) { $inf = (Get-ChildItem -LiteralPath $kl.FullName -Filter '*.inf' | Select-Object -First 1).FullName; if (-not $inf) { continue }; $icerik = Get-Content -LiteralPath $inf; $sinif = Deger $icerik '^\s*Class\s*=\s*(\w+)'; if (-not $sinif) { $sinif = 'Diger' }; $surum = Deger $icerik '^\s*DriverVer\s*=\s*[^,]*,\s*([\d\.]+)'; $uretici = Deger $icerik '^\s*Provider\s*=\s*(.+)$'; if ($uretici -match '^%%(.+)%%$') { $uretici = Deger $icerik ('^\s*' + [regex]::Escape($Matches[1]) + '\s*=\s*(.+)$') }; $ad = [IO.Path]::GetFileNameWithoutExtension($inf); $oem = $oemHash[(Get-FileHash -LiteralPath $inf -Algorithm MD5).Hash]; if ($oem -and $cihaz.ContainsKey($oem)) { $w = $cihaz[$oem]; $ad = $w.DeviceName; if ($w.DriverProviderName) { $uretici = $w.DriverProviderName }; if ($w.DriverVersion) { $surum = $w.DriverVersion } }; $sinifAd = $sinifTR[$sinif]; if (-not $sinifAd) { $sinifAd = $sinif }; $sk = Join-Path $h (Temiz $sinifAd); [IO.Directory]::CreateDirectory($sk) | Out-Null; $parca = @(@($uretici, $ad) | Where-Object { $_ }); if ($surum) { $parca += ('v' + $surum) }; $temel = Temiz ($parca -join ' - '); $yeni = Join-Path $sk $temel; $i = 2; while (Test-Path -LiteralPath $yeni) { $yeni = Join-Path $sk ($temel + ' (' + $i + ')'); $i++ }; [IO.Directory]::Move($kl.FullName, $yeni); [pscustomobject]@{ Sinif = $sinifAd; Uretici = $uretici; Cihaz = $ad; Surum = $surum } }; $sirali = $liste | Sort-Object Sinif, Uretici; Write-Host ($sirali | Format-Table Sinif, Uretici, Cihaz, Surum -AutoSize | Out-String -Width 300); $sirali | Format-Table -AutoSize | Out-String -Width 500 | Out-File -LiteralPath (Join-Path $h 'Surucu_Listesi.txt') -Encoding utf8; Write-Host ('Toplam ' + @($liste).Count + ' surucu duzenlendi.')"
if %errorlevel% neq 0 goto duzen_hata
echo.
echo Yedekleme tamamlandi. Surucu listesi: Surucu_Listesi.txt
start "" "%HEDEF%"
goto bitti

:yedek_hata
echo HATA: Yedekleme tamamlanamadi.
goto bitti

:duzen_hata
echo UYARI: Suruculer yedeklendi ancak klasorler adlandirilamadi.
echo Yedek yine de gecerlidir ve geri yukleme icin kullanilabilir.
start "" "%HEDEF%"
goto bitti

:klasor_hata
echo HATA: Klasor olusturulamadi.
goto bitti

:secilmedi_yedek
echo Klasor secilmedi.
timeout /t 2 >nul
goto yedek_menu

:: ===================== 2. GERI YUKLEME =====================
:geri
echo.
echo Acilan pencereden surucu yedeginin bulundugu klasoru secin...
set "ACIKLAMA=Surucu yedeginin bulundugu klasoru secin"
call :klasorsec
if not defined SECILEN goto secilmedi_geri
dir /s /b "%SECILEN%\*.inf" >nul 2>&1
if %errorlevel% neq 0 goto infyok
echo.
echo Secilen klasor: %SECILEN%
set "onay="
set /p onay="Bu klasordeki suruculer yuklensin mi? (E/H): "
if /i not "%onay%"=="E" goto menu
echo.
echo Suruculer yukleniyor, lutfen bekleyin...
echo.

pnputil /add-driver "%SECILEN%\*.inf" /subdirs /install
set "SONUC=%errorlevel%"
echo.
if "%SONUC%"=="0" echo Suruculer basariyla yuklendi.
if "%SONUC%"=="3010" echo Suruculer yuklendi. Bilgisayari yeniden baslatin.
goto bitti

:secilmedi_geri
echo Klasor secilmedi.
goto bitti

:infyok
echo HATA: Secilen klasorde surucu dosyasi (.inf) bulunamadi.
goto bitti

:: ===================== 3. EKSIK SURUCULER =====================
:eksik
echo.
echo Surucusu eksik veya hatali aygitlar:
echo.
powershell -NoProfile -Command "$e = Get-PnpDevice | Where-Object { $_.Status -ne 'OK' }; if ($e) { $e | Sort-Object Class | Format-Table FriendlyName, Class, Status -AutoSize | Out-String -Width 300 | Write-Host } else { Write-Host 'Tum aygitlar duzgun calisiyor, eksik surucu yok.' }"
goto bitti

:: ===================== 4. WINDOWS UPDATE =====================
:wupdate
echo.
echo Windows Update uzerinden surucu araniyor (internet gereklidir)...
echo.
powershell -NoProfile -Command "try { $Session = New-Object -ComObject Microsoft.Update.Session; $Searcher = $Session.CreateUpdateSearcher(); $Searcher.ServerSelection = 2; $Result = $Searcher.Search(\"IsInstalled=0 and Type='Driver'\"); if ($Result.Updates.Count -eq 0) { Write-Host 'Yeni surucu bulunamadi.'; exit 0 }; $coll = New-Object -ComObject Microsoft.Update.UpdateColl; foreach ($u in $Result.Updates) { Write-Host ('Bulundu: ' + $u.Title); $coll.Add($u) | Out-Null }; Write-Host 'Indiriliyor...'; $dl = $Session.CreateUpdateDownloader(); $dl.Updates = $coll; $dl.Download() | Out-Null; Write-Host 'Yukleniyor...'; $inst = $Session.CreateUpdateInstaller(); $inst.Updates = $coll; $r = $inst.Install(); if ($r.RebootRequired) { Write-Host 'Tamamlandi. Yeniden baslatma gerekiyor.' } else { Write-Host 'Tamamlandi.' } } catch { Write-Host ('HATA: ' + $_.Exception.Message); Write-Host 'Internet baglantisini kontrol edin.' }"
goto bitti

:: ===================== 5. MARKA/MODEL =====================

:marka
echo.
powershell -NoProfile -Command "$c = Get-CimInstance Win32_ComputerSystem; $b = Get-CimInstance Win32_BIOS; 'Uretici : ' + $c.Manufacturer; 'Model   : ' + $c.Model; 'Seri No : ' + $b.SerialNumber; 'Anakart : ' + (Get-CimInstance Win32_BaseBoard).Product"
echo.
echo Bu bilgilerle ureticinin resmi destek sayfasindan surucu indirebilirsiniz.
goto bitti

:: ======================= YARDIMCI =======================
:klasorsec
set "SECILEN="
for /f "usebackq delims=" %%K in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $o = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = $env:ACIKLAMA; if ($f.ShowDialog($o) -eq 'OK') { $f.SelectedPath }"`) do set "SECILEN=%%K"
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
