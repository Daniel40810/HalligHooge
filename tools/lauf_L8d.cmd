@echo off
rem L8d (Seegang Werkbuch 122): S10d Spuren und Ton am Ufer, dazu A46 (Hoehe der Wellen im Netz nach der Tiefe).
rem Neu: Hoehe des Grunds aus der Clipmap des Gelaendes im Netz (netz.comp), Hoechststand der letzten 25 h im Feld der Naesse
rem (Teek-Linie, Schlickfilm auf Gras), Windschatten hinter Warft, Deich und Haus (Uferfeld), Truebungssaum, Schaumstreifen
rem und Schaumflocken ab Bft 7, Ton am Ufer (Schwappen, Klatschen, Glucksen).
rem Schritte: 0 die App schliessen; 1 bauen (mit Abbild); 2 SpurenCheck (S10d); 3 NaesseCheck (S10c haelt noch);
rem 4 UferbandCheck (S10b); 5 SteuerhausCheck; 6 Ausgaben; 7 die App.
rem Ausgaben: HalligHooge\docs\status\Status_L8d_*.txt, S10d_Spuren.md, S10d_*.png, S10c_*.png
rem Erwartete Dauer: rund 20 min. Sicherung vorher: _to_delete\vorS10d.
rem Anhalten zwischen zwei Schritten: eine Datei STOPP.txt neben dieses Skript legen.
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0.."

set "P=C:\Users\Dan40810\Documents\NetBeansProjects"
set "HH=%P%\HalligHooge"
set "RE=%P%\Renderer"
set "SH=%P%\Steuerhaus"
set "ST=%HH%\docs\status"
set "U=-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8"
set "R=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\Renderer.jar"
set "J=java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -cp dist\HalligHooge.jar"

if not exist "%ST%" mkdir "%ST%"
set "UE=%ST%\Status_L8d_.txt"
set "E=0"
>"%UE%" echo Lauf L8d (S10d Spuren und Ton), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6) do >"%ST%\Status_L8d_%%N.txt" echo Status_L8d_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8d_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8d_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 SpurenCheck (Renderer, alle Teile)
set "L=%ST%\Status_L8d_2.txt"
set "N=2 SpurenCheck (Formeln, Karte, im Bild, Kosten)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.SpurenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 NaesseCheck (S10c, ob alles noch haelt)
set "L=%ST%\Status_L8d_3.txt"
set "N=3 NaesseCheck (S10c mit S10d)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.NaesseCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 UferbandCheck (S10b)
set "L=%ST%\Status_L8d_4.txt"
set "N=4 UferbandCheck (S10b mit S10d)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.UferbandCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E4=%E%"
popd

rem ---------------------------------------------------------------- 5 SteuerhausCheck
set "L=%ST%\Status_L8d_5.txt"
set "N=5 SteuerhausCheck (Manifest, Katalog, Pakete)"
set "C=%J% com.dan.steuerhaus.demo.SteuerhausCheck --manifest src\szenen\Hooge.steuerhaus --quellen ..\Steuerhaus\src --bilder docs\status"
call :lauf
set "E5=%E%"

rem ---------------------------------------------------------------- 6 Ausgaben
set "L=%ST%\Status_L8d_6.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  6 Ausgaben
if exist "%RE%\docs\status\S10d_Spuren.md" copy /y "%RE%\docs\status\S10d_Spuren.md" "%ST%\S10d_Spuren.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\S10c_Naesse.md" copy /y "%RE%\docs\status\S10c_Naesse.md" "%ST%\S10c_Naesse.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\S10b_Uferband.md" copy /y "%RE%\docs\status\S10b_Uferband.md" "%ST%\S10b_Uferband.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10d_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\S10c_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   6 Ausgaben

rem ---------------------------------------------------------------- 7 App
>>"%UE%" echo [%DATE% %TIME%] Start  7 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Spuren %E2%, Naesse %E3%, Uferband %E4%, Steuerhaus %E5%)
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
