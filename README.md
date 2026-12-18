# NewAssault

Stock Assault for Unreal Tournament 469 plus the gameplay League Assault servers play with. It runs with any player mod such as [InstaGib+](https://github.com/rxut/InstaGibPlus) and needs nothing from it. When InstaGib+ releases a new version you only swap the InstaGib+ package.

## What it adds

* **The warmup leaves the map untouched.** Until the match starts nobody can complete an objective, press a button that starts something, or open a door by shooting it. At the start every object goes back to how the map set it up. Doors that close again by themselves still open during warmup so players can move around the map. Doors and gates that only an objective or a button opens let players walk through them in warmup. They are solid again when the match starts. Anything else a trigger sets off waits for the match too, such as kill zones and moving blades. A mover that opens when a player walks into it or stands on it still works in warmup even if it sets off another event. None of the stock Assault maps has one.
* **Spawn protection.** After spawning a player takes no damage and no push from anything but their own shots. It lasts 2 seconds for attackers and 1 for defenders as on League Assault servers with ESP. The time starts when the player leaves the spawn spot. The player shows see-through and fades in while it lasts.
* **Spawn protection per map.** Like League Assault's ESP mutator a map can give one side or one group of spawn points its own time. The list from ESP comes with it: Bridge, DesertStorm, Asthenosphere, Ballistic, GolgothaAL, Riverbed]l[, GekokujouAL][ and TheDungeon]l[AL. With `bProtectedNoBlock=True` other players walk through a player who is still protected.
* **Team pauses.** `mutate pause` pauses the game after a 5 second warning. Each team has 3 minutes of pause time. The team that paused types `mutate cancelpause` to resume. The game also resumes by itself once that team's time is used up. An admin can end any pause. InstaGib+'s own pause when a player drops still works next to it.
* **Match mode.** An admin runs a match over several maps with team names, a score that carries from map to map and a password for each team. A player who joins with the red or blue password lands on that team. Team changes are off during a match. The score shows in the server name and in the extended HUD. A match ends after its last map, when an admin ends it, or after the server has been empty for 5 minutes.
* **Objectives on the scoreboard.** Under the teams the scoreboard lists the objectives in large text, as on League Assault. Each objective's name is gold. Under it is who completed it in green, or "Not completed" in red. It shows at the end of a map too.
* **Team chat tag.** Team chat lines start with "(Team)", so they don't look like lines everyone sees.
* **Extended HUD.** On the left of the screen: the match score, the objectives with the ones already done in green, and each teammate's health, armour, weapon, ammo and location. Nobody gets this information about the other team. The NewAssault window or `mutate hud` switches it off and on. The game remembers the choice.
* **Show FortStandards.** A flag on every objective that is still open. The choices are Off, On (Eavy mode) in the world, Always On Top through walls, and Huge (UtoaP mode), big and through walls. Set it in the NewAssault window, or with `mutate forts` (next choice) and `mutate forts 0` to `3`. The flags start on (Eavy mode). A flag goes away when its objective is done. The game remembers the choice.
* **NewAssault window.** `!assault` in chat (or `mutate assault`, for a key bind) opens a small window with Show FortStandards, the extended HUD switch, Mute Mode and No Minigun Muzzle Flash. Nobody else sees the `!assault` line.
* **No Minigun Muzzle Flash.** In the NewAssault window a player can hide the muzzle flash of their own minigun in first person. Only their own screen changes. The game remembers the choice.
* **Mute Mode.** In the NewAssault window a player can pick Mute Enemy Messages or Mute ALL Messages. The server stops sending them those lines. The scoreboard shows MUTE ENEMY or MUTE ALL in red under that player's ping, so everyone knows. Their own lines and server messages always show. Spoken messages are not muted. The game remembers the choice and says so at the start of each map while it is on.
* **Spawn points.** A player spawns at a random start of their side. It's never the start used last and never one somebody stands on.
* **Starting weapons.** Hammer and two Enforcers.
* **Who defends.** Part 1 starts with the team set in `CurrentDefender` defending. The team that wins a map attacks first on the next one.
* **Standard settings.** Hardcore at normal game speed, air control 0.35, weapons stay, players respawn at once, no commanders. Cannons have 100 health.
* **No suicide penalty.** Killing yourself or dying to the level costs no point.
* **Team balance.** When one team has 2 or more players more than the other for 60 seconds the next player of the bigger team who dies respawns on the other team.
* **Switching teams.** `mutate changeteams` moves you between attackers and defenders. The server takes it at most once every 2 seconds. Your shots still in flight are removed when you switch.
* **Throwing armour to a teammate.** `mutate throwarmor` drops the first armour you carry. `mutate throwarmor 1` drops thigh pads, `2` body armour and `3` a shield belt. `throwarmour` works too. League Assault's plain `throwarmor` and `throwarmour` commands work as well, so old binds keep working. To bind it to G type `set input G throwarmor` in the console.
* **Map fixes.** Crushing movers, objective names and order, spawn points, pickups and cannons on Frigate, Rook, Overlord, Mazon, HiSpeed, Lavafort][, Bridge, Ballistic, Asthenosphere, OceanFloor, OceanFloorAL, RiverbedAL, Riverbed]l[AL, GuardiaAL, GolgothaAL and AutoRIP. On every map players can't open movers by grabbing them. Objectives players complete by reaching them never stop shots, and reaching them still completes them.
* **More map fixes from MapFixesLA.** Ballistic's team teleporter turns off again, and invisible walls close gaps at the warehouse pillars, the arch and the loading bay pillar tops. A player in Ballistic's warehouse corner shows for everyone. Desolate][ gets solid pipe columns, an invisible floor piece and League Assault's order of attacker spawn points. GolgothaAL pushes players off the blood wall in the dungeons, and players in two outside spots show for everyone who can see them. Overlord's beach walls are high enough that nobody gets over them. Walls and resized pieces are the same on the server and on every player's machine.
* **Pickups that appear during the map, from MapFixesLA.** Ballistic gets a shield belt 10 seconds after the Generator. Body armour appears on Desolate][ after the Lower Levels, in Riverbed]l[AL's truck after the Compressor and at TheDungeon]l[AL's boots after the Skull Lock. TheProjectEXT5 has a rocket launcher on the bridge under the panel shield switch and rockets near the switch. Once there they respawn like any other pickup.
* **Pickup changes from MapFixesLA.** On BridgePV_beta8 three bullet boxes are rifle shells and the defenders' belt is body armour. It also gets a big health pack in the box at the attackers' start and a rocket launcher at the underwater teleporter exit. SaqqaraPE_beta4a1 gets a rocket launcher on the bridge under the panel shield switch.
* **Golgotha][XT5** gets the same walls over the hole in the roof at the start as Golgotha][AL. **Ballistic_pu** and **Golgotha_pu** get the MapFixesLA fixes of Ballistic and GolgothaAL. Ballistic_pu also gets Ballistic's League Assault fixes (Golgotha_pu already has no pulse gun).
* **The rest of MapFixesLA, for maps that aren't on the servers yet.** Bridge's trees are solid, and players at six spots show for everyone. Coldersteel gets moved spawn points, more rocket launchers and ammo, a sniper rifle, a minigun and thigh pads, fewer power-ups, clearer objective names, a kill zone for defenders in each attacker start, and a message when attackers reach the roof. Golgotha][AL gets walls over the hole in the roof at the start and drops lights that cost frames. RocketCommandSE moves four objectives and two ammo boxes, adds a pulse gun, and gets faster doors you can shoot open and walls that open with the side door. Saqqara plays without music, because it crashes some sound drivers. SnowdunesAL_preview gets floor pieces. TheDungeon]l[ betas keep their door open once it opens.

Everything else is stock Assault: two parts, the attackers' time to beat, objectives, end cameras.

## Player commands

```
!assault                     opens the NewAssault window (mutate assault does too)
mutate forts                 next Show FortStandards choice, mutate forts 0 to 3 picks one
mutate hud                   extended HUD off and on
mutate pause                 pauses the game for your team after 5 seconds
mutate cancelpause           ends your team's pause
mutate changeteams           moves you to the other team
mutate throwarmor            drops armour for a teammate, add 1, 2 or 3 for a kind
```

To put one on a key type `set input F mutate assault` in the console.

## Running a match

Tournament mode has to be on. Log in as admin with `adminlogin <password>` before the match starts.

```
mutate match names Alpha Bravo     team names, red first
mutate match password red r1       a password for each team, "spec" for spectators
mutate match password blue b1      no password after the team name clears it
mutate match start 3               starts a match over 3 maps
mutate match                       the score, the maps played and the pause time left
mutate match void red              takes back red's last map win
mutate match end                   ends the match
```

Players join with `open <server>?password=r1` or type the password when the game asks for it. Once a match runs only the team passwords get in. Without team passwords anyone can join and pick a team as usual.

## Installation

1. Copy `NewAssault_v1.u` and `NewAssault_v1.int` into the server's System folder.
2. Set the game type to `NewAssault_v1.NewAssault` in place of `Botpack.Assault`.

Players download the package by themselves when they join. It's about 130 KB. It doesn't need a `ServerPackages` line. A later release that changes the package gets a new number in its name. A player with an older copy then never gets a version mismatch.

To run it with InstaGib+ use `NewAssault_v1.NewAssault` as the game type and add InstaGib+'s mutators as usual. For a warmup set `bTournament=True` and InstaGib+'s `bWarmup=True`. NewAssault brings its own scoreboard. It is the stock Assault scoreboard with the mute tag and the objective list, and it shows InstaGib+'s green flag for players who are ready in warmup.

## Server settings

In the server's ini, with the defaults:

```ini
[NewAssault_v1.NewAssault]
bNoSuicidePenalties=True
bStandardise=True
bTeamBalance=True
TeamBalanceDelay=60
AttackerSpawnProtection=2.0
DefenderSpawnProtection=1.0
bProtectedNoBlock=False
MaxPauseTime=180
PauseWarningTime=5
MatchMaps=1
bScoreInServerName=True
ProtectionOverrides[0]=AS-Bridge*;D;2;PlayerStart
```

Set a time to 0 to turn spawn protection off for that side. Each `ProtectionOverrides` line is `Map;Side;Seconds;Tag` with up to 64 lines. `Map*` matches every map whose name starts with Map. Side is `A` for attackers or `D` for defenders. Tag is the tag of the spawn points the time is for. Leave it empty for the whole side. A line with a tag wins over one without. `bStandardise=False` keeps the server's own hardcore, speed and air control settings. Stock Assault saves its own settings such as `Part`, `SavedTime` and `CurrentDefender` in this section too.

## What's in this repo

* `Classes/NewAssault.uc` is the game type. It extends stock `Botpack.Assault` and holds the warmup freeze, spawn points, starting weapons, who defends, standard settings, team balance and team switching.
* `Classes/NewAssaultMutator.uc` handles the `mutate` commands and starts spawn protection for each new spawn.
* `Classes/NewAssaultSpawnProtection.uc` is the spawn protection a player carries after spawning.
* `Classes/NewAssaultPause.uc` runs the team pauses.
* `Classes/NewAssaultHUDInfo.uc` collects what the extended HUD shows one player and sends it only to that player. It also keeps the player's Show FortStandards, Mute Mode and minigun muzzle flash choices and opens the NewAssault window.
* `Classes/NewAssaultHUDOverlay.uc` draws the extended HUD and the FortStandards flags on the player's screen.
* `Classes/NewAssaultMenu.uc` and `Classes/NewAssaultMenuClient.uc` are the NewAssault window.
* `Classes/NewAssaultScoreBoard.uc` is the stock Assault scoreboard with the mute tag and the objective list. `Classes/NewAssaultMuteList.uc` tells every player who has muted chat.
* `Classes/NewAssaultMapFixes.uc` holds the map fixes. It runs once when a map loads. `NewAssaultBlocker.uc`, `NewAssaultMapCollision.uc`, `NewAssaultRelevancyTrigger.uc`, `NewAssaultItemSpawner.uc`, `NewAssaultPlayerStart.uc`, `NewAssaultDefenderDeath.uc` and `NewAssaultMusicOff.uc` are the pieces it places.
* `build.sh` compiles the package on a Mac.

## Building

On a Mac with the OldUnreal 469 patch place this folder in the Unreal Tournament folder next to `System` and run `./build.sh`. It writes `NewAssault_v1.u` and `NewAssault_v1.int` to the game's System folder. Raise `VERSION` in `build.sh` for every release.

On Windows or Linux copy the `Classes` folder into a folder called `NewAssault_v1` next to `System`. Add `EditPackages=NewAssault_v1` at the end of the `EditPackages` lines in `UnrealTournament.ini` and run `ucc make`. The `.int` file holds these three lines:

```ini
[Public]
Object=(Name=NewAssault_v1.NewAssault,Class=Class,MetaClass=Botpack.TournamentGameInfo)
Preferences=(Caption="NewAssault",Parent="Game Types",Class=NewAssault_v1.NewAssault,Immediate=True)
```

## Credits

NewAssault builds on the work of the utassault.net community. Thanks to everyone who made these mods.

* **[League Assault](https://github.com/Sizzl/LeagueAssault)** by the Advanced Assault project team at [utassault.net](https://www.utassault.net). Sizzl (timo) keeps it up today. It grew out of the Eavy Assault Plus mutator. NewAssault's map fixes, spawn protection, spawn points, starting weapons, team switching, who defends next, team pauses, match mode and extended HUD follow it. Apache License 2.0.
* **League Assault 1.40** ([headers](https://github.com/Sizzl/LeagueAS140), [download](https://www.utassault.net/leagueas/files/LeagueAS140.zip)) by the same team. Show FortStandards, Mute Mode, No Minigun Muzzle Flash, their wording and the MUTE tag on the scoreboard work like its options. NewAssault uses its own code for them.
* **[ESP, Enhanced Spawn Protection](https://github.com/Sizzl/ESP)** by Sizzl (timo). The spawn protection list per map, its format and the 2 and 1 second times come from it. MIT License, Copyright (c) 2021 Sizzl.
* **[MapFixesLA](https://github.com/Sizzl/MapFixesLA)** by Sizzl (timo) and cratos of utassault.net. It started from the ASPlus Assault Addon by '//3iRd(o). The fixes for Ballistic, Desolate][, GolgothaAL and Overlord's beach walls come from it. The pickups that appear during the map and the pickup changes come from Ulv's [add-project-and-saqqara-changes](https://github.com/bondeulv/MapFixesLA/tree/add-project-and-saqqara-changes) branch. MIT License, Copyright (c) 2020 Sizzl.

## License

NewAssault is released under the GNU General Public License v3.0. See `LICENSE`. The parts that follow League Assault come from code under the Apache License 2.0. The ESP list and the MapFixesLA fixes come from code under the MIT License.
