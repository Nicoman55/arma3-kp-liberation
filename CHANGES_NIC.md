# KP Liberation Altis (0.96.7a, your fork) - updated for Arma 3 2.22 / CBA 3.18+

## Which version
There were three Altis candidates:

| Folder | Date | |
|---|---|---|
| `KP Liberation\source` | 2022-05-07 | older |
| `KP Liberation\KP-Liberation` (git) | 2022-06-09 | **used** |
| `kp_liberation.Altis v0.96.7a.1.tmp\kp_liberation.Altis.pbo` | 2022-06-09 | your last build = identical to git |

The git version is a superset of `source`. It contains your later work: compatibility
hooks for your Paradrop mod and Tinter Furniture, cleaned up functions
(`fn_getNearestFob`, `fn_spawnVehicle`, `open_logistic`), and the start of an
"AI service" feature. `mission.sqm` is identical in both.

`kp_liberation.Altis` in this folder = `Missionframework\addons` + `Missionbasefiles\kp_liberation.Altis\mission.sqm`.

## Fixes
* **Arsenal empty / players spawn naked** with current CBA (3.18+).
  CBA now stores `cba_disposable_NormalLaunchers` / `cba_disposable_LoadedLaunchers`
  as HashMaps; `getVariable` on them threw an error and aborted the arsenal setup.
  `scripts\client\misc\init_arsenal.sqf` now handles HashMap and old namespace
  (same fix as the official KP hotfix 749e850 by veteran29, plus the second variable).
* `presets\opfor\gm_west_win.sqf`: missing comma after
  `"gm_ge_army_m113a1g_apc_milan_win"` - the whole preset failed to compile.
* `scripts\server\patrols\manage_one_civilian_patrol.sqf`:
  `sleep 150 + (random 150)` slept 150 s and then threw a script error
  (`sleep` binds before `+`). Now `sleep (150 + random 150)`.
* `functions\fn_spawnCivilians.sqf`: `array #floor dayTime` depends on the `#`
  operator precedence; now explicit `(array select (floor dayTime))`.
* Unfinished "AI service" (`manage_service.sqf` is mostly commented out, nothing
  ever fills `KPLIB_service`): parameter **AI Service now defaults to OFF**, so its
  empty menu entry and idle server loop are gone. Code and save format kept, so
  saves from your June 2022 build still load.

## Checked, no change needed
* All ~400 scripts linted (syntax), `description.ext` + includes parsed.
* Mission `addons[]` are vanilla only (Altis, Jets carrier).
* Faction presets: all 0 (vanilla). Your BLUFOR custom preset contains RHS / NIC /
  USAF vehicles; Liberation filters missing classes out (`KPLIB_fnc_checkClass`),
  so the mission runs vanilla, and those entries appear when the mods are loaded.
  All core objects (FOB, arsenal crate, Huron, crew, storage) are vanilla.
* ACE calls (`ace_arsenal_fnc_openBox`, `ace_dragging_fnc_setCarryable`) match current ACE.
* Optional mod hooks (Paradrop, Tinter Furniture, NIC sniper) are guarded.
* Saves are keyed per map (`KP_LIBERATION_ALTIS_SAVEGAME` in your profile), not per
  mission file name - your existing Altis save is used.

## Installed as
`Arma 3\MPMissions\kp_liberation.Altis.pbo`  -> Multiplayer > Host > Altis > KP Liberation.

## 2026-12-10: Tinter Furniture FOB fix moved into the mission
Your NIC fork of 'Tinter Furniture' only differed from the original in one relevant point: houses inside FOB
range were never furnished. That fix now lives here, so the **unmodified Workshop Tinter** can be used:
* new `KPLIB_fnc_tintFobHouses` (functions\fn_tintFobHouses.sqf): marks all houses within `GRLIB_fob_range`
  of every FOB with Tinter's own `tint_house_blacklisted` variable; houses that were already furnished are handed
  to Tinter's dress-down queue; houses of a lost / repackaged FOB are released again.
* runs on every player machine: at client start, on every `GRLIB_all_fobs` broadcast, and on the machine that
  changed the FOB list (build_fob_remote_call, do_repackage_fob, attack_in_progress_fob, save_manager).
* the existing hook in do_build.sqf (FOB building marked as dressed) stays.

## Carrier departure (2026-12-10)

New lobby parameter **"Carrier leaves the operations area"** (`CarrierDeparture`): Disabled (default) /
after 3, 5, 7, 10, 14, 21 in-game days / random 3-21 (rolled once, kept in the save).

