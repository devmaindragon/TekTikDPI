@ECHO OFF
SETLOCAL
TITLE TekTikDPI - Kurulum
SET "SELF=%~f0"

fltmc >nul 2>&1
IF ERRORLEVEL 1 (
  echo Yonetici izni isteniyor...
  powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -Verb RunAs"
  EXIT /B
)

PUSHD "%~dp0"
SET "_native=%PROCESSOR_ARCHITECTURE%"
IF DEFINED PROCESSOR_ARCHITEW6432 SET "_native=%PROCESSOR_ARCHITEW6432%"
IF /I "%_native%"=="ARM64" (
  echo HATA: ARM64 Windows desteklenmiyor.
  GOTO fail
)
SET "_arch=x86"
IF /I "%_native%"=="AMD64" SET "_arch=x86_64"

IF NOT EXIST "%CD%\%_arch%\goodbyedpi.exe" GOTO missing
IF NOT EXIST "%CD%\%_arch%\WinDivert.dll" GOTO missing
IF NOT EXIST "%CD%\%_arch%\WinDivert64.sys" GOTO missing

echo [1/2] GoodbyeDPI hizmeti kuruluyor...
sc stop "GoodbyeDPI" >nul 2>&1
sc delete "GoodbyeDPI" >nul 2>&1
timeout /t 2 /nobreak >nul
sc create "GoodbyeDPI" binPath= "\"%CD%\%_arch%\goodbyedpi.exe\" -5 --set-ttl 5 --dns-addr 77.88.8.8 --dns-port 1253 --dnsv6-addr 2a02:6b8::feed:0ff --dnsv6-port 1253" start= "auto"
IF ERRORLEVEL 1 GOTO fail
sc description "GoodbyeDPI" "Turkiye icin DNS zorlamasini kaldirir." >nul
sc start "GoodbyeDPI" >nul
timeout /t 2 /nobreak >nul
sc query "GoodbyeDPI" | find "RUNNING" >nul
IF ERRORLEVEL 1 (
  echo HATA: Hizmet baslatilamadi. Antivirus dosyalari engelliyor olabilir.
  GOTO fail
)

echo [2/2] DNS ayarlaniyor...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\dns.ps1" -Action Set
IF ERRORLEVEL 1 (
  echo HATA: Hizmet calisiyor ama DNS ayarlanamadi. README'deki elle ayar bolumune bakin.
  GOTO fail
)

echo.
echo Kurulum tamam. Bu klasoru tasimayin veya silmeyin.
POPD
pause
EXIT /B 0

:missing
echo HATA: Program dosyalari eksik. Antivirus silmis olabilir, ZIP'i yeniden cikarin.
:fail
echo.
echo Kurulum tamamlanamadi.
POPD
pause
EXIT /B 1
