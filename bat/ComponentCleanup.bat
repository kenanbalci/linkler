@echo off
title Windows Bilesen Deposu Temizligi (StartComponentCleanup)

:: --- Yonetici yetkisi kontrolu ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Yonetici yetkisi isteniyor...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================================
echo   Windows Bilesen Deposu (WinSxS) Temizligi
echo ============================================================
echo.
echo [1] Standart temizlik (StartComponentCleanup)
echo [2] Derin temizlik (StartComponentCleanup /ResetBase)
echo     UYARI: /ResetBase sonrasi yuklu guncellemeler kaldirilamaz.
echo [3] Sadece analiz et (AnalyzeComponentStore)
echo [0] Cikis
echo.
set /p secim="Seciminiz (0-3): "

if "%secim%"=="1" goto standart
if "%secim%"=="2" goto derin
if "%secim%"=="3" goto analiz
if "%secim%"=="0" exit /b
echo Gecersiz secim.
goto son

:standart
echo.

echo Standart temizlik baslatiliyor... Bu islem uzun surebilir.
DISM /Online /Cleanup-Image /StartComponentCleanup
goto sonuc

:derin
echo.
set /p onay="Guncellemeleri kaldirma imkani kaybolacak. Emin misiniz? (E/H): "
if /i not "%onay%"=="E" goto son
echo Derin temizlik baslatiliyor... Bu islem uzun surebilir.
DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase
goto sonuc

:analiz
echo.
DISM /Online /Cleanup-Image /AnalyzeComponentStore
goto son

:sonuc
if %errorlevel% equ 0 (
    echo.
    echo Islem basariyla tamamlandi.
) else (
    echo.
    echo Islem bir hata ile sonuclandi. Hata kodu: %errorlevel%
)

:son
echo.
pause
