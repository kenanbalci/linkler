@echo off
setlocal EnableExtensions
title Windows Arac Kutusu

:: --- Yonetici olarak yeniden baslat ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: --- Masaustu, rapor klasoru ve varsayilan surucu yedek konumu ---
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "MASAUSTU=%%D"
if not defined MASAUSTU set "MASAUSTU=%USERPROFILE%\Desktop"
set "RAPOR=%MASAUSTU%\Arac_Kutusu_Raporlari"
set "SURUCU_VARSAYILAN=C:\drivers_yedekleme"

:: ================================================================
::                           ANA MENU
:: ================================================================
:anamenu
set "DONUS=anamenu"
cls
echo ==================================================================
echo                       WINDOWS ARAC KUTUSU
echo ==================================================================
echo.
echo   [1] Sistem Bakimi ve Onarim
echo   [2] Yazici Sorun Giderme
echo   [3] Ag ve Internet
echo   [4] Kullanici ve Guvenlik
echo   [5] Yedekleme ve Dosya

echo   [6] Donanim ve Sistem Bilgisi
echo   [7] Performans
echo   [8] Ofis ve Okul Ortami
echo.
echo   [0] Cikis
echo.
echo   Raporlar Masaustundeki "Arac_Kutusu_Raporlari" klasorune kaydedilir.
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto m_bakim
if "%secim%"=="2" goto m_yazici
if "%secim%"=="3" goto m_ag
if "%secim%"=="4" goto m_guv
if "%secim%"=="5" goto m_yedek
if "%secim%"=="6" goto m_donanim
if "%secim%"=="7" goto m_perf
if "%secim%"=="8" goto m_ofis
if "%secim%"=="0" exit /b
goto anamenu

:: ================================================================
::                     1. SISTEM BAKIMI VE ONARIM
:: ================================================================
:m_bakim
set "DONUS=m_bakim"
cls
echo ==================== SISTEM BAKIMI VE ONARIM ====================
echo.
echo  --- ONARIM ---
echo   [1]  DISM CheckHealth        (Hizli saglik kontrolu)
echo   [2]  DISM ScanHealth         (Detayli tarama)

echo   [3]  DISM RestoreHealth      (Windows goruntusunu onar)
echo   [4]  SFC /scannow            (Sistem dosyalarini onar)
echo   [5]  CHKDSK taramasi         (Disk hata kontrolu, salt okunur)
echo.
echo  --- TEMIZLIK ---
echo   [6]  Bilesen deposunu analiz et (WinSxS)
echo   [7]  Bilesen deposu standart temizlik
echo   [8]  Bilesen deposu derin temizlik (/ResetBase)
echo   [9]  Gecici dosyalari temizle
echo   [10] Disk Temizleme aracini ac
echo   [11] Surucuyu optimize et (SSD: TRIM / HDD: birlestirme)
echo.
echo  --- GUNCELLEME VE GUVENLIK ---
echo   [12] Winget ile tum uygulamalari guncelle
echo   [13] Windows Update bilesenlerini sifirla
echo   [14] Defender imza guncelleme + hizli tarama
echo   [15] Microsoft Store onbellegini sifirla
echo.
echo  --- DIGER ---
echo   [16] Sistem geri yukleme noktasi olustur
echo   [17] UEFI/BIOS ayarlarina yeniden baslat
echo.
echo   [99] TAM BAKIM (16 - 3 - 4 - 7 - 9 - 12 sirayla)
echo   [0]  Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1"  goto b_check
if "%secim%"=="2"  goto b_scan
if "%secim%"=="3"  goto b_restore
if "%secim%"=="4"  goto b_sfc
if "%secim%"=="5"  goto b_chkdsk

if "%secim%"=="6"  goto b_analiz
if "%secim%"=="7"  goto b_temizlik
if "%secim%"=="8"  goto b_derin
if "%secim%"=="9"  goto b_temp
if "%secim%"=="10" goto b_cleanmgr
if "%secim%"=="11" goto b_optimize
if "%secim%"=="12" goto b_winget
if "%secim%"=="13" goto b_wureset
if "%secim%"=="14" goto b_defender
if "%secim%"=="15" goto b_wsreset
if "%secim%"=="16" goto b_rpoint
if "%secim%"=="17" goto b_uefi
if "%secim%"=="99" goto b_tam
if "%secim%"=="0"  goto anamenu
goto m_bakim

:b_check
DISM /Online /Cleanup-Image /CheckHealth
goto bitti

:b_scan
echo Detayli tarama uzun surebilir...
DISM /Online /Cleanup-Image /ScanHealth
goto bitti

:b_restore
echo Onarim uzun surebilir, internet baglantisi gereklidir...
DISM /Online /Cleanup-Image /RestoreHealth
goto bitti

:b_sfc
sfc /scannow

goto bitti

:b_chkdsk
chkdsk C: /scan
goto bitti

:b_analiz
DISM /Online /Cleanup-Image /AnalyzeComponentStore
goto bitti

:b_temizlik
DISM /Online /Cleanup-Image /StartComponentCleanup
goto bitti

:b_derin
echo UYARI: Bu islemden sonra yuklu guncellemeler kaldirilamaz.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_bakim
DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase
goto bitti

:b_temp
call :tempclean
goto bitti

:b_cleanmgr
start "" cleanmgr /d C:
goto bitti

:b_optimize
defrag C: /O /U

goto bitti

:b_winget
winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:b_wureset
echo Windows Update hizmetleri durdurulup onbellegi sifirlanacak.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_bakim
net stop wuauserv
net stop cryptSvc
net stop bits
net stop msiserver
if exist "%windir%\SoftwareDistribution.old" rd /s /q "%windir%\SoftwareDistribution.old"
if exist "%windir%\System32\catroot2.old" rd /s /q "%windir%\System32\catroot2.old"
ren "%windir%\SoftwareDistribution" SoftwareDistribution.old
ren "%windir%\System32\catroot2" catroot2.old
net start wuauserv
net start cryptSvc
net start bits
net start msiserver
echo Windows Update bilesenleri sifirlandi.
goto bitti

:b_defender
echo Virus tanimlari guncelleniyor...
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -SignatureUpdate
echo Hizli tarama baslatiliyor...
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -Scan -ScanType 1
goto bitti

