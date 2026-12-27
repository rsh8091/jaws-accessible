param(
    [string]$Executable = (Join-Path $PSScriptRoot '..\bin\HELLO.exe')
)

$ErrorActionPreference = 'Stop'

$executablePath = (Resolve-Path -LiteralPath $Executable).Path
$executableDirectory = Split-Path -Parent $executablePath
$logPath = Join-Path $executableDirectory 'accessible-narration.log'
$scriptedInput = @('1', '2025', 'syracuse', '1', '2025', 'boston col', '1', '1', '4', '1', '1', 'confirm', 'continue', 'continue', '4')

Push-Location $executableDirectory
try {
    $transcript = $scriptedInput | & $executablePath --accessible --accessible-test --accessible-narration-diagnostic 2>&1 | Out-String
}
finally {
    Pop-Location
}

if ($LASTEXITCODE -ne 0) {
    throw "Accessible narration diagnostic exited with code $LASTEXITCODE.`n$transcript"
}

if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
    throw "Accessible narration diagnostic did not create $logPath."
}

$log = Get-Content -Raw -LiteralPath $logPath
foreach ($expected in @('Accessible narration diagnostic', 'QUEUE|sequence=', 'FLUSH_BEGIN|', 'PRINT|sequence=', 'POSSESSION|number=1|', 'FLUSH_END|ms=', 'DIAGNOSTIC_END|')) {
    if (-not $log.Contains($expected)) {
        throw "Accessible narration diagnostic log did not contain: $expected`n$log"
    }
}

$queued = [regex]::Matches($log, '(?m)^QUEUE\|sequence=(\d+)') | ForEach-Object { $_.Groups[1].Value }
$printed = [regex]::Matches($log, '(?m)^PRINT\|sequence=(\d+)') | ForEach-Object { $_.Groups[1].Value }
if (@($queued).Count -ne @($printed).Count -or (Compare-Object $queued $printed)) {
    throw "Queued and printed narration sequence numbers differ.`n$log"
}

if ($transcript -match '\f\s*Possession \d+ of 6:') {
    throw 'Possession changes must preserve the previous play.'
}
if ($log.Contains('PROMPT|')) { throw 'Automated play unexpectedly paused.' }

# The clock fixture enables two real computer pauses, even in test mode.
$setup = @('1','2025','duke','1','2003','syracuse','1','1','2','1','1','confirm','continue','continue','auto','1','1')
Push-Location $executableDirectory
try {
    $paused = ($setup + @('1','','end','4')) | & $executablePath --accessible --accessible-test --accessible-clock-test --accessible-narration-diagnostic 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0 -or $paused.Contains('CLOCK_TEST_FAIL') -or !$paused.Contains('CLOCK_TEST_COMPLETE')) {
        throw "Computer pause fixture failed.$paused"
    }
    $timing = Get-Content -Raw -LiteralPath $logPath
} finally {
    Pop-Location
}
if ([regex]::Matches($timing, '(?m)^PROMPT\|').Count -ne 2 -or
    [regex]::Matches($timing, '(?m)^CONTINUE\|').Count -ne 1) {
    throw "Expected two prompts and one continuation.$timing"
}
if ($timing -notmatch 'CONTINUE\|sequence=\d+\|ms=(\d+)\r?\nFLUSH_END\|ms=(\d+)') {
    throw "Missing continue timing.$timing"
}
# Account for midnight rollover and Windows timer precision.
$elapsed = ([long]$Matches[2] - [long]$Matches[1] + 86400000) % 86400000
if ($elapsed -lt 230) { throw "Play resumed too early after $elapsed ms." }
Write-Output "Narration and possession tests passed. Continue pause measured $elapsed ms."

# Pass, pass again to a chosen player, then shoot. No blank lines for Enter.
$choices = @('1','pass','1','2')
Push-Location $executableDirectory
try {
    $plays = ($setup + $choices + $choices + @('4')) | & $executablePath --accessible --accessible-test --accessible-substitution-test --substitution-case=pass-narration --accessible-narration-diagnostic 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0 -or $plays.Contains('SUBSTITUTION_TEST_FAIL') -or !$plays.Contains('SUBSTITUTION_TEST_COMPLETE')) {
        throw 'Pass narration scenario failed to finish both halves.'
    }
    $timing = Get-Content -Raw -LiteralPath $logPath
} finally {
    Pop-Location
}
$halves = [regex]::Split($plays, 'PASS_TEST_HALF [12]')
if ($halves.Count -ne 3) { throw 'Expected two pass sequences.' }
foreach ($half in 1..2) {
    $play = $halves[$half].Split('SUBSTITUTION_TEST_LINEUP')[0]
    $steps = @('1. Pass.', 'Automatic pass to Starter 2.', 'Starter 2 has the ball.', 'Offensive choices',
        'Enter a player number:', 'Selected pass to Starter 1.', 'Starter 1 has the ball.', 'Offensive choices')
    $offset = 0
    foreach ($step in $steps) {
        $index = $play.IndexOf($step, $offset, [StringComparison]::Ordinal)
        if ($index -lt 0) { throw "Missing or misplaced '$step' in half $half." }
        $offset = $index + $step.Length
    }
    if ($play.Substring(0,$offset) -match '\f|Press Enter to continue' -or
        [regex]::Matches($play, 'Enter a player number:').Count -ne 1 -or
        [regex]::Matches($play, 'Offensive choices').Count -ne 3) {
        throw "Unexpected clear, pause, or repeated prompt in half $half."
    }
}
$events = [regex]::Matches($timing, '(?m)^PRINT\|[^\r\n]*\|ms=(\d+)\|text=(?:Automatic|Selected) pass to Starter [12]\.\r?\nFLUSH_END\|ms=(\d+)')
if ($events.Count -ne 4) { throw 'Expected four paced pass results without a continue prompt.' }
foreach ($event in $events) {
    $gap = ([long]$event.Groups[2].Value - [long]$event.Groups[1].Value + 86400000) % 86400000
    if ($gap -lt 180) { throw "Pass result was followed by the next decision after only $gap ms." }
}
Write-Output 'Pass narration passed for automatic and selected recipients in both halves.'
