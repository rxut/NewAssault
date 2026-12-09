// The touch area of an objective players complete by reaching it. The objective itself
// has no size, so it never stops shots. Same idea as League Assault's FortStandardTrigger.
class NewAssaultFortTouch extends Triggers;

var FortStandard Fort;

function Touch(Actor Other)
{
	if (Fort == None || Fort.bDeleteMe)
		Destroy();
	else
		Fort.Touch(Other);
}

defaultproperties
{
	RemoteRole=ROLE_None
}
