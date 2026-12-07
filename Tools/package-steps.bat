@echo off
rem WinUI for Delphi : etapes du paquet de conception, communes a build-packages.bat et a
rem WinUIForDelphiD.dproj (PreBuildEvent / PostBuildEvent)
rem   package-steps.bat pre                 -> IDE\WinUI.Paths.inc, puis XamlPreview.exe (Win32)
rem   package-steps.bat post "<dossier Bpl>" -> copie XamlPreview.exe a cote du BPL
rem Tous les chemins partent de l'emplacement de ce fichier : on peut l'appeler de n'importe ou.
setlocal
if not defined BDS set "BDS=C:\Program Files (x86)\Embarcadero\Studio\37.0"
for %%I in ("%~dp0..") do set "ROOT=%%~fI\"
if /I "%~1"=="pre" goto pre
if /I "%~1"=="post" goto post
echo Usage : package-steps.bat pre ^| post "<dossier Bpl>"
exit /b 1

:pre
rem Dossiers des sources, ajoutes par les assistants au chemin de recherche
> "%ROOT%IDE\WinUI.Paths.inc" echo const WUISourceDirs: array[0..3] of string = ('%ROOT%Source\Core', '%ROOT%Source\Designer', '%ROOT%Source\Xaml', '%ROOT%Source\Extensible');
if errorlevel 1 goto failpaths
rem Apercu XAML (toujours x86 : il tourne a cote de l'IDE)
call "%ROOT%build.bat" Preview Win32 > nul || (echo Echec de XamlPreview & exit /b 1)
exit /b 0
:failpaths
echo Echec : impossible d'ecrire IDE\WinUI.Paths.inc
exit /b 1

:post
set "DEST=%~2"
if "%DEST%"=="" goto usagepost
if "%DEST:~-1%"=="\" set "DEST=%DEST:~0,-1%"
if not exist "%ROOT%Preview\Win32\XamlPreview.exe" goto nopreview
if not exist "%DEST%\" mkdir "%DEST%"
copy /Y "%ROOT%Preview\Win32\XamlPreview.exe" "%DEST%\" > nul
if errorlevel 1 goto failcopy
exit /b 0
:usagepost
echo Usage : package-steps.bat post "<dossier Bpl>"
exit /b 1
:nopreview
echo Echec : XamlPreview.exe introuvable dans %ROOT%Preview\Win32
exit /b 1
:failcopy
echo Echec : impossible de copier XamlPreview.exe dans %DEST%
exit /b 1
