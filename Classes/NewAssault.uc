// Stock Assault plus the gameplay League Assault servers play with.
// Works with any player mod (IG+ included) and needs nothing from it.
// Spawn picking, spawn protection, the loadout, team handling and the map fixes
// follow League Assault (github.com/Sizzl/LeagueAssault, Apache License 2.0).
class NewAssault extends Assault;

var() config bool bNoSuicidePenalties;
var() config bool bStandardise;
var() config bool bTeamBalance;
var() config int TeamBalanceDelay;
var() config float AttackerSpawnProtection;
var() config float DefenderSpawnProtection;
// Protected players don't block others (others walk through them).
var() config bool bProtectedNoBlock;
// Spawn protection for one map, side and spawn stage, overriding the two times above:
// "Map;A|D;Seconds;Tag". "Map*" matches every map starting with Map. Tag is the tag of the
// spawn points of that stage, "*" or empty for all of them. A tagged entry beats an untagged one.
var() config string ProtectionOverrides[64];
// The team that attacks first on the next map, -1 when nobody won. ResetGame applies it.
var config int NextDefender;

// Team pauses: seconds each team may pause, per match (per map outside a match).
var() config int MaxPauseTime;
var() config int PauseWarningTime;
var config int PauseTimeLeft[2];

// Match mode: a match over MatchMaps maps with team names, a running score and team passwords.
var() config string TeamNameRed;
var() config string TeamNameBlue;
var() config int MatchMaps;
var() config bool bScoreInServerName;
var() config private string MatchPasswordRed;
var() config private string MatchPasswordBlue;
var() config private string MatchPasswordSpec;
var config bool bMatchMode;
var config int MapsLeft;
var config int MatchScore[2];
var config string MatchResults;

var NewAssaultPause Pauser;
// The server name from before the match. The score is shown after it while a match runs.
var config string MatchServerName;
// When the match last saved, in minutes. A saved match an hour old has been left.
var config int MatchStamp;
var int EmptySeconds;
var bool bAllowTeamChange;

// Global settings bStandardise changes, put back before anything saves the config.
var bool bSavedHardCore;
var float SavedAirControl, SavedGameSpeed;
var bool bStandardised;

var float TeamChangeTime;
var int UnbalancedSeconds;

// Map objects switched off before the match, with the state to put back at the start.
// A fixed list: 512 is far above what any Assault map holds.
var Actor Frozen[512];
var byte FrozenFlags[512];
var int NumFrozen;
var bool bFreezeChecked;
// Events OpenLockedDoors follows.
var name DoorEvent[128];
var int NumDoorEvents;

// Every objective of the map, done or not, and who completed it, for the extended HUD.
var FortStandard ObjectiveFort[16];
var string ObjectiveName[16];
var string ObjectiveBy[16];
var int NumObjectives;
var bool bListedObjectives;

const FLAG_COLLIDE = 1;
const FLAG_BLOCKACTORS = 2;
const FLAG_BLOCKPLAYERS = 4;
const FLAG_PROJTARGET = 8;
const FLAG_DAMAGETRIGGERED = 16;
const FLAG_ACTIVE = 32;
const FLAG_PASSABLE = 64;

event InitGame(string Options, out string Error)
{
	Super.InitGame(Options, Error);
	BaseMutator.AddMutator(Spawn(class'NewAssaultMutator'));
	// Before the map's actors start up, so player mods swap what the fixes spawn.
	Spawn(class'NewAssaultMapFixes').Apply(self);
}

function PreBeginPlay()
{
	local TeamCannon C;

	Super.PreBeginPlay();

	if (bStandardise) {
		// Hardcore at normal speed, the settings Assault leagues play.
		bSavedHardCore = bHardCoreMode;
		SavedAirControl = AirControl;
		SavedGameSpeed = GameSpeed;
		bStandardised = true;
		bHardCoreMode = true;
		bChallengeMode = false;
		bMultiWeaponStay = true;
		AirControl = 0.35;
		GameSpeed = 1.0;
		Level.TimeDilation = 1.1;
		SetTimer(Level.TimeDilation, true);
		Level.SetupTimer();
	}
	bForceRespawn = true;
	MaxCommanders = 0;

	foreach AllActors(class'TeamCannon', C)
		C.Health = 100;

	Pauser = Spawn(class'NewAssaultPause');
	Pauser.G = self;
	if (bMatchMode == false) {
		PauseTimeLeft[0] = MaxPauseTime;
		PauseTimeLeft[1] = MaxPauseTime;
	}
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	if (bMatchMode && Abs(Minutes() - MatchStamp) > 60) {
		bMatchMode = false;
		RestoreServerName();
		SaveMatch();
		Log("A saved match was over an hour old and has ended", 'NewAssault');
	}
	ShowMatch();
}