:b_wsreset
start "" wsreset.exe
goto bitti

:b_rpoint
call :rpoint
goto bitti

:b_uefi
echo Bilgisayar yeniden baslatilip UEFI/BIOS ekranina girilecek.
echo Acik dosyalarinizi kaydedin. Yalnizca UEFI sistemlerde calisir.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_bakim
shutdown /r /fw /t 0
exit /b

:b_tam
echo Tam bakim 30-60 dakika surebilir.
set "onay="
set /p onay="Baslatilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_bakim
echo.
echo [1/6] Geri yukleme noktasi olusturuluyor...
call :rpoint
echo.
echo [2/6] Windows goruntusu onariliyor...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo [3/6] Sistem dosyalari taraniyor...
sfc /scannow

echo.
echo [4/6] Bilesen deposu temizleniyor...
DISM /Online /Cleanup-Image /StartComponentCleanup
echo.
echo [5/6] Gecici dosyalar temizleniyor...
call :tempclean
echo.
echo [6/6] Uygulamalar guncelleniyor...
winget upgrade --all --accept-package-agreements --accept-source-agreements
goto bitti

:: ================================================================
::                     2. YAZICI SORUN GIDERME
:: ================================================================
:m_yazici
set "DONUS=m_yazici"
cls
echo ===================== YAZICI SORUN GIDERME ======================
echo.
echo  --- KUYRUK VE HIZMET ---
echo   [1]  Yazdirma kuyrugunu temizle (takilan isleri sil)
echo   [2]  Yazdirma hizmetini (Spooler) yeniden baslat
echo   [3]  Spooler hizmetini otomatik baslangica ayarla
echo   [4]  Bekleyen yazdirma islerini goster
echo.
echo  --- YAZICI ISLEMLERI ---
echo   [5]  Yuklu yazicilari listele
echo   [6]  Varsayilan yaziciyi degistir
echo   [7]  Test sayfasi yazdir
echo   [8]  Yaziciyi kaldir
echo   [9]  Yazici surucusu yonetimi
echo.

echo  --- KISAYOLLAR ---
echo   [10] Yazicilar ve tarayicilar ayarlarini ac
echo   [11] Aygitlar ve Yazicilar penceresini ac
echo.
echo   [99] TAM ONARIM (3 - 1 - 5 sirayla)
echo   [0]  Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1"  goto yz_kuyruk
if "%secim%"=="2"  goto yz_spooler
if "%secim%"=="3"  goto yz_otomatik
if "%secim%"=="4"  goto yz_isler
if "%secim%"=="5"  goto yz_liste
if "%secim%"=="6"  goto yz_varsayilan
if "%secim%"=="7"  goto yz_test
if "%secim%"=="8"  goto yz_kaldir
if "%secim%"=="9"  goto yz_surucu
if "%secim%"=="10" goto yz_ayarlar
if "%secim%"=="11" goto yz_aygitlar
if "%secim%"=="99" goto yz_tam
if "%secim%"=="0"  goto anamenu
goto m_yazici

:yz_kuyruk
call :kuyruktemizle
goto bitti

:yz_spooler
echo Yazdirma hizmeti yeniden baslatiliyor...
net stop spooler /y
net start spooler

goto bitti

:yz_otomatik
call :spoolerauto
goto bitti

:yz_isler
powershell -NoProfile -Command "Get-Printer | ForEach-Object { Get-PrintJob -PrinterName $_.Name -ErrorAction SilentlyContinue } | Format-Table PrinterName, Id, DocumentName, UserName, JobStatus -AutoSize"
echo Liste bossa bekleyen is yoktur.
goto bitti

:yz_liste
call :yazicilistele
goto bitti

:yz_varsayilan
call :yazicilistele
set "yazici="
set /p yazici="Varsayilan yapilacak yazicinin tam adini yazin: "
if not defined yazici goto m_yazici
rundll32 printui.dll,PrintUIEntry /y /n "%yazici%"
echo Varsayilan yazici ayarlandi.
goto bitti

:yz_test
call :yazicilistele
set "yazici="
set /p yazici="Test sayfasi gonderilecek yazicinin tam adini yazin: "
if not defined yazici goto m_yazici
rundll32 printui.dll,PrintUIEntry /k /n "%yazici%"
echo Test sayfasi gonderildi.
goto bitti

:yz_kaldir
call :yazicilistele
set "yazici="
set /p yazici="Kaldirilacak yazicinin tam adini yazin: "
if not defined yazici goto m_yazici
set "onay="
set /p onay="Yazici kaldirilacak. Emin misiniz? (E/H): "
if /i not "%onay%"=="E" goto m_yazici
rundll32 printui.dll,PrintUIEntry /dl /n "%yazici%"
echo Yazici kaldirildi.
goto bitti

:yz_surucu
start "" rundll32 printui.dll,PrintUIEntry /s /t2
goto bitti

:yz_ayarlar
start "" ms-settings:printers
goto bitti

:yz_aygitlar
start "" control printers
goto bitti

:yz_tam
echo [1/3] Spooler hizmeti otomatik baslangica ayarlaniyor...
call :spoolerauto
echo.
echo [2/3] Yazdirma kuyrugu temizleniyor...
call :kuyruktemizle
echo.

echo [3/3] Yazici durumlari:
call :yazicilistele
goto bitti

:: ================================================================
::                        3. AG VE INTERNET
:: ================================================================
:m_ag
set "DONUS=m_ag"
cls
echo ========================= AG VE INTERNET =========================
echo.
echo   [1] Baglanti testi (modem, internet, DNS)
echo   [2] Ayrintili rota testi (tracert)
echo   [3] Kayitli Wi-Fi sifrelerini goster ve kaydet
echo   [4] DNS sunucusunu degistir
echo   [5] IP bilgileri (yerel ve genel IP)
echo   [6] DNS onbellegini temizle
echo   [7] Ag kartini kapatip ac
echo   [8] Ag ayarlarini tamamen sifirla (yeniden baslatma gerekir)
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto ag_test
if "%secim%"=="2" goto ag_tracert
if "%secim%"=="3" goto ag_wifi
if "%secim%"=="4" goto ag_dns
if "%secim%"=="5" goto ag_ip
if "%secim%"=="6" goto ag_flush
if "%secim%"=="7" goto ag_kart

