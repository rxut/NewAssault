// A fresh spawn takes no damage and no push from others. The time only runs once
// the player has left the spawn spot. The player is drawn see-through and fades in.
// With bNoBlock others walk through the player while it lasts.
class NewAssaultSpawnProtection extends Info;

var bool bActive;
var bool bUnblocked, bWasBlocking;
var vector SpawnSpot;
var int Steps, StepsLeft;

const STEP = 0.2;

function Start(float Seconds, bool bNoBlock)
{
	local Pawn P;

	P = Pawn(Owner);
	if (P == None) {
		Destroy();
		return;
	}
	Steps = Max(1, int(Seconds / STEP + 0.5));
	StepsLeft = Steps;
	SpawnSpot = P.Location;
	bActive = true;
	P.Style = STY_Translucent;
	P.ScaleGlow = 0.0;
	if (bNoBlock) {
		bUnblocked = true;
		bWasBlocking = P.bBlockPlayers;
		P.SetCollision(P.bCollideActors, P.bBlockActors, false);
	}
	SetTimer(STEP, true);
}

function Timer()
{
	local Pawn P;

	P = Pawn(Owner);
	if (P == None || P.bDeleteMe || P.Health <= 0) {
		Destroy();
		return;
	}
	if (P.Location.X == SpawnSpot.X && P.Location.Y == SpawnSpot.Y)
		return;

	if (--StepsLeft >= 0) {
		P.ScaleGlow = float(Steps - StepsLeft) / float(Steps);
		return;
	}

	bActive = false;
	SetTimer(0, false);
	RestoreLook(P);
	P.ClientMessage("Spawn protection has worn off.", 'Pickup');
	Destroy();
}

function RestoreLook(Pawn P)
{
	local Inventory Inv;

	if (bUnblocked && P.Health > 0)
		P.SetCollision(P.bCollideActors, P.bBlockActors, bWasBlocking);
	bUnblocked = false;

	// Invisibility keeps its own look.
	for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory)
		if (Inv.IsA('UT_Invisibility'))
			return;
	P.Style = P.Default.Style;
	P.ScaleGlow = P.Default.ScaleGlow;
}

function Destroyed()
{
	local Pawn P;

	// Died or respawned while still protected: drop the see-through look.
	P = Pawn(Owner);
	if (bActive && P != None && P.bDeleteMe == false)
		RestoreLook(P);
	Super.Destroyed();
}

defaultproperties
{
	RemoteRole=ROLE_None
}
