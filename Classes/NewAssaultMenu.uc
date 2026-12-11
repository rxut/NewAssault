// The small settings window "!assault" opens: objective flags, extended HUD, chat mute and the minigun muzzle flash.
class NewAssaultMenu extends UWindowFramedWindow;

function Created()
{
	bSizable = false;
	Super.Created();
}

defaultproperties
{
	ClientClass=class'NewAssaultMenuClient'
	WindowTitle="NewAssault"
}
