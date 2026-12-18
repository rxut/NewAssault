// Draws the extended HUD on the left of the screen: the match score, the objectives
// and the team. The scoreboard (NewAssaultScoreBoard) shows the objectives and who
// completed them under the teams, so they are there at the end of a map too. Also shows a flag on each objective still open when the player asks
// for it ("mutate forts"), like League Assault 1.40's "Show FortStandards".
// Only exists on the player's own machine.
class NewAssaultHUDOverlay extends Mutator;

var NewAssaultHUDInfo Info;

// The objectives this machine changed and how the map had them.
var FortStandard Fort[32];
var EDrawType OldDrawType[32];
var float OldDrawScale[32];
// Drawing a fort on top (modes 2 and 3) leaves it hidden, so On and Off put this back.
var byte OldHidden[32];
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
				Fort[i].bHidden = OldHidden[i] != 0;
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
		if (Mode == 1)
			F.bHidden = OldHidden[i] != 0;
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
	OldHidden[NumForts] = byte(F.bHidden);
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

	SmallFont(C);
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
			Line(C, X, Y, YL, ObjectiveColor(i), "  "$ObjectiveText(i));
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

// Under the teams, as on League Assault: "Objectives", then the objectives in map order,
// one in each half of the screen in turn. Each name is gold and centred, with who completed
// it in green or "Not completed" in red under it. The list ends above the scoreboard's bottom lines.
simulated function DrawScoreboardObjectives(Canvas C)
{
	local float XL, YL, TitleYL, Y, Top, X;
	local int i, n, Rows, Size;
	local ChallengeHUD H;

	if (Info == None || PlayerPawn(Owner) == None)
		return;
	while (n < ArrayCount(Info.ObjectiveName) && Info.ObjectiveName[n] != "")
		n++;
	if (n == 0)
		return;
	Rows = (n + 1) / 2;

	H = ChallengeHUD(PlayerPawn(Owner).myHUD);
	C.Style = ERenderStyle.STY_Normal;
	// The biggest size that fits between the middle of the screen and the bottom lines.
	for (Size = 0; Size < 3; Size++) {
		ListFont(C, H, Size, true);
		C.StrLen("X", XL, TitleYL);
		ListFont(C, H, Size, false);
		C.StrLen("X", XL, YL);
		if (TitleYL * 1.5 + Rows * YL * 2.4 <= C.ClipY * 0.36)
			break;
	}
	Top = C.ClipY * 0.88 - TitleYL * 1.5 - Rows * YL * 2.4;

	ListFont(C, H, Size, true);
	Y = Top;
	Centred(C, C.ClipX / 2, Y, TitleYL, Gold, "Objectives");
	ListFont(C, H, Size, false);
	for (i = 0; i < n; i++) {
		X = C.ClipX * 0.25;
		if (i % 2 == 1)
			X = C.ClipX * 0.75;
		else if (n == 1)
			X = C.ClipX / 2;
		Y = Top + TitleYL * 1.5 + (i / 2) * YL * 2.4;
		Centred(C, X, Y, YL, Gold, Info.ObjectiveName[i]);
		if (Info.ObjectiveDone[i] == 0)
			Centred(C, X, Y, YL, Red, "Not completed");
		else if (Info.ObjectiveBy[i] != "")
			Centred(C, X, Y, YL, Green, "Completed by"@Info.ObjectiveBy[i]);
		else
			Centred(C, X, Y, YL, Green, "Completed");
	}
}

// Size 0 is the biggest: the title in the huge font, the lines in the medium one.
simulated function ListFont(Canvas C, ChallengeHUD H, int Size, bool bTitle)
{
	if (H == None) {
		C.Font = C.MedFont;
		return;
	}
	if (bTitle)
		C.Font = H.MyFonts.GetFontIndex(6 - Size, C.ClipX);
	else
		C.Font = H.MyFonts.GetFontIndex(4 - Size, C.ClipX);
}

simulated function SmallFont(Canvas C)
{
	if (ChallengeHUD(PlayerPawn(Owner).myHUD) != None)
		C.Font = ChallengeHUD(PlayerPawn(Owner).myHUD).MyFonts.GetSmallestFont(C.ClipX);
	else
		C.Font = C.SmallFont;
}

simulated function string ObjectiveText(int i)
{
	if (Info.ObjectiveDone[i] != 0 && Info.ObjectiveBy[i] != "")
		return Info.ObjectiveName[i]$":"@Info.ObjectiveBy[i];
	if (Info.ObjectiveDone[i] != 0)
		return Info.ObjectiveName[i]$": done";
	return Info.ObjectiveName[i];
}

simulated function color ObjectiveColor(int i)
{
	if (Info.ObjectiveDone[i] != 0)
		return Green;
	return Red;
}

simulated function Centred(Canvas C, float X, out float Y, float YL, color Col, string S)
{
	local float XL, H;

	C.StrLen(S, XL, H);
	C.DrawColor = Col;
	C.SetPos(X - XL / 2, Y);
	C.DrawText(S, false);
	Y += YL;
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
