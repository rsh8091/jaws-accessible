# Replay four consecutive groups from a computer possession without running the
# simulator. Keep the same heading, three event lines and prompt on every page.
$ErrorActionPreference = 'Stop'
$events = @(
    'PASS TO D.HAND JR'
    "HE'S PRESSURED"
    'D.HAND JR REVERSES THE DRIBBLE'
    "HE'S GUARDED BY J.J.STARLING"
    'D.HAND JR LEANS FORWARD'
    "HE'S OPEN FROM 3-POINT RANGE! 38*"
    'D.HAND JR SHOOTS THE 3-POINTER!'
    "IT'S OFF THE RIM...NO GOOD!"
    'R.McFARLANE HAS THE OFF RB'
    'HE PUTS IT UP AGAIN'
    'IT BOUNCES OFF'
    'OFFENSIVE GOAL TENDING'
)
$modes = @('Clear before each group', 'Clear and pause between lines', 'Keep previous text')
$ratings = @('Everything heard', 'Missed plays', 'Missed prompts', 'Missed both')
$results = @()

function Read-ListeningChoice {
    $answer = [Console]::ReadLine()
    if ($null -eq $answer -or $answer.Trim() -in @('end','99')) { exit 0 }
    return $answer.Trim()
}

[Console]::WriteLine('JAWS listening test. Three rounds repeat the same possession.')
[Console]::WriteLine('Each round has four pages. Expect three play lines and a continue prompt on each page.')
[Console]::WriteLine('Wait for speech to finish, then press Enter once, even if you missed the prompt.')
[Console]::WriteLine('After four pages, rate the round. Type 99 and press Enter at any time to stop.')
foreach ($mode in $modes) {
    [Console]::WriteLine("Round $($results.Count + 1). $mode. Press Enter to start.")
    $null = Read-ListeningChoice
    for ($i = 0; $i -lt $events.Count; $i += 3) {
        if ($mode -ne 'Keep previous text' -and ![Console]::IsOutputRedirected) {
            [Console]::Clear()
        }
        [Console]::WriteLine('Play-by-play: BOSTON COLL.')
        foreach ($line in $events[$i..($i + 2)]) {
            [Console]::WriteLine($line)
            if ($mode -eq 'Clear and pause between lines') { Start-Sleep -Milliseconds 350 }
        }
        [Console]::Write('Press Enter to continue, or type end to finish this segment: ')
        $null = Read-ListeningChoice
    }
    [Console]::WriteLine('Rate this round. Type a number, then press Enter.')
    for ($n = 0; $n -lt $ratings.Count; $n++) {
        [Console]::WriteLine("$n. $($ratings[$n]).")
    }
    do {
        [Console]::Write('Enter 0 through 3: ')
        $rating = Read-ListeningChoice
    } until ($rating -match '^[0-3]$')
    $results += "$mode. $($ratings[[int]$rating])."
}
[Console]::WriteLine('Listening results')
foreach ($result in $results) { [Console]::WriteLine($result) }
