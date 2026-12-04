// A player standing in this area is sent to everyone, wherever they are. Some map
// spots hid a player from players who could see them. From MapFixesLA's RelevancyTrigger.
class NewAssaultRelevancyTrigger extends Triggers;

function Touch(Actor A)
{
	if (Pawn(A) != None && Pawn(A).bIsPlayer)
		A.bAlwaysRelevant = true;
}

function UnTouch(Actor A)
{
	if (Pawn(A) != None && Pawn(A).bIsPlayer && A.default.bAlwaysRelevant == false)
		A.bAlwaysRelevant = false;
}
