// An invisible wall for map fixes. Every player gets it, so their own movement
// stops at it the same way the server's does. Its Tag event turns it off and on.
class NewAssaultBlocker extends BlockAll;

function Trigger(Actor Other, Pawn EventInstigator)
{
	SetCollision(!bCollideActors, !bBlockActors, !bBlockPlayers);
}

defaultproperties
{
	bStatic=False
	bAlwaysRelevant=True
	NetUpdateFrequency=1
}
