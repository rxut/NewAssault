// Map fixes League Assault servers play with: crushing movers, objective names and order,
// starts, pickups and cannons on 15 Assault maps, plus two fixes for every map.
// Ported from League Assault's ServerSideModule (github.com/Sizzl/LeagueAssault, Apache License 2.0).
// Plus MapFixesLA's fixes for AS-Ballistic, AS-Desolate][, AS-GolgothaAL and AS-Overlord,
// its item spawns for AS-Ballistic, AS-Desolate][, AS-Riverbed]l[AL, AS-TheDungeon]l[AL
// and AS-TheProjectEXT5, its pickup changes for AS-BridgePV_beta8 and AS-SaqqaraPE_beta4a1, and
// its fixes for AS-Bridge, AS-Coldersteel, AS-Golgotha][AL (its roof walls also on AS-Golgotha][XT5), AS-RocketCommandSE, AS-Saqqara,
// AS-SnowdunesAL_preview and the AS-TheDungeon]l[ betas.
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
	local NewAssaultFortTouch FT;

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
		else if (Map ~= "AS-Ballistic" || Map ~= "AS-Ballistic_pu") {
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
		// and objectives players complete by reaching them can't stop shots.
		// Their touch area moves to a NewAssaultFortTouch of the same size.
		if (A.IsA('Mover'))
			Mover(A).bUseTriggered = false;
		else if (A.IsA('FortStandard') && FortStandard(A).bTriggerOnly) {
			// Not for one the map gave no collision, such as Meltdown's bomb, which a delivery completes.
			if (A.bCollideActors && A.CollisionRadius > 0 && A.CollisionHeight > 0) {
				FT = Spawn(class'NewAssaultFortTouch',,, A.Location);
				FT.SetCollisionSize(A.CollisionRadius, A.CollisionHeight);
				FT.Fort = FortStandard(A);
			}
			A.SetCollisionSize(0, 0);
			A.bProjTarget = false;
		}
	}

	ApplyMapFixesLA(Map);

	Log("Map fixes applied for"@Map, 'NewAssault');
	Destroy();
}

// The fixes MapFixesLA turns on by default for maps on the servers (github.com/Sizzl/MapFixesLA,
// MIT License, Copyright (c) 2020 Sizzl, by timo and cratos at utassault.net). The item spawns
// come from Ulv's branch (github.com/bondeulv/MapFixesLA, add-project-and-saqqara-changes).
function ApplyMapFixesLA(string Map)
{
	local Dispatcher D;
	local Kicker K;
	local Inventory Inv;
	local Mover M;
	local int i;

	if (Map ~= "AS-Ballistic" || Map ~= "AS-Ballistic_pu") {
		// The teleporter dispatcher turned on "teamtele" and then a misspelled event,
		// so the teleporter never turned off again.
		foreach AllActors(class'Dispatcher', D)
			if (D.Tag == 'latchtele')
				D.OutEvents[1] = 'teamtele';
		// Walls around two warehouse pillars, the arch between them and the pillar tops in the loading bay.
		Block(vect(-1202,-5670,-784), 55, 500); Block(vect(-1165,-5642,-784), 20, 500);
		Block(vect(-1239,-5642,-784), 20, 500); Block(vect(-1220,-5645,-784), 20, 500);
		Block(vect(-1186,-5645,-784), 20, 500);
		Block(vect(-785,-5670,-784), 55, 500); Block(vect(-749,-5642,-784), 20, 500);
		Block(vect(-823,-5642,-784), 20, 500); Block(vect(-805,-5645,-784), 20, 500);
		Block(vect(-770,-5645,-784), 20, 500);
		Block(vect(-999,-5651,-384), 95, 100); Block(vect(-858,-5651,-384), 95, 100);
		Block(vect(-1130,-5651,-384), 95, 100); Block(vect(-785,-5693,-784), 55, 500);
		Block(vect(-747,-5728,-784), 20, 500); Block(vect(-817,-5728,-784), 20, 500);
		Block(vect(-2292,-2890,-435), 20, 50); Block(vect(-2292,-2855,-435), 20, 50);
		Block(vect(-2292,-2700,-435), 20, 50); Block(vect(-2292,-2665,-435), 20, 50);
		Block(vect(-2292,-2505,-435), 20, 50); Block(vect(-2292,-2470,-435), 20, 50);
		Block(vect(-2415,-2346,-435), 20, 50); Block(vect(-2450,-2346,-435), 20, 50);
		Block(vect(-2610,-2346,-435), 20, 50); Block(vect(-2645,-2346,-435), 20, 50);
		Block(vect(-2805,-2346,-435), 20, 50); Block(vect(-2840,-2346,-435), 20, 50);
		// From MapFixesLA's LAS140 tweaks: a player in the warehouse corner is sent to everyone,
		// so nobody vanishes there.
		Spawn(class'NewAssaultRelevancyTrigger',,, vect(-784,-3254,-689)).SetCollisionSize(250, 80);
		// A shield belt 10 seconds after the Generator.
		ItemAt(class'UT_ShieldBelt', vect(-778.608215,-377.934814,-1006.903076), rot(0,0,0), 'powerdestroyed', 10);
	}
	else if (Map ~= "AS-Desolate][") {
		Block(vect(-1673.08,2372.74,-894.18), 1400, 10);
		Spawn(class'NewAssaultMapCollision');
		// League Assault's attacker spawn order (MapFixesLA's LAS140 tweaks, also in the pug server's LeagueAS-SP).
		foreach AllActors(class'Dispatcher', D) {
			if (D.Name == 'Dispatcher0') {
				D.OutEvents[2] = 'newspawn';
				D.OutEvents[3] = 'A2';
			} else if (D.Name == 'Dispatcher1' || D.Name == 'Dispatcher5') {
				D.OutEvents[0] = 'A3';
				D.OutEvents[1] = 'newspawn';
			} else if (D.Name == 'Dispatcher4') {
				D.OutEvents[0] = 'attackfinal';
				D.OutEvents[1] = 'a4';
			} else if (D.Name == 'Dispatcher8') {
				D.OutEvents[0] = 'A2';
				D.OutEvents[1] = 'A1';
			}
		}
		// Body armour after the Lower Levels.
		ItemAt(class'Armor2', vect(-5275.133789,-477.6875,-1106.479858), rot(0,0,0), 'dis1', 0);
	}
	else if (Map ~= "AS-GolgothaAL" || Map ~= "AS-Golgotha_pu") {
		// Two spots where a player didn't show for players who could see them.
		Spawn(class'NewAssaultRelevancyTrigger',,, vect(-1120,-4960,-1312)).SetCollisionSize(600, 200);
		Spawn(class'NewAssaultRelevancyTrigger',,, vect(-960,-5904,-1312)).SetCollisionSize(600, 200);
		// Pushers along the blood wall in the dungeons, so nobody stands on it.
		// InstaGib+ gives each player a local copy of every pusher for prediction, so the
		// server's own stays on the server: both would push on the player's machine.
		for (i = 0; i < 8; i++) {
			K = Spawn(class'Kicker',,, vect(0,-2950,-1949) + vect(1,0,0) * KickerX(i));
			K.SetCollisionSize(150, 20);
			K.KickVelocity = vect(150,150,-80);
			K.RemoteRole = ROLE_None;
		}
	}
	else if (Map ~= "AS-Overlord")
		Spawn(class'NewAssaultMapCollision');
	else if (Map ~= "AS-Riverbed]l[AL")
		// Body armour in the truck after the Compressor.
		ItemAt(class'Armor2', vect(-2340.212158,-3763.42041,975.493347), rot(0,0,0), 'DP2', 0);
	else if (Map ~= "AS-TheDungeon]l[AL")
		// Body armour at the boots 10 seconds after the skull lock's dispatcher fires skullboom.
		ItemAt(class'Armor2', vect(11218.932617,11338.771484,1018.700195), rot(0,0,0), 'skullboom', 10);
	else if (Map ~= "AS-TheProjectEXT5") {
		// A rocket launcher on the bridge under the panel shield switch and rockets near the switch.
		Spawn(class'UT_Eightball',,, vect(-1227.281006,-5216.09375,1007.294189), rot(0,-48884,0));
		Spawn(class'RocketPack',,, vect(-1232.739258,-5205.072266,1268.9729));
	}
	else if (Map ~= "AS-BridgePV_beta8") {
		// Three bullet boxes become rifle shells, the defenders' belt becomes body armour.
		foreach AllActors(class'Inventory', Inv) {
			if (Inv.Name == 'BulletBox3' || Inv.Name == 'BulletBox4' || Inv.Name == 'BulletBox11') {
				Level.Game.BaseMutator.ReplaceWith(Inv, "Botpack.RifleShell");
				Remove(Inv);
			} else if (Inv.Name == 'UT_ShieldBelt0') {
				Level.Game.BaseMutator.ReplaceWith(Inv, "Botpack.Armor2");
				Remove(Inv);
			}
		}
		// A big health pack in the box at the attackers' start and a rocket launcher
		// by the sniper rifle and flak cannon at the underwater teleporter exit.
		Spawn(class'HealthPack',,, vect(-3120.438721,581.074585,792.103943));
		Spawn(class'UT_Eightball',,, vect(295.72644,-448.705444,-1373.900024));
	}
	else if (Map ~= "AS-SaqqaraPE_beta4a1")
		// A rocket launcher on the bridge under the panel shield switch.
		Spawn(class'UT_Eightball',,, vect(-422.773407,3849.777588,-151), rot(-332,-11696,0));
	else if ((Left(Map, 10) ~= "AS-Saqqara") && !(Left(Map, 12) ~= "AS-SaqqaraPE"))
		Spawn(class'NewAssaultMusicOff');
	else if (Map ~= "AS-Coldersteel")
		FixColdersteel();
	else if (Map ~= "AS-RocketCommandSE")
		FixRocketCommandSE();
	else if (Map ~= "AS-Golgotha][AL" || Map ~= "AS-Golgotha][XT5") {
		// The hole in the roof at the start. Golgotha][XT5 has the same hole (Ulv).
		Block(vect(-4217.195801,3266.204590,-1162.392578), 60, 10);
		Block(vect(-4253.23291,3308.805908,-1162.392578), 60, 10);
		Block(vect(-4253.098145,3200.064453,-1162.392578), 60, 10);
		Block(vect(-4274.643066,3132.049805,-1162.392578), 60, 10);
		Block(vect(-4284.736816,3052.366943,-1162.392578), 60, 10);
		Spawn(class'NewAssaultMapCollision');
	}
	else if (Map ~= "AS-SnowdunesAL_preview") {
		Block(vect(4156.974609,-2480.983887,-653), 240, 15);
		Block(vect(4032.196533,-2296.87915,-653), 240, 15);
		Block(vect(4094.547363,-2373.578369,-653), 240, 15);
		Block(vect(3901.788574,-2187.179932,-653), 240, 15);
		Block(vect(3839.057617,-2041.466553,-653), 200, 15);
	}
	else if (Map ~= "AS-TheDungeon]l[beta2_e" || Map ~= "AS-Dungeon]l[ALbeta2" || Map ~= "AS-TheDungeon]l[beta2") {
		// The door stays open once opened.
		foreach AllActors(class'Mover', M)
			if (M.Name == 'Mover3') {
				M.MoverEncroachType = ME_CrushWhenEncroach;
				M.StayOpenTime = 99999;
				M.InitialState = 'TriggerOpenTimed';
			}
		foreach AllActors(class'Dispatcher', D)
			if (D.Name == 'Dispatcher7')
				D.Destroy();
	}
	if (Map ~= "AS-Bridge")
		FixBridge();
}

