@echo off
rem WS4b2 (Werkbuch Wellenstudio 23): nach WS4b1 gestellt. Wellen 2 als Rueckseitenwetter (Schauerwolken, Sonne in einer Luecke,
rem Sicht 80 km), Wolken mit hoechstens 150 m je Schritt (Versuch gegen Sprenkel, Vergleich ohne); Wellen 3 im Augenblick des
rem Brechens (WSF27); Wellen 5 0,8 s nach dem Augenblick (WSF28), Kette fuer Wellen 2, 3, 5. Dazu Wellen 2 mit Stratocumulus.
rem Schritte: 1 Renderer bauen (nur das Jar); 2 Wellen 2, 3, 5; 3 Wellen 2 mit Stratocumulus.
rem Ausgaben: HalligHooge\docs\status\Status_WS4b2_*.txt, Bilder in HalligHooge\docs\status\wellenstudio\WS4b2_*.
rem Erwartete Dauer: rund 17 min. Die App darf offen bleiben.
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
set "UE=%ST%\Status_WS4b2_.txt"
set "E=0"
>"%UE%" echo Lauf WS4b2 (Wolken gestellt, WSF27, WSF28), gestartet %DATE% %TIME%
for %%N in (1 2 3) do >"%ST%\Status_WS4b2_%%N.txt" echo Status_WS4b2_%%N

set "L=%ST%\Status_WS4b2_1.txt"
set "N=1 Renderer bauen"
pushd "%RE%"
set "C=call "%ANT%" -q -Dohne.paketpruefung=true -f build.xml jar"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

set "L=%ST%\Status_WS4b2_2.txt"
set "N=2 Wellen 2, 3, 5: Rueckseitenwetter, Augenblick Wellen 3 und 5, Kette"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4b2_ -Dstudio.brechen=2,4 -Dstudio.brechen.nach=4:0.8 -Dstudio.licht=1,2,4 -Dstudio.wolkenweg=150 -Dstudio.ohne=wolkenweg,wolken -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1,2,4"
call :lauf
set "E2=%E%"
popd

set "L=%ST%\Status_WS4b2_3.txt"
set "N=3 Wellen 2 mit Stratocumulus (Sonne frei, Sicht 80 km)"
pushd "%RE%"
set "C=%R% -Dstudio.breite=1600 -Dstudio.praefix=WS4b2s_ -Dstudio.wolken=1,0.65,0.25,600,1400,1 -Dstudio.wolkenweg=150 -Dstudio.licht=1 -Dstudio.roh=%ROH% com.dan.lauf.demo.StudioBilder "%HH%\docs\img\referenz" "%WS%" 768 512 0.5 180 1"
call :lauf
set "E3=%E%"
popd

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Wellen 2, 3, 5 %E2%, Stratocumulus %E3%)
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