if "%secim%"=="8" goto ag_reset
if "%secim%"=="0" goto anamenu
goto m_ag

:ag_test
set "GW="
for /f "tokens=3" %%G in ('route print -4 0.0.0.0 ^| findstr /r /c:"^ *0\.0\.0\.0 "') do if not defined GW set "GW=%%G"
echo [1/3] Modem / ag gecidi kontrol ediliyor...
if not defined GW echo     Ag gecidi bulunamadi - kablo veya Wi-Fi baglantisini kontrol edin.
if defined GW ping -n 2 %GW% | find "TTL=" >nul && echo     BASARILI || echo     BASARISIZ - Modeme ulasilamiyor.
echo [2/3] Internet erisimi - 8.8.8.8 ...
ping -n 2 8.8.8.8 | find "TTL=" >nul && echo     BASARILI || echo     BASARISIZ - Internete cikilamiyor.
echo [3/3] DNS cozumleme - google.com ...
ping -n 2 google.com | find "TTL=" >nul && echo     BASARILI || echo     BASARISIZ - DNS sorunu olabilir.
echo.
echo Yorum: 2. adim basarili, 3. adim basarisizsa sorun DNS'tedir.
echo Not: Bazi kurum aglari ping'i engeller; bu durumda test yaniltici olabilir.
goto bitti

:ag_tracert
tracert -d -h 20 8.8.8.8
goto bitti

:ag_wifi
call :rk
set "WTMP=%TEMP%\wifi_export"
if exist "%WTMP%" rd /s /q "%WTMP%"
mkdir "%WTMP%"
netsh wlan export profile key=clear folder="%WTMP%" >nul 2>&1
powershell -NoProfile -Command "$r = Get-ChildItem $env:WTMP -Filter *.xml | ForEach-Object { [xml]$x = Get-Content $_.FullName -Raw -Encoding UTF8; [pscustomobject]@{ Ag = $x.WLANProfile.name; Sifre = $x.WLANProfile.MSM.security.sharedKey.keyMaterial } }; if ($r) { $r | Format-Table -AutoSize | Out-String | Write-Host; $r | Format-Table -AutoSize | Out-File -Encoding utf8 ($env:RAPOR + '\WiFi_Sifreleri.txt'); Write-Host 'Liste kaydedildi: Arac_Kutusu_Raporlari\WiFi_Sifreleri.txt'; Write-Host 'DIKKAT: Bu dosya sifreleri acik metin olarak icerir.' } else { Write-Host 'Kayitli Wi-Fi agi bulunamadi.' }"
rd /s /q "%WTMP%"
goto bitti

:ag_dns
cls
echo Mevcut DNS ayarlari:
powershell -NoProfile -Command "Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses } | Format-Table InterfaceAlias, ServerAddresses -AutoSize"
echo   [1] Google      - 8.8.8.8 / 8.8.4.4
echo   [2] Cloudflare  - 1.1.1.1 / 1.0.0.1
echo   [3] Otomatik    - modemden veya kurumdan al, varsayilan
echo   [0] Geri
echo.
echo   Not: Kurum aglarinda ozel DNS, ic sistemlere erisimi bozabilir.
echo        Sorun olursa [3] ile otomatige donun.
echo.
set "d="
set /p d="Seciminiz: "
set "DNSLER="
if "%d%"=="1" set "DNSLER=8.8.8.8,8.8.4.4"
if "%d%"=="2" set "DNSLER=1.1.1.1,1.0.0.1"
if "%d%"=="3" set "DNSLER=OTOMATIK"
if not defined DNSLER goto m_ag
if "%DNSLER%"=="OTOMATIK" goto ag_dns_oto
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ($env:DNSLER -split ',') }"
goto ag_dns_son

:ag_dns_oto
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses }"

:ag_dns_son
ipconfig /flushdns >nul
echo DNS ayari guncellendi.
goto bitti

:ag_ip
powershell -NoProfile -Command "Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' } | Out-Host; try { 'Genel IP adresi: ' + (Invoke-RestMethod -Uri 'https://api.ipify.org' -TimeoutSec 5) } catch { 'Genel IP adresi alinamadi.' }"
goto bitti

:ag_flush
ipconfig /flushdns
goto bitti

:ag_kart
echo Ag baglantisi birkac saniye kesilecek.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_ag
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | Restart-NetAdapter -Confirm:$false"
echo Ag karti yeniden baslatildi.
goto bitti

:ag_reset
echo UYARI: Ag baglantisi kesilecek ve yeniden baslatma gerekecek.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_ag
ipconfig /flushdns
ipconfig /release
ipconfig /renew
netsh winsock reset
netsh int ip reset
echo Lutfen bilgisayari yeniden baslatin.
goto bitti

:: ================================================================
::                    4. KULLANICI VE GUVENLIK

:: ================================================================
:m_guv
set "DONUS=m_guv"
cls
echo ===================== KULLANICI VE GUVENLIK =====================
echo.
echo   [1] Guvenlik duvari durumunu goster
echo   [2] Guvenlik duvarini ac
echo   [3] Guvenlik duvarini kapat
echo   [4] Guvenlik duvarini varsayilana sifirla
echo   [5] Yerel kullanici hesaplarini listele
echo   [6] Sifre politikasini goster
echo   [7] Sifre suresini sinirsiz yap
echo   [8] BitLocker durumunu goster
echo   [9] BitLocker kurtarma anahtarini yedekle
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto g_fwdurum
if "%secim%"=="2" goto g_fwac
if "%secim%"=="3" goto g_fwkapat
if "%secim%"=="4" goto g_fwsifirla
if "%secim%"=="5" goto g_kullanici
if "%secim%"=="6" goto g_politika
if "%secim%"=="7" goto g_sinirsiz
if "%secim%"=="8" goto g_bldurum
if "%secim%"=="9" goto g_blanahtar
if "%secim%"=="0" goto anamenu
goto m_guv

:g_fwdurum
netsh advfirewall show allprofiles state
goto bitti

:g_fwac
netsh advfirewall set allprofiles state on
goto bitti

:g_fwkapat
echo UYARI: Guvenlik duvarini kapatmak bilgisayari savunmasiz birakir.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_guv
netsh advfirewall set allprofiles state off
goto bitti

