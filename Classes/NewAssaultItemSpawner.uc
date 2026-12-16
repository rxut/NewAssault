// Puts a pickup on the map when its Tag event fires, after SpawnDelay seconds.
// Once there it respawns like any other pickup of its kind.
// From MapFixesLA's ItemEventSpawner (github.com/bondeulv/MapFixesLA, MIT License).
class NewAssaultItemSpawner extends Info;

var class<Inventory> SpawnClass;
var float SpawnDelay;

function Trigger(Actor Other, Pawn EventInstigator)
{
	if (SpawnDelay > 0)
		SetTimer(SpawnDelay, false);
	else
		Timer();
}

function Timer()
{
	Spawn(SpawnClass,,, Location, Rotation);
}

defaultproperties
{
	RemoteRole=ROLE_None
}
