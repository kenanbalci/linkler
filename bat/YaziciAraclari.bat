@echo off
title Yazici Sorun Giderme Araci

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo                   YAZICI SORUN GIDERME ARACI
echo ==================================================================
echo.
echo  --- KUYRUK VE HIZMET ---
echo   [1]  Yazdirma kuyrugunu temizle (takilan isleri sil)
echo   [2]  Yazdirma hizmetini (Spooler) yeniden baslat
echo   [3]  Spooler hizmetini otomatik baslayacak sekilde ayarla
echo   [4]  Bekleyen yazdirma islerini goster
echo.
echo  --- YAZICI ISLEMLERI ---
echo   [5]  Yuklu yazicilari listele
echo   [6]  Varsayilan yaziciyi degistir
echo   [7]  Test sayfasi yazdir
echo   [8]  Yaziciyi kaldir
echo   [9]  Yazici surucusu yonetimi (surucu silme/inceleme)
echo.
echo  --- KISAYOLLAR ---
echo   [10] Yazicilar ve tarayicilar ayarlarini ac
echo   [11] Aygitlar ve Yazicilar penceresini ac

echo.
echo   [99] TAM ONARIM (3 + 1 + 5 sirayla)
echo   [0]  Cikis
echo.
set "secim="
set /p secim="Seciminiz: "

if "%secim%"=="1"  goto kuyruk
if "%secim%"=="2"  goto spooler
if "%secim%"=="3"  goto otomatik
if "%secim%"=="4"  goto isler
if "%secim%"=="5"  goto liste
if "%secim%"=="6"  goto varsayilan
if "%secim%"=="7"  goto test
if "%secim%"=="8"  goto kaldir
if "%secim%"=="9"  goto surucu
if "%secim%"=="10" goto ayarlar
if "%secim%"=="11" goto aygitlar
if "%secim%"=="99" goto tam
if "%secim%"=="0"  exit /b
echo Gecersiz secim.
timeout /t 2 >nul
goto menu

:: ===================== KUYRUK VE HIZMET =====================
:kuyruk
call :kuyruktemizle
goto bitti

:spooler
echo Yazdirma hizmeti yeniden baslatiliyor...
net stop spooler /y

net start spooler
goto bitti

:otomatik
call :spoolerauto
goto bitti

:isler
powershell -NoProfile -Command "Get-Printer | ForEach-Object { Get-PrintJob -PrinterName $_.Name -ErrorAction SilentlyContinue } | Format-Table PrinterName, Id, DocumentName, UserName, JobStatus -AutoSize"
echo (Liste bossa bekleyen is yoktur.)
goto bitti

:: ===================== YAZICI ISLEMLERI =====================
:liste
call :yazicilistele
goto bitti

:varsayilan
call :yazicilistele
set "yazici="
set /p yazici="Varsayilan yapilacak yazicinin tam adini yazin: "
if "%yazici%"=="" goto menu
rundll32 printui.dll,PrintUIEntry /y /n "%yazici%"
echo "%yazici%" varsayilan yazici olarak ayarlandi.
goto bitti

:test
call :yazicilistele
set "yazici="
set /p yazici="Test sayfasi gonderilecek yazicinin tam adini yazin: "
if "%yazici%"=="" goto menu
rundll32 printui.dll,PrintUIEntry /k /n "%yazici%"

echo Test sayfasi gonderildi.
goto bitti

:kaldir
call :yazicilistele
set "yazici="
set /p yazici="Kaldirilacak yazicinin tam adini yazin: "
if "%yazici%"=="" goto menu
set "onay="
set /p onay=""%yazici%" kaldirilacak. Emin misiniz? (E/H): "
if /i not "%onay%"=="E" goto menu
rundll32 printui.dll,PrintUIEntry /dl /n "%yazici%"
echo Yazici kaldirildi.
goto bitti

:surucu
echo Yazdirma sunucusu ozellikleri - Suruculer sekmesi aciliyor...
start "" rundll32 printui.dll,PrintUIEntry /s /t2
goto bitti

:: ======================== KISAYOLLAR ========================
:ayarlar
start "" ms-settings:printers
goto bitti

:aygitlar
start "" control printers
goto bitti

:: ======================== TAM ONARIM ========================
:tam
echo [1/3] Spooler hizmeti otomatik baslangica ayarlaniyor...

call :spoolerauto
echo.
echo [2/3] Yazdirma kuyrugu temizleniyor...
call :kuyruktemizle
echo.
echo [3/3] Yazici durumlari:
call :yazicilistele
goto bitti

:: ===================== YARDIMCI BOLUMLER ====================
:kuyruktemizle
echo Yazdirma hizmeti durduruluyor...
net stop spooler /y >nul 2>&1
timeout /t 2 >nul
echo Takilan isler siliniyor...
del /q /f /s "%windir%\System32\spool\PRINTERS\*" >nul 2>&1
echo Yazdirma hizmeti baslatiliyor...
net start spooler >nul 2>&1
sc query spooler | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo Kuyruk temizlendi, hizmet calisiyor.
) else (
    echo UYARI: Spooler hizmeti baslatilamadi.
)
exit /b

:spoolerauto
sc config spooler start= auto >nul
net start spooler >nul 2>&1
echo Spooler hizmeti otomatik baslangica ayarlandi ve calisiyor.
exit /b

:yazicilistele
powershell -NoProfile -Command "Get-Printer | Format-Table Name, PrinterStatus, PortName, DriverName -AutoSize"
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Islem tamamlandi. Ana menuye donmek icin bir tusa basin.
pause >nul
goto menu
