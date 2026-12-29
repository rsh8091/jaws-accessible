param(
    [string]$Executable = (Join-Path $PSScriptRoot '..\bin\HELLO.exe'),
    [switch]$Listen
)

$ErrorActionPreference = 'Stop'
$executablePath = (Resolve-Path -LiteralPath $Executable).Path
# Keep the fixture HTML separate from the player's most recent box score.
$results = New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot ('..\dist\boxscore-tests-' + [guid]::NewGuid().ToString('N')))
function Invoke-BoxscoreFixture([scriptblock]$Run) {
    $previous = $env:COURTSIDE_BOXSCORE_TEST_DIR
    $report = Join-Path (Split-Path -Parent $executablePath) 'accessible-boxscore.html'
    $guard = $null
    try {
        if (Test-Path -LiteralPath $report) {
            $guard = [IO.File]::OpenRead($report)
        }
        $env:COURTSIDE_BOXSCORE_TEST_DIR = $results.FullName
        & $Run
        if ($LASTEXITCODE -ne 0) { throw "Box score fixture exited with code $LASTEXITCODE." }
    }
    finally {
        $env:COURTSIDE_BOXSCORE_TEST_DIR = $previous
        if ($guard) { $guard.Dispose() }
    }
}
if ($Listen) {
    Invoke-BoxscoreFixture {
        Write-Output 'Practice game. Press Enter after the final score, then choose 4 for the HTML box score.'
        Write-Output 'Alt+Tab back to Courtside and press Enter. Listen for all five choices. Enter repeats them.'
        Write-Output 'Choice 5 ends the practice without saving. Choose 4 at the main menu to exit.'
        & $executablePath --accessible --accessible-boxscore-test --boxscore-scheduled
    }
    return
}
$transcript = Invoke-BoxscoreFixture {
    & $executablePath --accessible --accessible-boxscore-test --accessible-boxscore-transition-test 2>&1 | Out-String
}

$expectedText = @(
    'Accessible box score test mode.',
    'Automated accessible box score validation.',
    'SYRACUSE defeated DUKE, 78 to 72.',
    'DUKE team totals.',
    'Field goals:',
    'Combined player minutes:',
    'J. Blakes.',
    'D. Lively.',
    'Did not play.',
    'You have completed the visiting team player box score for DUKE.',
    'Moving to the home team player box score for SYRACUSE.',
    'B. EDELIN.',
    'You have completed the home team player box score for SYRACUSE.',
    'SYRACUSE team totals.',
    'SYRACUSE players.',
    'Exiting Courtside College Basketball.'
)

foreach ($expected in $expectedText) {
    if (-not $transcript.Contains($expected)) {
        throw "Accessible box score transcript did not contain: $expected`n$transcript"
    }
}

$menuInput = @('continue', '2', '5', '3', '5', '', '5', '4')
$menuTranscript = Invoke-BoxscoreFixture {
    $menuInput | & $executablePath --accessible --accessible-boxscore-test 2>&1 | Out-String
}

if (-not $menuTranscript.Contains('Box score test complete. Returning to the accessible main menu.')) {
    throw "Interactive box score test did not return to the accessible main menu.`n$menuTranscript"
}

if (-not $menuTranscript.Contains('Main menu')) {
    throw "Accessible main menu was not shown after the box score test.`n$menuTranscript"
}

function Assert-PostgameMenus([string]$Transcript, [string]$LastChoice, [int]$Count) {
    $menus = [regex]::Split($Transcript, 'Postgame options\.')
    if ($menus.Count -ne $Count + 1) {
        throw "Expected $Count postgame menus, found $($menus.Count - 1)."
    }
    if ($Transcript -match 'Enter a choice from 1 through 5\.|\f\s*Postgame options\.') {
        throw 'Postgame return cleared the screen or rejected the repeat request.'
    }
    foreach ($menu in $menus[1..$Count]) {
        $offset = 0
        foreach ($phrase in @('1. Hear the game summary.', '2. Hear the visiting team box score.',
            '3. Hear the home team box score.', '4. Create the HTML box score and open the folder containing it.',
            $LastChoice, 'Enter choice, or press Enter to repeat postgame options:')) {
            $index = $menu.IndexOf($phrase, $offset, [StringComparison]::Ordinal)
            if ($index -lt 0) { throw "Postgame menu missing or out of order: $phrase" }
            $offset = $index + $phrase.Length
        }
    }
}
Assert-PostgameMenus $menuTranscript '5. Return to the main menu.' 4
if ($menuTranscript -notmatch '(?s)DUKE box score\..*Postgame options\..*SYRACUSE box score\..*Postgame options\.') {
    throw 'Expected to return from both team box scores.'
}

# Run option 4 without opening Explorer. Return, repeat, and choose the save path.
$htmlPath = Join-Path $results.FullName 'accessible-boxscore.html'
$scheduled = Invoke-BoxscoreFixture {
    @('', '4', '', '', '5', '4') | & $executablePath --accessible --accessible-test --accessible-boxscore-test --boxscore-scheduled 2>&1 | Out-String
}
if ($scheduled -notmatch '(?s)The accessible HTML box score has been created\..*Press Enter to hear postgame options:.*Postgame options\..*Box score test complete\.' -or
    !(Test-Path -LiteralPath $htmlPath)) {
    throw 'HTML box score did not return to postgame options.'
}
Assert-PostgameMenus $scheduled '5. Continue to save the schedule result.' 3

$htmlTranscript = Invoke-BoxscoreFixture {
    & $executablePath --accessible --accessible-boxscore-test --accessible-boxscore-html-test 2>&1 | Out-String
}

if (-not (Test-Path -LiteralPath $htmlPath)) {
    throw "Accessible HTML box score was not created.`n$htmlTranscript"
}

$html = Get-Content -LiteralPath $htmlPath -Raw
$expectedHtml = @(
    '<html lang="en">',
    '<h1>Courtside College Basketball box score</h1>',
    '<h2 id="summary-heading">Game summary</h2>',
    '<table aria-describedby="table-help">',
    '<caption>DUKE player and team statistics</caption>',
    '<caption>SYRACUSE player and team statistics</caption>',
    '<th scope="col">Player</th>',
    '<th scope="row">J. ROACH</th>',
    '<th scope="row">Team totals</th>',
    '<td>DNP</td>'
)

foreach ($expected in $expectedHtml) {
    if (-not $html.Contains($expected)) {
        throw "Accessible HTML box score did not contain: $expected"
    }
}

Write-Output 'Accessible spoken box score test passed.'
