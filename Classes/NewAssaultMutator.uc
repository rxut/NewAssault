// NewAssault's console commands and spawn protection.
// "mutate throwarmor [1|2|3]" (also "throwarmour"), "mutate changeteams".
class NewAssaultMutator extends Mutator;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	Level.Game.RegisterDamageMutator(self);
}

function Mutate(string MutateString, PlayerPawn Sender)
{
	local string Cmd;
	local NewAssault G;

	G = NewAssault(Level.Game);
	Cmd = Caps(MutateString);
	if (G != None) {
		if (Left(Cmd, 11) == "THROWARMOUR")
			G.ThrowArmor(Sender, int(Mid(Cmd, 11)));
		else if (Left(Cmd, 10) == "THROWARMOR")
			G.ThrowArmor(Sender, int(Mid(Cmd, 10)));
		else if (Cmd == "CHANGETEAMS")
			G.SwitchSides(Sender);
	}

	Super.Mutate(MutateString, Sender);
}

function ModifyPlayer(Pawn Other)
{
	local NewAssault G;
	local NewAssaultSpawnProtection SP;
	local float Seconds;

	G = NewAssault(Level.Game);
	if (G != None && Other.bIsPlayer && Other.PlayerReplicationInfo != None && Other.IsA('Spectator') == false) {
		foreach Other.ChildActors(class'NewAssaultSpawnProtection', SP)
			SP.Destroy();
		if (G.Attacker != None && Other.PlayerReplicationInfo.Team == G.Attacker.TeamIndex)
			Seconds = G.AttackerSpawnProtection;
		else
			Seconds = G.DefenderSpawnProtection;
		if (Seconds > 0)
			Spawn(class'NewAssaultSpawnProtection', Other).Start(Seconds);
	}

	Super.ModifyPlayer(Other);
}

function MutatorTakeDamage(out int ActualDamage, Pawn Victim, Pawn InstigatedBy, out vector HitLocation, out vector Momentum, name DamageType)
{
	local NewAssaultSpawnProtection SP;

	if (Victim != InstigatedBy)
		foreach Victim.ChildActors(class'NewAssaultSpawnProtection', SP)
			if (SP.bActive) {
				ActualDamage = 0;
				Momentum = vect(0,0,0);
			}

	if (NextDamageMutator != None)
		NextDamageMutator.MutatorTakeDamage(ActualDamage, Victim, InstigatedBy, HitLocation, Momentum, DamageType);
}
