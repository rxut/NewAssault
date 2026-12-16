// Stops the map's music for every player who joins. AS-Saqqara's music crashes some sound drivers.
// From MapFixesLA's Saqqara fix (github.com/Sizzl/MapFixesLA, MIT License).
class NewAssaultMusicOff extends Info;

var PlayerPawn Done[64];

function PostBeginPlay()
{
	SetTimer(1.0, true);
}

function Timer()
{
	local Pawn P;
	local int i;
	local bool bSeen;

	for (i = 0; i < ArrayCount(Done); i++)
		if (Done[i] != None && Done[i].bDeleteMe)
			Done[i] = None;
	for (P = Level.PawnList; P != None; P = P.NextPawn) {
		if (PlayerPawn(P) == None || NetConnection(PlayerPawn(P).Player) == None)
			continue;
		bSeen = false;
		for (i = 0; i < ArrayCount(Done); i++)
			if (Done[i] == P)
				bSeen = true;
		if (bSeen)
			continue;
		for (i = 0; i < ArrayCount(Done); i++)
			if (Done[i] == None) {
				Done[i] = PlayerPawn(P);
				PlayerPawn(P).ClientSetMusic(None, 0, 0, MTRAN_Instant);
				break;
			}
	}
}

defaultproperties
{
	RemoteRole=ROLE_None
}
