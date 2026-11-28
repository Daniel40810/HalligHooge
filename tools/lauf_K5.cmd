@echo off
rem K5 (Werkbuch HalligHooge 184): Bruecken. Das DGM1 hat unter einer Bruecke den Graben; die Pferdebusse fuhren darum
rem hindurch statt darueber. Schritt gestalt legt jetzt Decks an (gestalt\bruecken.txt, Koerper in bau\koerper.bin), die
rem Kutschen fahren auf dem Deck. Schritte: 1 bauen (mit Abbild); 2 Aufbereitung, Schritt gestalt (in HalligHooge\daten\gebiet,
rem OSM von D:); 3 GestaltCheck; 4 GespanneCheck (mit Bildern an der Bruecke); 5 PferdebusCheck.
rem Ausgaben: HalligHooge\docs\status\Status_K5_*.txt, K5_Bruecke_Bock.png, K5_Bruecke_Seite.png, K3_*.png
rem Erwartete Dauer: rund 15 min. Kein Fenster. Netz: keins. Platte D: muss angeschlossen sein (OSM).
rem Sicherung vorher: HalligHooge\_to_delete\vorK5 (gestalt\, koerper.bin), Renderer\_to_delete\vorK5 (Quellen).
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "SH=%P%\Steuerhaus"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_K5_.txt"
set "E=0"
>"%UE%" echo Lauf K5 (Bruecken), gestartet %DATE% %TIME%
for %%N in (1 2 3 4 5) do >"%ST%\Status_K5_%%N.txt" echo Status_K5_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_K5_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 Schritt gestalt
set "L=%ST%\Status_K5_2.txt"
set "N=2 Aufbereitung, Schritt gestalt (Decks der Bruecken)"
pushd "%RE%"
set "C=%R% com.dan.aufbereitung.Aufbereitung ..\HalligHooge\gebiet\Hooge.rezept --schritte gestalt --ziel %HH%\daten\gebiet"
call :lauf
popd
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 3 GestaltCheck
set "L=%ST%\Status_K5_3.txt"
set "N=3 GestaltCheck (Karte, Koerper, Decks)"
pushd "%RE%"
set "C=%R% com.dan.aufbereitung.demo.GestaltCheck --gebiet %HH%\daten\gebiet"
call :lauf
popd
set "E3=%E%"
set "E=0"

rem ---------------------------------------------------------------- 4 GespanneCheck
set "L=%ST%\Status_K5_4.txt"
set "N=4 GespanneCheck (ueber die Bruecken, Bilder)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.GespanneCheck --szenen "%HH%\src\szenen\Hooge.szenen" --vorschau "%HH%\src\szenen\vorschau""
call :lauf
popd
set "E4=%E%"
set "E=0"
for %%F in ("%RE%\docs\status\K5_*.png" "%RE%\docs\status\K3_*.png") do copy /y "%%F" "%ST%\" >nul
if exist "%RE%\docs\status\K3_Kutschen.md" copy /y "%RE%\docs\status\K3_Kutschen.md" "%ST%\K3_Kutschen.md" >nul

rem ---------------------------------------------------------------- 5 PferdebusCheck
set "L=%ST%\Status_K5_5.txt"
set "N=5 PferdebusCheck (Rundgang, Postkarte)"
set "C=%J% com.dan.steuerhaus.demo.PferdebusCheck --manifest src\szenen\Hooge.steuerhaus --bilder docs\status"
call :lauf
set "E5=%E%"
set "E=0"

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gestalt %E3%, Gespanne %E4%, Pferdebus %E5%)
echo.
echo Fertig. Uebersicht: %UE%
echo Sichtpruefung: docs\status\K5_Bruecke_Bock.png, K5_Bruecke_Seite.png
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
