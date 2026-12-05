@echo off
rem L8h (Seegang Werkbuch 124): Loch hinter Bauwerkskanten aus dem Uferband (Westspitze, Lesezeichen 9); die Front greift nicht an
rem Bauwerkskanten. App 2.18.
rem Schritte: 0 die App schliessen; 1 bauen; 2 FrontCheck; 3 WaterCheck; 4 BildCheck (ohne Attest); 5 SpurenCheck; 6 Ausgaben; 7 die App.
rem Sicherung vorher: _to_delete\vorL8h.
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
set "UE=%ST%\Status_L8h_.txt"
set "E=0"
>"%UE%" echo Lauf L8h (Loch), gestartet %DATE% %TIME%
for %%N in (0 1 2 3 4 5 6) do >"%ST%\Status_L8h_%%N.txt" echo Status_L8h_%%N

rem ---------------------------------------------------------------- 0 App schliessen
set "L=%ST%\Status_L8h_0.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  0 App schliessen
powershell -NoProfile -Command "$a = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' -or ($_.ProcessName -like 'java*' -and $_.MainWindowTitle -like '*Hooge*') }); 'App offen: ' + $a.Count; foreach ($y in $a) { [void]$y.CloseMainWindow(); 'geschlossen (Fenster): ' + $y.Id }; Start-Sleep -Seconds 8; $b = @(Get-Process | Where-Object { $_.ProcessName -eq 'HalligHooge' }); 'App danach noch offen: ' + $b.Count" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   0
type "%L%" >>"%UE%"

rem ---------------------------------------------------------------- 1 Bauen
set "L=%ST%\Status_L8h_1.txt"
set "N=1 Bauen (Renderer, Steuerhaus, HalligHooge, Abbild)"
set "C=call "%HH%\tools\bauen.cmd" "%P%""
call :lauf
if not "%E%"=="0" goto :abbruch

pushd "%RE%"
rem ---------------------------------------------------------------- 2 FrontCheck (Regel, im Bild)
set "L=%ST%\Status_L8h_2.txt"
set "N=2 FrontCheck (Regel in Java, Bilder Westspitze und Japsand)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.FrontCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E2=%E%"

rem ---------------------------------------------------------------- 3 WaterCheck (Karte gegen Java bitgleich, mit Front)
set "L=%ST%\Status_L8h_3.txt"
set "N=3 WaterCheck (render.water, mit Front)"
set "C=%R% -Djava.awt.headless=true com.dan.render.water.demo.WaterCheck"
call :lauf
set "E3=%E%"

rem ---------------------------------------------------------------- 4 BildCheck (Wasserlinie aus dem Archiv, ohne Attest)
set "L=%ST%\Status_L8h_4.txt"
set "N=4 BildCheck (ohne Attest)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.BildCheck --ohne-attest"
call :lauf
set "E4=%E%"

rem ---------------------------------------------------------------- 5 SpurenCheck (S10d, mit dem Loch)
set "L=%ST%\Status_L8h_5.txt"
set "N=5 SpurenCheck (S10d)"
set "C=%R% -Djava.awt.headless=true com.dan.lauf.demo.SpurenCheck --szenen %HH%\src\szenen\Hooge.szenen"
call :lauf
set "E5=%E%"

popd

rem ---------------------------------------------------------------- 6 Ausgaben
set "L=%ST%\Status_L8h_6.txt"
>>"%UE%" echo [%DATE% %TIME%] Start  6 Ausgaben
if exist "%RE%\docs\status\L8f_Front.md" copy /y "%RE%\docs\status\L8f_Front.md" "%ST%\L8f_Front.md" >>"%L%" 2>&1
if exist "%RE%\docs\status\P6_Wasser.md" copy /y "%RE%\docs\status\P6_Wasser.md" "%ST%\P6_Wasser.md" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8f_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8g_*.png" "%ST%\" >>"%L%" 2>&1
copy /y "%RE%\docs\status\L8h_*.png" "%ST%\" >>"%L%" 2>&1
>>"%UE%" echo [%DATE% %TIME%] Ende   6 Ausgaben

rem ---------------------------------------------------------------- 7 App
>>"%UE%" echo [%DATE% %TIME%] Start  7 App HalligHooge (Fenster bleibt offen)
start "HalligHooge" java %U% --enable-native-access=ALL-UNNAMED -Xmx12g -jar dist\HalligHooge.jar

>>"%UE%" echo.
>>"%UE%" echo FERTIG %DATE% %TIME% (Front %E2%, Water %E3%, Bild %E4%, Spuren %E5%)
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
