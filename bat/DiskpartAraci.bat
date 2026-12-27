@echo off
setlocal EnableExtensions
title Diskpart Araci (Guvenli Disk Temizleme ve Bolumleme)

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ==================================================================
echo             DISKPART ARACI - TEMIZLEME ve BOLUMLEME
echo ==================================================================
echo.
echo   [1] Diskleri listele (bilgi)
echo   [2] Diski temizle (clean) - tum bolumleri siler, hizli
echo   [3] Diski GUVENLI temizle (clean all) - tum diske yazar, cok uzun
echo   [4] Diski temizle + bolum olustur (1-4 parca, boyut sorar) ve formatla
echo.
echo   [0] Cikis
echo.
echo   Not: Sistem/boot diski guvenlik icin secim penceresinde gosterilmez.
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto liste
if "%secim%"=="2" goto temizle
if "%secim%"=="3" goto guvenli
if "%secim%"=="4" goto hazirla
if "%secim%"=="0" exit /b
goto menu

:liste
echo.
powershell -NoProfile -Command "Get-Disk | Select-Object Number, FriendlyName, @{n='Boyut(GB)';e={[math]::Round($_.Size/1GB)}}, PartitionStyle, @{n='Sistem';e={if($_.IsBoot -or $_.IsSystem){'EVET'}else{''}}} | Format-Table -AutoSize | Out-String -Width 200 | Write-Host"
goto bitti

:temizle
call :disksec
if not defined DISK goto menu
call :dogrula
if errorlevel 1 goto bitti
call :detay
if not "%ONAY%"=="SIL" goto iptal
echo.
echo Disk temizleniyor (clean)...
> "%TEMP%\dp_script.txt" echo select disk %DISK%
>> "%TEMP%\dp_script.txt" echo clean
diskpart /s "%TEMP%\dp_script.txt"
del "%TEMP%\dp_script.txt" >nul 2>&1
echo.
echo Tamamlandi. Disk bos ve bicimlendirilmemis durumda.
echo Kullanmak icin [4] ile bolum olusturup formatlayabilirsiniz.
goto bitti

:guvenli
call :disksec
if not defined DISK goto menu
call :dogrula
if errorlevel 1 goto bitti
echo.
echo UYARI: "clean all" diskin TAMAMININ uzerine yazar. Buyuk disklerde
echo bu islem SAATLERCE surebilir ve durdurulmamalidir.
call :detay
if not "%ONAY%"=="SIL" goto iptal
echo.
echo Disk guvenli bicimde temizleniyor (clean all)... Lutfen bekleyin.
> "%TEMP%\dp_script.txt" echo select disk %DISK%
>> "%TEMP%\dp_script.txt" echo clean all
diskpart /s "%TEMP%\dp_script.txt"
del "%TEMP%\dp_script.txt" >nul 2>&1
echo.
echo Tamamlandi. Diskin tum verileri guvenli sekilde yok edildi.
echo Kullanmak icin [4] ile bolum olusturup formatlayabilirsiniz.
goto bitti

:hazirla
call :disksec
if not defined DISK goto menu
call :dogrula
if errorlevel 1 goto bitti
call :detay
if not "%ONAY%"=="SIL" goto iptal

set "DISKGB="
for /f %%S in ('powershell -NoProfile -Command "[math]::Floor((Get-Disk -Number %DISK%).Size/1GB)"') do set "DISKGB=%%S"
if not defined DISKGB set "DISKGB=0"
echo.
echo Disk toplam boyutu: yaklasik %DISKGB% GB

:sorparca
set "PARCA="
set /p PARCA="Kac parca olsun? (1-4): "
echo %PARCA%|findstr /r "^[1-4]$" >nul || goto sorparca

set /a KALAN=%DISKGB%-1
> "%TEMP%\dp_script.txt" echo select disk %DISK%
>> "%TEMP%\dp_script.txt" echo clean
>> "%TEMP%\dp_script.txt" echo convert gpt

