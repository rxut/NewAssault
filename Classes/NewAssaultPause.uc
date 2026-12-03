// Team pauses, after League Assault's pauser. A player asks with "mutate pause". After a short
// warning the game pauses and the asking team's pause time runs down. That team resumes with
// "mutate cancelpause", or the game resumes once its time is used up. An admin can cancel any pause.
// IG+ (and UTPure) count down 5 seconds by themselves after any pause, so the resume here only
// counts down when nothing else will.
class NewAssaultPause extends Info;

var NewAssault G;
var int Phase;           // 0 none, 1 warning, 2 paused, 3 resuming
var int Team;            // the team that asked
var int Count;
var string PauserName;

const PHASE_NONE = 0;
const PHASE_WARNING = 1;
const PHASE_PAUSED = 2;
const PHASE_RESUMING = 3;

function Request(PlayerPawn P)
{
	if (G == None || P == None || P.PlayerReplicationInfo == None || P.PlayerReplicationInfo.Team > 1)
		return;
	if (G.IsPreMatch() || G.bGameEnded) {
		P.ClientMessage("Pauses are only possible during the match.");
		return;
	}
	if (Phase != PHASE_NONE || Level.Pauser != "") {
		P.ClientMessage("The game is already pausing or paused.");
		return;
	}
	Team = P.PlayerReplicationInfo.Team;
	if (G.PauseTimeLeft[Team] <= 0) {
		P.ClientMessage(G.Teams[Team].TeamName@"has no pause time left.");
		return;
	}
	Phase = PHASE_WARNING;
	Count = Max(1, G.PauseWarningTime);
	PauserName = G.Teams[Team].TeamName@"pause";
	BroadcastMessage(P.PlayerReplicationInfo.PlayerName@"asked for a pause. The game pauses in"@Count@"seconds.", true);
	ShowWarning();
	SetTimer(Level.TimeDilation, true);
}

function Cancel(PlayerPawn P)
{
	local bool bAdmin;

	if (P == None || P.PlayerReplicationInfo == None)
		return;
	bAdmin = P.PlayerReplicationInfo.bAdmin;
	if (Phase == PHASE_NONE || Phase == PHASE_RESUMING)
		return;
	if (bAdmin == false && P.PlayerReplicationInfo.Team != Team) {
		P.ClientMessage("Only"@G.Teams[Team].TeamName@"or an admin can end this pause.");
		return;
	}
	if (Phase == PHASE_WARNING) {
		BroadcastMessage(P.PlayerReplicationInfo.PlayerName@"cancelled the pause.", true);
		EndPause();
		return;
	}
	BroadcastMessage(P.PlayerReplicationInfo.PlayerName@"ended the pause.", true);
	Resume();
}

function Timer()
{
	switch (Phase) {
	case PHASE_WARNING:
		if (Level.Pauser != "" || G.bGameEnded) {
			EndPause();
			return;
		}
		if (--Count > 0) {
			ShowWarning();
			return;
		}
		Phase = PHASE_PAUSED;
		Level.Pauser = PauserName;
		BroadcastMessage("Game paused by"@G.Teams[Team].TeamName$". Type 'mutate cancelpause' to resume.", true);
		ShowPaused();
		break;
	case PHASE_PAUSED:
		// Someone else (an admin) ended the pause.
		if (Level.Pauser == "") {
			EndPause();
			return;
		}
		G.PauseTimeLeft[Team] = Max(0, G.PauseTimeLeft[Team] - 1);
		if (G.PauseTimeLeft[Team] <= 0) {
			BroadcastMessage(G.Teams[Team].TeamName@"used up its pause time.", true);
			Resume();
			return;
		}
		ShowPaused();
		break;
	case PHASE_RESUMING:
		if (Level.Pauser == "") {
			EndPause();
			return;
		}
		if (--Count > 0) {
			ShowProgress("Game resumes in"@Count$"...", "", "");
			return;
		}
		Level.Pauser = "";
		EndPause();
		break;
	}
}

function Resume()
{
	G.SavePauseTime();
	if (OtherCountdown()) {
		// IG+ pauses again for its own countdown as soon as this pause clears.
		Level.Pauser = "";
		EndPause();
		return;
	}
	Phase = PHASE_RESUMING;
	Count = 5;
	ShowProgress("Game resumes in"@Count$"...", "", "");
}

// True when IG+'s auto pause watches this pause and counts down once it ends.
function bool OtherCountdown()
{
	local Info I;

	foreach AllActors(class'Info', I)
		if (I.IsA('PureAutoPause') && I.GetStateName() == 'PausedGame')
			return true;
	return false;
}

function EndPause()
{
	if (Phase == PHASE_PAUSED || Phase == PHASE_RESUMING)
		G.SavePauseTime();
	Phase = PHASE_NONE;
	SetTimer(0, false);
	ShowProgress("", "", "");
}

function ShowWarning()
{
	ShowProgress("Pausing in"@Count$"...", G.Teams[Team].TeamName$": 'mutate cancelpause' cancels it.", "");
}

function ShowPaused()
{
	ShowProgress("Game paused by"@G.Teams[Team].TeamName,
		G.Teams[0].TeamName@"pause time left:"@NiceTime(G.PauseTimeLeft[0])$","@G.Teams[1].TeamName$":"@NiceTime(G.PauseTimeLeft[1]),
		G.Teams[Team].TeamName$": 'mutate cancelpause' resumes the game.");
}

function string NiceTime(int Seconds)
{
	local int M, S;

	M = Seconds / 60;
	S = Seconds - M * 60;
	if (S < 10)
		return M$":0"$S;
	return M$":"$S;
}

function ShowProgress(string A, string B, string C)
{
	local Pawn P;

	for (P = Level.PawnList; P != None; P = P.NextPawn)
		if (PlayerPawn(P) != None) {
			PlayerPawn(P).ClearProgressMessages();
			if (A == "")
				continue;
			PlayerPawn(P).SetProgressTime(10000);
			PlayerPawn(P).SetProgressMessage(A, 0);
			PlayerPawn(P).SetProgressMessage(B, 1);
			PlayerPawn(P).SetProgressMessage(C, 2);
		}
}

defaultproperties
{
	bAlwaysTick=True
	RemoteRole=ROLE_None
}