:g_fwsifirla
echo UYARI: Sonradan eklenen tum guvenlik duvari kurallari silinecek.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_guv
netsh advfirewall reset
goto bitti

:g_kullanici
powershell -NoProfile -Command "Get-LocalUser | Format-Table Name, Enabled, LastLogon, PasswordExpires, Description -AutoSize"
goto bitti

:g_politika
net accounts
goto bitti

:g_sinirsiz
echo Yerel hesaplarin sifre suresi dolmayacak sekilde ayarlanacak.
echo Not: Etki alanina bagli bilgisayarlarda kurum politikasi bunu gecersiz kilabilir.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_guv
net accounts /maxpwage:unlimited
goto bitti

:g_bldurum
manage-bde -status
goto bitti

:g_blanahtar
call :rk
manage-bde -protectors -get C: > "%RAPOR%\BitLocker_Anahtari_%COMPUTERNAME%.txt" 2>&1
echo Anahtar kaydedildi: Arac_Kutusu_Raporlari\BitLocker_Anahtari_%COMPUTERNAME%.txt
echo DIKKAT: Bu dosyayi USB bellek gibi guvenli bir yere tasiyin ve
echo         bilgisayardaki kopyayi silin.
goto bitti

:: ================================================================
::                      5. YEDEKLEME VE DOSYA
:: ================================================================
:m_yedek
set "DONUS=m_yedek"
cls
echo ======================= YEDEKLEME VE DOSYA =======================
echo.
echo   [1] Kisisel klasorleri yedekle (Masaustu, Belgeler, Resimler, Indirilenler)
echo   [2] Buyuk dosyalari bul
echo   [3] Buyuk klasorleri bul

echo   [4] Kopya dosyalari bul (sadece listeler, silmez)
echo   [5] Bos klasorleri temizle
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto y_yedek
if "%secim%"=="2" goto y_buyukdosya
if "%secim%"=="3" goto y_buyukklasor
if "%secim%"=="4" goto y_kopya
if "%secim%"=="5" goto y_bos
if "%secim%"=="0" goto anamenu
goto m_yedek

:y_yedek
echo Yedeklerin kaydedilecegi konumu yazin.
echo Ornek: E:\Yedek  veya  \\sunucu\paylasim
set "HEDEF="
set /p HEDEF="Hedef: "
if not defined HEDEF goto m_yedek
set HEDEF=%HEDEF:"=%
if "%HEDEF:~-1%"=="\" set "HEDEF=%HEDEF:~0,-1%"
set "YEDEKKOK=%HEDEF%\Yedek_%COMPUTERNAME%_%USERNAME%"
mkdir "%YEDEKKOK%" 2>nul
if not exist "%YEDEKKOK%\" goto y_hedefyok
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('MyDocuments')"`) do set "BELGELER=%%P"
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('MyPictures')"`) do set "RESIMLER=%%P"
call :robo "%MASAUSTU%" "Masaustu"
call :robo "%BELGELER%" "Belgeler"
call :robo "%RESIMLER%" "Resimler"
call :robo "%USERPROFILE%\Downloads" "Indirilenler"

echo.
echo Yedekleme tamamlandi: %YEDEKKOK%
echo Tekrar calistirildiginda yalnizca yeni ve degisen dosyalar kopyalanir.
goto bitti

:y_hedefyok
echo Hedef konuma ulasilamadi. Surucunun takili oldugunu kontrol edin.
goto bitti

:y_buyukdosya
call :yolsor
if not defined YOL goto m_yedek
set "MB="
set /p MB="En az kac MB? Bos birakirsaniz 500: "
if not defined MB set "MB=500"
call :rk
echo Taraniyor, biraz surebilir...
powershell -NoProfile -Command "$r = Get-ChildItem -LiteralPath $env:YOL -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge ([int64]$env:MB * 1MB) } | Sort-Object Length -Descending | Select-Object -First 50 @{n='Boyut (MB)';e={[math]::Round($_.Length/1MB)}}, FullName; if ($r) { $r | Format-Table -AutoSize -Wrap | Out-String -Width 300 | Write-Host; $r | Format-Table -AutoSize | Out-String -Width 400 | Out-File -Encoding utf8 ($env:RAPOR + '\Buyuk_Dosyalar.txt') } else { Write-Host 'Bu boyutun ustunde dosya bulunamadi.' }"
goto bitti

:y_buyukklasor
call :yolsor
if not defined YOL goto m_yedek
call :rk
echo Taraniyor, biraz surebilir...
powershell -NoProfile -Command "$r = Get-ChildItem -LiteralPath $env:YOL -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $s = (Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [pscustomobject]@{ 'Boyut (GB)' = [math]::Round($s/1GB,2); Klasor = $_.FullName } } | Sort-Object 'Boyut (GB)' -Descending; $r | Format-Table -AutoSize | Out-String -Width 300 | Write-Host; $r | Format-Table -AutoSize | Out-String -Width 400 | Out-File -Encoding utf8 ($env:RAPOR + '\Buyuk_Klasorler.txt')"
goto bitti

:y_kopya
call :yolsor
if not defined YOL goto m_yedek
call :rk

echo Taraniyor, buyuk klasorlerde uzun surebilir...
powershell -NoProfile -Command "$r = Get-ChildItem -LiteralPath $env:YOL -Recurse -File -ErrorAction SilentlyContinue | Where-Object Length -gt 0 | Group-Object Length | Where-Object Count -gt 1 | ForEach-Object { $_.Group } | Get-FileHash -Algorithm MD5 -ErrorAction SilentlyContinue | Group-Object Hash | Where-Object Count -gt 1; if ($r) { $out = $r | ForEach-Object { '--- Kopya grubu (' + $_.Count + ' dosya) ---'; $_.Group.Path; '' }; $out | Out-File -Encoding utf8 ($env:RAPOR + '\Kopya_Dosyalar.txt'); Write-Host ($r.Count.ToString() + ' kopya grubu bulundu. Liste: Arac_Kutusu_Raporlari\Kopya_Dosyalar.txt') } else { Write-Host 'Kopya dosya bulunamadi.' }"
goto bitti

