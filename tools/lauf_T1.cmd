@echo off
rem T1 (Werkbuch HalligHooge 189, F306-F310): Baumkurrenkutter aus "Trawler BOA Activity G" - Texturen im Schwimmerbild,
rem Fischer in der Norderaue (schleppt 06-17 UTC, sonst vor Anker).
rem Schritte: 1 bauen (mit Abbild); 2 TrawlerCheck Teil 1 (ohne Grafikkarte); 3 TrawlerCheck Teil 2 (Bilder T1_*);
rem 4 SteuerhausCheck (Manifest: Quelle, Katalog).
rem Ausgaben: HalligHooge\docs\status\Status_T1_*.txt, T1_*.png, T1_Trawler.md
rem Erwartete Dauer: rund 15 min. Kein Fenster. Netz: keins.
rem Sicherung vorher: Renderer\_to_delete\vorT1, HalligHooge\_to_delete\vorT1.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_T1_.txt"
set "E=0"
>"%UE%" echo Lauf T1 (Baumkurrenkutter), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_T1_%%N.txt" echo Status_T1_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_T1_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 TrawlerCheck Teil 1
set "L=%ST%\Status_T1_2.txt"
set "N=2 TrawlerCheck Teil 1 (Netz, Koerper, Fischer)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.TrawlerCheck --szenen "%HH%\src\szenen\Hooge.szenen" --teil 1"
call :lauf
popd
set "E2=%E%"
set "E=0"
copy /y "%RE%\docs\status\T1_Trawler.md" "%ST%\T1_Trawler_Teil1.md" >nul

rem ---------------------------------------------------------------- 3 TrawlerCheck Teil 2
set "L=%ST%\Status_T1_3.txt"
set "N=3 TrawlerCheck Teil 2 (Bilder auf Hooge)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.TrawlerCheck --szenen "%HH%\src\szenen\Hooge.szenen" --teil 2"
call :lauf
popd
set "E3=%E%"
set "E=0"
copy /y "%RE%\docs\status\T1_Trawler.md" "%ST%\T1_Trawler_Teil2.md" >nul
for %%F in ("%RE%\docs\status\T1_*.png") do copy /y "%%F" "%ST%\" >nul

rem ---------------------------------------------------------------- 4 SteuerhausCheck
set "L=%ST%\Status_T1_4.txt"
set "N=4 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E4=%E%"
set "E=0"

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Teil1 %E2%, Teil2 %E3%, Steuerhaus %E4%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 30 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% (Bauen Exit %E%)
timeout /t 30 >nul
goto :eof

:lauf
if not exist "%~dp0STOPP.txt" goto :lauf2
echo [%DATE% %TIME%] STOPP  %N%
>>"%UE%" echo [%DATE% %TIME%] STOPP  %N%  - uebersprungen
set "E=99"
goto :eof
:lauf2
echo [%DATE% %TIME%] Start  %N%
>>"%UE%" echo [%DATE% %TIME%] Start  %N%
>>"%L%" echo.
>>"%L%" echo ^>%C%
%C% >>"%L%" 2>&1
set "E=%ERRORLEVEL%"
echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
>>"%UE%" echo [%DATE% %TIME%] Ende   %N%  - Exit %E%
goto :eof
