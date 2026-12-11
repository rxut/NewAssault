// What the extended HUD shows one player: the objectives, each teammate's health, armour,
// weapon and ammo, and the match score. Only its owner receives it, so nobody learns
// anything about the other team. "mutate hud" switches the extended HUD on and off.
// It also holds the player's choice for the objective flags ("mutate forts"), chat mute
// and the minigun muzzle flash, and opens the NewAssault window ("!assault").
class NewAssaultHUDInfo extends ReplicationInfo
	config(User);

const MAX_MATES = 15;

var config bool bShowExtendedHUD;
// Flags on the objectives still open: 0 off, 1 in the world, 2 also through walls, 3 big and through walls.
var config byte FortMode;
// Chat from other players this player doesn't get: 0 nobody, 1 the other team, 2 everyone.
// The server drops those lines (NewAssaultMutator.MutatorTeamMessage).
var config byte MuteMode;
// Hides the muzzle flash of the player's own minigun in first person. Only this player's screen.
var config bool bNoMinigunFlash;
var bool bSentMute;
var bool bWantMenu;

var PlayerReplicationInfo Mate[15];
var int MateHealth[15];
var int MateArmour[15];
var string MateWeapon[15];
var int MateAmmo[15];

var string ObjectiveName[16];
var byte ObjectiveDone[16];
// Who completed the objective, empty when nobody did it (an event of the map).
var string ObjectiveBy[16];
var string MatchLine;

var NewAssaultHUDOverlay Overlay;

replication
{
	reliable if (Role == ROLE_Authority && bNetOwner)
		Mate, MateHealth, MateArmour, MateWeapon, MateAmmo,
		ObjectiveName, ObjectiveDone, ObjectiveBy, MatchLine;
	reliable if (Role == ROLE_Authority)
		ClientToggle, ClientSetFortMode, ClientOpenMenu;
	reliable if (Role < ROLE_Authority)
		ServerSetMute;
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	Update();
	SetTimer(0.5, true);
}

function Timer()
{
	if (Pawn(Owner) == None || Owner.bDeleteMe) {
		Destroy();
		return;
	}
	Update();
}

function Update()
{
	local Pawn Me, P;
	local NewAssault G;
	local int i, n;

	Me = Pawn(Owner);
	if (Me == None || Me.PlayerReplicationInfo == None)
		return;

	// A completed objective's FortStandard is gone.
	G = NewAssault(Level.Game);
	if (G != None) {
		G.ListObjectives();
		for (i = 0; i < G.NumObjectives; i++) {
			ObjectiveName[i] = G.ObjectiveName[i];
			ObjectiveDone[i] = byte(G.ObjectiveFort[i] == None || G.ObjectiveFort[i].bDeleteMe);
			ObjectiveBy[i] = G.ObjectiveBy[i];
		}
	}

	for (P = Level.PawnList; P != None && n < MAX_MATES; P = P.NextPawn) {
		if (P == Me || P.bIsPlayer == false || P.PlayerReplicationInfo == None || P.IsA('Spectator'))
			continue;
		if (P.PlayerReplicationInfo.Team != Me.PlayerReplicationInfo.Team)
			continue;
		Mate[n] = P.PlayerReplicationInfo;
		MateHealth[n] = Max(0, P.Health);
		MateArmour[n] = ArmourOf(P);
		if (P.Weapon != None) {
			MateWeapon[n] = P.Weapon.ItemName;
			if (P.Weapon.AmmoType != None)
				MateAmmo[n] = P.Weapon.AmmoType.AmmoAmount;
			else
				MateAmmo[n] = -1;
		} else {
			MateWeapon[n] = "";
			MateAmmo[n] = -1;
		}
		n++;
	}
	for (i = n; i < MAX_MATES; i++)
		Mate[i] = None;

	if (G != None && G.bMatchMode)
		MatchLine = G.ScoreLine()$","@G.MapsLeft@"map(s) left";
	else
		MatchLine = "";
}

function int ArmourOf(Pawn P)
{
	local Inventory Inv;
	local int Total;

	for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory)
		if (Inv.bIsAnArmor)
			Total += Inv.Charge;
	return Total;
}

simulated function ClientToggle()
{
	bShowExtendedHUD = !bShowExtendedHUD;
	SaveConfig();
	if (PlayerPawn(Owner) != None) {
		if (bShowExtendedHUD)
			PlayerPawn(Owner).ClientMessage("Extended HUD on. 'mutate hud' turns it off.");
		else
			PlayerPawn(Owner).ClientMessage("Extended HUD off. 'mutate hud' turns it on.");
	}
}

