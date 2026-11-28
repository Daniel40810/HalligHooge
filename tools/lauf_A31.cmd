@echo off
rem A31 (Werkbuch HalligHooge 185): Maehne und Schweif als Haarkarten mit Durchsicht.
rem Schritte: 1 bauen (mit Abbild); 2 GespannCheck (ohne Grafikkarte); 3 GespannBildCheck (Java gleich Bild, Bilder K2_*);
rem 4 GespanneCheck Teil 4 (Bilder auf Hooge: K3_*, K5_*).
rem Ausgaben: HalligHooge\docs\status\Status_A31_*.txt, K2_*.png, K3_*.png, K5_*.png
rem Erwartete Dauer: rund 10 min. Kein Fenster. Netz: keins.
rem Sicherung vorher: Renderer\_to_delete\vorA31.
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
set "UE=%ST%\Status_A31_.txt"
set "E=0"
>"%UE%" echo Lauf A31 (Maehne und Schweif), gestartet %DATE% %TIME%
for %%N in (1 2 3 4) do >"%ST%\Status_A31_%%N.txt" echo Status_A31_%%N

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_A31_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

rem ---------------------------------------------------------------- 2 GespannCheck
set "L=%ST%\Status_A31_2.txt"
set "N=2 GespannCheck (ohne Grafikkarte)"
pushd "%RE%"
set "C=%R% com.dan.physics.gespann.demo.GespannCheck"
call :lauf
popd
set "E2=%E%"
set "E=0"

rem ---------------------------------------------------------------- 3 GespannBildCheck
set "L=%ST%\Status_A31_3.txt"
set "N=3 GespannBildCheck (Bilder K2)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.GespannBildCheck --breite 1280 --hoehe 720"
call :lauf
popd
set "E3=%E%"
set "E=0"
for %%F in ("%RE%\docs\status\K2_*.png") do copy /y "%%F" "%ST%\" >nul

rem ---------------------------------------------------------------- 4 GespanneCheck Teil 4
set "L=%ST%\Status_A31_4.txt"
set "N=4 GespanneCheck Teil 4 (Bilder auf Hooge)"
pushd "%RE%"
set "C=%R% com.dan.lauf.demo.GespanneCheck --szenen "%HH%\src\szenen\Hooge.szenen" --teil 4"
call :lauf
popd
set "E4=%E%"
set "E=0"
for %%F in ("%RE%\docs\status\K3_*.png" "%RE%\docs\status\K5_*.png") do copy /y "%%F" "%ST%\" >nul

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Gespann %E2%, Bild %E3%, Gespanne %E4%)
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
