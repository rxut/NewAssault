// An invisible wall for map fixes. Every player gets it, so their own movement
// stops at it the same way the server's does.
class NewAssaultBlocker extends BlockAll;

defaultproperties
{
	bStatic=False
	bAlwaysRelevant=True
	NetUpdateFrequency=1
}