:y_bos
call :yolsor
if not defined YOL goto m_yedek
powershell -NoProfile -Command "$p = $env:YOL; if ($p -match '^[A-Za-z]:\\?$' -or $p -match 'Windows|Program Files|ProgramData|AppData') { Write-Host 'Guvenlik nedeniyle bu konumda islem yapilmaz. Kisisel bir klasor secin.'; exit 1 }; $b = @(Get-ChildItem -LiteralPath $p -Recurse -Directory -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\AppData\\' -and -not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue) }); Write-Host ($b.Count.ToString() + ' bos klasor bulundu:'); $b | Select-Object -First 30 -ExpandProperty FullName; if ($b.Count -eq 0) { exit 1 }"
if errorlevel 1 goto bitti
set "onay="
set /p onay="Bos klasorler silinsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_yedek
powershell -NoProfile -Command "Get-ChildItem -LiteralPath $env:YOL -Recurse -Directory -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\AppData\\' } | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object { if (-not (Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue)) { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue } }; Write-Host 'Bos klasorler silindi.'"
goto bitti

:: ================================================================
::                  6. DONANIM VE SISTEM BILGISI
:: ================================================================
:m_donanim
set "DONUS=m_donanim"
cls
echo =================== DONANIM VE SISTEM BILGISI ===================
echo.
echo   [1] Donanim raporu (envanter icin, seri no dahil)
echo   [2] Disk sagligi (SMART)
echo   [3] Pil sagligi raporu (dizustu)
echo   [4] Suruculeri yedekle (cihaz adlariyla duzenlenmis)
echo   [5] Yedekten suruculeri yukle / guncelle
echo   [6] Windows lisans / etkinlestirme durumu
echo   [7] Ayrintili sistem bilgisi
echo.
echo   [0] Ana menu

echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto d_rapor
if "%secim%"=="2" goto d_disk
if "%secim%"=="3" goto d_pil
if "%secim%"=="4" goto d_yedek_menu
if "%secim%"=="5" goto d_yukle
if "%secim%"=="6" goto d_lisans
if "%secim%"=="7" goto d_sysinfo
if "%secim%"=="0" goto anamenu
goto m_donanim

:d_rapor
call :rk
powershell -NoProfile -Command "$c = Get-CimInstance Win32_ComputerSystem; $b = Get-CimInstance Win32_BIOS; $o = Get-CimInstance Win32_OperatingSystem; $m = Get-CimInstance Win32_BaseBoard; $r = [ordered]@{ 'Bilgisayar adi' = $env:COMPUTERNAME; 'Uretici' = $c.Manufacturer; 'Model' = $c.Model; 'Seri numarasi' = $b.SerialNumber; 'Anakart' = ($m.Manufacturer + ' ' + $m.Product); 'BIOS surumu' = $b.SMBIOSBIOSVersion; 'Islemci' = ((Get-CimInstance Win32_Processor).Name -join ', '); 'RAM (GB)' = [math]::Round($c.TotalPhysicalMemory/1GB,1); 'Isletim sistemi' = ($o.Caption + ' (' + $o.Version + ')'); 'Ekran karti' = ((Get-CimInstance Win32_VideoController).Name -join ', '); 'Diskler' = ((Get-CimInstance Win32_DiskDrive | ForEach-Object { $_.Model + ' - ' + [math]::Round($_.Size/1GB) + ' GB' }) -join ', '); 'MAC adresleri' = ((Get-NetAdapter -Physical | ForEach-Object { $_.Name + ': ' + $_.MacAddress }) -join ', ') }; $t = $r.GetEnumerator() | ForEach-Object { '{0,-16}: {1}' -f $_.Key, $_.Value }; $t; $t | Out-File -Encoding utf8 ($env:RAPOR + '\Donanim_' + $env:COMPUTERNAME + '.txt')"
echo.
echo Rapor kaydedildi: Arac_Kutusu_Raporlari\Donanim_%COMPUTERNAME%.txt
goto bitti

:d_disk
powershell -NoProfile -Command "Get-PhysicalDisk | Format-Table FriendlyName, MediaType, @{n='Boyut (GB)';e={[math]::Round($_.Size/1GB)}}, HealthStatus, OperationalStatus -AutoSize | Out-Host; Get-PhysicalDisk | Get-StorageReliabilityCounter | Format-Table DeviceId, Temperature, Wear, ReadErrorsTotal, WriteErrorsTotal, PowerOnHours -AutoSize | Out-Host"
echo HealthStatus "Healthy" ise disk saglikli. "Warning" veya "Unhealthy" ise
echo verilerinizi hemen yedekleyin.
goto bitti

:d_pil
call :rk
powercfg /batteryreport /output "%RAPOR%\Pil_Raporu.html"
if exist "%RAPOR%\Pil_Raporu.html" start "" "%RAPOR%\Pil_Raporu.html"
goto bitti

:: ---------------------- Surucu yedekleme ----------------------
:d_yedek_menu
cls
echo ========================= SURUCU YEDEKLEME =========================
echo.
echo   Yedeklerin kaydedilecegi konumu secin:
echo.
echo   [1] Klasor secme penceresini ac
echo   [2] Varsayilan konum: %SURUCU_VARSAYILAN%
echo.
echo   [0] Geri
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto d_yedek_sec
if "%secim%"=="2" goto d_yedek_varsayilan
if "%secim%"=="0" goto m_donanim
goto d_yedek_menu

:d_yedek_sec
set "ACIKLAMA=Suruculerin yedeklenecegi klasoru secin"
call :klasorsec
if not defined SECILEN goto d_secilmedi
set "SHEDEF=%SECILEN%"
goto d_yedek_basla

:d_yedek_varsayilan
set "SHEDEF=%SURUCU_VARSAYILAN%"
goto d_yedek_basla

:d_yedek_basla
if "%SHEDEF:~-1%"=="\" set "SHEDEF=%SHEDEF:~0,-1%"