function int Minutes()
{
	return ((Level.Year * 12 + Level.Month) * 31 + Level.Day) * 1440 + Level.Hour * 60 + Level.Minute;
}

function Timer()
{
	// First timer runs after every map actor has run its own PostBeginPlay,
	// so nothing resets what the freeze changes.
	if (bFreezeChecked == false) {
		bFreezeChecked = true;
		if (IsPreMatch())
			FreezeMap();
	}
	Super.Timer();
	if (bTeamBalance && bMatchMode == false && IsPreMatch() == false && bGameEnded == false)
		BalanceTeams();

	// A match nobody plays any more ends, so its passwords can't lock the server.
	ShowScoreInName();
	if (bMatchMode && NumPlayers == 0) {
		if (++EmptySeconds >= 300)
			EndMatch("Match ended: the server was empty for 5 minutes.");
	} else {
		EmptySeconds = 0;
	}
}

// Counts how long the teams have been 2 or more players apart.
function BalanceTeams()
{
	local int Num[2];

	CountTeams(Num);
	if (Abs(Num[0] - Num[1]) < 2)
		UnbalancedSeconds = 0;
	else
		UnbalancedSeconds++;
}

function CountTeams(out int Num[2])
{
	local Pawn P;

	Num[0] = 0;
	Num[1] = 0;
	for (P = Level.PawnList; P != None; P = P.NextPawn)
		if (P.bIsPlayer && P.PlayerReplicationInfo != None && P.IsA('Spectator') == false && P.PlayerReplicationInfo.Team < 2)
			Num[P.PlayerReplicationInfo.Team]++;
}

// Once the teams have been apart for TeamBalanceDelay seconds, the next player of the
// bigger team to die respawns on the other team. Never a player in a fight.
function MoveIfUnbalanced(Pawn Dead)
{
	local int Num[2], Big;

	if (bTeamBalance == false || bMatchMode || UnbalancedSeconds < TeamBalanceDelay || bGameEnded)
		return;
	if (Dead == None || Dead.bIsPlayer == false || Dead.PlayerReplicationInfo == None || Dead.IsA('Spectator'))
		return;
	CountTeams(Num);
	if (Num[1] > Num[0])
		Big = 1;
	if (Num[Big] - Num[1 - Big] < 2 || Dead.PlayerReplicationInfo.Team != Big)
		return;
	bAllowTeamChange = true;
	if (ChangeTeam(Dead, 1 - Big)) {
		BroadcastMessage(Dead.PlayerReplicationInfo.PlayerName@"was moved to"@Teams[1 - Big].TeamName@"to even the teams.", true);
		UnbalancedSeconds = 0;
	}
}

// Part 1 defenders come from CurrentDefender (stock lets the first player to spawn decide).
// Then a random start of the team's side, never the last one used and never an occupied one.
function NavigationPoint FindPlayerStart(Pawn Player, optional byte InTeam, optional string incomingName)
{
	local NavigationPoint N, Last;
	local bool bWasSet;
	local byte Team;

	bWasSet = bDefenseSet;
	if (Defender == None)
		bDefenseSet = true;
	Last = LastStartSpot;
	N = Super.FindPlayerStart(Player, InTeam, incomingName);
	LastStartSpot = Last;
	bDefenseSet = bWasSet;

	if (N == None || Teleporter(N) != None || Defender == None)
		return N;

	if (Player != None && Player.PlayerReplicationInfo != None)
		Team = Player.PlayerReplicationInfo.Team;
	else
		Team = InTeam;
	if (Team == 255)
		return N;
	if (Team > 1)
		Team = 0;
	if (Teams[Team] == Defender)
		return PickStart(0, N);
	return PickStart(1, N);
}

function NavigationPoint PickStart(byte Side, NavigationPoint Fallback)
{
	local NavigationPoint N;
	local NewAssaultPlayerStart M;
	local PlayerStart Best;
	local float BestScore;

	for (N = Level.NavigationPointList; N != None; N = N.NextNavigationPoint)
		RateStart(PlayerStart(N), Side, Best, BestScore);
	// Spawn points a map fix moved (NewAssaultMapFixes.MoveStart) aren't in the map's list.
	foreach AllActors(class'NewAssaultPlayerStart', M)
		RateStart(M, Side, Best, BestScore);
	if (Best == None)
		return Fallback;
	LastStartSpot = Best;
	return Best;
}

function RateStart(PlayerStart S, byte Side, out PlayerStart Best, out float BestScore)
{
	local Pawn P;
	local float Score;

	if (S == None || S.bEnabled == false || S.TeamNumber != Side)
		return;
	Score = 4000.0 * FRand();
	if (S == LastStartSpot)
		Score -= 6000.0;
	for (P = Level.PawnList; P != None; P = P.NextPawn)
		if (P.bIsPlayer && P.Health > 0 && P.IsA('Spectator') == false
			&& VSize(P.Location - S.Location) < S.CollisionRadius + S.CollisionHeight)
			Score -= 1000000.0;
	if (Best == None || Score > BestScore) {
		Best = S;
		BestScore = Score;
	}
}

// Hammer and two Enforcers, the second one bringing the ammo,
// and League Assault's console commands (NewAssaultCommands).
function AddDefaultInventory(Pawn P)
{
	local Inventory Inv;
	local Enforcer E, Second;

	if (PlayerPawn(P) != None && P.FindInventoryType(class'NewAssaultCommands') == None)
		Spawn(class'NewAssaultCommands', P).GiveTo(P);
	Super.AddDefaultInventory(P);

	for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory)
		if (Inv.IsA('Enforcer')) {
			E = Enforcer(Inv);
			break;
		}
	if (E == None || E.SlaveEnforcer != None)
		return;

	if (E.AmmoType != None)
		E.AmmoType.UseAmmo(28);
	Second = Spawn(E.Class, P);
	if (Second != None) {
		P.Inventory.HandlePickupQuery(Second);
		Second.Destroy();
	}
}

// Shots still in flight go when their shooter switches teams.
// During a match players keep the team they joined.
function bool ChangeTeam(Pawn Other, int NewTeam)
{
	local Projectile Proj;
	local bool bAllowed;

	bAllowed = bAllowTeamChange;
	bAllowTeamChange = false;
	if (bMatchMode && bAllowed == false && Other.PlayerReplicationInfo != None
		&& Other.PlayerReplicationInfo.Team < 2 && NewTeam != Other.PlayerReplicationInfo.Team) {
		if (PlayerPawn(Other) != None)
			PlayerPawn(Other).ClientMessage("Match in progress: team changes are off.");
		return false;
	}

	foreach AllActors(class'Projectile', Proj)
		if (Proj.Owner == Other || Proj.Instigator == Other)
			Proj.Destroy();
	return Super.ChangeTeam(Other, NewTeam);
}

// "mutate changeteams": attackers to defenders and back, at most once every 2 seconds on the server.
function SwitchSides(PlayerPawn P)
{
	if (P == None || P.PlayerReplicationInfo == None || P.PlayerReplicationInfo.Team > 1 || Level.TimeSeconds < TeamChangeTime)
		return;
	TeamChangeTime = Level.TimeSeconds + 2;
	P.ChangeTeam(1 - P.PlayerReplicationInfo.Team);
}

function RestartGame()
{
	if (bDontRestart == false && bGameEnded && EndTime <= Level.TimeSeconds && bStandardised) {
		bHardCoreMode = bSavedHardCore;
		AirControl = SavedAirControl;
		GameSpeed = SavedGameSpeed;
	}
	Super.RestartGame();
}

// The map result is known here, at the end of part 2. RestartGame doesn't run when a map
// vote ends the map, so anything that must reach the next map is saved here.
function bool SetEndCams(string Reason)
{
	local bool bResult;

	bResult = Super.SetEndCams(Reason);
	if (bDefenseSet)
		MapEnded(MapWinner());
	return bResult;
}

function int MapWinner()
{
	if (bAssaultWon)
		return Attacker.TeamIndex;
	if (bTiePartOne == false)
		return Defender.TeamIndex;
	return -1;
}

function MapEnded(int Winner)
{
	// The winner of the map attacks first on the next one.
	if (Winner >= 0)
		NextDefender = 1 - Winner;
	else
		NextDefender = -1;

	if (bMatchMode) {
		if (Winner >= 0) {
			MatchScore[Winner]++;
			MatchResults = MatchResults $ Left(string(Level), InStr(string(Level), ".")) @ Teams[Winner].TeamName $ ", ";
		} else {
			MatchResults = MatchResults $ Left(string(Level), InStr(string(Level), ".")) @ "tie, ";
		}
		MapsLeft--;
		if (MapsLeft <= 0) {
			bMatchMode = false;
			RestoreServerName();
			BroadcastMessage("Match over:"@ScoreLine()$".", true);
		} else {
			BroadcastMessage(ScoreLine()$","@MapsLeft@"map(s) left.", true);
		}
		ShowMatch();
	}
	SaveMatch();
}

// Writes what must reach the next map. Only NewAssault's own values change in the config,
// so the settings bStandardise changes for this map are never saved.
function SaveMatch()
{
	Default.NextDefender = NextDefender;
	Default.bMatchMode = bMatchMode;
	Default.MapsLeft = MapsLeft;
	Default.MatchScore[0] = MatchScore[0];
	Default.MatchScore[1] = MatchScore[1];
	Default.MatchResults = MatchResults;
	Default.PauseTimeLeft[0] = PauseTimeLeft[0];
	Default.PauseTimeLeft[1] = PauseTimeLeft[1];
	Default.TeamNameRed = TeamNameRed;
	Default.TeamNameBlue = TeamNameBlue;
	Default.MatchMaps = MatchMaps;
	Default.MatchPasswordRed = MatchPasswordRed;
	Default.MatchPasswordBlue = MatchPasswordBlue;
	Default.MatchPasswordSpec = MatchPasswordSpec;
	Default.MatchServerName = MatchServerName;
	MatchStamp = Minutes();
	Default.MatchStamp = MatchStamp;
	StaticSaveConfig();
}

// Pause time left only carries over to the next map during a match.
function SavePauseTime()
{
	if (bMatchMode)
		SaveMatch();
}

function string ScoreLine()
{
	return Teams[0].TeamName@MatchScore[0]@"-"@MatchScore[1]@Teams[1].TeamName;
}

// Team names and the score in the server name, while a match runs.
function ShowMatch()
{
	if (bMatchMode) {
		Teams[0].TeamName = TeamNameRed;
		Teams[1].TeamName = TeamNameBlue;
	} else {
		Teams[0].TeamName = TeamColor[0];
		Teams[1].TeamName = TeamColor[1];
	}
	ShowScoreInName();
}

// Checked every second, since a map vote mutator may set the name after the map starts.
function ShowScoreInName()
{
	if (bMatchMode && bScoreInServerName && MatchServerName != "")
		GameReplicationInfo.ServerName = MatchServerName@"["$ScoreLine()$"]";
}

function RestoreServerName()
{
	if (MatchServerName != "")
		GameReplicationInfo.ServerName = MatchServerName;
	MatchServerName = "";
}

function EndMatch(string Message)
{
	if (bMatchMode == false)
		return;
	bMatchMode = false;
	EmptySeconds = 0;
	BroadcastMessage(Message, true);
	ShowMatch();
	RestoreServerName();
	SaveMatch();
}

// "mutate match ...". Admins run the match, everybody can see the score.
function MatchCommand(PlayerPawn P, string Args)
{
	local string Cmd, Rest;
	local int i;

	if (P == None)
		return;
	Args = TrimSpaces(Args);
	i = InStr(Args, " ");
	if (i < 0) {
		Cmd = Caps(Args);
		Rest = "";
	} else {
		Cmd = Caps(Left(Args, i));
		Rest = TrimSpaces(Mid(Args, i + 1));
	}

	if (Cmd == "" || Cmd == "SCORE") {
		ShowStatus(P);
		return;
	}
	if (P.PlayerReplicationInfo == None || P.PlayerReplicationInfo.bAdmin == false) {
		P.ClientMessage("Only an admin can run a match. Log in with 'adminlogin <password>'.");
		return;
	}

	if (Cmd == "START") {
		if (bMatchMode) {
			P.ClientMessage("A match is already running. 'mutate match end' ends it.");
			return;
		}
		if (bTournament == false || IsPreMatch() == false) {
			P.ClientMessage("A match can only start before the game starts, with tournament mode on.");
			return;
		}
		if (int(Rest) > 0)
			MatchMaps = int(Rest);
		bMatchMode = true;
		MapsLeft = Max(1, MatchMaps);
		MatchScore[0] = 0;
		MatchScore[1] = 0;
		MatchResults = "";
		PauseTimeLeft[0] = MaxPauseTime;
		PauseTimeLeft[1] = MaxPauseTime;
		EmptySeconds = 0;
		MatchServerName = GameReplicationInfo.ServerName;
		ShowMatch();
		SaveMatch();
		BroadcastMessage("Match started:"@TeamNameRed@"vs"@TeamNameBlue$","@MapsLeft@"map(s). Team changes are off.", true);
	} else if (Cmd == "END") {
		EndMatch("The admin ended the match.");
	} else if (Cmd == "VOID") {
		i = TeamFromName(Rest);
		if (bMatchMode == false || i < 0 || MatchScore[i] <= 0) {
			P.ClientMessage("Usage: mutate match void red|blue (takes away that team's last map win).");
			return;
		}
		MatchScore[i]--;
		MapsLeft++;
		ShowMatch();
		SaveMatch();
		BroadcastMessage("A map win of"@Teams[i].TeamName@"was voided:"@ScoreLine()$","@MapsLeft@"map(s) left.", true);
	} else if (Cmd == "NAMES") {
		i = InStr(Rest, " ");
		if (i <= 0) {
			P.ClientMessage("Usage: mutate match names <red name> <blue name>");
			return;
		}
		TeamNameRed = Left(Rest, i);
		TeamNameBlue = TrimSpaces(Mid(Rest, i + 1));
		ShowMatch();
		SaveMatch();
		P.ClientMessage("Team names:"@TeamNameRed@"and"@TeamNameBlue$".");
	} else if (Cmd == "MAPS") {
		if (int(Rest) <= 0) {
			P.ClientMessage("Usage: mutate match maps <number of maps>");
			return;
		}
		MatchMaps = int(Rest);
		SaveMatch();
		P.ClientMessage("A match runs"@MatchMaps@"map(s).");
	} else if (Cmd == "PASSWORD") {
		i = InStr(Rest, " ");
		if (i < 0) {
			Cmd = Caps(Rest);
			Rest = "";
		} else {
			Cmd = Caps(Left(Rest, i));
			Rest = TrimSpaces(Mid(Rest, i + 1));
		}
		if (Cmd == "RED")
			MatchPasswordRed = Rest;
		else if (Cmd == "BLUE")
			MatchPasswordBlue = Rest;
		else if (Cmd == "SPEC")
			MatchPasswordSpec = Rest;
		else {
			P.ClientMessage("Usage: mutate match password red|blue|spec [password] (no password clears it)");
			return;
		}
		SaveMatch();
		P.ClientMessage("Password for"@Cmd@"set.");
	} else {
		P.ClientMessage("mutate match [score|start [maps]|end|void red|blue|names <red> <blue>|maps <n>|password red|blue|spec [pw]]");
	}
}