* `scripts/server/base/carrier_manager.sqf` (new, started from init_server): counts in-game days since
  campaign start. 24 h before the day: radio warning (only once a FOB exists). On the day: "departing"
  radio call, then `KPLIB_fnc_carrierDepart`. Postponed while no FOB exists.
* `KPLIB_fnc_carrierDepart`: units on deck (incl. crews of deck vehicles) -> FOB nearest to the carrier;
  everything else on deck deleted; clients get the sail-away copy; real carrier parts deleted.
* `KPLIB_fnc_carrierSailAway` (client, JIP): local simple-object copy, accelerates to 15 m/s, turns
  (0.4 deg/s) to the heading away from the island centre, removed after 15 min. Path precomputed and
  driven by server time, so all players see the same ship.
* `KPLIB_fnc_carrierRadio`: side chat (HQ) + hint. `KPLIB_fnc_carrierRelocate`: moves a unit where local.
* Save: `KPLIB_carrier` = [state, startDate, day, departHour] at save index 25 (older saves: start counts
  from first load). After a departed save is loaded the carrier and deck are removed without animation.
* After departure: Huron respawns at the FOB nearest to the old carrier position; no start vehicles;
  no deck FOB box; "Operation Base" removed from the deploy list. If no FOB is left, FOB boxes/trucks
  are listed as "Landing zone"; if none exists either, the server airdrops a FOB box on a quiet spot.
* stringtable: EN/DE for parameter and messages.

Test shortcut (server / host debug console, param must not be "Disabled", at least one FOB):
`KPLIB_carrier set [2, 1];` -> warning within 30 s.  `KPLIB_carrier set [3, 0];` -> departure within 30 s.

## AA sites (2026-12-10)

* AA_turret_manager.sqf v2: restore from save moved here from save_manager (skips sites with FOB/blufor sector within 1 km), data link + radar forced on, combat mode RED, crews joined correctly, lost sites removed without skipping entries, readiness scaling fixed (base x readiness/30, min half base), easiest difficulty really has no AA, remains of broken SAM/radar pairs deleted instead of exploded. Log category AA.

## 2026-12-15

* Fix: `functions\fn_carrierSailAway.sqf` line 41 used `sign`, which is not an SQF command ("Error Missing )" on the
  server, both HCs and every client at mission start). The function never compiled, so the carrier never sailed
  away. Now `([1, -1] select (_rest < 0))`.
* Fix: KP loadout dialog "Take loadout" (and the loadout chosen on respawn) did nothing with ACE arsenal loadouts, but still
  said "loaded": current ACE saves loadouts as CBA extended loadouts [loadout, extended info], `setUnitLoadout` ignored
  that silently. Now `CBA_fnc_setLoadout` (old and new format). `scripts\client\actions\open_arsenal.sqf`,
  `scripts\client\spawn\redeploy_manager.sqf`.
* `description.ext`: overviewPicture now `\NIC_LibUI\lib.paa` (new addon in the Chris Liberation Pack) - the mission-relative
  `res\lib.paa` gave "Picture res\lib.paa not found" in the dedicated server's mission list (#missions). loadScreen stays relative.

## 2026-12-21 - Logistic Overview rework, Tinter Furniture and build previews

* Logistic Overview (AI supply convoys, `ui\liberation_logistic.hpp`, `scripts\client\commander\open_logistic.sqf`,
  68 new strings EN + DE `STR_LOGI2_*`). Server side and save data unchanged.
  * Titles and labels everywhere: "Convoys" list, "Supplies / Ammo / Fuel" over the amount fields, "A - load here, bring to B",
    "B - load here, bring back to A", buttons "New convoy", "+ Buy truck", "Start convoy", "Stop and return" ...
  * Tooltips on every control (costs, refund, 300 per truck and trip, when buttons work).
  * Convoy list shows trucks and state ("Alpha - trucks: 2 - driving"); status in words with the place names
    ("Driving to FOB Bravo"); red waiting reasons have a tooltip.
  * Route line: distance, minutes per direction, capacity per trip; hint when the convoy has no truck.
  * "? Help" page with the steps and a worked example; opens by itself while there is no convoy.
  * Refresh every 2 s (before: only after a click). Place and amount fields are only refilled when the convoy or its
    orders change, so typing is not lost.
  * Orders are checked before sending, each problem with its reason (no truck, A or B missing, same place, nothing
    entered, a resource in both directions, route already used). Amounts are whole positive numbers.
* Tinter Furniture: the live build preview (local object moved around by the player) was furnished by Tinter, the
  furniture stayed hanging in the air. New `KPLIB_fnc_tintBlock`: preview blacklisted right after creation and
  cleaned before deletion (`do_build.sqf`, `do_sector_build.sqf`); buildings placed at a FOB are blacklisted on all
  machines (JIP too), like the rest of the FOB (`KPLIB_fnc_tintFobHouses`).

## 2026-12-22 - Elite UGV, bled out prisoners, logistic menu input

* New build menu entry "Elite UGV Enhanced" (270 / 90 / 75, normal one 175 / 60 / 50): same vehicle class, gunner skills
  general, aimingAccuracy, aimingSpeed, spotDistance, spotTime = 1. Entry marked with a 5th element "elite" in
  `presets\blufor\custom.sqf`; vehicle variable `KPLIB_eliteUgv`; new `KPLIB_fnc_eliteGunner`, called whenever the crew is
  created (build, load, 'Refresh AI' of the UGV mod). Saved as 7th value of the object entry, older saves still load.
  Recycling uses the elite price.
* Surrendered enemies who bleed out no longer cost reputation: `prisonner_ai.sqf` clears ACE's last damage source when the
  soldier becomes a civilian. Only damage done after that counts.
* `kill_manager.sqf`: killer of units not local to the server is now stored on the unit (`KPLIB_aceKiller`) instead of the
  shared `KP_liberation_ace_killer`. Before, a death without killer waited forever and then took the killer of the next death.
* Logistic Overview: place lists stay open and amount fields keep the input. Controls are enabled / shown only when their
  state changes; the 2 s refresh pauses while a list or field has the focus. Route line follows a chosen place at once.
* Fix: turret searchlight of a UGV loaded from the save did not work (no action, light stayed off). `save_manager.sqf` disabled
  the simulation while the crew was created, which breaks the light for good (tested step by step on fresh UGVs). Drones are now
  loaded last and with simulation on.
* Mission parameter "Respawn on attacked sectors" renamed to "Respawn on attacked FOBs" (EN + DE): it only ever affected FOBs.
  Class name `AttackedSectorRespawn` and saved value unchanged. Disabled (default) = no respawn at a FOB under attack.
* Fix: a FOB whose attack was beaten off within the first minute stayed marked as under attack until the next restart
  (`attack_in_progress_fob.sqf`), so nobody could respawn there.
* Fix: the Deploy button was only checked when another place was selected. It now follows attacks that start or end while the
  dialog is open (`redeploy_manager.sqf`).
* Carrier departure: the sailing carrier disappears after 30 minutes instead of 15 (`fn_carrierDepart.sqf`).
* Mission parameters: every parameter is followed by an info line that explains it (EN + DE, `STR_PARAMINFO_*`, classes `Info_*`
  in `ui\mission_params.hpp`). The debug switches share one line. Saved parameter values are not affected.
* Fix: "Server save interval" had no effect, `kp_liberation_config.sqf` always set it back to 600 seconds.
* Fix: "Chance that enemies will stay in immobile vehicles" had `text[]` instead of `texts[]`, so its option names were not used.
* Fix: the debug switch of the AI Service had the title "Production", like the one above it.
* Parameter explanations: light grey with the mod Liberation UI v1.1. Texts of "OPFOR aggressivity" (random attacks need 6 / 3 / 1
  players at Normal / Strong / Extreme) and "Hostile presence adapts to player count" (alone about 55 %, +5 % per player) corrected.
* Random enemy attacks at aggressivity Extreme now also come with 1 player (before 2), `random_battlegroups.sqf`.
* Players go into free fall from 50 m on instead of 100 m (`setUnitFreefallHeight 50`, `init_client.sqf`), so a parachute can be
  used when bailing out low.
* Fix: Huron and small helis could start a new campaign with damage (engine, fuel leak). Damage was switched on in the same moment
  as physics, before they had settled on the deck. Deck vehicles and boats now stay invulnerable for 10 s and are repaired first
  (`huron_manager.sqf`, `startvehicle_spawn.sqf`).
* Elite UGV Enhanced: own turret texture with a star (by Chris, `res\turret_elite_co.paa`), set when built and when loaded from
  the save. Already saved Elite UGVs get it too.
* Fix: AI squad members in vehicles were doubled after loading. If the group leader was on foot, they were saved as infantry and
  again as vehicle crew (`fn_getSaveData.sqf`). They are now saved as crew only.
* Fix: a player in a vehicle together with AI was saved as an additional AI crew member.
* Fix: AI squad members on foot were not saved at all, if the group leader was in a vehicle.
* Elite UGV Enhanced: new version of the turret texture (by Chris, yellow mark).
* New: CBA settings category "KP Liberation" (`scripts\shared\cba_settings.sqf`, `Extended_PreInit_EventHandlers`).
* New: parameter "AI Service Module" (default off, needs a mission restart). On: vehicles keep damage, fuel and ammo in the save
  (8th value of an object entry). Engineers at the FOBs (AI, on foot, not in a player's group) repair, refuel and rearm vehicles
  which stand still for 5 in-game minutes within 100 m (`manage_engineers.sqf`). Costs = recycling value which is restored.
  1 in-game hour of work for a nearly destroyed light vehicle, 2 hours for heavy vehicles and aircraft, up to 4 engineers,
  double speed with a Repair Depot. Recycling counts all damaged parts and used up magazines. ACE: no full repair, no bonus at
  repair trucks and depots; partial repairs, wheels, ammo and fuel trucks still work. Off: everything as before.
* New: CBA option "Resources minimum limit" (0 - 5000): the service is suspended rather than going below it.
* New: menu "Service Overview" (orange action near a FOB, only with the parameter "AI Service Module"). Shows engineers, Repair
  Depot, available resources and all vehicles at the FOB which need service with status, damage, missing ammo and fuel, costs,
  engineers and remaining time. Commanders can give a vehicle priority, exclude it, choose repair / refuel / rearm, and suspend
  all service (`ui\liberation_engineers.hpp`, `open_engineers.sqf`, `KPLIB_fnc_serviceCommand`). The choices are saved, priority is not.
  Save data: suspended = 27th value, choices = part of the vehicle state.
* The chat messages of the engineers are gone.
* The service of the engineers is switched on and off with the mission parameter "AI Service Module" (default enabled) instead of a CBA
  option. New parameter class `AiServiceModule`, so an old saved value of the unfinished feature is not used. The unfinished
  `manage_service.sqf` / `open_service.sqf` are no longer started. "Resources minimum limit" stays a CBA option.
* The debug parameter "AI Service Module" logs every step of the service.
* Service Overview: real check boxes with a green tick (`res\svc_check_on_ca.paa`, `res\svc_check_off_ca.paa`).
* Small drones (AR-2, AL-6 ...) have a battery: charging costs 2 supplies, no fuel. Recycling them does not depend on the charge.
* Vehicles more than 3 m above the ground (drones on roofs): engineers walk to the closest building position on the roof, the last
  metres are skipped. No building position within 10 m, or 3 engineers did not get there: "Not reachable".
* Removed the files of the old AI service: `scripts\server\resources\manage_service.sqf`, `scripts\client\commander\open_service.sqf`,
  `ui\liberation_service.hpp`. Its place in the save data (25th value) stays as an empty array.
* Engineers and other rearm systems: firing or new damage starts the 5 minutes again; no rearming while Rearm MK6 is at work, and none
  for static weapons which are loaded by hand with ACE.
* Ammo of heavy weapons has a price per round (ammo resource): mortars and static Titans 1, Scorcher / Sochor / other artillery 2,
  Sandstorm / Zamak MRL 3, SAMs 5 (`KPLIB_fnc_getRoundPrice`). Used by the engineers and by the recycling (missing rounds are deducted).
* The mods Rearm MK6 (from v1.6) and Rearm FSU (from v1.1) pay for their rounds near a FOB (`KPLIB_fnc_rearmRequest`), only with the
  parameter "AI Service Module" enabled.
* Engineers refuel from 2 % missing fuel (before: 5 %), drone batteries still from 5 %.
* Vehicles on roofs: an engineer who does not find the way up within 20 s walks to the foot of the building, the climb is skipped.
  Orders to walk are repeated every 20 s at most (before: every pass, which made him start his search for a path again and again).

## Carrier countdown (2026-12-25)
* After the warning a reminder comes every in-game hour with the hours left, to players at a FOB or on the carrier. One hour and 30 minutes before the departure everybody gets it. Files: `scripts/server/base/carrier_manager.sqf`, `functions/fn_carrierRadio.sqf`, `stringtable.xml` (EN + DE).

## Enemy fleet: victory condition and credits (2026-12-25)
* New parameter "Enemy Fleet needs to be completely destroyed" (Yes / No, default No) below the victory condition. Counts only while there is a fleet. All sectors taken but the fleet still at sea: radio message.
* `scripts/server/base/fleet_manager.sqf`: state and statistics of the fleet, save index 27 (older saves load as before).
* Closing credits: own page for the fleet (ships sunk, drones shot down, shells and cruise missiles fired), only if there was one.

## Enemy fleet: arrival, last battle, shelters (2026-12-26)
* Parameter "Carrier leaves the operations area": new choice "By difficulty" (day 21 / 18 / 15 / 12 / 9 / 7 / 5 / 3 for level 0-7, +-20 %). "Random" never earlier than the difficulty allows.
* Switched on or changed in a running campaign: counts from that moment, half of the normal time, at least 3 days.
* 70 % of the sectors taken: the warning comes at once.
* The enemy fleet really arrives, 12 in-game hours after the carrier has left (needs the mods HAFM, NIC HAFM Fleet and NIC HAFM Fleet Patch). Ships by difficulty, from one gunboat to five warships. Saved with the campaign.
* "Enemy Fleet needs to be completely destroyed" and all sectors taken before the fleet is here: no victory yet, the fleet comes 30 real minutes later.
* Two shelters in the build menu of every preset: industrial shed (250 supplies), airport hangar (400) with an action for its big doors. The doors are saved.
* The fleet takes over the difficulty of the mission, its test helpers (markers, chat, missile camera) are off.

## Player menu: campaign time (2026-12-26)
* New line "Campaign time: 6d 14h" below "Playtime" = in-game time since the start of the campaign, for everybody. The three lines above are a bit closer together.

## Shed and hangar under Logistics (2026-12-26)
* The two shelters moved from "Buildings" (free) to "Logistics" in the build menu, behind the hangar slot. They are still placed, saved and recycled like buildings.

## 2026-12-29 - bugs found by the campaign test
* **Sector monitor** (`fn_sectorMonitor.fsm`): with every sector taken and the enemy fleet still alive, it took
  a sector out of an empty list and threw about nine script errors a second until the end of the war. Fixed.
* **End screen** (`remote_call_endgame.sqf`): the credits also ran on the dedicated server and the headless
  client, which have no screen, and threw script errors there. Now only on players' machines.

## 2026-12-29 - informants
* **Informants** (`informant_manager.sqf`): tell about the enemy fleet, by civil reputation. Above 10: warning of its drones. Above 30:
  direction of the tanker about 18 in-game hours after it has stopped. Above 50: direction and distance after about 6 hours.
  Above 70: a report every morning around 9 am. Saved with the fleet (5th value of index 27), old saves load.

## 2026-12-29 - radar dome
* **Radar dome** (`radar_manager.sqf`, `radar_shells.sqf`, `radar_map.sqf`): as long as a dome stands at a FOB, every player sees enemy
  drones, cruise missiles and artillery shells within 16 km on the map. Drones and cruise missiles go to the data link too.

## 2026-12-29 - sector search
* **Sector search** (`sector_search_manager.sqf`): when the assault on a sector takes too long, the ships within 12 km send drones, which
  search 1 km around it for 2 in-game hours. Difficulty 0: after 6 hours, big cities only. Difficulty 7: after 1 hour, every sector.
  The same sector again after 6 hours at the earliest.
* **Radar dome**: enemy shells with a line to the point of impact and a countdown, like the artillery computer.

## 2026-12-29 - last stand
* **Parameter "Last stand"** (default No, `last_stand_manager.sqf`, `last_stand_menu.sqf`): with the carrier gone and no way back (FOB, FOB box or
  truck, respawn truck) the campaign is lost when the last player on the island is dead or leaves by the menu. Own outro, save deleted.
  Survivors hear a rumour about a FOB container (reputation above 0, own sector). After a crash there is one last chance.
  FOB boxes, FOB trucks and respawn trucks are saved wherever they are parked. Save index 28.
* **FOB reported by the fleet** (`fob_report_manager.sqf`): a drone which watches a FOB for 3 minutes calls a battlegroup to it, from difficulty 3 on.
* **Respawn** on an attacked FOB is always possible if there is no other place.
* **Fixed:** after the end of a campaign the deleted save was written again when the last player left.

## 2026-12-29 - version number
* Title, version text and `KP_liberation_version` say 0.97.0 now (were still 0.96.7a.1). Old saves load as before.

## 2026-12-29 - own parameter block "Enemy fleet"
* The parameters of the fleet stand together: main switch "Enemy fleet arrives, carrier leaves" (was "Carrier leaves the operations area"),
  "Victory: the fleet must be destroyed too" and "Last stand". Names, order and texts only, class names and values are the same.
* Message after the start if they contradict each other or the mods are missing (`fleet_param_check.sqf`). The overview on the map shows the main switch.

## 2026-12-29 - deploying right after the start
* **Fixed:** script error in `fn_checkGear.sqf` when a player deployed before the arsenal list was ready. The check waits for it now.
* **New lobby defaults** (Chris' own settings): `CarrierDeparture` = By difficulty (was off), `VictoryFleet` = Yes, `LastStand` = Yes (both were No).
  All other defaults already matched.
