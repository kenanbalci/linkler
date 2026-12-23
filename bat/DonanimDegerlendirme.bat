@echo off
setlocal EnableExtensions
title Donanim, Performans ve Batarya Degerlendirme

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
echo        DONANIM - PERFORMANS - BATARYA DEGERLENDIRME
echo ==================================================================
echo.
echo   [1] Donanim ozetini goster (hizli)
echo   [2] Performans degerlendirmesi yap ve 100 uzerinden puanla
echo   [3] Disk saglik ve tur bilgisi
echo   [4] Batarya sagligi (laptop)
echo   [5] Ayrintili pil raporu olustur (HTML)
echo   [6] Tam raporu Masaustune kaydet
echo.
echo   [0] Cikis
echo.
echo   Not: [2] secenegi WinSAT testi yapar (1-2 dk); kisitli ise tahmini puana gecer.
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto ozet
if "%secim%"=="2" goto puan
if "%secim%"=="3" goto disk
if "%secim%"=="4" goto batarya
if "%secim%"=="5" goto pilrapor
if "%secim%"=="6" goto rapor
if "%secim%"=="0" exit /b
goto menu

:ozet
echo.
powershell -NoProfile -Command "$c=Get-CimInstance Win32_ComputerSystem; $cpu=Get-CimInstance Win32_Processor; $os=Get-CimInstance Win32_OperatingSystem; $gpu=Get-CimInstance Win32_VideoController; $disk=Get-CimInstance Win32_DiskDrive; Write-Host ('Uretici/Model : ' + $c.Manufacturer + ' ' + $c.Model); Write-Host ('Islemci      : ' + ($cpu.Name -join ', ')); Write-Host ('   Cekirdek  : ' + ($cpu.NumberOfCores -join ',') + ' cekirdek / ' + ($cpu.NumberOfLogicalProcessors -join ',') + ' is parcacigi'); Write-Host ('RAM          : ' + [math]::Round($c.TotalPhysicalMemory/1GB,1) + ' GB'); $mem=Get-CimInstance Win32_PhysicalMemory; Write-Host ('   Hiz       : ' + (($mem.Speed | Select-Object -Unique) -join ', ') + ' MHz'); Write-Host ('Ekran Karti  : ' + ($gpu.Name -join ', ')); Write-Host ('Disk(ler)    : ' + (($disk | ForEach-Object { $_.Model + ' - ' + [math]::Round($_.Size/1GB) + ' GB' }) -join ' | ')); Write-Host ('Isletim Sis. : ' + $os.Caption + ' (' + $os.Version + ')')"
goto bitti

:puan
echo.
echo Performans degerlendirmesi calisiyor...
echo WinSAT testi 1-2 dakika surebilir; kisitli ise tahmini puana gecilir.
echo.
powershell -NoProfile -Command "$w=$null; try{ winsat formal -restart | Out-Null; $w=Get-CimInstance Win32_WinSAT }catch{}; if($w -and $w.CPUScore -gt 0){ function P($s){ $v=[math]::Round(($s/9.9)*100); if($v -gt 100){100}elseif($v -lt 0){0}else{$v} }; $cpu=P $w.CPUScore;$mem=P $w.MemoryScore;$disk=P $w.DiskScore;$gfx=P $w.GraphicsScore;$d3d=P $w.D3DScore; $genel=[math]::Round($cpu*0.30+$mem*0.20+$disk*0.25+$gfx*0.15+$d3d*0.10); $y= if($genel -ge 85){'Cok iyi'}elseif($genel -ge 70){'Iyi'}elseif($genel -ge 50){'Orta'}else{'Dusuk'}; Write-Host '========== PERFORMANS PUANLARI (WinSAT olcumu) =========='; Write-Host ('Islemci (CPU)   : '+$cpu+' / 100'); Write-Host ('Bellek (RAM)    : '+$mem+' / 100'); Write-Host ('Disk            : '+$disk+' / 100'); Write-Host ('Masaustu Grafik : '+$gfx+' / 100'); Write-Host ('Oyun Grafigi 3D : '+$d3d+' / 100'); Write-Host '--------------------------------------------------------'; Write-Host ('GENEL PUAN      : '+$genel+' / 100  ('+$y+')'); Write-Host ('Windows temel   : '+(P $w.WinSPRLevel)+' / 100'); } else { Write-Host 'WinSAT alinamadi; donanim ozelliklerinden TAHMINI puan hesaplaniyor...'; Write-Host ''; $cp=Get-CimInstance Win32_Processor; $lc=($cp.NumberOfLogicalProcessors | Measure-Object -Sum).Sum; $clk=(($cp.MaxClockSpeed | Measure-Object -Maximum).Maximum)/1000.0; $cpu=[math]::Min(100,[math]::Round($lc*$clk*3)); $ram=[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB); $mem= if($ram -ge 32){95}elseif($ram -ge 16){85}elseif($ram -ge 8){65}elseif($ram -ge 4){45}else{30}; $mt=(Get-PhysicalDisk -ErrorAction SilentlyContinue).MediaType; $disk= if($mt -contains 'SSD'){88}elseif($mt -contains 'HDD'){42}else{70}; $g=((Get-CimInstance Win32_VideoController).Name) -join ' '; $gfx= if($g -match 'NVIDIA|GeForce|Radeon RX|Arc'){85}elseif($g -match 'Microsoft Basic'){30}else{55}; $genel=[math]::Round($cpu*0.30+$mem*0.20+$disk*0.25+$gfx*0.25); $y= if($genel -ge 85){'Cok iyi'}elseif($genel -ge 70){'Iyi'}elseif($genel -ge 50){'Orta'}else{'Dusuk'}; Write-Host '====== PERFORMANS PUANLARI (TAHMINI - ozelliklerden) ======'; Write-Host ('Islemci (CPU)   : '+$cpu+' / 100'); Write-Host ('Bellek (RAM)    : '+$mem+' / 100  ('+$ram+' GB)'); Write-Host ('Disk            : '+$disk+' / 100'); Write-Host ('Grafik          : '+$gfx+' / 100'); Write-Host '--------------------------------------------------------'; Write-Host ('GENEL PUAN      : '+$genel+' / 100  ('+$y+')'); Write-Host 'Not: Bu puan gercek test degil, donanim ozelliklerine dayali tahmindir.'; }"
goto bitti

