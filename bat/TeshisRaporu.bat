@echo off
setlocal EnableExtensions
title Donma Teshis Raporu

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"
set "R_PATH=%MASAUSTU%\Teshis_Raporu.txt"

echo.
echo Teshis raporu olusturuluyor, lutfen bekleyin...
echo.

powershell -NoProfile -Command "$o=New-Object System.Collections.Generic.List[string]; function Y($s){ $o.Add([string]$s); Write-Host $s }; $nl=[Environment]::NewLine; Y('=== DONMA TESHIS RAPORU ==='); Y('Tarih: '+(Get-Date)); Y(''); $c=Get-CimInstance Win32_ComputerSystem; $os=Get-CimInstance Win32_OperatingSystem; $r=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; Y('Model     : '+$c.Manufacturer+' '+$c.Model); Y('Windows   : '+$os.Caption+'  Build '+$r.CurrentBuild+'.'+$r.UBR+'  ('+$r.DisplayVersion+')'); Y('RAM       : '+[math]::Round($c.TotalPhysicalMemory/1GB,1)+' GB'); try{ $up=(Get-Date)-$os.LastBootUpTime; Y('Acik sure : '+[int]$up.TotalHours+' saat') }catch{}; Y(''); Y('--- DISK SAGLIGI ---'); try{ Get-PhysicalDisk | ForEach-Object{ $rc=$_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue; Y(('{0} | {1} | Saglik: {2} | Sicaklik: {3}C | Yipranma: {4} | Oku/Yaz hata: {5}/{6}' -f $_.FriendlyName,$_.MediaType,$_.HealthStatus,$rc.Temperature,$rc.Wear,$rc.ReadErrorsTotal,$rc.WriteErrorsTotal)) } }catch{ Y('Disk saglik bilgisi alinamadi.') }; Y(''); Y('--- BOS ALAN ---'); Get-Volume | Where-Object DriveLetter | ForEach-Object{ Y(('{0}: {1} GB bos / {2} GB' -f $_.DriveLetter,[math]::Round($_.SizeRemaining/1GB,1),[math]::Round($_.Size/1GB))) }; Y(''); Y('--- MAVI EKRAN (BSOD) ---'); $md=Get-ChildItem 'C:\Windows\Minidump\*.dmp' -ErrorAction SilentlyContinue; if($md){ Y(($md.Count.ToString()+' adet dump dosyasi var. Son: '+($md | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime)) } else { Y('Minidump bulunamadi.') }; $bc=Get-WinEvent -FilterHashtable @{LogName='System'; Id=1001} -MaxEvents 3 -ErrorAction SilentlyContinue; foreach($e in $bc){ Y(('BugCheck '+$e.TimeCreated+': '+(($e.Message -split $nl)[0])) ) }; Y(''); Y('--- KRITIK OLAYLAR (son 25) ---'); Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,1001,6008,7,11,51,129,153} -MaxEvents 25 -ErrorAction SilentlyContinue | ForEach-Object{ Y(('{0} | Id {1} | {2} | {3}' -f $_.TimeCreated,$_.Id,$_.ProviderName,(($_.Message -split $nl)[0]))) }; Y(''); Y('--- SURUCUSU SORUNLU AYGITLAR ---'); $pp=Get-PnpDevice | Where-Object { $_.Status -ne 'OK' -and $_.Class -ne $null }; if($pp){ $pp | ForEach-Object{ Y(('{0} | {1} | {2}' -f $_.FriendlyName,$_.Class,$_.Status)) } } else { Y('Sorunlu aygit yok.') }; Y(''); Y('--- SON KURULAN GUNCELLEMELER ---'); Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 6 | ForEach-Object{ Y(('{0}  {1}' -f $_.HotFixID,$_.InstalledOn)) }; Y(''); Y('--- EN COK BELLEK KULLANAN 6 ISLEM ---'); Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 6 | ForEach-Object{ Y(('{0}  {1} MB' -f $_.ProcessName,[math]::Round($_.WorkingSet64/1MB))) }; Y(''); Y('--- SICAKLIK ---'); try{ $t=Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction Stop; foreach($z in $t){ Y(('Termal bolge: '+[math]::Round(($z.CurrentTemperature/10)-273.15,1)+' C')) } }catch{ Y('Sicaklik sensoru okunamadi (normaldir, her bilgisayarda olmaz).') }; $o | Out-File -LiteralPath $env:R_PATH -Encoding utf8"

echo.
echo Rapor kaydedildi: %R_PATH%
start "" "%R_PATH%"
echo.
echo Bu dosyayi (Teshis_Raporu.txt) sohbette bana gonderin.
pause
exit /b