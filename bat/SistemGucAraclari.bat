@echo off
setlocal EnableExtensions
title Sistem ve Guc Araclari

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
echo                     SISTEM VE GUC ARACLARI
echo ==================================================================
echo.
echo  --- TEMIZLIK ---
echo   [1] Derin temizlik (gecici + tarayici onbellek + guncelleme onbellegi)
echo   [2] Buyuk dosyalari bul
echo.
echo  --- GUC / SUNUM ---
echo   [3] Sunum modu (uyku ve ekran kapanmasi KAPALI)
echo   [4] Normal mod (uyku ve ekran kapanmasi acik)
echo.
echo  --- ZAMANLAMA ---
echo   [5] Zamanli kapatma
echo   [6] Zamanli yeniden baslatma
echo   [7] Planli kapatma/baslatmayi IPTAL et
echo.
echo  --- UYGULAMA ---
echo   [8] Yuklu programlari listele
echo   [9] Program kaldir (winget)
echo.
echo   [0] Cikis
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto temizlik
if "%secim%"=="2" goto buyukdosya
if "%secim%"=="3" goto sunum
if "%secim%"=="4" goto normal
if "%secim%"=="5" goto kapatma
if "%secim%"=="6" goto yenidenbaslat
if "%secim%"=="7" goto iptal
if "%secim%"=="8" goto proglist
if "%secim%"=="9" goto progkaldir
if "%secim%"=="0" exit /b
goto menu

:temizlik
echo.
echo Derin temizlik yapiliyor...
echo - Gecici dosyalar
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%G in ("%TEMP%\*") do rd /s /q "%%G" >nul 2>&1
del /q /f /s "%windir%\Temp\*" >nul 2>&1
for /d %%G in ("%windir%\Temp\*") do rd /s /q "%%G" >nul 2>&1
echo - Windows Update onbellegi
net stop wuauserv >nul 2>&1
del /q /f /s "%windir%\SoftwareDistribution\Download\*" >nul 2>&1
net start wuauserv >nul 2>&1
echo - Tarayici onbellekleri (acik tarayicilar kapatilir)
taskkill /f /im chrome.exe >nul 2>&1
taskkill /f /im msedge.exe >nul 2>&1
taskkill /f /im firefox.exe >nul 2>&1
timeout /t 2 >nul
for %%B in ("%LOCALAPPDATA%\Google\Chrome\User Data" "%LOCALAPPDATA%\Microsoft\Edge\User Data") do (
    if exist "%%~B" for /d %%P in ("%%~B\*") do (
        for %%C in ("Cache" "Code Cache" "GPUCache") do if exist "%%~P\%%~C" rd /s /q "%%~P\%%~C" >nul 2>&1
    )
)
if exist "%LOCALAPPDATA%\Mozilla\Firefox\Profiles" for /d %%P in ("%LOCALAPPDATA%\Mozilla\Firefox\Profiles\*") do if exist "%%~P\cache2" rd /s /q "%%~P\cache2" >nul 2>&1
echo.
echo Temizlik tamamlandi.
goto bitti

:buyukdosya
echo.
set "YOL="
set /p YOL="Taranacak klasor (bos = kullanici klasoru): "
if not defined YOL set "YOL=%USERPROFILE%"
set YOL=%YOL:"=%
if not exist "%YOL%\" (echo Klasor bulunamadi. & goto bitti)
set "MB="
set /p MB="En az kac MB? (bos = 500): "
if not defined MB set "MB=500"
echo Taraniyor...
powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%YOL%' -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge ([int64]%MB% * 1MB) } | Sort-Object Length -Descending | Select-Object -First 40 @{n='Boyut(MB)';e={[math]::Round($_.Length/1MB)}}, FullName | Format-Table -AutoSize | Out-String -Width 320 | Write-Host"
goto bitti

:sunum
echo.
powercfg /change monitor-timeout-ac 0
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
echo Sunum modu etkin: Fise takiliyken ekran ve uyku KAPANMAYACAK.
echo Sunum/ders bitince [4] Normal mod ile geri alin.
goto bitti

:normal
echo.
powercfg /change monitor-timeout-ac 10
powercfg /change standby-timeout-ac 30
powercfg /change hibernate-timeout-ac 60
echo Normal mod: Ekran 10 dk, uyku 30 dk sonra devreye girer.
goto bitti

:kapatma
echo.
set "dk="
set /p dk="Kac dakika sonra kapansin? (ornek 30): "
echo %dk%|findstr /r "^[0-9][0-9]*$" >nul || (echo Gecersiz sayi. & goto bitti)
set /a sn=%dk%*60
shutdown /s /t %sn%
echo Bilgisayar %dk% dakika sonra kapanacak. Iptal icin [7].
goto bitti

:yenidenbaslat
echo.
set "dk="
set /p dk="Kac dakika sonra yeniden baslasin? (ornek 5): "
echo %dk%|findstr /r "^[0-9][0-9]*$" >nul || (echo Gecersiz sayi. & goto bitti)
set /a sn=%dk%*60
shutdown /r /t %sn%
echo Bilgisayar %dk% dakika sonra yeniden baslayacak. Iptal icin [7].
goto bitti

:iptal
echo.
shutdown /a >nul 2>&1
if %errorlevel% equ 0 (echo Planli islem iptal edildi.) else (echo Iptal edilecek planli bir islem yok.)
goto bitti

:proglist
echo.
echo Yuklu programlar listeleniyor...
winget list
goto bitti

:progkaldir
echo.
echo Once yuklu programlari gormek icin ID sutununa dikkat edin.
echo Ornek ID: Google.Chrome
set "pid="
set /p pid="Kaldirilacak programin ID'sini yazin (bos = iptal): "
if not defined pid goto menu
echo.
echo %pid% kaldirilacak.
set "onay="
set /p onay="Emin misiniz? (E/H): "
if /i not "%onay%"=="E" goto menu
winget uninstall --id %pid% --silent
goto bitti

:bitti
echo.
echo ------------------------------------------------------------------
echo Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu