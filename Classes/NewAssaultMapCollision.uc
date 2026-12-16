// Map fixes that resize pieces of the map itself. Those pieces sit in every player's
// copy of the map too, so this actor goes to every player and changes them there as well.
// From MapFixesLA (github.com/Sizzl/MapFixesLA, MIT License, Copyright (c) 2020 Sizzl).
class NewAssaultMapCollision extends Info;

simulated function PostBeginPlay()
{
	local Actor A;
	local string Map, N;
	local int i;

	Super.PostBeginPlay();
	Map = Left(string(Level), InStr(string(Level), "."));
	foreach AllActors(class'Actor', A) {
		N = Mid(string(A), InStr(string(A), ".") + 1);
		if (Map ~= "AS-Desolate][" && A.IsA('Pipe')) {
			// Pipes players got stuck on or slipped between.
			if (N ~= "Pipe89" || N ~= "Pipe90" || N ~= "Pipe97")
				A.SetCollisionSize(50, 300);
			else if (N ~= "Pipe50" || N ~= "Pipe51")
				A.SetCollisionSize(30, 70);
			else {
				// The pipe columns: Pipe4, Pipe7, Pipe9 to Pipe21 and Pipe25 to Pipe49.
				i = int(Mid(N, 4));
				if (i == 4 || i == 7 || (i >= 9 && i <= 21) || (i >= 25 && i <= 49))
					A.SetCollisionSize(48, 800);
			}
		}
		else if (Map ~= "AS-Overlord" && A.IsA('BlockAll') && N != "BlockAll6")
			// The walls along the beach, made high enough that nobody gets over them.
			A.SetCollisionSize(450, 10000);
		else if (Map ~= "AS-Bridge" && (A.IsA('Tree2') || A.IsA('Tree3') || A.IsA('Tree4'))) {
			// Trees players went through or got stuck in.
			A.SetCollision(true, true, true);
			A.SetCollisionSize(20 * A.DrawScale, 160);
		}
		else if (Map ~= "AS-Golgotha][AL" && (A.Name == 'Light420' || A.IsA('TriggerLight'))) {
			// Lights that cost players a lot of frames.
			A.LightType = LT_None;
			A.bDynamicLight = false;
		}
	}
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	NetUpdateFrequency=1
}
