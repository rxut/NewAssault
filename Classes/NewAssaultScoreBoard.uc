// Stock Assault scoreboard plus a red "MUTE ENEMY" or "MUTE ALL" under the ping of a
// player who has muted chat, as League Assault showed it. Under the teams it lists the
// objectives and who completed them, drawn by the player's NewAssaultHUDOverlay.
class NewAssaultScoreBoard extends AssaultScoreBoard;

var NewAssaultMuteList MuteList;
var NewAssaultHUDInfo Info;

function ShowScores(Canvas Canvas)
{
	Super.ShowScores(Canvas);
	if (Info == None)
		foreach AllActors(class'NewAssaultHUDInfo', Info)
			if (Info.Owner == Owner)
				break;
	if (Info != None && Info.Owner != Owner)
		Info = None;
	if (Info != None && Info.Overlay != None)
		Info.Overlay.DrawScoreboardObjectives(Canvas);
}

function DrawNameAndPing(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset, bool bCompressed)
{
	local string S;
	local float XL, YL;
	local Font OldFont;

	Super.DrawNameAndPing(Canvas, PRI, XOffset, YOffset, bCompressed);

	// The ready flag InstaGib+ sends through HasFlag during a tournament warmup,
	// drawn like its own Assault scoreboard does.
	if (PRI.HasFlag != None && PRI.HasFlag.IsA('PureFlag')) {
		Canvas.DrawColor = WhiteColor;
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.SetPos(XOffset - 32, YOffset);
		Canvas.DrawIcon(Texture'Botpack.Icons.GreenFlag', 1.0);
	}

	if (Canvas.ClipX <= 512)
		return;
	if (MuteList == None)
		foreach AllActors(class'NewAssaultMuteList', MuteList)
			break;
	if (MuteList == None)
		return;
	switch (MuteList.ModeOf(PRI)) {
	case 1: S = "MUTE ENEMY"; break;
	case 2: S = "MUTE ALL"; break;
	default: return;
	}
	OldFont = Canvas.Font;
	Canvas.Font = MyFonts.GetAReallySmallFont(Canvas.ClipX);
	Canvas.StrLen(PingString$":     ", XL, YL);
	// Under the time and ping lines the stock scoreboard draws there.
	Canvas.DrawColor = RedColor;
	Canvas.SetPos(XOffset - XL - 6, YOffset + 2 * (YL + 1));
	Canvas.DrawText(S, false);
	Canvas.Font = OldFont;
}