// Solid trees with a wall under each, and players at six spots show for everyone.
function FixBridge()
{
	local Decoration T;

	foreach AllActors(class'Decoration', T)
		if (T.IsA('Tree2') || T.IsA('Tree3') || T.IsA('Tree4'))
			Block(T.Location - vect(0,0,325), 20 * T.DrawScale, 200);
	Spawn(class'NewAssaultMapCollision');
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(734,-5712,144)).SetCollisionSize(30, 30);
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(686.426147,-5712,144)).SetCollisionSize(30, 30);
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(155.852341,-5728,144)).SetCollisionSize(40, 30);
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(273.278503,-5712,144)).SetCollisionSize(25, 30);
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(638,-5712,144)).SetCollisionSize(30, 30);
	Spawn(class'NewAssaultRelevancyTrigger',,, vect(221,-5728,128)).SetCollisionSize(35, 30);
}

function FixRocketCommandSE()
{
	local FortStandard F;
	local Actor A;
	local Mover M;
	local NewAssaultBlocker B;
	local int i;

	if (Level.Title != "Rocket Command [Second Edition]")
		return;
	foreach AllActors(class'FortStandard', F) {
		if (F.Name == 'FortStandard9')
			F.SetLocation(vect(-13110.313477,-2717.143555,106.599998));
		else if (F.Name == 'FortStandard17')
			F.SetLocation(vect(-5616.643066,-4362.471191,-590.89917));
		else if (F.Name == 'FortStandard25')
			F.SetLocation(vect(-14446.114258,1052.59668,100.599998));
		else if (F.Name == 'FortStandard26') {
			F.SetLocation(vect(-10915.303711,-2594.994629,534.496704));
			F.SetCollisionSize(30, 30);
		}
	}
	foreach AllActors(class'Actor', A) {
		if (A.Name == 'ShockRifle4')
			A.Destroy();
		else if (A.Name == 'BulletBox5')
			A.SetLocation(vect(8434.818359,5831.952148,36.099785));
		else if (A.Name == 'BulletBox6')
			A.SetLocation(vect(8478.554688,5734.411133,35.099937));
		else if (A.Name == 'TeamTrigger2')
			A.SetCollisionSize(30, 20);
	}
	Spawn(class'PulseGun',,, vect(-4130,-1820,-617));
	foreach AllActors(class'Mover', M)
		if (M.Name == 'Mover66' || M.Name == 'Mover53') {
			M.MoveTime = 0.5;
			M.bDamageTriggered = true;
			M.StayOpenTime = 6;
		}
	// Walls at the side door that go away when it opens.
	for (i = 0; i < 4; i++) {
		if (i == 0)
			B = Spawn(class'NewAssaultBlocker',,, vect(-8310,-500,-550));
		else
			B = Spawn(class'NewAssaultBlocker',,, vect(-8444,-430,-520) + vect(28,0,0) * (i - 1));
		if (B == None)
			continue;
		if (i == 0)
			B.SetCollisionSize(55, 150);
		else
			B.SetCollisionSize(70, 150);
		B.Tag = 'SideDoorDisp';
	}
}

