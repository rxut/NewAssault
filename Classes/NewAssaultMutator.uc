// NewAssault's console commands and spawn protection.
// "mutate throwarmor [1|2|3]" (also "throwarmour"), "mutate changeteams",
// "mutate pause", "mutate cancelpause", "mutate match ...", "mutate hud",
// "mutate forts [0|1|2|3]", "mutate assault" or "!assault" in chat for the NewAssault window.
// Also drops chat lines a player has muted.
class NewAssaultMutator extends Mutator;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	Level.Game.RegisterDamageMutator(self);
	Level.Game.RegisterMessageMutator(self);
	Spawn(class'NewAssaultMuteList');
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
		else if (Cmd == "PAUSE")
			G.Pauser.Request(Sender);
		else if (Cmd == "CANCELPAUSE" || Cmd == "UNPAUSE")
			G.Pauser.Cancel(Sender);
		else if (Cmd == "MATCH" || Left(Cmd, 6) == "MATCH ")
			G.MatchCommand(Sender, Mid(MutateString, 5));
		else if (Cmd == "HUD")
			ToggleHUD(Sender);
		else if (Cmd == "FORTS" || Left(Cmd, 6) == "FORTS ")
			SetForts(Sender, Mid(Cmd, 6));
		else if (Cmd == "ASSAULT")
			OpenMenu(Sender);
	}

	Super.Mutate(MutateString, Sender);
}

function ToggleHUD(PlayerPawn P)
{
	local NewAssaultHUDInfo Info;

	if (P == None)
		return;
	foreach P.ChildActors(class'NewAssaultHUDInfo', Info)
		Info.ClientToggle();
}

function OpenMenu(PlayerPawn P)
{
	local NewAssaultHUDInfo Info;

	if (P == None)
		return;
	foreach P.ChildActors(class'NewAssaultHUDInfo', Info)
		Info.ClientOpenMenu();
}

// Say and TeamSay pass here once for every player who would get the line.
function bool MutatorTeamMessage(Actor Sender, Pawn Receiver, PlayerReplicationInfo PRI, coerce string S, name Type, optional bool bBeep)
{
	// "!assault" opens the window and nobody sees the line.
	if (S ~= "!assault" && PlayerPawn(Sender) != None) {
		if (Receiver == Sender)
			OpenMenu(PlayerPawn(Sender));
		return false;
	}
	if (IsMuted(Receiver, PRI))
		return false;
	// A team line starts with "(Team)", so it doesn't look like one everyone sees.
	if (Type == 'TeamSay' && PRI != None && Receiver != None) {
		if (NextMessageMutator != None && !NextMessageMutator.MutatorTeamMessage(Sender, Receiver, PRI, S, Type, bBeep))
			return false;
		Receiver.TeamMessage(PRI, "(Team)"@S, Type, bBeep);
		return false;
	}
	if (NextMessageMutator != None)
		return NextMessageMutator.MutatorTeamMessage(Sender, Receiver, PRI, S, Type, bBeep);
	return true;
}

// A player always gets their own lines and messages that come from no player.
function bool IsMuted(Pawn Receiver, PlayerReplicationInfo PRI)
{
	local NewAssaultHUDInfo Info;

	if (PRI == None || Receiver == None || Receiver.PlayerReplicationInfo == None || PRI == Receiver.PlayerReplicationInfo)
		return false;
	foreach Receiver.ChildActors(class'NewAssaultHUDInfo', Info) {
		if (Info.MuteMode == 2)
			return true;
		if (Info.MuteMode == 1)
			return PRI.Team != Receiver.PlayerReplicationInfo.Team;
	}
	return false;
}

// No number goes to the next mode.
function SetForts(PlayerPawn P, string Arg)
{
	local NewAssaultHUDInfo Info;
	local int M;

	if (P == None)
		return;
	M = -1;
	if (Arg != "")
		M = Clamp(int(Arg), 0, 3);
	foreach P.ChildActors(class'NewAssaultHUDInfo', Info)
		Info.ClientSetFortMode(M);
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
		Seconds = G.SpawnProtectionFor(Other);
		if (Seconds > 0)
			Spawn(class'NewAssaultSpawnProtection', Other).Start(Seconds, G.bProtectedNoBlock);
		G.GiveHUDInfo(PlayerPawn(Other));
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