function ShowStatus(PlayerPawn P)
{
	if (bMatchMode == false) {
		P.ClientMessage("No match running.");
		return;
	}
	P.ClientMessage("Match:"@ScoreLine()$","@MapsLeft@"map(s) left.");
	if (MatchResults != "")
		P.ClientMessage("Maps:"@Left(MatchResults, Len(MatchResults) - 2));
	P.ClientMessage("Pause time left:"@Teams[0].TeamName@PauseTimeLeft[0]$"s,"@Teams[1].TeamName@PauseTimeLeft[1]$"s.");
}

function int TeamFromName(string S)
{
	if (S ~= "red" || S ~= TeamNameRed)
		return 0;
	if (S ~= "blue" || S ~= TeamNameBlue)
		return 1;
	return -1;
}

function string TrimSpaces(string S)
{
	while (Left(S, 1) == " ")
		S = Mid(S, 1);
	while (Right(S, 1) == " ")
		S = Left(S, Len(S) - 1);
	return S;
}

// During a match with team passwords set, the password picks the team.
function bool TeamPasswords()
{
	return bMatchMode && MatchPasswordRed != "" && MatchPasswordBlue != "";
}

// The stock checks run first (a full server, an IP ban, the game password). During a match
// a team password (or the spectator password, for spectators) replaces the game password.
event PreLogin(string Options, string Address, out string Error, out string FailCode)
{
	local string Password;
	local bool bSpectator;

	Super.PreLogin(Options, Address, Error, FailCode);
	if (TeamPasswords() == false || (Error != "" && Error != NeedPassword && Error != WrongPassword))
		return;

	Password = ParseOption(Options, "Password");
	bSpectator = InStr(Caps(ParseOption(Options, "OverrideClass")), "SPECTATOR") >= 0;
	if (bSpectator && MatchPasswordSpec == "")
		return;
	if (Password ~= MatchPasswordRed || Password ~= MatchPasswordBlue || (bSpectator && Password ~= MatchPasswordSpec)) {
		Error = "";
		FailCode = "";
		return;
	}
	Error = "Match in progress: a team password is needed.";
	if (Password == "")
		FailCode = "NEEDPW";
	else
		FailCode = "WRONGPW";
}

event PlayerPawn Login(string Portal, string Options, out string Error, class<PlayerPawn> SpawnClass)
{
	local PlayerPawn P;
	local string Password;
	local int T;

	P = Super.Login(Portal, Options, Error, SpawnClass);
	if (P == None || TeamPasswords() == false || P.IsA('Spectator') || P.PlayerReplicationInfo == None)
		return P;
	Password = ParseOption(Options, "Password");
	if (Password ~= MatchPasswordRed)
		T = 0;
	else if (Password ~= MatchPasswordBlue)
		T = 1;
	else
		return P;
	if (P.PlayerReplicationInfo.Team != T) {
		bAllowTeamChange = true;
		ChangeTeam(P, T);
	}
	return P;
}

// Runs when the map changes, from RestartGame or a map vote. Stock sets team 0 to defend.
static function ResetGame()
{
	Super.ResetGame();
	if (Default.NextDefender >= 0) {
		Default.CurrentDefender = Default.NextDefender;
		Default.NextDefender = -1;
		StaticSaveConfig();
	}
}

