Declare Function IsAccessibleMode% Static
Declare Function IsAccessibleTestMode% Static
Declare Function IsAccessibleHalftimeTestMode% Static
Declare Function IsAccessibleComputerSubsTestMode% Static
Declare Function IsAccessibleFoulOutSubsTestMode% Static
Declare Function IsAccessiblePlaySafeTestMode% Static
Declare Function IsAccessibleBoxscoreTestMode% Static
Declare Function IsAccessibleBoxscoreTransitionTestMode% Static
Declare Function IsAccessibleBoxscoreHtmlTestMode% Static
Declare Function IsAccessibleOvertimeTestMode% Static
Declare Function IsAccessibleIntentionalFoulTestMode% Static
Declare Function IsAccessibleJawsIntentionalFoulTestMode% Static
Declare Function IsAccessibleJawsOvertimeTestMode% Static
Declare Function IsAccessibleStrategyOwnershipTestMode% Static
Declare Function IsAccessibleTurnoverDiagnosticMode% Static
Declare Function IsAccessibleNarrationDiagnosticMode% Static
Declare Function AccessibleComputerControlsTeam% (teamIdx) Static
Declare Function AccessibleRunStrategyOwnershipTest% () Static
Declare Sub AccessibleResetPeriodDefense ()
Declare Sub AccessibleResetTurnoverDiagnostic ()
Declare Sub AccessibleRecordTurnoverCheck (teamIdx, threshold, passNumber)
Declare Sub AccessibleRecordTurnover (teamIdx, reasonCode)
Declare Sub AccessiblePrintTurnoverDiagnostic ()
Declare Function AccessibleHtml$ (value$) Static
Declare Function AccessibleReadCommand$ (promptText$) Static
Declare Sub AccessibleCoachingPause ()
Declare Function AccessibleCoachingCommand$ (promptText$) Static
Declare Sub AccessibleMainMenu ()
Declare Sub AccessibleShowHelp ()
Dim Shared accessibleScheduleReading%, accessibleScheduleReadFailed%
Dim Shared accessibleScheduleReturnMain
Dim Shared accessibleScheduleRangeActive%
Dim Shared accessibleCompilingStats%
Declare Function AccessibleStatsRead$ (path$)
Declare Function AccessibleStatsWrite% (path$, bytes$)
Declare Function AccessibleStatsSnapshot$ (filePath$, contents$)
Declare Function AccessibleStageStats$ (filePath$, before$, after$, resetStats%)
Declare Function AccessibleCommitSchedule% (filePath$, contents$, updated$, resetStats%)
Declare Function AccessibleStatsValid% (folder$, teamIdx)
Declare Sub AccessiblePlayScheduleRange (filePath$, contents$)
Dim Shared accessibleScheduledGame%, accessibleScheduledComplete%, accessibleScheduledRecord$
Declare Sub AccessiblePlayScheduledGame (filePath$, contents$, gameNumber)
Declare Sub AccessibleApplyScheduledRules ()
Declare Function AccessibleSaveScheduledResult% (filePath$, contents$, gameNumber) Static
Declare Sub AccessibleScheduleMenu ()
Declare Sub AccessibleResetSchedule (filePath$, contents$)
Declare Sub AccessibleExtractTeamSchedule ()
Declare Function AccessibleScheduleSavePath$ (suggestedName$) Static
Declare Sub AccessibleReviewSchedule (filePath$)
Declare Sub AccessiblePrintScheduleGame (contents$, gameNumber)
Declare Sub AccessibleReviewScheduleGame (filePath$, contents$, selectedGame)
Declare Function AccessibleScheduleBytes$ (filePath$, byteOffset&, byteCount&) Static
Declare Function AccessibleScheduleTeam$ (season$, teamNumber) Static
Declare Function AccessiblePickSchedule$ () Static
$If WIN Then
    Declare Library "./AccessibleScheduleDialog"
        Function OpenScheduleDialog& Alias "openScheduleDialog" (folder As String, resultPath As String, Byval capacity As Long)
    End Declare
