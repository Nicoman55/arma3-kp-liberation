// Service Overview (engineers at the FOBs), parameter "AI Service Module"
// 2026-12-24 Nicoman. Same look as the Logistic Overview. Handled by scripts\client\commander\open_engineers.sqf

#define SVX(N) (N * safezoneW + safezoneX)
#define SVY(N) (N * safezoneH + safezoneY)

class KPLIB_SvcCheckBox {
    idc = -1;
    type = 77;
    style = 0;
    checked = 0;
    deletable = 0;
    w = 0.021 * safezoneH;
    h = 0.028 * safezoneH;
    color[] = {1, 1, 1, 0.9};
    colorFocused[] = {1, 1, 1, 0.9};
    colorHover[] = {1, 1, 1, 1};
    colorPressed[] = {1, 1, 1, 1};
    colorDisabled[] = {1, 1, 1, 0.35};
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundFocused[] = {0, 0, 0, 0};
    colorBackgroundHover[] = {0, 0, 0, 0};
    colorBackgroundPressed[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
    textureChecked = "res\svc_check_on_ca.paa";
    textureUnchecked = "res\svc_check_off_ca.paa";
    textureFocusedChecked = "res\svc_check_on_ca.paa";
    textureFocusedUnchecked = "res\svc_check_off_ca.paa";
    textureHoverChecked = "res\svc_check_on_ca.paa";
    textureHoverUnchecked = "res\svc_check_off_ca.paa";
    texturePressedChecked = "res\svc_check_on_ca.paa";
    texturePressedUnchecked = "res\svc_check_off_ca.paa";
    textureDisabledChecked = "res\svc_check_on_ca.paa";
    textureDisabledUnchecked = "res\svc_check_off_ca.paa";
    tooltip = "";
    tooltipColorText[] = {1, 1, 1, 1};
    tooltipColorBox[] = {1, 1, 1, 1};
    tooltipColorShade[] = {0, 0, 0, 0.65};
    soundEnter[] = {"", 0, 1};
    soundPush[] = {"", 0, 1};
    soundClick[] = {"\a3\Ui_f\data\Sound\CfgIngameUI\hintExpand", 0.891251, 1};
    soundEscape[] = {"", 0, 1};
};

class liberation_engineers {
    idd = 75810;
    movingEnable = false;
    controlsBackground[] = {};
    controls[] = {
        "OuterBG1", "OuterBG_F1", "InnerBG1", "InnerBG_F1", "InnerBG2", "InnerBG_F2", "InnerBG3", "InnerBG_F3",
        "Header", "ButtonClose",
        "FobTitle", "FobCombo", "EngTitle", "EngText", "DepotTitle", "DepotText", "ResTitle",
        "ResText", "ColBG", "ColName", "ColStatus", "ColDmg", "ColAmmo", "ColFuel",
        "ColCost", "ColNum", "ColTime", "VehList", "EmptyText", "SelTitle", "AllTitle",
        "ButtonPrio", "CheckPrio", "ButtonSkip", "CheckSkip", "ButtonRepair", "CheckRepair", "ButtonRefuel", "CheckRefuel", "ButtonRearm", "CheckRearm", "ButtonSuspend", "CheckSuspend", "ButtonClose2"
    };
    objects[] = {};

    class OuterBG1: StdBG {
        colorBackground[] = COLOR_BROWN;
        x = SVX(0.2) - (2 * BORDERSIZE);
        y = SVY(0.15) - (3 * BORDERSIZE);
        w = (0.6 * safezoneW) + (4 * BORDERSIZE);
        h = (0.65 * safezoneH) + (6 * BORDERSIZE);
    };
    class OuterBG_F1: OuterBG1 {
        style = ST_FRAME;
    };
    class InnerBG1: OuterBG1 {
        colorBackground[] = COLOR_GREEN;
        x = SVX(0.2) - BORDERSIZE;
        y = SVY(0.2) - (0.75 * BORDERSIZE);
        w = (0.6 * safezoneW) + (2 * BORDERSIZE);
        h = (0.075 * safezoneH) + (1.5 * BORDERSIZE);
    };
    class InnerBG_F1: InnerBG1 {
        style = ST_FRAME;
    };
    class InnerBG2: InnerBG1 {
        y = SVY(0.295) - (0.75 * BORDERSIZE);
        h = (0.35 * safezoneH) + (1.5 * BORDERSIZE);
    };
    class InnerBG_F2: InnerBG2 {
        style = ST_FRAME;
    };
    class InnerBG3: InnerBG1 {
        y = SVY(0.665) - (0.75 * BORDERSIZE);
        h = (0.09 * safezoneH) + (1.5 * BORDERSIZE);
    };
    class InnerBG_F3: InnerBG3 {
        style = ST_FRAME;
    };
    class Header: StdHeader {
        x = SVX(0.2) - BORDERSIZE;
        y = SVY(0.14);
        w = (0.6 * safezoneW) + (2 * BORDERSIZE);
        h = (0.05 * safezoneH) - BORDERSIZE;
        text = $STR_ENGSVC_HEADER;
    };
    class ButtonClose: StdButton {
        idc = 758101;
        x = SVX(0.785);
        y = SVY(0.145);
        w = 0.015 * safezoneW;
        h = 0.02 * safezoneH;
        text = "X";
        action = "closeDialog 0";
    };

