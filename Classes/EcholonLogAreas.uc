// EcholonLogAreas.uc - Package EcholonBot
// D-27: the one table that maps a log key ("COMBAT_REPICK", the text before the first space) to a log area.
// Each PFX_* const holds the comma-separated key prefixes of one area. The longest matching prefix wins, so a special
// key (COMBAT_REPICK) can sit in another area than its family (COMBAT_). A key that ends in _CONFIG is core. No match = misc.
// kit\tools\log_areas_check.py parses these consts: keep one const per area, one quoted string, no concatenation.
// A new log prefix must be added here (see kit\skills-project\build-and-log.md).

class EcholonLogAreas extends Object;

const AREA_CORE = 0;
const AREA_COMBAT = 1;
const AREA_TARGETING = 2;
const AREA_HEAL = 3;
const AREA_NAV = 4;
const AREA_NAVDATA = 5;
const AREA_TRACE = 6;
const AREA_TRAFFIC = 7;
const AREA_ZONES = 8;
const AREA_SQUAD = 9;
const AREA_OBJECTIVE = 10;
const AREA_TRADER = 11;
const AREA_LOOK = 12;
const AREA_SPAWN = 13;
const AREA_AVATAR = 14;
const AREA_MISC = 15;
const AREA_COUNT = 16;

// Area names in index order (the ini key is "bLog" plus the name with a capital letter; ?LogAreas= uses the name).
const AREA_NAMES = "core,combat,targeting,heal,nav,navdata,trace,traffic,zones,squad,objective,trader,look,spawn,avatar,misc";

const PFX_CORE = "PLAYTEST_,BOT_DEATH,TRADER_SKIP,SHOP_REMOTE,LOG_";
const PFX_COMBAT = "COMBAT_,WD_,RETREAT_,WEAPON_,GRUNT_";
const PFX_TARGETING = "COMBAT_REPICK,COMBAT_HEADLESS,HEADLESS_,ZED_";
const PFX_HEAL = "MEDIC_,HEAL_";
const PFX_NAV = "NAV_,NAV2_,NODE_,GOAL_,SPRINT_";
const PFX_NAVDATA = "NAV_GRID_,NAV_SCAN,NAV_MAPDATA_,GRID_,NAVDUMP_";
const PFX_TRACE = "TRACE_";
const PFX_TRAFFIC = "TRAFFIC_";
const PFX_ZONES = "ZONE_,HOLD_,TETHER_,OVERWATCH_,HOTSPOT_";
const PFX_SQUAD = "ORDER_,CMD_,HUB_,RANK_,STATE_,SLOT_,LT_,VIP_,FOLLOWGATE_,REGROUP_,HUNT_ORDER_,DWELL_";
const PFX_OBJECTIVE = "OBJ_";
const PFX_TRADER = "SHOP_,SHOPFIX_,TRADER_,VOTE_";
const PFX_LOOK = "LOOK_";
const PFX_SPAWN = "SPAWN_,SURVEY_";
const PFX_AVATAR = "AVATAR_,SPECTATE_";

var transient array<string> Prefixes;      // every prefix, all areas
var transient array<int> PrefixArea;       // area index of the prefix at the same position
var transient array<int> PrefixLen;        // length of the prefix at the same position
var transient string LastKey;              // key of the last AreaOf call (hot keys repeat)
var transient int LastArea;                // area of LastKey
var transient array<string> AreaNames;
var transient bool bReady;

// Parses the consts once. Never call this per line.
function Init()
{
    if (bReady)
        return;
    bReady = true;
    ParseStringIntoArray(AREA_NAMES, AreaNames, ",", true);
    AddArea(AREA_CORE, PFX_CORE);
    AddArea(AREA_COMBAT, PFX_COMBAT);
    AddArea(AREA_TARGETING, PFX_TARGETING);
    AddArea(AREA_HEAL, PFX_HEAL);
    AddArea(AREA_NAV, PFX_NAV);
    AddArea(AREA_NAVDATA, PFX_NAVDATA);
    AddArea(AREA_TRACE, PFX_TRACE);
    AddArea(AREA_TRAFFIC, PFX_TRAFFIC);
    AddArea(AREA_ZONES, PFX_ZONES);
    AddArea(AREA_SQUAD, PFX_SQUAD);
    AddArea(AREA_OBJECTIVE, PFX_OBJECTIVE);
    AddArea(AREA_TRADER, PFX_TRADER);
    AddArea(AREA_LOOK, PFX_LOOK);
    AddArea(AREA_SPAWN, PFX_SPAWN);
    AddArea(AREA_AVATAR, PFX_AVATAR);
}

function AddArea(int Area, string List)
{
    local array<string> Parts;
    local int I;

    ParseStringIntoArray(List, Parts, ",", true);
    for (I = 0; I < Parts.Length; I++)
    {
        Prefixes[Prefixes.Length] = Parts[I];
        PrefixArea[PrefixArea.Length] = Area;
        PrefixLen[PrefixLen.Length] = Len(Parts[I]);
    }
}

// Area index of a name from ?LogAreas= ("combat"), or -1. "core" is not a switch: -1.
function int IndexOfName(string AreaName)
{
    local int I;

    for (I = 1; I < AreaNames.Length; I++)
    {
        if (AreaNames[I] ~= AreaName)
            return I;
    }
    return -1;
}

// Area of a log line. Msg is "KEY name=value"; the key is the text before the first space.
function int AreaOf(string Msg)
{
    local string Key;
    local int Sp, I, KeyLen, BestLen, Best;

    Sp = InStr(Msg, " ");
    Key = Msg;
    if (Sp >= 0)
        Key = Left(Msg, Sp);
    if (Key == LastKey)
        return LastArea;
    KeyLen = Len(Key);
    if (KeyLen > 7 && Right(Key, 7) == "_CONFIG")
        Best = AREA_CORE;
    else
    {
        Best = AREA_MISC;
        BestLen = 0;
        for (I = 0; I < Prefixes.Length; I++)
        {
            if (PrefixLen[I] > BestLen && InStr(Key, Prefixes[I]) == 0)
            {
                Best = PrefixArea[I];
                BestLen = PrefixLen[I];
            }
        }
    }
    LastKey = Key;
    LastArea = Best;
    return Best;
}

defaultproperties
{
}
