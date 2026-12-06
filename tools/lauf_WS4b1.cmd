@echo off
rem WS4b1 (Werkbuch Wellenstudio 23, WSF37 A): Wolken aus der Wetter-Engine im Messwerkzeug (render.wetter, Wellen 2 Sturm,
rem die anderen heiter), WSF27 Wasser von Wellen 3 messen (Kette Szene - Belichtung - Kurve - Abzug, mit und ohne Schaum),
rem WSF28 Wellen 5 im Augenblick des Brechens. Mit dem Loeser seit WSF60.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 1-5 (768 x 512 zu 0,5 m, Vorlauf 180 s), Kette Wellen 2 und 3,
rem Augenblick Wellen 4 und 5; 3 Wellen 2 und 3 ohne Wolken bzw. ohne Schaum, Kette je Variante.
rem Ausgaben: HalligHooge\docs\status\Status_WS4b1_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4b1_*.
rem Erwartete Dauer: rund 25 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4b1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4b1 (Wolken, WSF27, WSF28), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4b1_%%N.txt" echo Status_WS4b1_%%N

set "L=%ST%\Status_WS4b1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4b1_2.txt"
set "N=2 Wellen 1-5 mit Farbvergleich, Kette Wellen 2 und 3, Augenblick Wellen 4 und 5"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4b1_ -Dstudio.brechen=3,4 -Dstudio.licht=1,2 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 0,1,2,3,4"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4b1_3.txt"
set "N=3 Wellen 2 und 3 ohne Wolken bzw. ohne Schaum, Kette je Variante"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4b1v_ -Dstudio.licht=1,2 -Dstudio.ohne=wolken,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1,2"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 1-5 %E2%, Varianten %E3%)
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