    // ---- top: FOB, engineers, depot, resources
    class FobTitle: StdText {
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.2);
        y = SVY(0.2);
        w = 0.14 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_FOB;
        tooltip = $STR_ENGSVC_TT_FOB;
    };
    class FobCombo: StdCombo {
        idc = 758110;
        sizeEx = 0.018 * safezoneH;
        x = SVX(0.2);
        y = SVY(0.23);
        w = 0.14 * safezoneW;
        h = 0.022 * safezoneH;
        tooltip = $STR_ENGSVC_TT_FOB;
    };
    class EngTitle: StdText {
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.345);
        y = SVY(0.2);
        w = 0.14 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_ENGINEERS;
        tooltip = $STR_ENGSVC_TT_ENGINEERS;
    };
    class EngText: KPLIB_LogiStructured {
        idc = 758111;
        x = SVX(0.345);
        y = SVY(0.226);
        w = 0.14 * safezoneW;
        h = 0.048 * safezoneH;
    };
    class DepotTitle: StdText {
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.49);
        y = SVY(0.2);
        w = 0.11 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_DEPOT;
        tooltip = $STR_ENGSVC_TT_DEPOT;
    };
    class DepotText: KPLIB_LogiStructured {
        idc = 758112;
        x = SVX(0.49);
        y = SVY(0.226);
        w = 0.11 * safezoneW;
        h = 0.048 * safezoneH;
    };
    class ResTitle: StdText {
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.605);
        y = SVY(0.2);
        w = 0.195 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_RES;
        tooltip = $STR_ENGSVC_TT_RES;
    };
    class ResText: KPLIB_LogiStructured {
        idc = 758113;
        x = SVX(0.605);
        y = SVY(0.226);
        w = 0.195 * safezoneW;
        h = 0.048 * safezoneH;
    };

    // ---- middle: vehicles. The column titles use the same positions as columns[] of the list
    class ColBG: StdBG {
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.2);
        y = SVY(0.295);
        w = 0.6 * safezoneW;
        h = 0.02 * safezoneH;
    };
    class ColName: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.2);
        y = SVY(0.295);
        w = 0.138 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_NAME;
        tooltip = $STR_ENGSVC_TT_NAME;
    };
    class ColStatus: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.338);
        y = SVY(0.295);
        w = 0.12 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_STATUS;
        tooltip = $STR_ENGSVC_TT_STATUS;
    };
    class ColDmg: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.458);
        y = SVY(0.295);
        w = 0.042 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_DMG;
        tooltip = $STR_ENGSVC_TT_DMG;
    };
    class ColAmmo: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.5);
        y = SVY(0.295);
        w = 0.042 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_AMMO;
        tooltip = $STR_ENGSVC_TT_AMMO;
    };
    class ColFuel: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.542);
        y = SVY(0.295);
        w = 0.048 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_FUEL;
        tooltip = $STR_ENGSVC_TT_FUEL;
    };
    class ColCost: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.59);
        y = SVY(0.295);
        w = 0.096 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_COST;
        tooltip = $STR_ENGSVC_TT_COST;
    };
    class ColNum: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.686);
        y = SVY(0.295);
        w = 0.048 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_NUM;
        tooltip = $STR_ENGSVC_TT_NUM;
    };
    class ColTime: StdText {
        sizeEx = 0.017 * safezoneH;
        x = SVX(0.734);
        y = SVY(0.295);
        w = 0.066 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_COL_TIME;
        tooltip = $STR_ENGSVC_TT_TIME;
    };
    class VehList: StdListNBox {
        idc = 758120;
        x = SVX(0.2);
        y = SVY(0.317);
        w = 0.6 * safezoneW;
        h = 0.328 * safezoneH;
        columns[] = {0, 0.23, 0.43, 0.5, 0.57, 0.65, 0.81, 0.89};
        rowHeight = 1.3 * 0.018 * safezoneH;
        shadow = 2;
        onLBSelChanged = "";
    };
    class EmptyText: KPLIB_LogiStructured {
        idc = 758121;
        x = SVX(0.25);
        y = SVY(0.42);
        w = 0.5 * safezoneW;
        h = 0.08 * safezoneH;
    };

    // ---- bottom: selected vehicle, everything
    class SelTitle: StdText {
        idc = 758130;
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.2);
        y = SVY(0.665);
        w = 0.44 * safezoneW;
        h = 0.02 * safezoneH;
        text = "";
    };
    class AllTitle: StdText {
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = SVX(0.65);
        y = SVY(0.665);
        w = 0.15 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_ENGSVC_ALL;
    };
    class ButtonPrio: StdButton {
        idc = 758131;
        x = SVX(0.2) + (0.023 * safezoneH);
        y = SVY(0.692);
        w = (0.2175 * safezoneW) - (0.023 * safezoneH);
        h = 0.028 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_PRIO;
        action = "KPLIB_svcClick = 'prio'";
    };
    class CheckPrio: KPLIB_SvcCheckBox {
        idc = 758181;
        x = SVX(0.2);
        y = SVY(0.692);
        tooltip = $STR_ENGSVC_TT_PRIO;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'prio'}";
    };
    class ButtonSkip: StdButton {
        idc = 758132;
        x = SVX(0.4225) + (0.023 * safezoneH);
        y = SVY(0.692);
        w = (0.2175 * safezoneW) - (0.023 * safezoneH);
        h = 0.028 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_SKIP;
        action = "KPLIB_svcClick = 'skip'";
    };
    class CheckSkip: KPLIB_SvcCheckBox {
        idc = 758182;
        x = SVX(0.4225);
        y = SVY(0.692);
        tooltip = $STR_ENGSVC_TT_SKIP;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'skip'}";
    };
    class ButtonRepair: StdButton {
        idc = 758133;
        x = SVX(0.2) + (0.023 * safezoneH);
        y = SVY(0.726);
        w = (0.1433 * safezoneW) - (0.023 * safezoneH);
        h = 0.028 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_WORKS;
        action = "KPLIB_svcClick = 'repair'";
    };
    class CheckRepair: KPLIB_SvcCheckBox {
        idc = 758183;
        x = SVX(0.2);
        y = SVY(0.726);
        tooltip = $STR_ENGSVC_TT_WORKS;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'repair'}";
    };
    class ButtonRefuel: StdButton {
        idc = 758134;
        x = SVX(0.3483) + (0.023 * safezoneH);
        y = SVY(0.726);
        w = (0.1433 * safezoneW) - (0.023 * safezoneH);
        h = 0.028 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_WORKS;
        action = "KPLIB_svcClick = 'refuel'";
    };
    class CheckRefuel: KPLIB_SvcCheckBox {
        idc = 758184;
        x = SVX(0.3483);
        y = SVY(0.726);
        tooltip = $STR_ENGSVC_TT_WORKS;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'refuel'}";
    };
    class ButtonRearm: StdButton {
        idc = 758135;
        x = SVX(0.4967) + (0.023 * safezoneH);
        y = SVY(0.726);
        w = (0.1433 * safezoneW) - (0.023 * safezoneH);
        h = 0.028 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_WORKS;
        action = "KPLIB_svcClick = 'rearm'";
    };
    class CheckRearm: KPLIB_SvcCheckBox {
        idc = 758185;
        x = SVX(0.4967);
        y = SVY(0.726);
        tooltip = $STR_ENGSVC_TT_WORKS;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'rearm'}";
    };
    class ButtonSuspend: StdButton {
        idc = 758136;
        x = SVX(0.65) + (0.023 * safezoneH);
        y = SVY(0.692);
        w = (0.15 * safezoneW) - (0.023 * safezoneH);
        h = 0.062 * safezoneH;
        text = "";
        tooltip = $STR_ENGSVC_TT_SUSPEND;
        action = "KPLIB_svcClick = 'suspend'";
    };
    class CheckSuspend: KPLIB_SvcCheckBox {
        idc = 758186;
        x = SVX(0.65);
        y = SVY(0.709);
        tooltip = $STR_ENGSVC_TT_SUSPEND;
        onCheckedChanged = "if !(missionNamespace getVariable ['KPLIB_svcSetting', false]) then {KPLIB_svcClick = 'suspend'}";
    };
    class ButtonClose2: StdButton {
        idc = 758199;
        x = SVX(0.455);
        y = SVY(0.77);
        w = 0.09 * safezoneW;
        h = 0.035 * safezoneH;
        text = $STR_CLOSE;
        action = "closeDialog 0";
    };
};
