# Courtside accessibility project handoff

Updated December 12, 2026. Read this file and `AGENTS.md` before continuing.

## Where we are

This is the accessible Courtside College Basketball project, based on Jason's
LHG CollegeBB. The user tests with JAWS and prefers clear numbered menus, concise
instructions, and pauses that allow announcements to finish.

- Our repository: https://github.com/rsh8091/jaws-accessible
- Upstream: https://github.com/jleonard2099/LHG_CollegeBB
- Active development branch: **`play-season`**. Continue season work here.
- Latest implementation commit: **`4c30a9c`**, "Save cumulative season statistics
  with scheduled game results", pushed to `origin/play-season` December 12.
- `main` contains the released accessible version 1.0 (`f931a5a`). Season work
  has not been merged into main or released.
- Primary development chat: "Identify current project",
  ID `01a0e8bb-0805-7752-a4ed-103abf94f9dc`. This handoff is intended to make
  continuing possible without that chat.

On a fresh clone:

```powershell
git clone https://github.com/rsh8091/jaws-accessible.git
Set-Location jaws-accessible
git switch play-season
git status --short --branch
```

For an existing checkout, inspect its status before switching branches or pulling;
preserve local files. Fetch origin and use a fast-forward pull when appropriate.
The handoff document may be in a later commit than the implementation above.

## Preserve these files when moving computers

**A Git clone alone does not include the user's saved season, installed team
data, compiler, or built executable.** Download fresh official team and schedule
data from Jason as described below. Copy personal saves separately.

- `bin/Schedules/`: copy the whole directory, including extracted schedules and
  every accompanying `.stats` directory.
- Active user schedule: `bin/Schedules/Syracuse-2010-289.SCD` and the entire
  `bin/Schedules/Syracuse-2010-289.SCD.stats/` directory. Keep them together.
- `bin/BASK.*` and `bin/COLBBTMS.*`: installed season/team data, ignored by Git;
  these can be downloaded fresh from Jason rather than copied.
- `bin/DEFAULT`: personal settings; tracked, but intentionally locally modified
  and excluded from the feature commit.
- `bin/FOLDERS.CFG`: local path configuration, ignored by Git. Check for paths
  pointing to the old machine and adjust them before use.
- `bin/HELLO.exe`: current tested executable, ignored by Git.
- `.tools/qb64pe/`: the full local compiler installation, ignored by Git.
- Copy any personally wanted boxscores or other local exports as well.

The user wants a fresh Codex installation, without carrying over old Codex
configuration problems. Prefer a fresh clone plus selected personal game files.
Do not copy the old user-level `.codex` directory, plugins, settings, or caches.
`AGENTS.md` and this handoff are tracked and arrive with the clone on `play-season`.
Verify the personal files arrived before removing the old copy.
Do not use `git clean` or reset local data to make the
working tree look clean. At handoff, the remaining local changes were
`bin/DEFAULT` and untracked `bin/Schedules/`; these are intentional user data.
Do not publish them in a code commit.

## Install fresh season data from Jason