:disk
echo.
powershell -NoProfile -Command "Get-PhysicalDisk | Format-Table FriendlyName, MediaType, @{n='Boyut (GB)';e={[math]::Round($_.Size/1GB)}}, HealthStatus, OperationalStatus -AutoSize | Out-String -Width 200 | Write-Host; Write-Host 'MediaType SSD ise disk hizlidir; HDD ise sistemi en cok yavaslatan parca genelde budur.'; Write-Host 'HealthStatus Healthy degilse verilerinizi hemen yedekleyin.'"
goto bitti

:batarya
echo.
powershell -NoProfile -Command "$fc=Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue; $ds=Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue; if(-not $fc -or -not $ds){ Write-Host 'Batarya bulunamadi. Bu bir masaustu olabilir ya da pil bilgisi okunamiyor.'; exit 0 }; $full=($fc | Select-Object -First 1).FullChargedCapacity; $design=($ds | Select-Object -First 1).DesignedCapacity; if(-not $design -or $design -eq 0){ Write-Host 'Tasarim kapasitesi okunamadi.'; exit 0 }; $saglik=[math]::Round($full/$design*100); if($saglik -gt 100){$saglik=100}; $yipranma=100-$saglik; $sarj=(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue).EstimatedChargeRemaining; $yorum= if($saglik -ge 80){'Iyi'} elseif($saglik -ge 60){'Orta (yipranmis)'} else {'Zayif (degisim dusunulebilir)'}; Write-Host '==================== BATARYA SAGLIGI ===================='; Write-Host ('Tasarim kapasitesi    : ' + $design + ' mWh'); Write-Host ('Mevcut tam dolum      : ' + $full + ' mWh'); Write-Host ('Mevcut sarj           : ' + $sarj + ' %%'); Write-Host '--------------------------------------------------------'; Write-Host ('SAGLIK PUANI          : ' + $saglik + ' / 100   (' + $yorum + ')'); Write-Host ('Yipranma              : ' + $yipranma + ' %%'); Write-Host '========================================================'; Write-Host ''; Write-Host 'Saglik puani, bataryanin fabrika kapasitesine gore su an ne kadarini tutabildigini gosterir.'"
goto bitti

:pilrapor
echo.
set "P=%MASAUSTU%\Pil_Raporu.html"
powercfg /batteryreport /output "%P%" >nul 2>&1
if exist "%P%" (
    echo Ayrintili pil raporu olusturuldu: %P%
    start "" "%P%"
) else (
    echo Pil raporu olusturulamadi. Bu bir masaustu olabilir.
)
goto bitti