set /a i=1
:parcadongu
if %i% GEQ %PARCA% goto sonparca
:sorboyut
set "boyut="
set /a kullanilabilir=%KALAN%-(%PARCA%-%i%)
set /p boyut="%i%. parca boyutu (GB, en fazla %kullanilabilir%): "
echo %boyut%|findstr /r "^[1-9][0-9]*$" >nul || goto sorboyut
if %boyut% GTR %kullanilabilir% (
    echo Cok buyuk. En fazla %kullanilabilir% GB girebilirsiniz.
    goto sorboyut
)
set /a mb=%boyut%*1024
set /a KALAN=%KALAN%-%boyut%
>> "%TEMP%\dp_script.txt" echo create partition primary size=%mb%
>> "%TEMP%\dp_script.txt" echo format fs=ntfs quick label=VERI%i%
>> "%TEMP%\dp_script.txt" echo assign
set /a i+=1
goto parcadongu

:sonparca
>> "%TEMP%\dp_script.txt" echo create partition primary
>> "%TEMP%\dp_script.txt" echo format fs=ntfs quick label=VERI%PARCA%
>> "%TEMP%\dp_script.txt" echo assign
echo.
echo Disk temizleniyor ve %PARCA% parca olusturuluyor...
diskpart /s "%TEMP%\dp_script.txt"
del "%TEMP%\dp_script.txt" >nul 2>&1
echo.
echo Tamamlandi. %PARCA% bolum olusturuldu, NTFS olarak formatlandi ve
echo surucu harfleri atandi. Son parca kalan tum alani kullanir.
goto bitti

:: ==================== YARDIMCI BOLUMLER ====================

:dogrula
powershell -NoProfile -Command "$d=Get-Disk -Number %DISK% -ErrorAction SilentlyContinue; if(-not $d){exit 2}; if($d.IsBoot -or $d.IsSystem){exit 3}; exit 0"
if "%errorlevel%"=="0" exit /b 0
echo.
if "%errorlevel%"=="3" echo HATA: Secilen disk sistem/boot diski. Guvenlik icin islem yapilmadi.
if "%errorlevel%"=="2" echo HATA: Disk bulunamadi.
exit /b 1

:detay
echo.
powershell -NoProfile -Command "$d=Get-Disk -Number %DISK%; Write-Host ('Secilen disk: ' + $d.Number + '  ' + $d.FriendlyName + '  ' + [math]::Round($d.Size/1GB) + ' GB')"
echo.
echo *** DIKKAT: Bu diskteki BUTUN veriler SILINECEK ve geri getirilemez. ***
set "ONAY="
set /p ONAY="Onaylamak icin buyuk harfle yazin: SIL "
exit /b

:iptal
echo.
echo Onay alinmadi. Islem iptal edildi.
goto bitti

:disksec
set "DISK="
echo.
echo Acilan pencereden islem yapilacak diski secin...
for /f "usebackq delims=" %%K in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $disks=Get-Disk ^| Where-Object { -not $_.IsBoot -and -not $_.IsSystem } ^| Sort-Object Number; $f=New-Object Windows.Forms.Form; $f.Text='Disk Sec'; $f.Size=New-Object Drawing.Size(470,340); $f.StartPosition='CenterScreen'; $f.TopMost=$true; $lb=New-Object Windows.Forms.ListBox; $lb.Size=New-Object Drawing.Size(430,210); $lb.Location=New-Object Drawing.Point(12,12); $lb.Font=New-Object Drawing.Font('Consolas',10); $map=@{}; foreach($d in $disks){ $t=('Disk {0}:  {1}  {2} GB  {3}' -f $d.Number,$d.FriendlyName,[math]::Round($d.Size/1GB),$d.PartitionStyle); [void]$lb.Items.Add($t); $map[$t]=[string]$d.Number }; if($lb.Items.Count -eq 0){ [void]$lb.Items.Add('(Sistem diski disinda disk bulunamadi)') }; $f.Controls.Add($lb); $ok=New-Object Windows.Forms.Button; $ok.Text='Sec'; $ok.Size=New-Object Drawing.Size(80,30); $ok.Location=New-Object Drawing.Point(278,240); $ok.DialogResult='OK'; $c=New-Object