Official source: [Jason's v5.26 release](https://github.com/jleonard2099/LHG_CollegeBB/releases/tag/v5.26).
The following asset names were verified on December 12, 2026. This is the data
version used by our current installation and tests, not a claim that it is the
latest upstream release.

1. From the repository root, run the existing team-data installer:

   ```powershell
   .\scripts\install-team-data.ps1
   ```

   It downloads `NCAA_Teams_thru2025.zip` from that release, caches it in `.tools`,
   and installs matching `BASK.*` and `COLBBTMS.*` files into `bin`.
   [Direct team-data download](https://github.com/jleonard2099/LHG_CollegeBB/releases/download/v5.26/NCAA_Teams_thru2025.zip).

2. Download [NCAA_Schedules_thru2025.zip](https://github.com/jleonard2099/LHG_CollegeBB/releases/download/v5.26/NCAA_Schedules_thru2025.zip)
   from the same release. Extract into a separate staging folder first and inspect
   its directory layout. Place the supplied schedule files under `bin/Schedules/`,
   avoiding an accidental extra nested `Schedules` directory. The team-data
   installer does not install schedules; a release installer option is still
   pending in issue 11.

3. Restore the user's extracted `Syracuse-2010-289.SCD` and its entire matching
   `.stats` directory from the old machine. Official downloads cannot restore
   personal game results or accumulated statistics. Do not overwrite these
   personal files with an official historical schedule or reset their scores.

4. Check the game's configured schedule location and correct any old absolute
   paths in `bin/FOLDERS.CFG`. Confirm the picker opens the intended schedule
   directory and the needed seasons, including 2010 and 2025, load successfully.

Use the official data assets; do not replace our accessible executable with the
upstream Windows game package. The compiler can also be installed fresh; the
build script expects `.tools/qb64pe/qb64pe.exe` unless given a compiler path.

## Completed season functionality

1. Accessible schedule selection, paged review, and individual game details.
2. Extraction of one team's schedule from a season schedule.
3. Playing one scheduled game through the existing simulator, including human
   control choices comparable to single-game play.
4. Saving completed game results to the schedule; unfinished games are not saved.
5. Reset Scores: mark the schedule unplayed, with explicit confirmation.
6. Playing a selected range, skipping completed games, saving each completed
   game, and choosing whether to continue or stop.
7. Saving both teams' cumulative season statistics and game histories alongside
   the schedule, with failure/retry protection and matching checkpoints.
8. Updated Accessibility Help and automated regression coverage for this work.

Main menu: 1 single game, 2 Accessibility Help, 3 Schedules, 4 Exit.
The Schedules submenu preserves upstream numbers: 2 Play/Edit, 3 Extract Team.
Within schedule navigation, 5 resets scores and 6 plays a range. Individual
unplayed game details offer 4 to play that game.

A selected range lasts only for the running session. After closing the game,
reopen the saved schedule and select a range again; completed games are skipped.
An unfinished or unsaved game must be played again.

## How statistics persistence works

`src/AccessibleSeasonStats.bm` is the new adapter. It uses upstream's
`COMPILESTATFILES` routine and file formats, preserving simulation calculations.
The only new change in `src/HELLO.BAS` for this feature suppresses the graphical
saving display when the accessible adapter calls that routine.

Each schedule has its own `<filename>.SCD.stats/` directory. Numbered checkpoint
folders contain upstream team totals/history files, a `FILES` manifest,
`BEFORE.SCD`, `RESULT.SCD`, and a `READY` marker. The latest complete checkpoint
whose result exactly matches the current schedule supplies the next totals.
Do not delete or renumber individual checkpoint folders.

Saving locks and verifies the schedule, stages both teams' statistics, and then
writes the updated schedule. Failed or interrupted saves must not double-count
games on retry. Reset Scores starts fresh statistics but retains old checkpoints.
Externally edited schedules, conflicting rosters, missing checkpoint files, and
upstream's 100-game per-team history limit are checked before extending totals.
Partial schedule writes have best-effort rollback, not a guarantee against every
possible operating-system or disk failure.

Games saved before statistics support retain their scores, but detailed player
statistics cannot be reconstructed from those scores. Existing schedules can
continue; statistics accumulate for games saved with the new feature.

## Testing and current build

The final statistics build passed these suites during implementation:

- `scripts/test-accessible-season-stats.py`: 8 cases covering persistence,
  filesystem failure/retry, interrupted saves, new opponents, reset/replay,
  roster mismatch, capacity, missing manifest, and external schedule changes.
- `scripts/test-accessible-schedule-range.ps1`: 13 cases, including statistics
  counts and agreement between player, team, and history scoring totals.
- `scripts/test-accessible-scheduled-play.ps1`: 18 cases.
- `scripts/test-accessible-menu.ps1`
- `scripts/test-accessible-schedules.ps1`
- `scripts/test-accessible-human-vs-computer.ps1`

The user manually tested schedule extraction/review, scheduled human play,
range play, and saving. We verified a saved Syracuse–Seton Hall game: Syracuse
72, Seton Hall 58, with one game in both teams' statistics and matching totals.
Further games may have been played since that inspection; inspect the copied
files rather than assuming the season still has only that statistics checkpoint.
Manual confirmation of continued accumulation across another game remains useful.

On December 12, the executable hash matched the previously tested build. The
regressions were not rerun that day; staged whitespace checks passed after
removing a trailing blank line. No functional code changed during the commit.

Tested `bin/HELLO.exe` SHA256:
`E171DC7B2DDC43022D96C7A6010177B198C541C9BB19FB7510EED5417E24A9BD`

Build from the repository root with PowerShell:

```powershell
.\scripts\build.ps1
```

Default compiler: `.tools/qb64pe/qb64pe.exe`. Always build to `bin/HELLO.exe`.
Never create another executable for testing. If it is locked, identify the
process; only stop stale automated tests. Wait for the user to close an
interactive game before rebuilding. Builds can take several minutes.

Run PowerShell regression scripts from the repository root. The statistics test
requires a real Python 3 interpreter; the old machine's Microsoft Store `python`
alias did not work, so we used Codex's bundled Python. Discover its location on
the new machine rather than hardcoding an old WindowsApps path. Schedule tests
use generated `dist/` fixtures, not the user's schedule, and require team data
including the 2025 season.

Launch interactively from `bin` so runtime files resolve correctly:

```powershell
Set-Location bin
.\HELLO.exe --accessible
```

## What to do next

1. Verify the new machine has the branch, compiler/runtime data, saved schedule,
   and complete statistics directory. Confirm build/launch and relevant tests.
2. Next planned feature: **accessible team-statistics reports** for the saved
   season. Statistics persistence is implemented; report menus are not.
3. Trace upstream reporting in `src/LOOKY.BAS` and the statistics readers in
   `src/FileTeamSelection.bm`. Propose a small testable numbered-menu flow with
   concise, paced output for team totals and player statistics. Discuss the
   user-facing flow with the user before expanding the scope.
4. Later work can cover conference standings and leaders; consult upstream
   `src/COMPCON.BAS`. These are not implemented by the statistics-save feature.

Keep the existing design agreement: accessible interaction around upstream
behavior, minimal changes to main simulator files, and no unrequested simulator
changes. Use the existing accessibility modules. Keep Exit the last numbered
main-menu choice, insert any new main-menu feature immediately before it, and
update help/tests. Explain changed controls in Accessibility Help; numbered
choices are primary and typed commands optional. Long output needs a deliberate
continue/pause step for screen-reader users.

Useful implementation files: `src/AccessibleSchedules.bm`,
`src/AccessibleScheduledPlay.bm`, `src/AccessibleScheduleRange.bm`,
`src/AccessibleSeasonStats.bm`, and `src/AccessibleMode.bi` / `.bm`.
See `doc/accessible-schedule-review.md` for detailed behavior and testing notes.

## Open follow-ups

- Release packaging should offer schedule downloads, similar to team downloads:
  https://github.com/rsh8091/jaws-accessible/issues/11
- An upstream schedule-data duplicate was confirmed: `NCAA 2009-10.SCD`
  games 745 and 753 represent the same Syracuse–North Carolina game on November
  20, 2009, with reversed teams/scores (87–71 / 71–87). The extracted Syracuse
  schedule also contains the duplicate. The user authorized reporting this;
  posting was blocked by GitHub access/sign-in, so do not assume an upstream
  issue was created. Check before filing a duplicate. Do not silently alter
  the user's in-progress schedule.
- Do not merge or package a new release merely because this handoff exists.
  Continue on `play-season` and arrange user testing of the next feature.