for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmm"`) do set "TARIH=%%T"
set "SHEDEF=%SHEDEF%\Surucu_Yedegi_%TARIH%"
mkdir "%SHEDEF%" 2>nul
if not exist "%SHEDEF%\" goto d_klasor_hata
echo.
echo Hedef: %SHEDEF%
echo.
echo [1/2] Suruculer yedekleniyor, lutfen bekleyin...
echo.
dism /online /export-driver /destination:"%SHEDEF%"
if %errorlevel% neq 0 goto d_yedek_hata
echo.
echo [2/2] Klasorler cihaz adlarina gore duzenleniyor...
echo.
powershell -NoProfile -Command "$h = $env:SHEDEF; $bad = [IO.Path]::GetInvalidFileNameChars(); function Temiz($t) { $t = [string]$t; foreach ($c in $bad) { $t = $t.Replace([string]$c, '_') }; $t = $t.Trim().TrimEnd('.'); if ($t.Length -gt 70) { $t = $t.Substring(0,70).Trim() }; if (-not $t) { $t = 'Bilinmeyen' }; $t }; function Deger($satirlar, $desen) { $m = $satirlar | Select-String -Pattern $desen | Select-Object -First 1; if ($m) { $m.Matches[0].Groups[1].Value.Split(';')[0].Trim().Trim([char]34).Trim() } else { '' } }; $sinifTR = @{ Display = 'Ekran kartlari'; Net = 'Ag bagdastiricilari'; Media = 'Ses ve video'; Bluetooth = 'Bluetooth'; USB = 'USB denetleyicileri'; System = 'Sistem aygitlari'; HDC = 'Depolama denetleyicileri'; SCSIAdapter = 'Depolama denetleyicileri'; DiskDrive = 'Disk suruculeri'; Image = 'Kamera ve tarayicilar'; Camera = 'Kameralar'; Printer = 'Yazicilar'; HIDClass = 'Giris aygitlari'; Keyboard = 'Klavyeler'; Mouse = 'Fare ve isaretleme aygitlari'; Monitor = 'Monitorler'; Biometric = 'Biyometrik aygitlar'; SoftwareComponent = 'Yazilim bilesenleri'; Extension = 'Uzanti suruculeri'; Firmware = 'Bellenim'; SecurityDevices = 'Guvenlik aygitlari'; Battery = 'Piller'; Sensor = 'Algilayicilar'; Ports = 'Baglanti noktalari' }; $oemHash = @{}; Get-ChildItem -Path (Join-Path $env:windir 'INF') -Filter 'oem*.inf' | ForEach-Object { $oemHash[(Get-FileHash -LiteralPath $_.FullName -Algorithm MD5).Hash] = $_.Name.ToLower() }; $cihaz = @{}; Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.InfName -and $_.DeviceName } | ForEach-Object { $n = $_.InfName.ToLower(); if (-not $cihaz.ContainsKey($n)) { $cihaz[$n] = $_ } }; $liste = foreach ($kl in @(Get-ChildItem -LiteralPath $h -Directory)) { $inf = Join-Path $kl.FullName ((($kl.Name -split '\.inf_')[0]) + '.inf'); if (-not (Test-Path -LiteralPath $inf)) { $inf = (Get-ChildItem -LiteralPath $kl.FullName -Filter '*.inf' | Select-Object -First 1).FullName }; if (-not $inf) { continue }; $icerik = Get-Content -LiteralPath $inf; $sinif = Deger $icerik '^\s*Class\s*=\s*(\w+)'; if (-not $sinif) { $sinif = 'Diger' }; $surum = Deger $icerik '^\s*DriverVer\s*=\s*[^,]*,\s*([\d\.]+)'; $uretici = Deger $icerik '^\s*Provider\s*=\s*(.+)$'; if ($uretici -match '^%%(.+)%%$') { $uretici = Deger $icerik ('^\s*' + [regex]::Escape($Matches[1]) + '\s*=\s*(.+)$') }; $ad = [IO.Path]::GetFileNameWithoutExtension($inf); $oem = $oemHash[(Get-FileHash -LiteralPath $inf -Algorithm MD5).Hash]; if ($oem -and $cihaz.ContainsKey($oem)) { $w = $cihaz[$oem]; $ad = $w.DeviceName; if ($w.DriverProviderName) { $uretici = $w.DriverProviderName }; if ($w.DriverVersion) { $surum = $w.DriverVersion } }; $sinifAd = $sinifTR[$sinif]; if (-not $sinifAd) { $sinifAd = $sinif }; $sk = Join-Path $h (Temiz $sinifAd); [IO.Directory]::CreateDirectory($sk) | Out-Null; $parca = @(@($uretici, $ad) | Where-Object { $_ }); if ($surum) { $parca += ('v' + $surum) }; $temel = Temiz ($parca -join ' - '); $yeni = Join-Path $sk $temel; $i = 2; while (Test-Path -LiteralPath $yeni) { $yeni = Join-Path $sk ($temel + ' (' + $i + ')'); $i++ }; [IO.Directory]::Move($kl.FullName, $yeni); [pscustomobject]@{ Sinif = $sinifAd; Uretici = $uretici; Cihaz = $ad; Surum = $surum; Klasor = $yeni.Substring($h.Length + 1) } }; $sirali = $liste | Sort-Object Sinif, Uretici; Write-Host ($sirali | Format-Table Sinif, Uretici, Cihaz, Surum -AutoSize | Out-String -Width 300); $sirali | Format-Table -AutoSize | Out-String -Width 500 | Out-File -LiteralPath (Join-Path $h 'Surucu_Listesi.txt') -Encoding utf8; Write-Host ('Toplam ' + @($liste).Count + ' surucu duzenlendi.')"
if %errorlevel% neq 0 goto d_duzen_hata
echo.
echo Yedekleme tamamlandi. Surucu listesi: Surucu_Listesi.txt
start "" "%SHEDEF%"
goto bitti

:d_yedek_hata
echo.
echo HATA: Yedekleme tamamlanamadi.
goto bitti

:d_duzen_hata
echo.
echo UYARI: Suruculer yedeklendi ancak klasorler adlandirilamadi.
echo Yedek yine de gecerlidir ve geri yukleme icin kullanilabilir.
start "" "%SHEDEF%"
goto bitti

:d_klasor_hata
echo HATA: Klasor olusturulamadi.
goto bitti