$End If
Declare Sub AccessibleSingleGameSetup ()
Declare Function AccessibleChooseTeam% (roleName$, yearNumber$, chosenIdx, teamName$) Static
Declare Function AccessibleLoadTeams% (yearNumber$) Static
Declare Function AccessibleTeamDisplay$ (teamName$) Static
Declare Function AccessibleTeamSearchKey$ (teamName$) Static
Declare Function AccessibleConfigureGame% (setupStep) Static
Declare Function AccessibleSetupPrevious% (setupStep) Static
Declare Function AccessibleSetupComputer% (gameIdx) Static
Declare Sub AccessibleSetupNavigation (backLabel$)
Declare Sub AccessibleSetupSummary ()
Declare Function AccessiblePrepareMatchup% (visitorYear$, homeYear$, visitorIdx, homeIdx) Static
Declare Sub AccessibleShowLoadedTeam (gameIdx, roleName$)
Declare Function AccessibleChooseLineup% (gameIdx, roleName$, computerControlled) Static
Declare Function AccessibleChooseOffense% (gameIdx) Static
Declare Function AccessibleChooseDefense% (gameIdx) Static
Declare Sub AccessibleAutoLineup (gameIdx)
Declare Sub AccessiblePrintLineup (gameIdx, roleName$)
Declare Sub AccessibleRunGame ()
Declare Function AccessiblePrepareJawsIntentionalFoulTest% () Static
Declare Sub AccessiblePrepareJawsOvertimeTest ()
Declare Function AccessibleReadPassChoice% (teamIdx) Static
Declare Function AccessibleReadDefenderChoice% (teamIdx) Static
Declare Function AccessibleReadStrategicFoulChoice% (defendingTeam) Static
Declare Function AccessibleReadPlayChoice% (teamIdx) Static
Declare Sub AccessiblePrintGameStatus ()
Declare Sub AccessiblePrintGameClock ()
Declare Sub AccessibleReviewStatus (clockOnly)
Declare Sub AccessiblePrintLineupCondition (teamIdx)
Declare Sub AccessibleQueuePbp (teamIdx, eventText$)
Declare Sub AccessibleFlushPbp ()
Declare Sub AccessiblePrintQueuedPbp (waitForContinue)
Declare Sub AccessibleStartNarrationDiagnostic ()
Declare Sub AccessibleStopNarrationDiagnostic ()
Declare Sub AccessibleDeadBallMenu (humanTeam, userTakeTO)
Declare Function AccessibleSubstitutionMenu% (humanTeam, returnContext)
Declare Sub AccessibleHalftimeSubstitution ()
Declare Sub AccessibleReplaceFouledOutPlayer (humanTeam, fouledSlot)
Declare Sub AccessibleDefPlaySafeNormal (teamIdx)
Declare Function AccessibleHalftimeMenu% Static
Declare Sub AccessibleHalftimeStrategy (defenseChoice)
Declare Function AccessibleOvertimeMenu% (overtimeNumber)
Declare Sub AccessiblePrintHalftimeSummary ()
Declare Sub AccessiblePrintRegulationSummary ()
Declare Sub AccessiblePrintOvertimeTransition (overtimeNumber)
Declare Sub AccessiblePostgameMenu ()
Declare Sub AccessiblePrintGameSummary ()
Declare Sub AccessibleTeamBoxscoreMenu (teamIdx)
Declare Sub AccessiblePrintTeamTotals (teamIdx)
Declare Sub AccessiblePrintPlayerList (teamIdx)
Declare Sub AccessiblePlayerBoxscoreMenu (teamIdx)
Declare Sub AccessiblePrintPlayerStats (teamIdx, playerIdx)
Declare Sub AccessibleLoadBoxscoreFixture ()
Declare Sub AccessibleWriteHtmlBoxscore (htmlPath$)
Declare Sub AccessibleWriteHtmlTeamTable (htmlFile, teamIdx)
Declare Sub AccessibleOpenHtmlBoxscore ()
Declare Function AccessiblePlayerPosition$ (gameIdx, playerIdx) Static
Declare Function AccessibleLineupRole$ (slot) Static
Declare Function AccessiblePlayerMatchesRole% (gameIdx, playerIdx, slot) Static
