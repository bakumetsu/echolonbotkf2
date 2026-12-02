// EcholonLogCfg.uc - Package EcholonBot
// D-27: the log master ini, KFGame\Config\KFEcholonLog.ini, section [EcholonBot.EcholonLogCfg].
// EcholonMut creates this object only when bLogMasterIni is true; the engine fills it from the ini. LogCfgVer is a
// stamp (like ZoneConfigVer): the first start writes every switch true, a later release that adds an area sets only the new one.
// The file filters output only. Edit values, do not delete lines (a missing bool reads false).

class EcholonLogCfg extends Object config(EcholonLog);

var() config bool bLogAll;        // top switch: false = no line at all, core lines included
var() config bool bLogCombat;
var() config bool bLogTargeting;
var() config bool bLogHeal;
var() config bool bLogNav;
var() config bool bLogNavData;
var() config bool bLogTrace;
var() config bool bLogTraffic;
var() config bool bLogZones;
var() config bool bLogSquad;
var() config bool bLogObjective;
var() config bool bLogTrader;
var() config bool bLogLook;
var() config bool bLogSpawn;
var() config bool bLogAvatar;
var() config bool bLogMisc;
var() config int LogCfgVer;       // 0 = never written; 1 = first release (bLogAll + 15 areas)

// Writes the defaults for every stamp the file has not seen yet. Returns true when it saved.
function bool EnsureDefaults()
{
    if (LogCfgVer >= 1)
        return false;
    bLogAll = true;
    bLogCombat = true;
    bLogTargeting = true;
    bLogHeal = true;
    bLogNav = true;
    bLogNavData = true;
    bLogTrace = true;
    bLogTraffic = true;
    bLogZones = true;
    bLogSquad = true;
    bLogObjective = true;
    bLogTrader = true;
    bLogLook = true;
    bLogSpawn = true;
    bLogAvatar = true;
    bLogMisc = true;
    LogCfgVer = 1;
    SaveConfig();
    return true;
}

// Bit mask of the areas that are on (bit n = area n of EcholonLogAreas; bit 0, core, is always set).
function int AreaMask()
{
    local int M;

    M = 1;
    if (bLogCombat) M = M | (1 << 1);
    if (bLogTargeting) M = M | (1 << 2);
    if (bLogHeal) M = M | (1 << 3);
    if (bLogNav) M = M | (1 << 4);
    if (bLogNavData) M = M | (1 << 5);
    if (bLogTrace) M = M | (1 << 6);
    if (bLogTraffic) M = M | (1 << 7);
    if (bLogZones) M = M | (1 << 8);
    if (bLogSquad) M = M | (1 << 9);
    if (bLogObjective) M = M | (1 << 10);
    if (bLogTrader) M = M | (1 << 11);
    if (bLogLook) M = M | (1 << 12);
    if (bLogSpawn) M = M | (1 << 13);
    if (bLogAvatar) M = M | (1 << 14);
    if (bLogMisc) M = M | (1 << 15);
    return M;
}

defaultproperties
{
}
