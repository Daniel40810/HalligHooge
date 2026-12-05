@echo off
rem WS1-WS3 (Werkbuch Wellenstudio 2): Renderer bauen, Loeser pruefen (Referenz in Java, Karte gegen Referenz, Zeit je
rem Schritt auf 512 x 512), Standbilder der Ansichten neben den Fotos (docs\status\wellenstudio\WS_*.png), Verknuepfung
rem "Wellenstudio" auf dem Desktop, dann das Studio oeffnen. Rund 10 min. Bitte waehrenddessen nichts am PC tun.
rem Sicherung: keine noetig (nur neue Packages: physics\boussinesq, render\wellenstudio, lauf\Wellenstudio*, lauf\demo\...).
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
set "UE=%ST%\Status_WS1_.txt"
>"%UE%" echo Lauf WS1 (Wellenstudio WS1-WS3), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5 6) do >"%ST%\Status_WS1_%%N.txt" echo Status_WS1_%%N

rem ---------------------------------------------------------------- 1 Renderer bauen (clean jar, mit SPIR-V und Paketpruefung)
set "L=%ST%\Status_WS1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -f build.xml clean jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 Referenz in Java (Synolakis, Ruhe, Welle)
set "L=%ST%\Status_WS1_2.txt"
set "N=2 Referenz des Loesers (Java)"
set "C=%R% com.dan.physics.boussinesq.demo.ReferenzPruefung"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 Karte gegen Referenz, Zeit je Schritt
set "L=%ST%\Status_WS1_3.txt"
set "N=3 Loeser auf der Karte (gegen Referenz, Leistung 512 x 512)"
set "C=%R% com.dan.lauf.demo.BoussinesqPruefung 512"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 Standbilder der Ansichten neben den Fotos
set "L=%ST%\Status_WS1_4.txt"
set "N=4 Standbilder (512 x 512 zu 1 m, Vorlauf 150 s)"
set "C=%R% -Dstudio.breite=1600 com.dan.lauf.demo.StudioBilder "%HH%\docs\img" "%WS%" 512 512 1.0 150"
call :lauf
set "E4=%E%"
popd

rem ---------------------------------------------------------------- 5 Verknuepfung auf dem Desktop
set "L=%ST%\Status_WS1_5.txt"
set "N=5 Verknuepfung Wellenstudio auf dem Desktop"
set "C=powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Wellenstudio.lnk'); $s.TargetPath='%RE%\tools\wellenstudio.cmd'; $s.WorkingDirectory='%RE%'; $s.IconLocation='%HH%\src\szenen\HalligHooge.ico,0'; $s.Description='Wellenstudio - Brandung im Boussinesq-Loeser'; $s.WindowStyle=7; $s.Save(); 'Verknuepfung: '+$s.FullName""
call :lauf

rem ---------------------------------------------------------------- 6 Studio oeffnen
>>"%UE%" echo [%DATE% %TIME%] Start  6 Wellenstudio (Fenster bleibt offen)
call "%RE%\tools\wellenstudio.cmd"

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Referenz %E2%, Karte %E3%, Standbilder %E4%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 10 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% (Bauen Exit %E%)
timeout /t 30 >nul
goto :eof

:lauf
echo [%DATE% %TIME%] Start  %N%
>>"%UE%" echo [%DATE% %TIME%] Start  %N%
>>"%L%" echo.
>>"%L%" echo ^>%C%
%C% >>"%L%" 2>&1
set "E=%ERRORLEVEL%"
echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
>>"%UE%" echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
type "%L%" >>"%UE%"
goto :eof
