@ECHO OFF
SETLOCAL
TITLE TekTikDPI - Kaldirma
SET "SELF=%~f0"

fltmc >nul 2>&1
IF ERRORLEVEL 1 (
  echo Yonetici izni isteniyor...
  powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -Verb RunAs"
  EXIT /B
)

echo [1/2] Hizmet kaldiriliyor...
sc stop "GoodbyeDPI" >nul 2>&1
sc delete "GoodbyeDPI" >nul 2>&1
timeout /t 2 /nobreak >nul
sc stop "WinDivert" >nul 2>&1
sc delete "WinDivert" >nul 2>&1
sc stop "WinDivert14" >nul 2>&1
sc delete "WinDivert14" >nul 2>&1

echo [2/2] DNS otomatige donduruluyor...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\dns.ps1" -Action Reset
IF ERRORLEVEL 1 (
  echo HATA: DNS geri alinamadi. Windows ayarlarindan DNS'i Otomatik yapin.
  pause
  EXIT /B 1
)

echo.
echo Kaldirma tamam.
pause
EXIT /B 0
