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

const FLAG_COLLIDE = 1;
const FLAG_BLOCKACTORS = 2;
const FLAG_BLOCKPLAYERS = 4;
const FLAG_PROJTARGET = 8;
const FLAG_DAMAGETRIGGERED = 16;
const FLAG_ACTIVE = 32;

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
	if (bTeamBalance && IsPreMatch() == false && bGameEnded == false)
		BalanceTeams();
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

	if (bTeamBalance == false || UnbalancedSeconds < TeamBalanceDelay || bGameEnded)
		return;
	if (Dead == None || Dead.bIsPlayer == false || Dead.PlayerReplicationInfo == None || Dead.IsA('Spectator'))
		return;
	CountTeams(Num);
	if (Num[1] > Num[0])
		Big = 1;
	if (Num[Big] - Num[1 - Big] < 2 || Dead.PlayerReplicationInfo.Team != Big)
		return;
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
	local PlayerStart S, Best;
	local Pawn P;
	local float Score, BestScore;

	for (N = Level.NavigationPointList; N != None; N = N.NextNavigationPoint) {
		S = PlayerStart(N);
		if (S == None || S.bEnabled == false || S.TeamNumber != Side)
			continue;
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
	if (Best == None)
		return Fallback;
	LastStartSpot = Best;
	return Best;
}

// Hammer and two Enforcers, the second one bringing the ammo.
function AddDefaultInventory(Pawn P)
{
	local Inventory Inv;
	local Enforcer E, Second;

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
function bool ChangeTeam(Pawn Other, int NewTeam)
{
	local Projectile Proj;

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
	local int Winner;
	local bool bMapOver;

	if (bDontRestart || bGameEnded == false || EndTime > Level.TimeSeconds) {
		Super.RestartGame();
		return;
	}

	if (bStandardised) {
		bHardCoreMode = bSavedHardCore;
		AirControl = SavedAirControl;
		GameSpeed = SavedGameSpeed;
	}

	bMapOver = bDefenseSet;
	Winner = -1;
	if (bMapOver) {
		if (bAssaultWon)
			Winner = Attacker.TeamIndex;
		else if (bTiePartOne == false)
			Winner = Defender.TeamIndex;
	}

	Super.RestartGame();

	// The winner of the map attacks first on the next one.
	if (bMapOver && Winner >= 0) {
		Default.CurrentDefender = 1 - Winner;
		StaticSaveConfig();
	}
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
	local Mover M;

	foreach AllActors(class'Trigger', T)
		if (OnlyOpensDoors(T) == false)
			Freeze(T);
	foreach AllActors(class'FortStandard', F)
		Freeze(F);
	foreach AllActors(class'Mover', M)
		if (M.bDamageTriggered && IsDoor(M) == false)
			Freeze(M);

	Log("Froze"@NumFrozen@"map objects until the match starts", 'NewAssault');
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
		if (Mover(A) != None) {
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

function ScoreKill(Pawn Killer, Pawn Other)
{
	Super.ScoreKill(Killer, Other);

	// Undo the point a suicide or an environment death takes away.
	if (bNoSuicidePenalties && (Killer == None || Killer == Other) && Other.PlayerReplicationInfo != None)
		Other.PlayerReplicationInfo.Score += 1;

	MoveIfUnbalanced(Other);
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
	bNoSuicidePenalties=True
	bStandardise=True
	bTeamBalance=True
	TeamBalanceDelay=60
	AttackerSpawnProtection=4.0
	DefenderSpawnProtection=2.0
	GameName="NewAssault"
}
