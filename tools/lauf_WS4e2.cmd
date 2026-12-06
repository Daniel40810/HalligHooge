@echo off
rem WS4e2 (Werkbuch Wellenstudio 24): nach WS4e1 nachgestellt.
rem WSF65: die fernen Vorhaenge am Himmel jetzt in wolken.comp (halbe Aufloesung, im Mittel ueber die Bilder); nach WS4e1
rem   blieb Korn je Bildpunkt aus den zwoelf Proben mit eigenem Zufall in wetter.comp. Wellen 2 mit Mittel und ohne; Fernglas.
rem WSF66, WSF67: Feldsuche strenger (ueber dem Feld Weisswasser in vier von fuenf Spalten, im Feld Wasser ohne Schaum,
rem   tiefer als 0,3 m bei Wellen 3, 0,1 m bei Wellen 5), bis 60 s.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 2; 3 Wellen 3 und 5 mit Feldsuche; 4 Fernglas (Anwendung).
rem Ausgaben: HalligHooge\docs\status\Status_WS4e2_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4e2*.
rem Erwartete Dauer: rund 15 min. Die App darf offen bleiben.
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
set "R12=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -Djava.awt.headless=true -cp dist\Renderer.jar"
set "ANT=ant"
where ant >nul 2>nul || set "ANT=C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat"

if not exist "%WS%" mkdir "%WS%"
if not exist "%ROH%" mkdir "%ROH%"
set "UE=%ST%\Status_WS4e2_.txt"
set "E=0"
>"%UE%" echo Lauf WS4e2 (Vorhaenge im Mittel, Feldsuche strenger), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_WS4e2_%%N.txt" echo Status_WS4e2_%%N

set "L=%ST%\Status_WS4e2_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4e2_2.txt"
set "N=2 Wellen 2: Wolken und Vorhaenge mit Mittel und ohne, Rauschen"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e2_ -Dstudio.licht=1 -Dstudio.ohne=wolkenmittel -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4e2_3.txt"
set "N=3 Wellen 3 und 5 mit strenger Feldsuche"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4e2_ -Dstudio.feld=2,4 -Dstudio.feld.tiefe=2:0.3,4:0.1 -Dstudio.feld.bis=60 -Dstudio.licht=2,4 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 2,4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4e2_4.txt"
set "N=4 Fernglas: Buehne der Anwendung, Wolken mit Mittel und ohne"
pushd "%RE%"
set "C=%R12% com.dan.lauf.demo.WolkenFernglas --szenen "%HH%\src\szenen\Hooge.szenen" --aus "%WS%" --praefix WS4e2_"
call :lauf
set "E4=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 2 %E2%, Wellen 3 und 5 %E3%, Fernglas %E4%)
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
