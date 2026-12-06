@echo off
rem WS4i1 (Werkbuch Wellenstudio 28): WSF77 A Wellen 4 mit 8 Grad als Vorgabe, Feldsuche mit Schaum vorn (Feld 2 weiss);
rem   WSF78 A Wellen 5 mit Weissabgleich R 1,17 / B 1,94 (Mittel ueber drei Felder), am Stand des Fotos +0,8 s;
rem   WSF79 A danach App schliessen, bauen.cmd (Renderer, Steuerhaus, HalligHooge, Abbild), App oeffnen (Xaver, Studio).
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 4 Feldsuche; 3 Wellen 5 +0,8 s; 4 App schliessen; 5 bauen.cmd; 6 App oeffnen.
rem Ausgaben: HalligHooge\docs\status\Status_WS4i1_*.txt, Bilder WS4i1*. Erwartete Dauer: rund 20 min. Die App wird in Schritt 4
rem   geschlossen und in Schritt 6 neu geoeffnet.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "WS=%ST%\wellenstudio"
set "ROH=D:\Daten\HalligHooge\wellenstudio"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx8g -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
if not exist "%ROH%" mkdir "%ROH%"
set "UE=%ST%\Status_WS4i1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4i1 (Wellen 4 mit 8 Grad und Schaum vorn, Weissabgleich Wellen 5, App), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_WS4i1_%%N.txt" echo Status_WS4i1_%%N

set "L=%ST%\Status_WS4i1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4i1_2.txt"
set "N=2 Wellen 4 (8 Grad) Feldsuche mit Schaum vorn"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4i1_ -Dstudio.feld=3 -Dstudio.feld.tiefe=3:0.3 -Dstudio.feld.vorn=3:0.4 -Dstudio.feld.bis=60 -Dstudio.ohne=lippe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4i1_3.txt"
set "N=3 Wellen 5 +0,8 s, neuer Weissabgleich"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4i1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.ohne=angleich,schaum,abzug -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4i1_4.txt"
set "N=4 App schliessen"
set "C=powershell -NoProfile -ExecutionPolicy Bypass -File "%HH%\tools\app_schliessen.ps1""
call :lauf

set "L=%ST%\Status_WS4i1_5.txt"
set "N=5 bauen.cmd (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

echo [%DATE% %TIME%] Start  6 App oeffnen
>>"%UE%" echo [%DATE% %TIME%] Start  6 App oeffnen (Xaver, Studio)
start "HalligHooge" java %U% -Dstudio=an --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar --szenen src\szenen\Hooge.szenen --szenario xaver --arbeitsbereich studio
>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 4 %E2%, Wellen 5 %E3%)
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
goto :eof
