// A spawn point a map fix puts somewhere new. Map spawn points can't move, so the fix
// turns the old one off and puts this one where it should be, with its team and tag.
class NewAssaultPlayerStart extends PlayerStart;

defaultproperties
{
	bStatic=False
	bNoDelete=False
}
