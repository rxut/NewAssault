# NewAssault

Stock Assault for Unreal Tournament plus the gameplay League Assault servers play with. It runs with any player mod such as InstaGib+ and needs nothing from it. When InstaGib+ releases a new version you only swap the InstaGib+ package.

## What it adds

* **The warmup leaves the map untouched.** Until the match starts nobody can complete an objective, press a button that starts something, or open a door by shooting it. At the start every object goes back to how the map set it up. Doors that close again by themselves still open during warmup so players can move around the map. Anything else a trigger sets off waits for the match too, such as kill zones and moving blades. A mover that opens when a player walks into it or stands on it still works in warmup even if it sets off another event. None of the stock Assault maps has one.
* **Spawn protection.** After spawning a player takes no damage and no push from anything but their own shots. It lasts 4 seconds for attackers and 2 for defenders. The time starts when the player leaves the spawn spot. The player shows see-through and fades in while it lasts.
* **Spawn points.** A player spawns at a random start of their side. It's never the start used last and never one somebody stands on.
* **Starting weapons.** Hammer and two Enforcers.
* **Who defends.** Part 1 starts with the team set in `CurrentDefender` defending. The team that wins a map attacks first on the next one.
* **Standard settings.** Hardcore at normal game speed, air control 0.35, weapons stay, players respawn at once, no commanders. Cannons have 100 health.
* **No suicide penalty.** Killing yourself or dying to the level costs no point.
* **Team balance.** When one team has 2 or more players more than the other for 60 seconds the next player of the bigger team who dies respawns on the other team.
* **Switching teams.** `mutate changeteams` moves you between attackers and defenders. The server takes it at most once every 2 seconds. Your shots still in flight are removed when you switch.
* **Throwing armour to a teammate.** `mutate throwarmor` drops the first armour you carry. `mutate throwarmor 1` drops thigh pads, `2` body armour and `3` a shield belt. `throwarmour` works too. To bind it to G type `set input G mutate throwarmor` in the console.
* **Map fixes.** Crushing movers, objective names and order, spawn points, pickups and cannons on Frigate, Rook, Overlord, Mazon, HiSpeed, Lavafort][, Bridge, Ballistic, Asthenosphere, OceanFloor, OceanFloorAL, RiverbedAL, Riverbed]l[AL, GuardiaAL, GolgothaAL and AutoRIP. On every map players can't open movers by grabbing them. Objectives that only an event completes no longer stop shots.

Everything else is stock Assault: two parts, the attackers' time to beat, objectives, end cameras.

## Installation

1. Copy `NewAssault_v1.u` and `NewAssault_v1.int` into the server's System folder.
2. Set the game type to `NewAssault_v1.NewAssault` in place of `Botpack.Assault`.

Players download the package by themselves when they join. It's about 50 KB. It doesn't need a `ServerPackages` line. Every release gets a new number in its name so a player with an older copy never gets a version mismatch.

To run it with InstaGib+ use `NewAssault_v1.NewAssault` as the game type and add InstaGib+'s mutators as usual. For a warmup set `bTournament=True` and InstaGib+'s `bWarmup=True`.

## Server settings

In the server's ini, with the defaults:

```ini
[NewAssault_v1.NewAssault]
bNoSuicidePenalties=True
bStandardise=True
bTeamBalance=True
TeamBalanceDelay=60
AttackerSpawnProtection=4.0
DefenderSpawnProtection=2.0
```

Set a time to 0 to turn spawn protection off for that side. `bStandardise=False` keeps the server's own hardcore, speed and air control settings. Stock Assault saves its own settings such as `Part`, `SavedTime` and `CurrentDefender` in this section too.

## What's in this repo

* `Classes/NewAssault.uc` is the game type. It extends stock `Botpack.Assault` and holds the warmup freeze, spawn points, starting weapons, who defends, standard settings, team balance and team switching.
* `Classes/NewAssaultMutator.uc` handles the `mutate` commands and starts spawn protection for each new spawn.
* `Classes/NewAssaultSpawnProtection.uc` is the spawn protection a player carries after spawning.
* `Classes/NewAssaultMapFixes.uc` holds the map fixes. It runs once when a map loads.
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

The map fixes, spawn protection, spawn points, starting weapons, team switching and who defends next follow League Assault by the utassault.net team (github.com/Sizzl/LeagueAssault, Apache License 2.0).

## License

NewAssault is released under the GNU General Public License v3.0. See `LICENSE`. The parts that follow League Assault come from code under the Apache License 2.0.