// M below 0 goes to the next mode.
simulated function ClientSetFortMode(int M)
{
	if (M < 0)
		FortMode = (FortMode + 1) % 4;
	else
		FortMode = Min(M, 3);
	SaveConfig();
	if (PlayerPawn(Owner) == None)
		return;
	switch (FortMode) {
	case 0: PlayerPawn(Owner).ClientMessage("Show FortStandards: Off. '!assault' changes it."); break;
	case 1: PlayerPawn(Owner).ClientMessage("Show FortStandards: On (Eavy mode). '!assault' changes it."); break;
	case 2: PlayerPawn(Owner).ClientMessage("Show FortStandards: Always On Top. '!assault' changes it."); break;
	case 3: PlayerPawn(Owner).ClientMessage("Show FortStandards: Huge (UtoaP mode). '!assault' changes it."); break;
	}
}

simulated function SetMute(int M)
{
	MuteMode = Clamp(M, 0, 2);
	SaveConfig();
	ServerSetMute(MuteMode);
	if (PlayerPawn(Owner) == None)
		return;
	switch (MuteMode) {
	case 0: PlayerPawn(Owner).ClientMessage("Mute Mode: No Mute."); break;
	case 1: PlayerPawn(Owner).ClientMessage("Mute Mode: Mute Enemy Messages. '!assault' changes it."); break;
	case 2: PlayerPawn(Owner).ClientMessage("Mute Mode: Mute ALL Messages. '!assault' changes it."); break;
	}
}

function ServerSetMute(byte M)
{
	local NewAssaultMuteList L;

	MuteMode = Min(M, 2);
	if (Pawn(Owner) != None)
		foreach AllActors(class'NewAssaultMuteList', L)
			L.Set(Pawn(Owner).PlayerReplicationInfo, MuteMode);
}

simulated function ClientOpenMenu()
{
	local PlayerPawn P;
	local WindowConsole C;

	P = PlayerPawn(Owner);
	if (P == None || P.Player == None)
		return;
	C = WindowConsole(P.Player.Console);
	if (C == None)
		return;
	if (C.bShowConsole == false) {
		C.bQuickKeyEnable = true;
		C.LaunchUWindow();
	}
	bWantMenu = true;
	TryOpenMenu();
}

// The console makes its root window at the next frame it draws, so the first try
// can find none: Tick tries again.
simulated function TryOpenMenu()
{
	local WindowConsole C;
	local UWindowWindow W;

	if (PlayerPawn(Owner) == None || PlayerPawn(Owner).Player == None)
		return;
	C = WindowConsole(PlayerPawn(Owner).Player.Console);
	if (C == None || C.Root == None)
		return;
	bWantMenu = false;
	W = C.Root.FindChildWindow(class'NewAssaultMenu', true);
	if (W == None)
		W = C.Root.CreateWindow(class'NewAssaultMenu', (C.Root.WinWidth - 280) / 2, (C.Root.WinHeight - 134) / 2, 280, 134);
	W.bLeaveOnscreen = true;
	W.ShowWindow();
	NewAssaultMenuClient(NewAssaultMenu(W).ClientArea).Load();
}

simulated function SetNoMinigunFlash(bool B)
{
	bNoMinigunFlash = B;
	SaveConfig();
	if (PlayerPawn(Owner) == None)
		return;
	if (bNoMinigunFlash)
		PlayerPawn(Owner).ClientMessage("Minigun muzzle flash hidden. '!assault' changes it.");
	else
		PlayerPawn(Owner).ClientMessage("Minigun muzzle flash shown.");
}

// The owner's machine draws it through a HUD mutator, on top of whatever HUD the player mod uses.
simulated function Tick(float Delta)
{
	local PlayerPawn P;

	if (bWantMenu)
		TryOpenMenu();
	if (Level.NetMode == NM_DedicatedServer)
		return;
	P = PlayerPawn(Owner);
	if (P != None && P.Weapon != None && P.Weapon.IsA('minigun2'))
		P.Weapon.bDrawMuzzleFlash = !bNoMinigunFlash && P.Weapon.default.bDrawMuzzleFlash;
	if (Overlay != None)
		return;
	if (P == None || Viewport(P.Player) == None || P.myHUD == None)
		return;
	// The saved mute choice reaches the server once a map.
	if (bSentMute == false) {
		bSentMute = true;
		if (MuteMode != 0)
			SetMute(MuteMode);
	}
	Overlay = Spawn(class'NewAssaultHUDOverlay', P);
	Overlay.Info = self;
	Overlay.RegisterHUDMutator();
}

simulated function Destroyed()
{
	if (Overlay != None)
		Overlay.Info = None;
	Super.Destroyed();
}

defaultproperties
{
	bShowExtendedHUD=True
	FortMode=1
	bAlwaysRelevant=False
	NetUpdateFrequency=4
	RemoteRole=ROLE_SimulatedProxy
}
