@echo off
setlocal EnableExtensions
title Windows ve Office Lisans Bilgisi

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"
set "SLMGR=%windir%\System32\slmgr.vbs"

:menu
cls
echo ==================================================================
echo                 WINDOWS VE OFFICE LISANS BILGISI
echo ==================================================================
echo.
echo   [1] Windows surumu ve aktivasyon durumu
echo   [2] OEM (BIOS) urun anahtari
echo   [3] Kurulu anahtarin son 5 hanesi + durum
echo   [4] Detayli lisans bilgisi (slmgr /dlv)
echo   [5] Office lisans durumu
echo   [6] Tum bilgileri Masaustune kaydet
echo   [7] Windows urun anahtari gir ve etkinlestir
echo   [8] Office urun anahtari gir ve etkinlestir
echo.
echo   [0] Cikis
echo.
set "secim="

set /p secim="Seciminiz: "
if "%secim%"=="1" goto durum
if "%secim%"=="2" goto oem
if "%secim%"=="3" goto son5
if "%secim%"=="4" goto detay
if "%secim%"=="5" goto office
if "%secim%"=="6" goto kaydet
if "%secim%"=="7" goto winkey
if "%secim%"=="8" goto officekey
if "%secim%"=="0" exit /b
goto menu

:durum
echo.
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; Write-Host ('Surum   : ' + $o.Caption + ' (' + $o.Version + ')')"
echo.
cscript //nologo "%SLMGR%" /xpr
goto bitti

:oem
echo.
echo OEM (BIOS) urun anahtari:
powershell -NoProfile -Command "$k=(Get-CimInstance -ClassName SoftwareLicensingService).OA3xOriginalProductKey; if($k){ Write-Host $k } else { Write-Host 'Bu bilgisayarda BIOS a gomulu OEM anahtari yok (retail / dijital lisans olabilir).' }"
goto bitti

:son5
echo.
echo Kurulu Windows anahtari bilgisi:
cscript //nologo "%SLMGR%" /dli
goto bitti

:detay

echo.
cscript //nologo "%SLMGR%" /dlv
goto bitti

:office
echo.
powershell -NoProfile -Command "$pp=@('C:\Program Files\Microsoft Office\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office16\ospp.vbs','C:\Program Files\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files\Microsoft Office\Office15\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office15\ospp.vbs') | Where-Object { Test-Path $_ } | Select-Object -First 1; if($pp){ cscript //nologo $pp /dstatus } else { Write-Host 'Office bulunamadi veya surumu desteklenmiyor.' }"
goto bitti

:kaydet
set "R=%MASAUSTU%\Lisans_Raporu.txt"
echo.
echo Rapor olusturuluyor...
> "%R%" echo === LISANS RAPORU ===
>> "%R%" echo Tarih: %date% %time%
>> "%R%" echo.
>> "%R%" echo --- WINDOWS SURUMU ---
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; 'Surum: ' + $o.Caption + ' (' + $o.Version + ')'" >> "%R%"
>> "%R%" echo.
>> "%R%" echo --- OEM (BIOS) ANAHTARI ---
powershell -NoProfile -Command "$k=(Get-CimInstance -ClassName SoftwareLicensingService).OA3xOriginalProductKey; if($k){$k}else{'Yok (retail/dijital)'}" >> "%R%"
>> "%R%" echo.
>> "%R%" echo --- AKTIVASYON ve KURULU ANAHTAR ---
cscript //nologo "%SLMGR%" /dli >> "%R%" 2>&1
>> "%R%" echo.
>> "%R%" echo --- OFFICE ---
powershell -NoProfile -Command "$pp=@('C:\Program Files\Microsoft Office\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office16\ospp.vbs','C:\Program Files\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\root\Office16\ospp.vbs') | Where-Object { Test-Path $_ } | Select-Object -First 1; if($pp){ cscript //nologo $pp /dstatus } else { 'Office bulunamadi.' }" >> "%R%" 2>&1
echo Rapor kaydedildi: %R%
start "" "%R%"
goto bitti

:winkey

echo.
set "KEY="
set /p KEY="Windows urun anahtarini girin (XXXXX-XXXXX-XXXXX-XXXXX-XXXXX): "
if not defined KEY goto menu
echo Anahtar uygulaniyor...
cscript //nologo "%SLMGR%" /ipk %KEY%
echo Etkinlestiriliyor...
cscript //nologo "%SLMGR%" /ato
goto bitti

:officekey
echo.
set "KEY="
set /p KEY="Office urun anahtarini girin: "
if not defined KEY goto menu
powershell -NoProfile -Command "$p=@('C:\Program Files\Microsoft Office\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\Office16\ospp.vbs','C:\Program Files\Microsoft Office\root\Office16\ospp.vbs','C:\Program Files (x86)\Microsoft Office\root\Office16\ospp.vbs') | Where-Object { Test-Path $_ } | Select-Object -First 1; if(-not $p){ Write-Host 'Office bulunamadi.'; exit 1 }; Write-Host 'Anahtar uygulaniyor...'; cscript //nologo $p ('/inpkey:' + $env:KEY); Write-Host 'Etkinlestiriliyor...'; cscript //nologo $p /act"
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