// Seconds of spawn protection for a player who just spawned.
function float SpawnProtectionFor(Pawn P)
{
	local PlayerStart S, Start;
	local string Map, Side, Tag, E, Entry, EMap, ESide, ETag;
	local float Seconds, Dist, Best;
	local bool bTagged;
	local int i, j;

	if (Attacker != None && P.PlayerReplicationInfo.Team == Attacker.TeamIndex) {
		Side = "A";
		Seconds = AttackerSpawnProtection;
	} else {
		Side = "D";
		Seconds = DefenderSpawnProtection;
	}

	// The spawn point the player stands on names the spawn stage.
	foreach RadiusActors(class'PlayerStart', S, 200, P.Location) {
		Dist = VSize(S.Location - P.Location);
		if (Start == None || Dist < Best) {
			Start = S;
			Best = Dist;
		}
	}
	if (Start != None)
		Tag = string(Start.Tag);

	Map = Left(string(Level), InStr(string(Level), "."));
	for (i = 0; i < ArrayCount(ProtectionOverrides); i++) {
		Entry = ProtectionOverrides[i];
		j = InStr(Entry, ";");
		if (j < 0)
			continue;
		EMap = Left(Entry, j);
		E = Mid(Entry, j + 1);
		j = InStr(E, ";");
		if (j < 0)
			continue;
		ESide = Left(E, j);
		E = Mid(E, j + 1);
		j = InStr(E, ";");
		ETag = "";
		if (j >= 0) {
			ETag = Mid(E, j + 1);
			E = Left(E, j);
		}
		if (!(ESide ~= Side))
			continue;
		if (Right(EMap, 1) == "*") {
			if (!(Left(Map, Len(EMap) - 1) ~= Left(EMap, Len(EMap) - 1)))
				continue;
		} else if (!(Map ~= EMap)) {
			continue;
		}
		if (ETag == "" || ETag == "*") {
			if (bTagged == false)
				Seconds = float(E);
		} else if (ETag ~= Tag) {
			Seconds = float(E);
			bTagged = true;
		}
	}
	return Seconds;
}

function bool IsPreMatch()
{
	return bNetReady || (bRequireReady && CountDown > 0);
}

function StartMatch()
{
	ThawMap();
	Super.StartMatch();
}

// Before the match nothing may change what the match starts with:
// no objectives, no buttons that start something, no shootable doors.
// Doors that close again by themselves keep working.
function FreezeMap()
{
	local Trigger T;
	local FortStandard F;
	local NewAssaultFortTouch FT;
	local Mover M;

	foreach AllActors(class'Trigger', T)
		if (OnlyOpensDoors(T) == false)
			Freeze(T);
	foreach AllActors(class'FortStandard', F)
		Freeze(F);
	foreach AllActors(class'NewAssaultFortTouch', FT)
		Freeze(FT);
	foreach AllActors(class'Mover', M)
		if (M.bDamageTriggered && IsDoor(M) == false)
			Freeze(M);

	Log("Froze"@NumFrozen@"map objects until the match starts", 'NewAssault');
	OpenLockedDoors();
}

// Players can walk through the doors and gates that only an objective or a frozen
// button opens, so they can look around the whole map before the match.
// Follows every event of what FreezeMap froze, through dispatchers, to the movers
// it would move.
function OpenLockedDoors()
{
	local int i, j, NumFrozenBefore;
	local Actor A;
	local Mover M;

	for (i = 0; i < NumFrozen; i++)
		AddEvent(Frozen[i].Event);

	NumFrozenBefore = NumFrozen;
	for (i = 0; i < NumDoorEvents; i++) {
		foreach AllActors(class'Actor', A, DoorEvent[i]) {
			AddEvent(A.Event);
			if (Dispatcher(A) != None)
				for (j = 0; j < ArrayCount(Dispatcher(A).OutEvents); j++)
					AddEvent(Dispatcher(A).OutEvents[j]);
			M = Mover(A);
			if (M != None && Left(string(M.InitialState), 7) ~= "Trigger" && M.bBlockPlayers && IsPassable(M) == false)
				MakePassable(M);
		}
	}
	if (NumFrozen > NumFrozenBefore)
		Log("Opened"@NumFrozen - NumFrozenBefore@"locked doors until the match starts", 'NewAssault');
}

function AddEvent(name E)
{
	local int i;

	if (E == '' || E == 'None' || NumDoorEvents >= ArrayCount(DoorEvent))
		return;
	for (i = 0; i < NumDoorEvents; i++)
		if (DoorEvent[i] == E)
			return;
	DoorEvent[NumDoorEvents++] = E;
}

function bool IsPassable(Mover M)
{
	local int i;

	for (i = 0; i < NumFrozen; i++)
		if (Frozen[i] == M && (FrozenFlags[i] & FLAG_PASSABLE) != 0)
			return true;
	return false;
}

