@echo off
setlocal
title Exe Olusturucu
set "KAYNAK=%~f0"
set "KLASOR=%~dp0"
set "KLASOR=%KLASOR:~0,-1%"

cls
echo ==================================================================
echo                      BAT DOSYASINDAN EXE OLUSTURUCU
echo ==================================================================
echo.
echo Exe dosyalari acilirken yonetici izni istensin mi?
echo   E = Evet  - bakim, surucu, yazici araclari gibi dosyalar icin
echo   H = Hayir - yonetici izni gerektirmeyen basit dosyalar icin
echo.
set "YONETICI="
set /p YONETICI="Seciminiz (E/H): "
if /i "%YONETICI%"=="E" (set "YONETICI=E") else (set "YONETICI=H")

echo.
echo Acilan pencereden exe yapilacak dosyalari secin.
echo Birden fazla dosya secmek icin Ctrl tusuna basili tutarak tiklayin.
echo.
powershell -NoProfile -STA -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName System.Windows.Forms; $own = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}; $dlg = New-Object System.Windows.Forms.OpenFileDialog; $dlg.Title = 'Exe yapilacak bat dosyalarini secin'; $dlg.Filter = 'Toplu is dosyalari (*.bat;*.cmd)|*.bat;*.cmd'; $dlg.Multiselect = $true; $dlg.InitialDirectory = $env:KLASOR; if ($dlg.ShowDialog($own) -ne 'OK') { Write-Host 'Dosya secilmedi.'; exit 2 }; $t = [IO.File]::ReadAllText($env:KAYNAK); $b = $t -split ('#' + '#BOLUM#' + '#'); $cs = $b[1].Trim(); $seviye = 'asInvoker'; if ($env:YONETICI -eq 'E') { $seviye = 'requireAdministrator' }; $man = $b[2].Trim().Replace('SEVIYE', $seviye); $mf = Join-Path $env:TEMP 'exe_manifest.xml'; [IO.File]::WriteAllText($mf, $man); $prov = New-Object Microsoft.CSharp.CSharpCodeProvider; $hata = 0; foreach ($bat in $dlg.FileNames) { if ($bat -eq $env:KAYNAK) { Write-Host 'Atlandi: ExeYap dosyasinin kendisi.'; continue }; $exe = [IO.Path]::ChangeExtension($bat, '.exe'); $p = New-Object System.CodeDom.Compiler.CompilerParameters; $p.GenerateExecutable = $true; $p.GenerateInMemory = $false; $p.OutputAssembly = $exe; $p.ReferencedAssemblies.Add('System.dll') | Out-Null; $p.EmbeddedResources.Add($bat) | Out-Null; $o = '/optimize /win32manifest:' + [char]34 + $mf + [char]34; $ico = [IO.Path]::ChangeExtension($bat, '.ico'); if (-not (Test-Path -LiteralPath $ico)) { $ico = Join-Path (Split-Path $bat -Parent) 'simge.ico' }; if (Test-Path -LiteralPath $ico) { $o += ' /win32icon:' + [char]34 + $ico + [char]34 }; $p.CompilerOptions = $o; $r = $prov.CompileAssemblyFromSource($p, $cs); if ($r.Errors.HasErrors) { $hata++; Write-Host ('HATA: ' + [IO.Path]::GetFileName($bat)); $r.Errors | ForEach-Object { Write-Host ('   ' + $_.ErrorText) } } else { Write-Host ('Olusturuldu: ' + [IO.Path]::GetFileName($exe)) } }; Remove-Item -LiteralPath $mf -ErrorAction SilentlyContinue; if ($hata -gt 0) { exit 1 }"
set "SONUC=%errorlevel%"
echo.
if "%SONUC%"=="0" echo Islem tamamlandi. Exe dosyalari bat dosyalarinin yaninda olusturuldu.
if "%SONUC%"=="1" echo Bazi dosyalar donusturulemedi. Exe aciksa kapatip tekrar deneyin.
echo.
pause
exit /b

##BOLUM##
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;

class BatCalistirici
{
    static int Main()
    {
        Assembly asm = Assembly.GetExecutingAssembly();
        string kaynakAdi = asm.GetManifestResourceNames()[0];
        string uzanti = Path.GetExtension(kaynakAdi);
        string gecici = Path.Combine(Path.GetTempPath(),
            Path.GetFileNameWithoutExtension(kaynakAdi) + "_" + Guid.NewGuid().ToString("N") + uzanti);
        using (Stream kaynak = asm.GetManifestResourceStream(kaynakAdi))
        using (FileStream hedef = File.Create(gecici))
        {
            kaynak.CopyTo(hedef);
        }
        try
        {
            ProcessStartInfo bilgi = new ProcessStartInfo("cmd.exe", "/c \"\"" + gecici + "\"\"");
            bilgi.UseShellExecute = false;
            Process islem = Process.Start(bilgi);
            islem.WaitForExit();
            return islem.ExitCode;
        }
        finally
        {
            try { File.Delete(gecici); } catch { }

        }
    }
}
##BOLUM##
<?xml version="1.0" encoding="utf-8"?>
<assembly manifestVersion="1.0" xmlns="urn:schemas-microsoft-com:asm.v1">
  <assemblyIdentity version="1.0.0.0" name="BatCalistirici.app"/>
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v2">
    <security>
      <requestedPrivileges xmlns="urn:schemas-microsoft-com:asm.v3">
        <requestedExecutionLevel level="SEVIYE" uiAccess="false"/>
      </requestedPrivileges>
    </security>
  </trustInfo>
</assembly>