:: --------------------- Surucu geri yukleme ---------------------
:d_yukle
cls
echo ===================== YEDEKTEN SURUCU YUKLEME =====================
echo.
echo Acilan pencereden surucu yedeklerinin bulundugu klasoru secin...
set "ACIKLAMA=Surucu yedeklerinin bulundugu klasoru secin"
call :klasorsec
if not defined SECILEN goto d_secilmedi
dir /s /b "%SECILEN%\*.inf" >nul 2>&1
if %errorlevel% neq 0 goto d_inf_yok
echo.
echo Secilen klasor: %SECILEN%
set "onay="
set /p onay="Bu klasordeki suruculer yuklensin mi? (E/H): "
if /i not "%onay%"=="E" goto m_donanim
echo.
echo Suruculer yukleniyor, lutfen bekleyin...
echo.
pnputil /add-driver "%SECILEN%\*.inf" /subdirs /install
set "SONUC=%errorlevel%"
echo.
if "%SONUC%"=="0" goto d_yukle_tamam
if "%SONUC%"=="3010" goto d_yukle_restart
echo Islem tamamlandi; bazi suruculer yuklenemedi ya da zaten guncel olabilir.
echo Ayrintilar icin yukaridaki ciktiyi kontrol edin.
goto bitti

:d_yukle_tamam
echo Suruculer basariyla yuklendi.
goto bitti

:d_yukle_restart
echo Suruculer yuklendi. Degisikliklerin gecerli olmasi icin bilgisayari yeniden baslatin.
goto bitti

:d_inf_yok
echo.
echo HATA: Secilen klasorde surucu dosyasi - .inf - bulunamadi.
goto bitti

:d_secilmedi
echo Klasor secilmedi.
timeout /t 2 >nul
goto m_donanim

:: ---------------------------------------------------------------
:d_lisans
cscript //nologo "%windir%\System32\slmgr.vbs" /dli
cscript //nologo "%windir%\System32\slmgr.vbs" /xpr
goto bitti

:d_sysinfo
systeminfo
goto bitti

:: ================================================================
::                          7. PERFORMANS
:: ================================================================

:m_perf
set "DONUS=m_perf"
cls
echo =========================== PERFORMANS ===========================
echo.
echo   [1] Baslangic programlarini listele
echo   [2] Gorev Yoneticisi'ni ac (baslangic programlarini kapatmak icin)
echo   [3] Guc planini degistir
echo   [4] Hazirda bekletmeyi ac
echo   [5] Hazirda bekletmeyi kapat (disk alani kazandirir)
echo   [6] Tarayici onbelleklerini temizle (Chrome, Edge, Firefox)
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "
if "%secim%"=="1" goto p_baslangic
if "%secim%"=="2" goto p_taskmgr
if "%secim%"=="3" goto p_guc
if "%secim%"=="4" goto p_hibon
if "%secim%"=="5" goto p_hiboff
if "%secim%"=="6" goto p_tarayici
if "%secim%"=="0" goto anamenu
goto m_perf

:p_baslangic
powershell -NoProfile -Command "Get-CimInstance Win32_StartupCommand | Sort-Object Name | Format-Table Name, Location, Command -AutoSize -Wrap | Out-String -Width 250 | Write-Host"
goto bitti

:p_taskmgr
start "" taskmgr
echo Gorev Yoneticisi'nde "Baslangic uygulamalari" bolumunden gereksizleri devre disi birakin.

goto bitti

:p_guc
powercfg /list
echo   [1] Dengeli   [2] Yuksek performans   [3] Guc tasarrufu
set "g="
set /p g="Seciminiz: "
if "%g%"=="1" powercfg /setactive SCHEME_BALANCED
if "%g%"=="2" powercfg /setactive SCHEME_MIN
if "%g%"=="3" powercfg /setactive SCHEME_MAX
if errorlevel 1 echo Bu plan bu bilgisayarda bulunmuyor.
powercfg /getactivescheme
goto bitti

:p_hibon
powercfg /hibernate on
echo Hazirda bekletme acildi.
goto bitti

:p_hiboff
echo Not: Bu islem Hizli Baslangic ozelligini de kapatir.
powercfg /hibernate off
echo Hazirda bekletme kapatildi.
goto bitti

:p_tarayici
echo Temizlik icin tarayicilar kapatilacak.
echo Sekmeler tarayici tekrar acildiginda genellikle geri yuklenebilir.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_perf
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
echo Tarayici onbellekleri temizlendi.
goto bitti

:: ================================================================
::                      8. OFIS VE OKUL ORTAMI
:: ================================================================
:m_ofis
set "DONUS=m_ofis"
cls
echo ======================= OFIS VE OKUL ORTAMI ======================
echo.
echo   [1] Office onarimi
echo   [2] Outlook gecici ek dosyalarini temizle
echo   [3] Teams onbellegini temizle
echo   [4] Ag yazicisi bagla
echo   [5] Paylasilan klasoru surucu harfiyle bagla
echo   [6] Ag surucusu baglantisini kaldir
echo   [7] Ekran / projeksiyon modu
echo.
echo   [0] Ana menu
echo.
set "secim="
set /p secim="Seciminiz: "

if "%secim%"=="1" goto o_office
if "%secim%"=="2" goto o_outlook
if "%secim%"=="3" goto o_teams
if "%secim%"=="4" goto o_yazici
if "%secim%"=="5" goto o_surucu
if "%secim%"=="6" goto o_surucusil
if "%secim%"=="7" goto o_ekran
if "%secim%"=="0" goto anamenu
goto m_ofis

:o_office
start "" appwiz.cpl
echo Acilan listede Microsoft 365 / Office'i secin, "Degistir"e tiklayin
echo ve "Hizli Onarim"i baslatin. Sorun devam ederse "Cevrimici Onarim"i deneyin.
goto bitti

:o_outlook
echo Outlook kapatilacak.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_ofis
taskkill /f /im outlook.exe >nul 2>&1
timeout /t 2 >nul
set "OLK=%LOCALAPPDATA%\Microsoft\Windows\INetCache\Content.Outlook"
if not exist "%OLK%" goto o_outlook_yok
del /q /f /s "%OLK%\*" >nul 2>&1
echo Outlook gecici dosyalari temizlendi.
goto bitti

:o_outlook_yok
echo Outlook gecici klasoru bulunamadi.
goto bitti

