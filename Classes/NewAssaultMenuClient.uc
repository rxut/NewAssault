// The controls of the NewAssault window. Every change goes straight to the player's
// NewAssaultHUDInfo, which saves it and tells the server what it needs.
class NewAssaultMenuClient extends UWindowDialogClientWindow;

var UWindowComboControl FortCombo, MuteCombo;
var UWindowCheckbox HUDCheck;
var bool bLoading;

function Created()
{
	Super.Created();

	FortCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', 10, 10, WinWidth - 20, 1));
	FortCombo.SetText("Objective flags");
	FortCombo.SetEditable(false);
	FortCombo.EditBoxWidth = 120;
	FortCombo.AddItem("Off");
	FortCombo.AddItem("In the world");
	FortCombo.AddItem("Through walls");
	FortCombo.AddItem("Big through walls");

	HUDCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', 10, 34, WinWidth - 20, 1));
	HUDCheck.SetText("Extended HUD");
	HUDCheck.Align = TA_Left;

	MuteCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', 10, 58, WinWidth - 20, 1));
	MuteCombo.SetText("Mute chat");
	MuteCombo.SetEditable(false);
	MuteCombo.EditBoxWidth = 120;
	MuteCombo.AddItem("Nobody");
	MuteCombo.AddItem("Other team");
	MuteCombo.AddItem("Everyone");
}

// Looked up each time: a window outlives the map, the info does not.
function NewAssaultHUDInfo FindInfo()
{
	local NewAssaultHUDInfo Info;

	if (GetPlayerOwner() == None)
		return None;
	foreach GetPlayerOwner().AllActors(class'NewAssaultHUDInfo', Info)
		return Info;
	return None;
}

function Load()
{
	local NewAssaultHUDInfo Info;

	Info = FindInfo();
	if (Info == None)
		return;
	bLoading = true;
	FortCombo.SetSelectedIndex(Info.FortMode);
	HUDCheck.bChecked = Info.bShowExtendedHUD;
	MuteCombo.SetSelectedIndex(Info.MuteMode);
	bLoading = false;
}

function Notify(UWindowDialogControl C, byte E)
{
	local NewAssaultHUDInfo Info;

	Super.Notify(C, E);
	if (E != DE_Change || bLoading)
		return;
	Info = FindInfo();
	if (Info == None)
		return;
	if (C == FortCombo && FortCombo.GetSelectedIndex() >= 0)
		Info.ClientSetFortMode(FortCombo.GetSelectedIndex());
	else if (C == HUDCheck && HUDCheck.bChecked != Info.bShowExtendedHUD)
		Info.ClientToggle();
	else if (C == MuteCombo && MuteCombo.GetSelectedIndex() >= 0)
		Info.SetMute(MuteCombo.GetSelectedIndex());
}
