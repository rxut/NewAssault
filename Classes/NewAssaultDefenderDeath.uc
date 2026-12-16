// Kills a defender who walks into the attackers' start, with a message.
// From MapFixesLA's TriggeredDefenderDeath (github.com/Sizzl/MapFixesLA, MIT License).
class NewAssaultDefenderDeath extends TriggeredDeath;

auto state Enabled
{
	function Touch(Actor Other)
	{
		if (PlayerPawn(Other) != None && PlayerPawn(Other).PlayerReplicationInfo != None && Assault(Level.Game) != None
			&& PlayerPawn(Other).PlayerReplicationInfo.Team == Assault(Level.Game).Defender.TeamIndex) {
			PlayerPawn(Other).ClientMessage("Don't enter the attackers spawnarea!");
			Super.Touch(Other);
		}
	}
}