:o_teams
echo Teams kapatilacak; yeniden acildiginda oturum tekrar istenebilir.
set "onay="
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" goto m_ofis
taskkill /f /im ms-teams.exe >nul 2>&1
taskkill /f /im Teams.exe >nul 2>&1
timeout /t 3 >nul
set "TNEW=%LOCALAPPDATA%\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams"
if exist "%TNEW%" rd /s /q "%TNEW%"
if exist "%APPDATA%\Microsoft\Teams" for %%F in ("Cache" "blob_storage" "databases" "GPUCache" "IndexedDB" "Local Storage" "tmp" "Code Cache") do if exist "%APPDATA%\Microsoft\Teams\%%~F" rd /s /q "%APPDATA%\Microsoft\Teams\%%~F"
echo Teams onbellegi temizlendi. Teams'i yeniden acabilirsiniz.
goto bitti

:o_yazici
echo Yazici yolunu yazin. Ornek: \\sunucu\yazici_adi
set "YZ="
set /p YZ="Yol: "
if not defined YZ goto m_ofis
rundll32 printui.dll,PrintUIEntry /in /n "%YZ%"
echo Baglanti istegi gonderildi. Yazicilar listesinden kontrol edin.
goto bitti

:o_surucu
set "HARF="
set /p HARF="Surucu harfi, ornek Z: "
if not defined HARF goto m_ofis
set "HARF=%HARF::=%"
set "PAY="
set /p PAY="Paylasim yolu, ornek \\sunucu\klasor: "
if not defined PAY goto m_ofis

set PAY=%PAY:"=%
set "KOMUT=net use %HARF%: "%PAY%" /persistent:yes"
call :normal
echo Yeni pencerede baglanti kuruluyor. Gerekirse kullanici adi ve sifre isteyecektir.
goto bitti

:o_surucusil
set "HARF="
set /p HARF="Kaldirilacak surucu harfi, ornek Z: "
if not defined HARF goto m_ofis
set "HARF=%HARF::=%"
set "KOMUT=net use %HARF%: /delete /y"
call :normal
goto bitti

:o_ekran
echo   [1] Sadece bilgisayar ekrani
echo   [2] Cogalt - ayni goruntu iki ekranda
echo   [3] Genislet
echo   [4] Sadece ikinci ekran / projeksiyon
set "e="
set /p e="Seciminiz: "
if "%e%"=="1" DisplaySwitch.exe /internal
if "%e%"=="2" DisplaySwitch.exe /clone
if "%e%"=="3" DisplaySwitch.exe /extend
if "%e%"=="4" DisplaySwitch.exe /external
echo Ipucu: Ayni islem icin Windows + P kisayolunu da kullanabilirsiniz.
goto bitti

:: ================================================================
::                        YARDIMCI BOLUMLER
:: ================================================================

:rk
if not exist "%RAPOR%" mkdir "%RAPOR%"
exit /b

:klasorsec
set "SECILEN="
for /f "usebackq delims=" %%K in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $o = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = $env:ACIKLAMA; $f.ShowNewFolderButton = $true; if ($f.ShowDialog($o) -eq 'OK') { $f.SelectedPath }"`) do set "SECILEN=%%K"
exit /b

:tempclean
echo Gecici dosyalar siliniyor, kullanimdaki dosyalar atlanir...
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1
del /q /f /s "%windir%\Temp\*" >nul 2>&1
for /d %%D in ("%windir%\Temp\*") do rd /s /q "%%D" >nul 2>&1
echo Gecici dosyalar temizlendi.
exit /b

:rpoint
powershell -NoProfile -Command "Checkpoint-Computer -Description 'Bakim Oncesi' -RestorePointType MODIFY_SETTINGS"
if %errorlevel% neq 0 echo Not: Geri yukleme noktasi olusturulamadi. Sistem Korumasi kapali olabilir.
exit /b

:kuyruktemizle
echo Yazdirma hizmeti durduruluyor...
net stop spooler /y >nul 2>&1
timeout /t 2 >nul
echo Takilan isler siliniyor...
del /q /f /s "%windir%\System32\spool\PRINTERS\*" >nul 2>&1
echo Yazdirma hizmeti baslatiliyor...
net start spooler >nul 2>&1
sc query spooler | find "RUNNING" >nul

if %errorlevel% neq 0 goto kuyruk_uyari
echo Kuyruk temizlendi, hizmet calisiyor.
exit /b

:kuyruk_uyari
echo UYARI: Spooler hizmeti baslatilamadi.
exit /b

:spoolerauto
sc config spooler start= auto >nul
net start spooler >nul 2>&1
echo Spooler hizmeti otomatik baslangica ayarlandi ve calisiyor.
exit /b

:yazicilistele
powershell -NoProfile -Command "Get-Printer | Format-Table Name, PrinterStatus, PortName, DriverName -AutoSize"
exit /b

:yolsor
set "YOL="
echo Taranacak klasoru yazin. Bos birakirsaniz kullanici klasorunuz taranir.
set /p YOL="Klasor: "
if not defined YOL set "YOL=%USERPROFILE%"
set YOL=%YOL:"=%
if exist "%YOL%\" exit /b
echo Klasor bulunamadi.
set "YOL="
pause
exit /b

:robo
if not exist "%~1" exit /b

echo Yedekleniyor: %~2 ...
robocopy "%~1" "%YEDEKKOK%\%~2" /E /XO /XJ /R:1 /W:1 /MT:8 /NFL /NDL /NP /LOG+:"%YEDEKKOK%\yedek_log.txt" >nul
if %errorlevel% geq 8 echo     UYARI: Bazi dosyalar kopyalanamadi, yedek_log.txt dosyasina bakin.
if %errorlevel% lss 8 echo     Tamam.
exit /b

:normal
:: Ag surucusu islemlerini normal (yonetici olmayan) oturumda calistirir;
:: boylece surucu Dosya Gezgini'nde gorunur.
> "%TEMP%\arac_normal.bat" echo @echo off
>> "%TEMP%\arac_normal.bat" echo %KOMUT%
>> "%TEMP%\arac_normal.bat" echo pause
explorer "%TEMP%\arac_normal.bat"
exit /b

:bitti
echo.
echo ------------------------------------------------------------------
echo Devam etmek icin bir tusa basin.
pause >nul
goto %DONUS%