function FixColdersteel()
{
	local Actor A;
	local SpecialEvent SE;
	local TeamTrigger TT;
	local string N;

	Spawn(class'NewAssaultDefenderDeath',,, vect(-16069,-6966,-1213)).SetCollisionSize(250, 1000);
	Spawn(class'NewAssaultDefenderDeath',,, vect(-16069,-9399,-1213)).SetCollisionSize(250, 1000);
	Still(class'UT_Eightball', vect(-16080,-6740,-1250), rot(0,624,0));
	Spawn(class'RocketPack',,, vect(-16290,-6720,-1250), rot(0,-1000,0));
	Spawn(class'RocketPack',,, vect(-16344,-6720,-1250), rot(0,-1000,0));
	Still(class'UT_Eightball', vect(-16085,-9660,-1250), rot(0,300,0));
	Spawn(class'RocketPack',,, vect(-16350,-9640,-1250), rot(0,-500,0));
	Spawn(class'RocketPack',,, vect(-16295,-9640,-1250), rot(0,-500,0));
	Still(class'SniperRifle', vect(-10450,-8650,-2080), rot(0,624,0));
	Still(class'BulletBox', vect(-10350,-8650,-2060), rot(0,624,0));
	Still(class'BulletBox', vect(-10550,-8650,-2130), rot(0,624,0));
	Still(class'UT_Eightball', vect(-850,-620,-990), rot(0,624,0));
	Spawn(class'RocketPack',,, vect(-840,-665,-990));
	Spawn(class'RocketPack',,, vect(-840,-570,-990));
	A = Spawn(class'ThighPads',,, vect(-1310.788208,40,-964.191406));
	if (A != None)
		Inventory(A).RespawnTime = 20;
	Still(class'Minigun2', vect(-4510,-5600,-1250), rot(16500,0,0));
	// Everyone is told when attackers reach the roof.
	SE = Spawn(class'SpecialEvent');
	SE.bBroadcast = true;
	SE.Message = "Attackers are on the roof";
	SE.Tag = 'RoofWarning';
	TT = Spawn(class'TeamTrigger',,, vect(5550,350,-110));
	TT.SetCollisionSize(1800, 120);
	TT.Team = 0;
	TT.RepeatTriggerTime = 5;
	TT.Event = 'RoofWarning';

	foreach AllActors(class'Actor', A) {
		N = Mid(string(A), InStr(string(A), ".") + 1);
		if (N ~= "Mover48" || N ~= "Mover52")
			Mover(A).MoverEncroachType = ME_IgnoreWhenEncroach;
		else if (N ~= "PlayerStart5") MoveStart(A, vect(-10794,-8140,-2142), rot(0,3008,0));
		else if (N ~= "PlayerStart67") MoveStart(A, vect(-10794,-8451,-2142), rot(0,3008,0));
		else if (N ~= "PlayerStart1") MoveStart(A, vect(-7700,-9030,-1624), rot(0,179720,0));
		else if (N ~= "PlayerStart66") MoveStart(A, vect(-7866,-9530,-1495), rot(0,-39052,0));
		else if (N ~= "PlayerStart11") MoveStart(A, vect(-7766,-9530,-1495), rot(0,-39052,0));
		else if (N ~= "PlayerStart12") MoveStart(A, vect(-7666,-9530,-1495), rot(0,-39052,0));
		else if (N ~= "PlayerStart13") MoveStart(A, vect(-7566,-9530,-1495), rot(0,-39052,0));
		else if (N ~= "PlayerStart21") MoveStart(A, vect(-7650,-8281,-1495), rot(0,97484,0));
		else if (N ~= "PlayerStart3") MoveStart(A, vect(-7650,-8381,-1495), rot(0,97484,0));
		else if (N ~= "PlayerStart65") MoveStart(A, vect(-7650,-8181,-1495), rot(0,97484,0));
		else if (N ~= "PlayerStart47") MoveStart(A, vect(-1115.233887,291.258667,-957.90863), rot(0,-30812,0));
		else if (N ~= "PlayerStart52") MoveStart(A, vect(-1145.233887,391.258667,-957.90863), rot(0,-30812,0));
		else if (N ~= "PlayerStart48") MoveStart(A, vect(-1015.233887,300,-957.90863), rot(0,101348,0));
		else if (N ~= "PlayerStart38") MoveStart(A, vect(-1015.233887,391.258667,-957.90863), rot(0,101348,0));
		else if (N ~= "PlayerStart30") MoveStart(A, vect(-800,410,-957.9198), rot(0,101348,0));
		else if (N ~= "PlayerStart51") MoveStart(A, vect(-900,410,-957.9198), rot(0,101348,0));
		else if (N ~= "PlayerStart49") MoveStart(A, vect(-870,480,-957.9198), rot(0,101348,0));
		else if (N ~= "PlayerStart50") MoveStart(A, vect(-870,340,-957.9198), rot(0,101348,0));
		else if (N ~= "PlayerStart56") MoveStart(A, vect(6540,-800,-919), rot(0,23776,0));
		else if (N ~= "PlayerStart62") MoveStart(A, vect(6630,-890,-919), rot(0,23776,0));
		else if (N ~= "PlayerStart69") MoveStart(A, vect(6748.633789,1775.126709,-919.900208), rot(0,-25796,0));
		else if (N ~= "PlayerStart68") MoveStart(A, vect(6647.633789,1675.126709,-919.900208), rot(0,-25796,0));
		else if (N ~= "PlayerStart64") MoveStart(A, vect(6517.633789,1555.126709,-919.900208), rot(0,-25796,0));
		else if (A.IsA('TeamCannon') || A.IsA('MinigunCannon') || A.IsA('UDamage') || A.IsA('UT_invisibility'))
			A.Destroy();
		else if (N ~= "Rocketpack23" || N ~= "Rocketpack24" || N ~= "Rocketpack25" || N ~= "Rocketpack26"
			|| N ~= "Rocketpack27" || N ~= "Rocketpack28" || N ~= "Rocketpack4" || N ~= "Rocketpack5"
			|| N ~= "Bladehopper8" || N ~= "Bladehopper9" || N ~= "Bladehopper11" || N ~= "Bladehopper13"
			|| N ~= "Miniammo5" || N ~= "Miniammo17" || N ~= "ShockCore4" || N ~= "ShockCore6"
			|| N ~= "FlakAmmo6" || N ~= "FlakAmmo8" || N ~= "TarydiumBarrel")
			A.Destroy();
		else if (N ~= "ShockRifle3") {
			A.SetLocation(vect(-4602,-5250,-1271));
			A.SetRotation(rot(0,0,0));
		}
		else if (N ~= "ShockCore9") A.SetLocation(vect(-4602,-5290,-1259));
		else if (N ~= "ShockCore7") A.SetLocation(vect(-4602,-5210,-1259));
		else if (N ~= "Armor4") A.SetLocation(vect(-4554,-4520,-1249.909424));
		else if (N ~= "Dispatcher0") {
			Dispatcher(A).OutEvents[0] = 'attackerStart2';
			Dispatcher(A).OutEvents[1] = 'attackerStart1';
			Dispatcher(A).OutEvents[2] = 'defenderStart2';
			Dispatcher(A).OutEvents[3] = 'defenderStart1b';
			Dispatcher(A).OutEvents[4] = 'defenderStart1';
		}
		else if (N ~= "Dispatcher1") {
			Dispatcher(A).OutEvents[0] = 'attackerStart4';
			Dispatcher(A).OutEvents[1] = 'attackerStart3';
			Dispatcher(A).OutEvents[2] = 'defenderStart4';
			Dispatcher(A).OutEvents[3] = 'defenderStart3';
		}
		else if (N ~= "Dispatcher2") {
			Dispatcher(A).OutEvents[0] = 'attackerStart3';
			Dispatcher(A).OutEvents[1] = 'attackerStart2';
			Dispatcher(A).OutEvents[2] = 'defenderStart3';
			Dispatcher(A).OutEvents[3] = 'defenderStart2';
		}
		else if (N ~= "Dispatcher3") {
			Dispatcher(A).OutEvents[0] = 'attackerStart5';
			Dispatcher(A).OutEvents[1] = 'attackerStart4';
			Dispatcher(A).OutEvents[2] = 'defenderStart5';
			Dispatcher(A).OutEvents[3] = 'defenderStart4';
		}
		else if (N ~= "Dispatcher4") {
			Dispatcher(A).OutEvents[0] = 'defenderStart1b';
			Dispatcher(A).OutEvents[1] = 'defenderStart1a';
		}
		else if (N ~= "FortStandard0") {
			FortStandard(A).FortName = "Laser fence";
			FortStandard(A).DestroyedMessage = "deactivated";
		}
		else if (N ~= "FortStandard1") {
			FortStandard(A).FortName = "Hanger door release 1";
			FortStandard(A).DestroyedMessage = "engaged";
		}
		else if (N ~= "FortStandard2") {
			FortStandard(A).FortName = "Hanger door release 2";
			FortStandard(A).DestroyedMessage = "engaged";
		}
		else if (N ~= "FortStandard3") {
			FortStandard(A).FortName = "The crew quarters";
			FortStandard(A).DestroyedMessage = "are now accessable";
		}
		else if (N ~= "FortStandard9") {
			FortStandard(A).FortName = "The Snowfield";
			FortStandard(A).DestroyedMessage = "has been reached";
		}
		else if (N ~= "FortStandard12")
			A.SetLocation(vect(9000,400,-600));
	}
}

