@echo off
rem K5b (Werkbuch HalligHooge 184): Nachlauf zu K5. Das LoD2 fuehrt die Bruecken als Bauwerk (flacher Block vom Wasser bis
rem zur Fahrbahn, im Bild ein Backsteinhaus mit Fenster unter dem Deck). Schritt gebaeude laesst sie jetzt aus.
rem Schritte: 1 bauen (mit Abbild); 2 Aufbereitung, Schritt gebaeude (in HalligHooge\daten\gebiet, LoD2 und DOP von D:);
rem 3 GebaeudeCheck; 4 GespanneCheck Teil 4 (Bilder an der Bruecke).
rem Ausgaben: HalligHooge\docs\status\Status_K5b_*.txt, K5_Bruecke_Bock.png, K5_Bruecke_Seite.png
rem Erwartete Dauer: rund 10 min. Kein Fenster. Netz: keins. Platte D: muss angeschlossen sein.
rem Sicherung vorher: HalligHooge\_to_delete\vorK5 (gebaeude.bin, gebaeude.txt).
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

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_K5b_.txt"
set "E=0"
>"%UE%" echo Lauf K5b (Bruecken aus dem LoD2), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_K5b_%%N.txt" echo Status_K5b_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_K5b_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 Schritt gebaeude
set "L=%ST%\Status_K5b_2.txt"
set "N=2 Aufbereitung, Schritt gebaeude (Bruecken des LoD2 auslassen)"
pushd "%RE%"
set "C=%R% com.dan.aufbereitung.Aufbereitung ..\HalligHooge\gebiet\Hooge.rezept --schritte gebaeude --ziel %HH%\daten\gebiet"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 3 GebaeudeCheck
set "L=%ST%\Status_K5b_3.txt"
set "N=3 GebaeudeCheck"
pushd "%RE%"
set "C=%R% com.dan.aufbereitung.demo.GebaeudeCheck --gebiet %HH%\daten\gebiet"
call :lauf
popd
set "E3=%E%"
set "E=0"

rem ---------------------------------------------------------------- 4 GespanneCheck Teil 4
set "L=%ST%\Status_K5b_4.txt"
set "N=4 GespanneCheck Teil 4 (Bilder an der Bruecke)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.GespanneCheck --szenen "%HH%\src\szenen\Hooge.szenen" --teil 4"
call :lauf
popd
set "E4=%E%"
set "E=0"
for %%F in ("%RE%\docs\status\K5_*.png") do copy /y "%%F" "%ST%\" >nul

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gebaeude %E3%, Gespanne %E4%)
echo.
echo Fertig. Uebersicht: %UE%
timeout /t 30 >nul
goto :eof

:abbruch
>>"%UE%" echo.
>>"%UE%" echo ABBRUCH %DATE% %TIME% nach: %N%
echo.
echo Abbruch nach: %N%  - siehe %L%
timeout /t 60 >nul
exit /b 1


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
