@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Bilgisayar yeniden baslatilip UEFI/BIOS ekranina girilecek.
echo Acik dosyalarinizi kaydedin.
set /p onay="Devam edilsin mi? (E/H): "
if /i not "%onay%"=="E" exit /b
shutdown /r /fw /t 0
