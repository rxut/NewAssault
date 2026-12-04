// The small settings window "!assault" opens: objective flags, extended HUD and chat mute.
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