// A pickup that stays still instead of turning.
function Still(class<Inventory> C, vector Where, rotator R)
{
	local Inventory I;

	I = Spawn(C,,, Where, R);
	if (I != None)
		I.bRotatingPickup = false;
}

// Map spawn points can't move: this one is turned off and gets a copy at the new spot.
// The old one also loses its tag, so the map's events switch only the copy.
function MoveStart(Actor A, vector Where, rotator R)
{
	local PlayerStart S;
	local NewAssaultPlayerStart C;

	S = PlayerStart(A);
	if (S == None)
		return;
	C = Spawn(class'NewAssaultPlayerStart',, S.Tag, Where, R);
	if (C == None)
		return;
	C.TeamNumber = S.TeamNumber;
	C.bEnabled = S.bEnabled;
	S.bEnabled = false;
	S.Tag = 'NewAssaultMovedStart';
}

function ItemAt(class<Inventory> C, vector Where, rotator R, name Event, float Delay)
{
	local NewAssaultItemSpawner S;

	S = Spawn(class'NewAssaultItemSpawner',,, Where, R);
	S.SpawnClass = C;
	S.Tag = Event;
	S.SpawnDelay = Delay;
}

function float KickerX(int i)
{
	switch (i) {
	case 0: return -2561;
	case 1: return -2849;
	case 2: return -2273;
	case 3: return -2041;
	case 4: return -1817;
	case 5: return -1537;
	case 6: return -1249;
	}
	return -945;
}

function Block(vector Where, float Radius, float Height)
{
	local NewAssaultBlocker B;

	B = Spawn(class'NewAssaultBlocker',,, Where);
	if (B != None)
		B.SetCollisionSize(Radius, Height);
}

// The engine keeps spawn points (they can't be destroyed), so those are switched off.
function Remove(Actor A)
{
	if (PlayerStart(A) != None)
		PlayerStart(A).bEnabled = false;
	else
		A.Destroy();
}
