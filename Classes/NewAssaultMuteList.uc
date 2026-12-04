// Who has chat muted, sent to every player so the scoreboard can show it.
class NewAssaultMuteList extends ReplicationInfo;

const MAX_PLAYERS = 32;

var PlayerReplicationInfo PRI[32];
var byte Mode[32];

replication
{
	reliable if (Role == ROLE_Authority)
		PRI, Mode;
}

function Set(PlayerReplicationInfo Who, byte M)
{
	local int i, Free;

	if (Who == None)
		return;
	Free = -1;
	for (i = 0; i < MAX_PLAYERS; i++) {
		if (PRI[i] == Who) {
			Mode[i] = M;
			if (M == 0)
				PRI[i] = None;
			return;
		}
		if (Free < 0 && (PRI[i] == None || PRI[i].bDeleteMe))
			Free = i;
	}
	if (M != 0 && Free >= 0) {
		PRI[Free] = Who;
		Mode[Free] = M;
	}
}

simulated function byte ModeOf(PlayerReplicationInfo Who)
{
	local int i;

	for (i = 0; i < MAX_PLAYERS; i++)
		if (PRI[i] == Who)
			return Mode[i];
	return 0;
}

defaultproperties
{
	bAlwaysRelevant=True
	NetUpdateFrequency=2
	RemoteRole=ROLE_SimulatedProxy
}
