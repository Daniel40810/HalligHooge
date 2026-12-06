# app_schliessen.ps1 - HalligHooge vor einem Bau schliessen (Werkbuch Wellenstudio 25, WSF70 A).
# Sucht die App: das Abbild (Prozess HalligHooge) und java/javaw mit HalligHooge.jar in der Befehlszeile.
# Erst das Fenster schliessen (wie ein Klick auf X), nach 20 s ohne Ende hart beenden.
$ziel = @(Get-CimInstance Win32_Process | Where-Object {
    $_.Name -eq 'HalligHooge.exe' -or (($_.Name -eq 'java.exe' -or $_.Name -eq 'javaw.exe') -and $_.CommandLine -like '*HalligHooge.jar*') })
'App offen: ' + $ziel.Count
foreach ($p in $ziel) {
    $pr = Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue
    if ($pr) { [void]$pr.CloseMainWindow(); 'Fenster schliessen: ' + $p.Name + ' ' + $p.ProcessId }
}
$ende = (Get-Date).AddSeconds(20)
do {
    Start-Sleep -Seconds 1
    $rest = @($ziel | Where-Object { Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue })
} while ($rest.Count -gt 0 -and (Get-Date) -lt $ende)
foreach ($p in $rest) { Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue; 'hart beendet: ' + $p.Name + ' ' + $p.ProcessId }
Start-Sleep -Seconds 2
'App danach offen: ' + @($ziel | Where-Object { Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }).Count
exit 0