:rapor
set "R=%MASAUSTU%\Donanim_Performans_Raporu.txt"
set "R_PATH=%R%"
echo.
echo Rapor olusturuluyor...
powershell -NoProfile -Command "$o=New-Object System.Collections.Generic.List[string]; function Y($s){ $o.Add([string]$s); Write-Host $s }; Y('=== DONANIM, PERFORMANS VE BATARYA RAPORU ==='); Y('Tarih: '+(Get-Date)); Y(''); $c=Get-CimInstance Win32_ComputerSystem; $cp=Get-CimInstance Win32_Processor; $os=Get-CimInstance Win32_OperatingSystem; $gpu=Get-CimInstance Win32_VideoController; $dd=Get-CimInstance Win32_DiskDrive; $b=Get-CimInstance Win32_BIOS; Y('Uretici/Model : '+$c.Manufacturer+' '+$c.Model); Y('Seri No       : '+$b.SerialNumber); Y('Islemci       : '+($cp.Name -join ', ')); Y('RAM           : '+[math]::Round($c.TotalPhysicalMemory/1GB,1)+' GB'); Y('Ekran Karti   : '+($gpu.Name -join ', ')); Y('Disk(ler)     : '+(($dd | ForEach-Object { $_.Model+' - '+[math]::Round($_.Size/1GB)+' GB' }) -join ' | ')); Y('Isletim Sis.  : '+$os.Caption+' ('+$os.Version+')'); Y(''); Y('--- PERFORMANS PUANLARI ---'); $w=$null; try{ winsat formal -restart | Out-Null; $w=Get-CimInstance Win32_WinSAT }catch{}; if($w -and $w.CPUScore -gt 0){ function P($s){ $v=[math]::Round(($s/9.9)*100); if($v -gt 100){100}elseif($v -lt 0){0}else{$v} }; $pcpu=P $w.CPUScore;$pm=P $w.MemoryScore;$pd=P $w.DiskScore;$pg=P $w.GraphicsScore;$p3=P $w.D3DScore; $genel=[math]::Round($pcpu*0.30+$pm*0.20+$pd*0.25+$pg*0.15+$p3*0.10); Y('(WinSAT olcumu)'); Y('Islemci : '+$pcpu+' / 100'); Y('Bellek  : '+$pm+' / 100'); Y('Disk    : '+$pd+' / 100'); Y('Grafik  : '+$pg+' / 100'); Y('Oyun 3D : '+$p3+' / 100'); Y('GENEL   : '+$genel+' / 100'); } else { Y('(TAHMINI - ozelliklerden, WinSAT alinamadi)'); $lc=($cp.NumberOfLogicalProcessors | Measure-Object -Sum).Sum; $clk=(($cp.MaxClockSpeed | Measure-Object -Maximum).Maximum)/1000.0; $pcpu=[math]::Min(100,[math]::Round($lc*$clk*3)); $ram=[math]::Round($c.TotalPhysicalMemory/1GB); $pm= if($ram -ge 32){95}elseif($ram -ge 16){85}elseif($ram -ge 8){65}elseif($ram -ge 4){45}else{30}; $mt=(Get-PhysicalDisk -ErrorAction SilentlyContinue).MediaType; $pd= if($mt -contains 'SSD'){88}elseif($mt -contains 'HDD'){42}else{70}; $g=($gpu.Name) -join ' '; $pg= if($g -match 'NVIDIA|GeForce|Radeon RX|Arc'){85}elseif($g -match 'Microsoft Basic'){30}else{55}; $genel=[math]::Round($pcpu*0.30+$pm*0.20+$pd*0.25+$pg*0.25); Y('Islemci : '+$pcpu+' / 100'); Y('Bellek  : '+$pm+' / 100'); Y('Disk    : '+$pd+' / 100'); Y('Grafik  : '+$pg+' / 100'); Y('GENEL   : '+$genel+' / 100  (tahmini)'); }; Y(''); Y('--- BATARYA SAGLIGI ---'); $fc=Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue; $dsb=Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue; if($fc -and $dsb){ $full=($fc|Select-Object -First 1).FullChargedCapacity; $design=($dsb|Select-Object -First 1).DesignedCapacity; if($design -gt 0){ $sag=[math]::Round($full/$design*100); if($sag -gt 100){$sag=100}; Y('SAGLIK PUANI : '+$sag+' / 100'); Y('Yipranma     : '+(100-$sag)+' %%') } else { Y('Batarya kapasitesi okunamadi.') } } else { Y('Batarya yok (masaustu olabilir).') }; $o | Out-File -LiteralPath $env:R_PATH -Encoding utf8"
echo.
echo Rapor kaydedildi: %R%
start "" "%R%"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu