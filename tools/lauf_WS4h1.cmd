@echo off
rem WS4h1 (Werkbuch Wellenstudio 27): WSF74 A Wellen 4 mit Seegang 15 Grad schraeg (der Bruch laeuft laengs des Kamms, rechts
rem   zuerst wie im Foto), Front und Lippe neu gemessen (je Schicht aus); WSF75 A Wellen 5 mit Verlaufsfilter (2,5 Blenden ueber der
rem   Kimm), mit und ohne; WSF76 A Wellen 5 +0,8 s: Lichtanteile des Schaums einzeln (HDR abgelegt), ohne Weissabgleich.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 4 schraeg; 3 Wellen 5 Feldsuche mit Verlauf; 4 Wellen 5 +0,8 s mit Verlauf
rem   und Lichtanteilen.
rem Ausgaben: HalligHooge\docs\status\Status_WS4h1_*.txt, Bilder WS4h1*. Erwartete Dauer: rund 15 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4h1_.txt"
set "E=0"
>"%UE%" echo Lauf WS4h1 (Wellen 4 schraeg, Wellen 5 Verlaufsfilter und Lichtanteile), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_WS4h1_%%N.txt" echo Status_WS4h1_%%N

set "L=%ST%\Status_WS4h1_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4h1_2.txt"
set "N=2 Wellen 4 mit Seegang 15 Grad schraeg, Augenblick und Folge, je Schicht aus"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4h1_ -Dstudio.richtung=3:-15 -Dstudio.brechen=3 -Dstudio.lippenfolge=0,0.2,0.4 -Dstudio.ohne=lippe,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 3"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4h1_3.txt"
set "N=3 Wellen 5 Feldsuche mit Verlaufsfilter"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4h1_ -Dstudio.feld=4 -Dstudio.feld.tiefe=4:0.1 -Dstudio.feld.bis=60 -Dstudio.licht=4 -Dstudio.ohne=verlauf,schaum -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E3=%E%"
popd

set "L=%ST%\Status_WS4h1_4.txt"
set "N=4 Wellen 5 +0,8 s mit Verlaufsfilter, Lichtanteile des Schaums"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4h1a_ -Dstudio.brechen=4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=4 -Dstudio.ohne=verlauf,angleich,schaum,licht1,licht2,licht3,licht4,abzug -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 4"
call :lauf
set "E4=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 4 %E2%, Wellen 5 Feldsuche %E3%, +0,8 s %E4%)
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
