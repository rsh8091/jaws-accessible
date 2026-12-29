$ErrorActionPreference = 'Stop'
$game = Join-Path $PSScriptRoot '..\bin\HELLO.exe'
$lines = @('5','2','','5','0','0') | & $game --accessible --accessible-defense-test
if ($LASTEXITCODE -ne 0) { throw "Defense practice exited with $LASTEXITCODE" }

$headers = @(for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq 'Defensive style for SYRACUSE.') { $i }
})
if ($headers.Count -ne 2) { throw 'Expected two defensive lists.' }
$styles = 'SOLID MAN-TO-MAN', 'PRESSURE MAN-TO-MAN'
foreach ($round in 0,1) {
    $start = $headers[$round]
    if ($lines[$start + 1] -ne "Current style: $($styles[$round]).") {
        throw 'Incorrect current defense before the list.'
    }
    foreach ($number in 1..18) {
        $choice = $lines[$start + 1 + $number]
        if ($choice -notlike "$number. ?*") { throw "Missing or misplaced defense $number" }
    }
    if ($lines[$start + 2] -ne '1. SOLID MAN-TO-MAN.' -or
        $lines[$start + 20] -ne '0. Back without changing style.' -or
        $lines[$start + 21] -notlike 'Choose a defensive style from 1 through 18, or 0 for Back:*') {
        throw 'Unexpected first defense, Back option or choice prompt.'
    }
}
$confirmations = @($lines -like '*Defensive style set to *')
if ($confirmations.Count -ne 1 -or $confirmations[0] -notlike '*Defensive style set to PRESSURE MAN-TO-MAN.') {
    throw 'Expected one confirmation for the change and none for Back.'
}
Write-Output 'Defense practice passed. Both lists start at 1 and include all 18 defenses.'
