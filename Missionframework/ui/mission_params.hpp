// Every parameter is followed by an info line (class Info_<parameter>, text STR_PARAMINFO_<PARAMETER>).
// Info lines are dummies like the section headers: one empty value, never read by a script.
class Params {
    class LoadSaveParams {
        title = $STR_PARAMS_LOADSAVEPARAMS;
        values[] = {0, 1, 2};
        texts[] = {$STR_PARAMS_LOADSAVEPARAMS_SAVE, $STR_PARAMS_LOADSAVEPARAMS_LOAD, $STR_PARAMS_LOADSAVEPARAMS_SELECTED};
        default = 1; // If you want to set mission parameters via server.cfg or this file, then set this value to 2
    };
    class Info_LoadSaveParams {
        title = $STR_PARAMINFO_LOADSAVEPARAMS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Spacer0 {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MissionOptions {
        title = $STR_PARAMS_MISSIONOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Unitcap {
        title = $STR_PARAMS_UNITCAP;
        values[] = {0, 1, 2, 3, 4, 5};
        texts[] = {$STR_PARAMS_UNITCAP1, $STR_PARAMS_UNITCAP2, $STR_PARAMS_UNITCAP3, $STR_PARAMS_UNITCAP4, $STR_PARAMS_UNITCAP5, $STR_PARAMS_UNITCAP6};
        default = 2;
    };
    class Info_Unitcap {
        title = $STR_PARAMINFO_UNITCAP;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Difficulty {
        title = $STR_PARAMS_DIFFICULTY;
        values[] = {0, 1, 2, 3, 4, 5, 6, 7};
        texts[] = {$STR_PARAMS_DIFFICULTY1, $STR_PARAMS_DIFFICULTY2, $STR_PARAMS_DIFFICULTY3, $STR_PARAMS_DIFFICULTY4, $STR_PARAMS_DIFFICULTY5, $STR_PARAMS_DIFFICULTY6, $STR_PARAMS_DIFFICULTY7, $STR_PARAMS_DIFFICULTY8};
		default = 5;
    };
    class Info_Difficulty {
        title = $STR_PARAMINFO_DIFFICULTY;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Aggressivity {
        title = $STR_AGGRESSIVITY_PARAM;
        values[] = {0, 1, 2, 3, 4};
        texts[] = {$STR_AGGRESSIVITY_PARAM0, $STR_AGGRESSIVITY_PARAM1, $STR_AGGRESSIVITY_PARAM2, $STR_AGGRESSIVITY_PARAM3, $STR_AGGRESSIVITY_PARAM4};
		default = 4;
    };
    class Info_Aggressivity {
        title = $STR_PARAMINFO_AGGRESSIVITY;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class AdaptToPlayercount {
        title = $STR_PARAM_ADAPT_TO_PLAYERCOUNT;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_AdaptToPlayercount {
        title = $STR_PARAMINFO_ADAPTTOPLAYERCOUNT;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Civilians {
        title = $STR_PARAMS_CIVILIANS;
        values[] = {0, 1, 2, 3};
        texts[] = {$STR_PARAMS_CIVILIANS1, $STR_PARAMS_CIVILIANS2, $STR_PARAMS_CIVILIANS3, $STR_PARAMS_CIVILIANS4};
		default = 1;
    };
    class Info_Civilians {
        title = $STR_PARAMINFO_CIVILIANS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class FirstFob {
        title = $STR_PARAMS_FIRSTFOB;
        values[] = {1, 0};
        texts[] = {$STR_YES, $STR_NO};
        default = 0;
    };
    class Info_FirstFob {
        title = $STR_PARAMINFO_FIRSTFOB;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class FirstFobVehicle {
        title = $STR_PARAMS_FIRSTFOBVEHICLE;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_FIRSTFOBVEHICLE_CONTAINTER, $STR_PARAMS_FIRSTFOBVEHICLE_TRUCK};
        default = 0;
    };
    class Info_FirstFobVehicle {
        title = $STR_PARAMINFO_FIRSTFOBVEHICLE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MaximumFobs {
        title = $STR_PARAM_FOBS_COUNT;
        values[] = {3, 5, 7, 10, 15, 20, 26};
        texts[] = {3, 5, 7, 10, 15, 20, 26};
 		default = 3;
    };
    class Info_MaximumFobs {
        title = $STR_PARAMINFO_MAXIMUMFOBS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MaxSquadSize {
        title = $STR_PARAM_SQUAD_SIZE;
        values[] = {0, 1, 2, 4, 6, 8, 10, 12, 16, 20, 24, 30, 36};
        texts[] = {0, 1, 2, 4, 6, 8, 10, 12, 16, 20, 24, 30, 36};
		default = 36;
    };
    class Info_MaxSquadSize {
        title = $STR_PARAMINFO_MAXSQUADSIZE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class BluforDefenders {
        title = $STR_PARAM_BLUFOR_DEFENDERS;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_BluforDefenders {
        title = $STR_PARAMINFO_BLUFORDEFENDERS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Autodanger {
        title = $STR_PARAM_AUTODANGER;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_Autodanger {
        title = $STR_PARAMINFO_AUTODANGER;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DayDuration {
        title = $STR_PARAMS_DAYDURATION;
        values[] = {8, 6, 4, 3, 2, 1};
        texts[] = {"3","4","6","8","12","24"};
 		default = 2;
    };
    class Info_DayDuration {
        title = $STR_PARAMINFO_DAYDURATION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ShorterNights {
        title = $STR_SHORTER_NIGHTS_PARAM;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 0;
    };
    class Info_ShorterNights {
        title = $STR_PARAMINFO_SHORTERNIGHTS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Weather {
        title = $STR_WEATHER_PARAM;
        values[] = {1, 2, 3};
        texts[] = {$STR_WEATHER_PARAM1, $STR_WEATHER_PARAM2, $STR_WEATHER_PARAM3};
        default = 3;
    };
    class Info_Weather {
        title = $STR_PARAMINFO_WEATHER;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class VanillaFog {
        title = $STR_FOG_PARAM;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_VanillaFog {
        title = $STR_PARAMINFO_VANILLAFOG;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ResourcesMultiplier {
        title = $STR_PARAMS_RESOURCESMULTIPLIER;
        values[] = {0, 1, 2, 3, 4, 5, 6, 7};
        texts[] = {"x0.25", "x0.5", "x0.75", "x1", "x1.25","x1.5","x2","x3"};
        default = 3;
    };
    class Info_ResourcesMultiplier {
        title = $STR_PARAMINFO_RESOURCESMULTIPLIER;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ArsenalType {
        title = $STR_PARAMS_ARSENAL;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_ARSENAL_BI, $STR_PARAMS_ARSENAL_ACE};
        default = 1;
    };
    class Info_ArsenalType {
        title = $STR_PARAMINFO_ARSENALTYPE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DirectArsenal {
        title = $STR_PARAMS_DIRECTARSENAL;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class Info_DirectArsenal {
        title = $STR_PARAMINFO_DIRECTARSENAL;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class PlayerMenu {
        title = $STR_PARAMS_PLAYERMENU;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_PLAYERMENU_GREUH, $STR_PARAMS_PLAYERMENU_KP};
        default = 1;
    };
    class Info_PlayerMenu {
        title = $STR_PARAMINFO_PLAYERMENU;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class VictoryCondition {
        title = $STR_PARAMS_VICTORYCONDITION;
        values[] = {0, 1, 2, 3, 4};
        texts[] = {$STR_PARAMS_VICTORYCONDITION_0, $STR_PARAMS_VICTORYCONDITION_1, $STR_PARAMS_VICTORYCONDITION_2, $STR_PARAMS_VICTORYCONDITION_3, $STR_PARAMS_VICTORYCONDITION_4};
		default = 4;
    };
    class Info_VictoryCondition {
        title = $STR_PARAMINFO_VICTORYCONDITION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class SpacerFleet {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class FleetOptions {
        title = $STR_PARAMS_FLEETOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    // main switch of this block
    class CarrierDeparture {
        title = $STR_PARAMS_CARRIERDEPARTURE;
        values[] = {0, 100, 99, 3, 5, 7, 10, 14, 21};
        texts[] = {$STR_PARAMS_CARRIER_OFF, $STR_PARAMS_CARRIER_LEVEL, $STR_PARAMS_CARRIER_RANDOM, $STR_PARAMS_CARRIER_D3, $STR_PARAMS_CARRIER_D5, $STR_PARAMS_CARRIER_D7, $STR_PARAMS_CARRIER_D10, $STR_PARAMS_CARRIER_D14, $STR_PARAMS_CARRIER_D21};
        default = 100;
    };
    class Info_CarrierDeparture {
        title = $STR_PARAMINFO_CARRIERDEPARTURE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class VictoryFleet {
        title = $STR_PARAMS_VICTORYFLEET;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_NO, $STR_PARAMS_YES};
        default = 1;
    };
    class Info_VictoryFleet {
        title = $STR_PARAMINFO_VICTORYFLEET;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class LastStand {
        title = $STR_PARAMS_LASTSTAND;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_NO, $STR_PARAMS_YES};
        default = 1;
    };
    class Info_LastStand {
        title = $STR_PARAMINFO_LASTSTAND;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Spacer1 {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveOptions {
        title = $STR_PARAMS_REVIVEOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveMode {
        title = $STR_A3_ReviveMode;
        values[] = {0, 1};
        texts[] = {$STR_A3_Disabled, $STR_A3_EnabledForAllPlayers};
        default = 1;
    };
    class Info_ReviveMode {
        title = $STR_PARAMINFO_REVIVEMODE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveDuration {
        title = $STR_A3_ReviveDuration;
        values[] = {6, 8, 10,12, 15, 20, 25, 30};
        texts[] = {6, 8, 10, 12, 15, 20, 25, 30};
        default = 6;
    };
    class Info_ReviveDuration {
        title = $STR_PARAMINFO_REVIVEDURATION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveRequiredTrait {
        title = $STR_A3_RequiredTrait;
        values[] = {0, 1};
        texts[] = {$STR_A3_None, $STR_A3_Medic};
        default = 1;
    };
    class Info_ReviveRequiredTrait {
        title = $STR_PARAMINFO_REVIVEREQUIREDTRAIT;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveMedicSpeedMultiplier {
        title = $STR_A3_RequiredTrait_MedicSpeedMultiplier;
        values[] = {1, 1.5, 2, 2.5, 3};
        texts[] = {"1x", "1.5x", "2x", "2.5x", "3x"};
        default = 1;
    };
    class Info_ReviveMedicSpeedMultiplier {
        title = $STR_PARAMINFO_REVIVEMEDICSPEEDMULTIPLIER;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveRequiredItems {
        title = $STR_A3_RequiredItems;
        values[] = {0, 1, 2};
        texts[] = {$STR_A3_None, $STR_A3_Medikit, $STR_A3_FirstAidKitOrMedikit};
        default = 1;
    };
    class Info_ReviveRequiredItems {
        title = $STR_PARAMINFO_REVIVEREQUIREDITEMS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class UnconsciousStateMode {
        title = $STR_A3_IncapacitationMode;
        values[] = {0, 1, 2};
        texts[] = {$STR_A3_Basic, $STR_A3_Advanced, $STR_A3_Realistic};
        default = 0;
    };
    class Info_UnconsciousStateMode {
        title = $STR_PARAMINFO_UNCONSCIOUSSTATEMODE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveBleedOutDuration {
        title = $STR_A3_BleedOutDuration;
        values[] = {10, 15, 20, 30, 45, 60, 90, 180};
        texts[] = {10, 15, 20, 30, 45, 60, 90, 180};
        default = 180;
    };
    class Info_ReviveBleedOutDuration {
        title = $STR_PARAMINFO_REVIVEBLEEDOUTDURATION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ReviveForceRespawnDuration {
        title = $STR_A3_ForceRespawnDuration;
        values[] = {3, 4, 5, 6, 7, 8, 9, 10};
        texts[] = {3, 4, 5, 6, 7, 8, 9, 10};
        default = 10;
    };
    class Info_ReviveForceRespawnDuration {
        title = $STR_PARAMINFO_REVIVEFORCERESPAWNDURATION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Spacer2 {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class GameplayOptions {
        title = $STR_PARAMS_GAMEPLAYOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Fatigue {
        title = $STR_PARAMS_FATIGUE;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        // default = 1;
		default = 0;
    };
    class Info_Fatigue {
        title = $STR_PARAMINFO_FATIGUE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class WeaponSway {
        title = $STR_PARAM_WEAPSWAY;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_WeaponSway {
        title = $STR_PARAMINFO_WEAPONSWAY;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ArsenalUsePreset {
        title = $STR_PARAMS_ARSENALUSEPRESET;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_NORESTRICTIONS, $STR_PARAMS_USEPRESET};
        default = 1;
    };
    class Info_ArsenalUsePreset {
        title = $STR_PARAMINFO_ARSENALUSEPRESET;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MapMarkers {
        title = $STR_PARAMS_MAPMARKERS;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_MapMarkers {
        title = $STR_PARAMINFO_MAPMARKERS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MobileRespawn {
        title = $STR_PARAMS_MOBILERESPAWN;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_MobileRespawn {
        title = $STR_PARAMINFO_MOBILERESPAWN;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class RespawnCooldown {
        title = $STR_PARAM_RESPAWN_COOLDOWN;
        values[] = {0, 300, 600, 900, 1200, 1800, 3600};
        texts[] = {$STR_PARAMS_DISABLED, 5, 10, 15, 20, 30, 60};
 		default = 900;
    };
    class Info_RespawnCooldown {
        title = $STR_PARAMINFO_RESPAWNCOOLDOWN;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class MobileArsenal {
        title = $STR_PARAMS_MOBILEARSENAL;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_MobileArsenal {
        title = $STR_PARAMINFO_MOBILEARSENAL;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class AttackedSectorRespawn {
        title = $STR_PARAMS_ATTACKEDSECTORRESPAWN;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class Info_AttackedSectorRespawn {
        title = $STR_PARAMINFO_ATTACKEDSECTORRESPAWN;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class AiLogistics {
        title = $STR_PARAMS_AILOGISTICS;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_AiLogistics {
        title = $STR_PARAMINFO_AILOGISTICS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
	
	
	
	
	
    class AiServiceModule {
        title = $STR_PARAMS_AISERVICE;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 1;
    };
    class Info_AiServiceModule {
        title = $STR_PARAMINFO_AISERVICE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Info_AiServiceModule2 {
        title = $STR_PARAMINFO_AISERVICE2;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
	
	
	
	
	
    class CR_Building {
        title = $STR_PARAM_CR_BUILDING;
        values[] = {1, 0};
        texts[] = {$STR_PARAM_CR_DAMAGED, $STR_PARAM_CR_DESTROYED};
        default = 0;
    };
    class Info_CR_Building {
        title = $STR_PARAMINFO_CR_BUILDING;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class HaloJump {
        title = $STR_HALO_PARAM;
        values[] = {1, 5, 10, 15, 20, 30, 0};
        texts[] = {$STR_HALO_PARAM1, $STR_HALO_PARAM2, $STR_HALO_PARAM3, $STR_HALO_PARAM4, $STR_HALO_PARAM5, $STR_HALO_PARAM6, $STR_PARAMS_DISABLED};
 		default = 0;
    };
    class Info_HaloJump {
        title = $STR_PARAMINFO_HALOJUMP;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ClearCargo {
        title = $STR_PARAM_CLEAR_CARGO;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
		default = 0;
    };
    class Info_ClearCargo {
        title = $STR_PARAMINFO_CLEARCARGO;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class AllowEnemiesInImmobile {
        title = $STR_PARAM_ALLOW_ENEMIES_IN_IMMOBILE;
        values[] = {0, 25, 50, 75, 100};
        texts[] = {$STR_PARAMS_DISABLED, "25%", "50%", "75%", "100%"};
        default = 50;
    };
    class Info_AllowEnemiesInImmobile {
        title = $STR_PARAMINFO_ALLOWENEMIESINIMMOBILE;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DelayDespawnMax {
        title = $STR_PARAM_DELAY_DESPAWN_MAX;
        values[] = {0, 5, 10, 15, 20, 25, 30};
        texts[] = {$STR_PARAMS_DISABLED, "5", "10", "15", "20", "25", "30"};
        default = 5;
    };
    class Info_DelayDespawnMax {
        title = $STR_PARAMINFO_DELAYDESPAWNMAX;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class CommanderZeus {
        title = $STR_PARAM_COMMANDERZEUS;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_CommanderZeus {
        title = $STR_PARAMINFO_COMMANDERZEUS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class LimitedZeus {
        title = $STR_PARAM_LIMITEDZEUS;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_LimitedZeus {
        title = $STR_PARAMINFO_LIMITEDZEUS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ZeusAddEnemies {
        title = $STR_PARAM_ZEUSADDENEMIES;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 0;
    };
    class Info_ZeusAddEnemies {
        title = $STR_PARAMINFO_ZEUSADDENEMIES;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class HighCommand {
        title = $STR_PARAM_HIGHCOMMAND;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_HighCommand {
        title = $STR_PARAMINFO_HIGHCOMMAND;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class SuppMod {
        title = $STR_PARAM_SUPPMOD;
        values[] = {0, 1, 2};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAM_SUPPMOD_CMDRANDWHITELIST, $STR_PARAM_SUPPMOD_EVERYONE};
        default = 1;
    };
    class Info_SuppMod {
        title = $STR_PARAMINFO_SUPPMOD;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Tutorial {
        title = $STR_PARAM_TUTORIAL;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
		default = 0;
    };
    class Info_Tutorial {
        title = $STR_PARAMINFO_TUTORIAL;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Spacer3 {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class TechnicalOptions {
        title = $STR_PARAMS_TECHNICALOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Permissions {
        title = $STR_PERMISSIONS_PARAM;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
        default = 1;
    };
    class Info_Permissions {
        title = $STR_PARAMINFO_PERMISSIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class CleanupVehicles {
        title = $STR_CLEANUP_PARAM;
        values[] = {0, 1, 2, 4};
        texts[] = {$STR_PARAMS_DISABLED, $STR_CLEANUP_PARAM1, $STR_CLEANUP_PARAM2, $STR_CLEANUP_PARAM3};
		default = 0;
    };
    class Info_CleanupVehicles {
        title = $STR_PARAMINFO_CLEANUPVEHICLES;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Introduction {
        title = $STR_PARAMS_INTRO;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
 		default = 0;
    };
    class Info_Introduction {
        title = $STR_PARAMINFO_INTRODUCTION;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DeploymentCinematic {
        title = $STR_PARAMS_DEPLOYMENTCAMERA;
        values[] = {1, 0};
        texts[] = {$STR_PARAMS_ENABLED, $STR_PARAMS_DISABLED};
 		default = 0;
    };
    class Info_DeploymentCinematic {
        title = $STR_PARAMINFO_DEPLOYMENTCINEMATIC;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Whitelist {
        title = $STR_WHITELIST_PARAM;
        values[] = {1, 0};
        texts[] = {$STR_WHITELIST_ENABLED, $STR_PARAMS_DISABLED};
        default = 0;
    };
    class Info_Whitelist {
        title = $STR_PARAMINFO_WHITELIST;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class ServerRestart {
        title = $STR_RESTART_PARAM;
        values[] = {0, 1, 2, 3, 4, 5, 6};
        texts[] = {$STR_PARAMS_DISABLED, "1", "2", "3", "4", "5", "6"};
        default = 0;
    };
    class Info_ServerRestart {
        title = $STR_PARAMINFO_SERVERRESTART;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
	class ServerSaveInterval {
        title = $STR_SERVER_SAVE_INTERVAL_PARAM;
        values[] = {20, 60, 120, 180, 300, 420, 600};
        texts[] = {$STR_SAVE_PARAM1, $STR_SAVE_PARAM2, $STR_SAVE_PARAM3, $STR_SAVE_PARAM4, $STR_SAVE_PARAM5, $STR_SAVE_PARAM6, $STR_SAVE_PARAM7};
 		default = 600;
    };
    class Info_ServerSaveInterval {
        title = $STR_PARAMINFO_SERVERSAVEINTERVAL;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
	class VehUnflipMethod {
        title = $STR_VEHICLE_UNFLIP_METHOD_PARAM;
        values[] = {0, 1};
        texts[] = {$STR_UNFLIP_PARAM1, $STR_UNFLIP_PARAM2};
        default = 1;
    };
    class Info_VehUnflipMethod {
        title = $STR_PARAMINFO_VEHUNFLIPMETHOD;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class WipeSave1 {
        title = $STR_WIPE_TITLE;
        values[] = {0, 1};
        texts[] =  {$STR_WIPE_NO, $STR_WIPE_YES};
        default = 0;
    };
    class Info_WipeSave1 {
        title = $STR_PARAMINFO_WIPESAVE1;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class WipeSave2 {
        title = $STR_WIPE_TITLE_2;
        values[] = {0, 1};
        texts[] = {$STR_WIPE_NO, $STR_WIPE_YES};
        default = 0;
    };
    class Info_WipeSave2 {
        title = $STR_PARAMINFO_WIPESAVE2;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Spacer4 {
        title = "";
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DebugOptions {
        title = $STR_PARAMS_DEBUGOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class Info_DebugOptions {
        title = $STR_PARAMINFO_DEBUGOPTIONS;
        values[] = {""};
        texts[] = {""};
        default = "";
    };
    class DebugAsymmetric {
        title = $STR_PARAMS_DEBUG_ASYMMETRIC;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugCivInfo {
        title = $STR_PARAMS_DEBUG_CIVINFO;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugCivRep {
        title = $STR_PARAMS_DEBUG_CIVREP;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugHighCommand {
        title = $STR_PARAM_DEBUG_HIGHCOMMAND;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugKill {
        title = $STR_PARAMS_DEBUG_KILL;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugLogistic {
        title = $STR_PARAMS_DEBUG_LOGISTIC;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugProduction {
        title = $STR_PARAMS_DEBUG_PRODUCTION;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
	
	
	
	
	class DebugService {
        title = $STR_PARAMS_DEBUG_SERVICE;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
	
	
	
	
	
    class DebugSave {
        title = $STR_PARAMS_DEBUG_SAVE;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
    class DebugSectorSpawn {
        title = $STR_PARAMS_DEBUG_SECTORSPAWN;
        values[] = {0, 1};
        texts[] = {$STR_PARAMS_DISABLED, $STR_PARAMS_ENABLED};
        default = 0;
    };
};