function MakePassable(Mover M)
{
	local byte Flags;

	if (NumFrozen >= ArrayCount(Frozen))
		return;
	Flags = FLAG_PASSABLE;
	if (M.bBlockActors)  Flags = Flags | FLAG_BLOCKACTORS;
	if (M.bBlockPlayers) Flags = Flags | FLAG_BLOCKPLAYERS;
	M.SetCollision(M.bCollideActors, false, false);
	Frozen[NumFrozen] = M;
	FrozenFlags[NumFrozen] = Flags;
	NumFrozen++;
}

// A mover that closes again by itself and sets off nothing else.
function bool IsDoor(Actor A)
{
	local Mover M;

	M = Mover(A);
	return M != None
		&& (M.InitialState == 'TriggerOpenTimed' || M.InitialState == 'TriggerControl')
		&& M.bTriggerOnceOnly == false
		&& M.Event == '';
}

function bool OnlyOpensDoors(Trigger T)
{
	local Actor A;
	local bool bAny;

	if (T.bTriggerOnceOnly || T.Event == '')
		return false;
	foreach AllActors(class'Actor', A, T.Event) {
		if (IsDoor(A) == false)
			return false;
		bAny = true;
	}
	return bAny;
}

function Freeze(Actor A)
{
	local byte Flags;
	local Mover M;

	if (NumFrozen >= ArrayCount(Frozen))
		return;

	M = Mover(A);
	if (M != None) {
		// Movers keep their collision (lifts and doors still work), they only stop opening when shot.
		if (M.bDamageTriggered)
			Flags = FLAG_DAMAGETRIGGERED;
		M.bDamageTriggered = false;
	} else {
		if (A.bCollideActors) Flags = Flags | FLAG_COLLIDE;
		if (A.bBlockActors)   Flags = Flags | FLAG_BLOCKACTORS;
		if (A.bBlockPlayers)  Flags = Flags | FLAG_BLOCKPLAYERS;
		if (A.bProjTarget)    Flags = Flags | FLAG_PROJTARGET;
		A.SetCollision(false, false, false);
		A.bProjTarget = false;
		// An inactive trigger also ignores its own timers and direct damage.
		if (Trigger(A) != None) {
			if (Trigger(A).bInitiallyActive)
				Flags = Flags | FLAG_ACTIVE;
			Trigger(A).bInitiallyActive = false;
		}
	}

	Frozen[NumFrozen] = A;
	FrozenFlags[NumFrozen] = Flags;
	NumFrozen++;
}

function ThawMap()
{
	local int i;
	local Actor A;
	local byte Flags;

	for (i = 0; i < NumFrozen; i++) {
		A = Frozen[i];
		Frozen[i] = None;
		if (A == None || A.bDeleteMe)
			continue;
		Flags = FrozenFlags[i];
		if ((Flags & FLAG_PASSABLE) != 0) {
			A.SetCollision(A.bCollideActors, (Flags & FLAG_BLOCKACTORS) != 0, (Flags & FLAG_BLOCKPLAYERS) != 0);
		} else if (Mover(A) != None) {
			Mover(A).bDamageTriggered = (Flags & FLAG_DAMAGETRIGGERED) != 0;
		} else {
			A.SetCollision((Flags & FLAG_COLLIDE) != 0, (Flags & FLAG_BLOCKACTORS) != 0, (Flags & FLAG_BLOCKPLAYERS) != 0);
			A.bProjTarget = (Flags & FLAG_PROJTARGET) != 0;
			if (Trigger(A) != None)
				Trigger(A).bInitiallyActive = (Flags & FLAG_ACTIVE) != 0;
		}
	}
	if (NumFrozen > 0)
		Log("Restored"@NumFrozen@"map objects", 'NewAssault');
	NumFrozen = 0;
}

function ListObjectives()
{
	local FortStandard F;

	if (bListedObjectives)
		return;
	bListedObjectives = true;
	foreach AllActors(class'FortStandard', F) {
		if (NumObjectives >= ArrayCount(ObjectiveFort))
			break;
		ObjectiveFort[NumObjectives] = F;
		ObjectiveName[NumObjectives] = F.FortName;
		NumObjectives++;
	}
}

function RemoveFort(FortStandard F, Pawn Instigator)
{
	local int i;

	ListObjectives();
	if (Instigator != None && Instigator.PlayerReplicationInfo != None)
		for (i = 0; i < NumObjectives; i++)
			if (ObjectiveFort[i] == F)
				ObjectiveBy[i] = Instigator.PlayerReplicationInfo.PlayerName;
	Super.RemoveFort(F, Instigator);
}

function ScoreKill(Pawn Killer, Pawn Other)
{
	Super.ScoreKill(Killer, Other);

	// Undo the point a suicide or an environment death takes away.
	if (bNoSuicidePenalties && (Killer == None || Killer == Other) && Other.PlayerReplicationInfo != None)
		Other.PlayerReplicationInfo.Score += 1;

	MoveIfUnbalanced(Other);
}

