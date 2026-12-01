// Map fixes League Assault servers play with: crushing movers, objective names and order,
// starts, pickups and cannons on 15 Assault maps, plus two fixes for every map.
// Ported from League Assault's ServerSideModule (github.com/Sizzl/LeagueAssault, Apache License 2.0).
class NewAssaultMapFixes extends Info;

function Apply(NewAssault G)
{
	local Actor A;
	local string Map, N;
	local Miniammo MA;
	local TeamTrigger TT;
	local TeamCannon TC;
	local minigun2 MG;
	local rotator R;

	Map = Left(string(Level), InStr(string(Level), "."));

	foreach AllActors(class'Actor', A) {
		N = Mid(string(A), InStr(string(A), ".") + 1);

		if (Map ~= "AS-Frigate") {
			if (N ~= "flakammo3" || N ~= "flakammo2")
				Inventory(A).RespawnTime = 10.0;
			else if (N ~= "PlayerStart10")
				PlayerStart(A).bEnabled = false;
		}
		else if (Map ~= "AS-Rook") {
			if (N ~= "Mover13")
				Mover(A).MoverEncroachType = ME_CrushWhenEncroach;
			else if (A.IsA('Mover'))
				Mover(A).MoverEncroachType = ME_IgnoreWhenEncroach;
			else if (N ~= "FortStandard1")
				FortStandard(A).FortName = "Chain 1";
			else if (N ~= "FortStandard0")
				FortStandard(A).FortName = "Chain 2";
			else if (N ~= "FortStandard3")
				FortStandard(A).FortName = "Escape!";
		}
		else if (Map ~= "AS-Overlord") {
			if (N ~= "Mover6" || N ~= "Mover7")
				Mover(A).MoverEncroachType = ME_CrushWhenEncroach;
			else if (N ~= "PlayerStart25" || N ~= "Trigger2")
				Remove(A);
			else if (N ~= "TeamTrigger3")
				A.SetCollisionSize(A.CollisionRadius * 2 / 3, A.CollisionHeight);
			else if (N ~= "FortStandard3") {
				FortStandard(A).bFlashing = false;
				FortStandard(A).FortName = "Main Gun Control";
			}
			else if (N ~= "FortStandard4") {
				FortStandard(A).FortName = "The Boiler Room";
				FortStandard(A).DestroyedMessage = "has been breached.";
			}
			else if (N ~= "FortStandard0") {
				FortStandard(A).FortName = "The Beachhead";
				FortStandard(A).DestroyedMessage = "has been breached.";
			}
			else if (N ~= "SniperRifle0") {
				MA = Spawn(class'Miniammo',,, vect(450, 1712, -1744), A.Rotation);
				if (MA != None) MA.RespawnTime = 5.0;
				MA = Spawn(class'Miniammo',,, vect(235, 1761, -1744), A.Rotation);
				if (MA != None) MA.RespawnTime = 5.0;
			}
			else if (N ~= "MortarSpawner0") {
				MortarSpawner(A).ShellSpeed = 500.0;
				MortarSpawner(A).RateOfFire = 8;
				MortarSpawner(A).ShellDamage = 100;
				MortarSpawner(A).Deviation = 800;
			}
		}
		else if (Map ~= "AS-Mazon") {
			if (N ~= "Mover4" || N ~= "Mover5" || N ~= "Mover6")
				Mover(A).MoverEncroachType = ME_CrushWhenEncroach;
			else if (N ~= "PlayerStart4" || N ~= "PlayerStart3" || N ~= "PlayerStart11" || N ~= "PlayerStart12" || N ~= "PlayerStart20")
				Remove(A);
		}
		else if (Map ~= "AS-HiSpeed") {
			if (N ~= "Mover5")
				A.SetCollision(false);
			else if (N ~= "Mover1" || N ~= "Mover2")
				Mover(A).MoverEncroachType = ME_IgnoreWhenEncroach;
		}
		else if (Map ~= "AS-Lavafort][") {
			if (N ~= "FortStandard7") {
				FortStandard(A).FortName = "The lava cave";
				FortStandard(A).DestroyedMessage = "has been entered!";
			}
			else if (N ~= "FortStandard6") {
				FortStandard(A).FortName = "The fort";
				FortStandard(A).DestroyedMessage = "has been entered!";
			}
			else if (N ~= "FortStandard4") {
				FortStandard(A).FortName = "The lift";
				FortStandard(A).DestroyedMessage = "has been passed!";
			}
			else if (N ~= "FortStandard3") {
				FortStandard(A).FortName = "The entrance cave";
				FortStandard(A).DestroyedMessage = "has been breached!";
			}
			else if (N ~= "FortStandard5" || N ~= "MinigunCannon0")
				Remove(A);
			else if (N ~= "FortStandard2")
				FortStandard(A).DefensePriority = 20;
		}
		else if (Map ~= "AS-Bridge") {
			if (N ~= "FortStandard3") {
				FortStandard(A).FortName = "The base";
				FortStandard(A).DestroyedMessage = "has been entered!";
			}
			else if (N ~= "FortStandard7") {
				FortStandard(A).FortName = "The bridge";
				FortStandard(A).DestroyedMessage = "has been reached!";
			}
			else if (N ~= "FortStandard22") {
				A.SetCollisionSize(A.CollisionRadius * 2 / 3, A.CollisionHeight);
				TT = Spawn(class'TeamTrigger', A, A.Tag, vect(2768, -1255, 1478), A.Rotation);
				if (TT != None) {
					TT.Team = 0;
					TT.Event = 'FF';
				}
			}
			else if (N ~= "Mover16" || N ~= "Mover17" || N ~= "Mover18" || N ~= "Mover19")
				A.SetCollision(false);
		}
		else if (Map ~= "AS-Ballistic") {
			if (N ~= "FortStandard3") {
				FortStandard(A).FortName = "Nuclear strike";
				FortStandard(A).DestroyedMessage = "underway!";
				FortStandard(A).DefensePriority = 0;
			}
			else if (N ~= "FortStandard1")
				A.SetCollisionSize(A.CollisionRadius, A.CollisionHeight * 2 / 3);
			else if (N ~= "FortStandard2")
				FortStandard(A).DefensePriority = 10;
			else if (N ~= "Mover22" || N ~= "Mover28") {
				Mover(A).EncroachDamage = 1;
				Mover(A).MoverEncroachType = ME_IgnoreWhenEncroach;
			}
		}
		else if (Map ~= "AS-Asthenosphere") {
			if (N ~= "Mover21" || N ~= "Mover26")
				Mover(A).MoverEncroachType = ME_CrushWhenEncroach;
			else if (N ~= "Mover0" || N ~= "Mover2" || N ~= "Mover3" || N ~= "Mover4" || N ~= "Mover17" || N ~= "Mover18" || N ~= "Mover19" || N ~= "Mover20" || N ~= "Mover32" || N ~= "Mover35")
				Mover(A).MoverEncroachType = ME_IgnoreWhenEncroach;
			else if (N ~= "ShockCore4" || N ~= "ShockCore15" || N ~= "RocketPack9" || N ~= "RocketPack11")
				Remove(A);
			else if (N ~= "ShockCore20" || N ~= "ShockCore19" || N ~= "ShockCore11" || N ~= "ShockCore12") {
				G.BaseMutator.ReplaceWith(A, "Botpack.HealthVial");
				Remove(A);
			}
			else if (N ~= "FortStandard8") {
				R.Yaw = -16264;
				TC = Spawn(class'TeamCannon', A, A.Tag, vect(0, -5628, 40.4), R);
				if (TC != None) {
					TC.MyTeam = 1;
					TC.ProjectileType = class'ShockProj';
				}
				TC = Spawn(class'TeamCannon', A, A.Tag, vect(0, -4848, 40.4), R);
				if (TC != None)
					TC.ProjectileType = class'RocketMk2';
				R.Yaw = 0;
				Spawn(class'ThighPads', A, A.Tag, vect(-336, -11800, -32), R);
				Spawn(class'ThighPads', A, A.Tag, vect(336, -11800, -32), R);
			}
		}
		else if (Map ~= "AS-OceanFloor") {
			if (N ~= "PAmmo0" || N ~= "PAmmo1") {
				G.BaseMutator.ReplaceWith(A, "Botpack.ShockCore");
				Remove(A);
			}
			else if (N ~= "PulseGun0") {
				MG = Spawn(class'minigun2', A.Owner, A.Tag, vect(215, -293, 2053), A.Rotation);
				if (MG != None)
					MG.bRotatingPickup = false;
				Remove(A);
			}
			else if (N ~= "ShockCore1" || N ~= "ShockCore2") {
				G.BaseMutator.ReplaceWith(A, "Botpack.Miniammo");
				Remove(A);
			}
		}
		else if (Map ~= "AS-OceanFloorAL") {
			if (A.IsA('Squid') || A.IsA('GiantManta') || A.IsA('Devilfish'))
				Remove(A);
		}
		else if (Map ~= "AS-RiverbedAL") {
			if (N ~= "SteelBox0" || N ~= "SteelBox2")
				Remove(A);
			else if (N ~= "FortStandard1")
				FortStandard(A).DefensePriority = 100;
			else if (N ~= "FortStandard0")
				FortStandard(A).DefensePriority = 50;
		}
		else if (Map ~= "AS-Riverbed]l[AL") {
			if (N ~= "FortStandard0")
				FortStandard(A).DefensePriority = 100;
			else if (N ~= "FortStandard1")
				FortStandard(A).DefensePriority = 90;
			else if (N ~= "FortStandard2")
				FortStandard(A).DefensePriority = 80;
			else if (N ~= "FortStandard6" || N ~= "FortStandard7")
				FortStandard(A).DefensePriority = 70;
			else if (N ~= "FortStandard3")
				FortStandard(A).DefensePriority = 60;
			else if (N ~= "FortStandard5")
				FortStandard(A).DefensePriority = 50;
		}
		else if (Map ~= "AS-GuardiaAL") {
			if (A.IsA('FlakAmmo'))
				Remove(A);
		}
		else if (Map ~= "AS-GolgothaAL") {
			if (A.IsA('PulseGun')) {
				G.BaseMutator.ReplaceWith(A, "Botpack.Miniammo");
				Remove(A);
			}
		}
		else if (Map ~= "AS-AutoRIP") {
			if (A.IsA('TeamTrigger') && int(Mid(N, 11)) >= 6 && int(Mid(N, 11)) <= 23 && Left(N, 11) ~= "TeamTrigger")
				Remove(A);
			else if (N ~= "PressureZone0")
				Remove(A);
			else if (N ~= "Mover4") {
				A.Tag = 'HJDJSHTICHFK';
				Mover(A).DoOpen();
			}
		}

		if (A.bDeleteMe)
			continue;
		// Every map: players can't open movers by grabbing them,
		// and objectives only events complete can't stop shots.
		if (A.IsA('Mover'))
			Mover(A).bUseTriggered = false;
		else if (A.IsA('FortStandard') && FortStandard(A).bTriggerOnly) {
			A.SetCollisionSize(0, 0);
			A.bProjTarget = false;
		}
	}

	Log("Map fixes applied for"@Map, 'NewAssault');
	Destroy();
}

// The engine keeps spawn points (they can't be destroyed), so those are switched off.
function Remove(Actor A)
{
	if (PlayerStart(A) != None)
		PlayerStart(A).bEnabled = false;
	else
		A.Destroy();
}
