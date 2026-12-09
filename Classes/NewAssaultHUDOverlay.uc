// Draws the extended HUD on the left of the screen: the match score, the objectives
// and the team. Also shows a flag on each objective still open when the player asks
// for it ("mutate forts"), like League Assault 1.40's "Show FortStandards".
// Only exists on the player's own machine.
class NewAssaultHUDOverlay extends Mutator;

var NewAssaultHUDInfo Info;

// The objectives this machine changed and how the map had them.
var FortStandard Fort[32];
var EDrawType OldDrawType[32];
var float OldDrawScale[32];
var int NumForts;
var float NextFortScan;

var color White, Gold, Green, Red, Grey;

simulated function PostRender(Canvas C)
{
	DrawForts(C);
	if (Info != None && Info.bShowExtendedHUD && PlayerPawn(Owner) != None && PlayerPawn(Owner).bShowScores == false)
		Draw(C);
	if (NextHUDMutator != None)
		NextHUDMutator.PostRender(C);
}

// A done objective is destroyed on the server and so disappears here too:
// only open objectives get a flag.
simulated function DrawForts(Canvas C)
{
	local FortStandard F;
	local int Mode, i;

	if (PlayerPawn(Owner) == None)
		return;
	if (Info != None)
		Mode = Info.FortMode;

	if (Mode == 0) {
		for (i = 0; i < NumForts; i++)
			if (Fort[i] != None && Fort[i].bDeleteMe == false) {
				Fort[i].DrawType = OldDrawType[i];
				Fort[i].DrawScale = OldDrawScale[i];
			}
		NumForts = 0;
		return;
	}

	if (Level.TimeSeconds >= NextFortScan) {
		NextFortScan = Level.TimeSeconds + 1;
		foreach AllActors(class'FortStandard', F)
			Remember(F);
	}

	for (i = 0; i < NumForts; i++) {
		F = Fort[i];
		if (F == None || F.bDeleteMe)
			continue;
		F.DrawType = DT_Mesh;
		if (Mode == 3)
			F.DrawScale = OldDrawScale[i] * 3;
		else
			F.DrawScale = OldDrawScale[i];
		if (Mode >= 2 && PlayerPawn(Owner).bShowScores == false)
			C.DrawActor(F, false, true);
	}
}

simulated function Remember(FortStandard F)
{
	local int i;

	for (i = 0; i < NumForts; i++)
		if (Fort[i] == F)
			return;
	if (NumForts >= ArrayCount(Fort))
		return;
	Fort[NumForts] = F;
	OldDrawType[NumForts] = F.DrawType;
	OldDrawScale[NumForts] = F.DrawScale;
	NumForts++;
	// The map hid the flag, so the server never sent how it looks or moves.
	if (F.Mesh == None)
		F.Mesh = class'FortStandard'.default.Mesh;
	if (F.Skin == None)
		F.Skin = class'FortStandard'.default.Skin;
	F.LoopAnim('Wave', 0.5);
}

simulated function Draw(Canvas C)
{
	local float X, Y, XL, YL;
	local int i;
	local string S;
	local PlayerReplicationInfo PRI;

	if (ChallengeHUD(PlayerPawn(Owner).myHUD) != None)
		C.Font = ChallengeHUD(PlayerPawn(Owner).myHUD).MyFonts.GetSmallestFont(C.ClipX);
	else
		C.Font = C.SmallFont;
	C.Style = ERenderStyle.STY_Normal;
	C.StrLen("X", XL, YL);
	X = 8;
	Y = C.ClipY * 0.32;

	if (Info.MatchLine != "") {
		Line(C, X, Y, YL, Gold, Info.MatchLine);
		Y += YL * 0.5;
	}

	if (Info.ObjectiveName[0] != "") {
		Line(C, X, Y, YL, Gold, "Objectives");
		for (i = 0; i < ArrayCount(Info.ObjectiveName); i++) {
			if (Info.ObjectiveName[i] == "")
				break;
			if (Info.ObjectiveDone[i] != 0 && Info.ObjectiveBy[i] != "")
				Line(C, X, Y, YL, Green, "  "$Info.ObjectiveName[i]$":"@Info.ObjectiveBy[i]);
			else if (Info.ObjectiveDone[i] != 0)
				Line(C, X, Y, YL, Green, "  "$Info.ObjectiveName[i]$": done");
			else
				Line(C, X, Y, YL, Red, "  "$Info.ObjectiveName[i]);
		}
		Y += YL * 0.5;
	}

	if (Info.Mate[0] != None) {
		Line(C, X, Y, YL, Gold, "Team");
		for (i = 0; i < ArrayCount(Info.Mate); i++) {
			PRI = Info.Mate[i];
			if (PRI == None)
				break;
			if (Info.MateHealth[i] <= 0) {
				Line(C, X, Y, YL, Grey, "  "$PRI.PlayerName$"  dead");
				continue;
			}
			S = "  "$PRI.PlayerName$"  "$Info.MateHealth[i]$" hp";
			if (Info.MateArmour[i] > 0)
				S = S$"  "$Info.MateArmour[i]$" armour";
			if (Info.MateWeapon[i] != "") {
				S = S$"  "$Info.MateWeapon[i];
				if (Info.MateAmmo[i] >= 0)
					S = S$" "$Info.MateAmmo[i];
			}
			S = S$"  "$Where(PRI);
			if (Info.MateHealth[i] < 40)
				Line(C, X, Y, YL, Red, S);
			else
				Line(C, X, Y, YL, White, S);
		}
	}
}

simulated function string Where(PlayerReplicationInfo PRI)
{
	if (PRI.PlayerLocation != None && PRI.PlayerLocation.LocationName != "")
		return PRI.PlayerLocation.LocationName;
	if (PRI.PlayerZone != None && PRI.PlayerZone.ZoneName != "")
		return PRI.PlayerZone.ZoneName;
	return "";
}

simulated function Line(Canvas C, float X, out float Y, float YL, color Col, string S)
{
	C.DrawColor = Col;
	C.SetPos(X, Y);
	C.DrawText(S, false);
	Y += YL;
}

defaultproperties
{
	White=(R=255,G=255,B=255)
	Gold=(R=255,G=255,B=0)
	Green=(R=0,G=255,B=0)
	Red=(R=255,G=80,B=80)
	Grey=(R=150,G=150,B=150)
	RemoteRole=ROLE_None
}