// Every player gets the extended HUD's data from the moment they join.
event PostLogin(PlayerPawn NewPlayer)
{
	Super.PostLogin(NewPlayer);
	GiveHUDInfo(NewPlayer);
}

function GiveHUDInfo(PlayerPawn P)
{
	local NewAssaultHUDInfo Info;

	if (P == None || P.IsA('Spectator'))
		return;
	foreach P.ChildActors(class'NewAssaultHUDInfo', Info)
		return;
	Spawn(class'NewAssaultHUDInfo', P);
}

// Drops one piece of armour for a teammate. Kind 1 thigh pads, 2 body armour, 3 shield belt, other: the first one found.
function ThrowArmor(Pawn P, int Kind)
{
	local Inventory Inv;

	if (P == None || P.Health <= 0 || P.IsA('Spectator') || bGameEnded)
		return;

	for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory) {
		if ((Inv.IsA('ThighPads') && (Kind == 1 || Kind < 1 || Kind > 3)) ||
			(Inv.IsA('Armor2') && (Kind == 2 || Kind < 1 || Kind > 3)) ||
			(Inv.IsA('UT_ShieldBelt') && (Kind == 3 || Kind < 1 || Kind > 3))
		) {
			DropArmor(P, Inv);
			return;
		}
	}
}

function DropArmor(Pawn P, Inventory Inv)
{
	local vector X, Y, Z;

	if (Inv.IsA('UT_ShieldBelt') && UT_ShieldBelt(Inv).MyEffect != None) {
		UT_ShieldBelt(Inv).MyEffect.Destroy();
		UT_ShieldBelt(Inv).MyEffect = None;
	}

	GetAxes(P.Rotation.Yaw * rot(0,1,0), X, Y, Z);
	Inv.Velocity = vector(P.ViewRotation) * 500 + vect(0,0,220);
	Inv.bTossedOut = true;
	Inv.DropFrom(P.Location + (P.CollisionRadius + Inv.CollisionRadius) * X - 0.5 * P.CollisionRadius * Y);
}

defaultproperties
{
	ScoreBoardType=Class'NewAssaultScoreBoard'
	bNoSuicidePenalties=True
	bStandardise=True
	bTeamBalance=True
	TeamBalanceDelay=60
	AttackerSpawnProtection=2.0
	DefenderSpawnProtection=1.0
	NextDefender=-1
	MaxPauseTime=180
	PauseWarningTime=5
	PauseTimeLeft(0)=180
	PauseTimeLeft(1)=180
	TeamNameRed="Red"
	TeamNameBlue="Blue"
	MatchMaps=1
	bScoreInServerName=True
	// League Assault's ESP list (github.com/Sizzl/ESP, MIT License, Copyright (c) 2021 Sizzl).
	ProtectionOverrides(0)="AS-Bridge*;D;2;PlayerStart"
	ProtectionOverrides(1)="AS-Bridge*;A;4;sp2"
	ProtectionOverrides(2)="AS-Bridge*;A;4;sp3"
	ProtectionOverrides(3)="AS-DesertStorm;A;3;at5"
	ProtectionOverrides(4)="AS-DesertStorm;A;4;at1"
	ProtectionOverrides(5)="AS-DesertStorm;D;2;def3"
	ProtectionOverrides(6)="AS-Asthenosphere*;A;4;"
	ProtectionOverrides(7)="AS-Asthenosphere*;D;2;startspawn"
	ProtectionOverrides(8)="AS-Asthenosphere*;D;2;spawn2"
	ProtectionOverrides(9)="AS-Ballistic*;D;2;startspawn"
	ProtectionOverrides(10)="AS-Ballistic*;A;3;secspawn"
	ProtectionOverrides(11)="AS-Ballistic*;A;3;thspawn"
	ProtectionOverrides(12)="AS-GolgothaAL;D;2;def1"
	ProtectionOverrides(13)="AS-GolgothaAL;D;2;def2"
	ProtectionOverrides(14)="AS-GolgothaAL;A;3;at3"
	ProtectionOverrides(15)="AS-GolgothaAL;A;4;at4"
	ProtectionOverrides(16)="AS-GolgothaAL;A;4;at5"
	ProtectionOverrides(17)="AS-GolgothaAL;A;4;at6"
	ProtectionOverrides(18)="AS-Riverbed]l[*;D;2;def3"
	ProtectionOverrides(19)="AS-Riverbed]l[*;D;2;def5"
	ProtectionOverrides(20)="AS-Riverbed]l[*;A;4;at1"
	ProtectionOverrides(21)="AS-Riverbed]l[*;A;3;at6"
	ProtectionOverrides(22)="AS-GekokujouAL][*;A;3;PlayerStart"
	ProtectionOverrides(23)="AS-TheDungeon]l[AL;D;2;"
	GameName="NewAssault"
}
