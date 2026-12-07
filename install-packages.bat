@echo off
rem WinUI for Delphi : installe les composants dans RAD Studio, IDE 32 bits et IDE 64 bits
rem en une fois (comme GetIt : compile Win32 et Win64, inscrit les deux paquets, puis ajoute
rem Source\* au chemin de bibliotheque).
rem   install-packages.bat             -> compile et installe
rem   install-packages.bat uninstall   -> retire les paquets et les chemins des deux IDE (les BPL restent)
setlocal
if not defined BDS set "BDS=C:\Program Files (x86)\Embarcadero\Studio\37.0"
call "%BDS%\bin\rsvars.bat"
set "ROOT=%~dp0"
set "KEY=HKCU\Software\Embarcadero\BDS\37.0"
set "BPL32=%BDSCOMMONDIR%\Bpl"
set "BPL64=%BDSCOMMONDIR%\Bpl\Win64"
set "DESC=WinUI for Delphi 1.0 - designer, wizards and XAML preview"

rem l'IDE garde les BPL ouverts et peut reecrire sa liste de paquets en se fermant
"%SystemRoot%\System32\tasklist.exe" /FI "IMAGENAME eq bds.exe" 2>nul | "%SystemRoot%\System32\find.exe" /I "bds.exe" > nul
if not errorlevel 1 goto running

if /I "%~1"=="uninstall" goto uninstall
if not "%~1"=="" goto usage

call :build Win32 "%BPL32%" || goto fail
call :build Win64 "%BPL64%" || goto fail

rem inscription seulement quand les deux plateformes sont compilees
call :register "Known Packages" "Disabled Packages" "%BPL32%" || goto fail
call :register "Known Packages x64" "Disabled Packages x64" "%BPL64%" || goto fail
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%Tools\library-path.ps1" add "%KEY%" || goto fail
echo.
echo WinUI for Delphi est installe dans les IDE 32 bits et 64 bits.
exit /b 0

:uninstall
reg delete "%KEY%\Known Packages" /v "%BPL32%\WinUIForDelphiD.bpl" /f > nul 2>&1
reg delete "%KEY%\Known Packages x64" /v "%BPL64%\WinUIForDelphiD.bpl" /f > nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%Tools\library-path.ps1" remove "%KEY%" || goto fail
echo WinUI for Delphi est retire des IDE 32 bits et 64 bits.
exit /b 0

:build
echo Compilation %~1...
msbuild "%ROOT%Packages\WinUIForDelphi.groupproj" /nologo /v:minimal /t:Build /p:Config=Release /p:Platform=%~1 "/p:DCC_BplOutput=%~2"
exit /b %ERRORLEVEL%

:register
rem un paquet decoche dans l'IDE reste dans la liste des paquets desactives : l'en retirer
reg delete "%KEY%\%~2" /v "%~3\WinUIForDelphiD.bpl" /f > nul 2>&1
reg add "%KEY%\%~1" /v "%~3\WinUIForDelphiD.bpl" /t REG_SZ /d "%DESC%" /f > nul
exit /b %ERRORLEVEL%

:running
echo Fermer RAD Studio (bds.exe), puis relancer install-packages.bat.
exit /b 1
:usage
echo Usage : install-packages.bat [uninstall]
exit /b 1
:fail
echo Echec de install-packages.bat.
exit /b 1
