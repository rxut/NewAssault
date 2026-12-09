// League Assault's plain console commands, for players who bound them there:
// "throwarmor" and "throwarmour" (1 thigh pads, 2 body armour, 3 shield belt).
// The engine looks for a typed command in the player's inventory too, so every player carries this.
class NewAssaultCommands extends Inventory;

simulated exec function ThrowArmor(optional int Kind)
{
	if (PlayerPawn(Owner) != None)
		PlayerPawn(Owner).ConsoleCommand("mutate throwarmor"@Kind);
}

simulated exec function ThrowArmour(optional int Kind)
{
	ThrowArmor(Kind);
}

defaultproperties
{
	// Not a pickup: the game's pickup check (stock DMMutator) would log it on every spawn.
	bGameRelevant=True
	bHidden=True
	bDisplayableInv=False
	bActivatable=False
	PickupMessage=""
	ItemName=""
}
