@echo off
setlocal EnableExtensions
title Windows Update Onarim ve Otomatik Yukleme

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
echo             WINDOWS UPDATE ONARIM ve OTOMATIK YUKLEME
echo ==================================================================
echo.
echo   [1] TUM guncellemeleri otomatik indir ve yukle (Windows Update)
echo   [2] Belirli bir KB'yi Catalog'dan otomatik indir ve kur
echo.
echo   [3] Windows Update bilesenlerini TAM sifirla
echo   [4] Guncelleme onbellegini temizle
echo   [5] Sistem dosyalarini onar (DISM + SFC)
echo   [6] Guncellemeyi yeniden aramaya zorla
echo   [7] Disk alanini kontrol et
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto otoyukle
if "%secim%"=="2" goto katalog
if "%secim%"=="3" goto tamsifirla
if "%secim%"=="4" goto onbellek
if "%secim%"=="5" goto sistem
if "%secim%"=="6" goto aramazorla
if "%secim%"=="7" goto disk
if "%secim%"=="0" exit /b
goto menu

:otoyukle
echo.
echo Tum guncellemeler araniyor, indiriliyor ve kuruluyor...
echo Internet gerekir. Bu islem uzun surebilir, lutfen bekleyin.
echo.
powershell -NoProfile -Command "try { $s=New-Object -ComObject Microsoft.Update.Session; $se=$s.CreateUpdateSearcher(); Write-Host 'Araniyor...'; $r=$se.Search('IsInstalled=0 and IsHidden=0'); if($r.Updates.Count -eq 0){ Write-Host 'Yuklenecek guncelleme yok, sistem guncel.'; exit 0 }; $dl=New-Object -ComObject Microsoft.Update.UpdateColl; foreach($u in $r.Updates){ if(-not $u.EulaAccepted){ try{$u.AcceptEula()}catch{} }; Write-Host ('Bulundu: ' + $u.Title); $dl.Add($u) | Out-Null }; Write-Host 'Indiriliyor...'; $d=$s.CreateUpdateDownloader(); $d.Updates=$dl; $d.Download() | Out-Null; $ins=New-Object -ComObject Microsoft.Update.UpdateColl; foreach($u in $r.Updates){ if($u.IsDownloaded){ $ins.Add($u) | Out-Null } }; if($ins.Count -eq 0){ Write-Host 'Hicbir guncelleme indirilemedi.'; exit 1 }; Write-Host 'Kuruluyor...'; $i=$s.CreateUpdateInstaller(); $i.Updates=$ins; $res=$i.Install(); Write-Host ('Sonuc kodu: ' + $res.ResultCode); if($res.RebootRequired){ Write-Host 'Kurulum tamamlandi. YENIDEN BASLATMA gerekiyor.' } else { Write-Host 'Kurulum tamamlandi.' } } catch { Write-Host ('HATA: ' + $_.Exception.Message); Write-Host 'Internet baglantisini kontrol edin ya da [3] ile bilesenleri sifirlayip tekrar deneyin.' }"
goto bitti

:katalog
echo.
set "KBNUM="
set /p KBNUM="Indirilecek KB numarasi (ornek KB5143899): "
if not defined KBNUM goto menu
echo.
echo %KBNUM% icin Microsoft Update Catalog'dan indiriliyor (en iyi caba)...
powershell -NoProfile -Command "try { $kb=$env:KBNUM; $q=[char]34; $u='https://www.catalog.update.microsoft.com/Search.aspx?q='+$kb; $resp=Invoke-WebRequest $u -UseBasicParsing; $pat='(?s)<a [^>]*id='+$q+'([a-f0-9\-]+)_link'+$q+'[^>]*>(.*?)</a>'; $ms=[regex]::Matches($resp.Content,$pat); $items=foreach($m in $ms){ [pscustomobject]@{ Id=$m.Groups[1].Value; Title=(($m.Groups[2].Value) -replace '\s+',' ').Trim() } }; $pick=$items | Where-Object { $_.Title -match 'x64' -and $_.Title -notmatch 'ARM' } | Select-Object -First 1; if(-not $pick){ $pick=$items | Select-Object -First 1 }; if(-not $pick){ Write-Host 'Bu KB icin sonuc bulunamadi. Sayfa aciliyor...'; Start-Process $u; exit 1 }; Write-Host ('Secilen: ' + $pick.Title); $body='updateIDs=[{'+$q+'size'+$q+':0,'+$q+'languages'+$q+':'+$q+$q+','+$q+'uidInfo'+$q+':'+$q+$pick.Id+$q+','+$q+'updateID'+$q+':'+$q+$pick.Id+$q+'}]&updateIDsBlockedForImport=&wsusApiPresent=&contentImport=&sku=&serverName=&ssl=&portNumber=&version='; $dlg=Invoke-WebRequest 'https://www.catalog.update.microsoft.com/DownloadDialog.aspx' -Method Post -Body $body -UseBasicParsing; $urlpat='https?://[^\s'+$q+']+\.msu'; $url=[regex]::Match($dlg.Content,$urlpat).Value; if(-not $url){ Write-Host 'Indirme baglantisi bulunamadi. Sayfa aciliyor...'; Start-Process $u; exit 1 }; $out=Join-Path $env:MASAUSTU ($kb + '.msu'); Write-Host 'Indiriliyor...'; Invoke-WebRequest $url -OutFile $out; Write-Host ('Indirildi: ' + $out); Write-Host 'Kuruluyor...'; Start-Process wusa.exe -ArgumentList ($q+$out+$q+' /quiet /norestart') -Wait; Write-Host 'Kurulum tetiklendi. Gerekirse bilgisayari yeniden baslatin.' } catch { Write-Host ('HATA: ' + $_.Exception.Message); Write-Host 'Catalog sayfasi aciliyor, elle indirebilirsiniz...'; Start-Process ('https://www.catalog.update.microsoft.com/Search.aspx?q='+$env:KBNUM) }"
goto bitti

:tamsifirla
echo.
echo Windows Update bilesenleri sifirlaniyor...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptSvc >nul 2>&1
net stop msiserver >nul 2>&1
if exist "%windir%\SoftwareDistribution.old" rd /s /q "%windir%\SoftwareDistribution.old"
if exist "%windir%\System32\catroot2.old" rd /s /q "%windir%\System32\catroot2.old"
ren "%windir%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
ren "%windir%\System32\catroot2"