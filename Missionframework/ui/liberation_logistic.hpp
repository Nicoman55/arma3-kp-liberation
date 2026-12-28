// Logistic Overview (AI supply convoys)
// 2026-12-21 Nicoman: reworked for clarity - list and column titles, labels over the amount fields,
// tooltips on every control, route info line, empty-list hint and a help page (button "? Help").
// IDCs of the original controls are unchanged (open_logistic.sqf and the server scripts rely on them).

class KPLIB_LogiStructured {
    idc = -1;
    type = CT_STRUCTURED_TEXT;
    style = ST_LEFT;
    colorBackground[] = COLOR_NOALPHA;
    colorText[] = COLOR_WHITE;
    size = 0.018 * safezoneH;
    shadow = 1;
    text = "";
    class Attributes {
        font = "PuristaMedium";
        color = "#ffffff";
        align = "left";
        shadow = 1;
    };
};

class liberation_logistic {
    idd = 75802;
    movingEnable = false;
    controlsBackground[] = {};

    controls[] = {
        "OuterBG1", "OuterBG_F1", "InnerBG1", "InnerBG_F1", "InnerBG2", "InnerBG_F2", "InnerBG3", "InnerBG_F3",
        "Header", "ButtonHelp", "ButtonClose", "ListTitle", "LogisticList", "ButtonCreateLogisticGroup", "ButtonDeleteLogisticGroup",
        "LogisticName", "StatusLabel", "Status", "TimeLabel", "Time", "DestinationLabel", "Destination",
        "LoadedTitle", "TruckCountLabel", "TruckCount", "LoadedSupplyLabel", "LoadedSupply", "LoadedAmmoLabel", "LoadedAmmo", "LoadedFuelLabel", "LoadedFuel", "ButtonBuyTruck", "ButtonSellTruck",
        "ATitle", "ACombo", "ASuppLabel", "AAmmoLabel", "AFuelLabel", "ASupp", "AAmmo", "AFuel",
        "BTitle", "BCombo", "BSuppLabel", "BAmmoLabel", "BFuelLabel", "BSupp", "BAmmo", "BFuel",
        "ALabel", "BLabel", "RouteInfo",
        "ButtonSaveLogistic", "ButtonAbortLogistic",
        "EmptyHint",
        "LogisticMap", "HelpBG", "HelpText", "ButtonClose2"
    };

    objects[] = {};

    class OuterBG1: StdBG {
        colorBackground[] = COLOR_BROWN;
        x = (0.2 * safezoneW + safezoneX) - (2 * BORDERSIZE);
        y = (0.15 * safezoneH + safezoneY) - (3 * BORDERSIZE);
        w = (0.6 * safezoneW) + (4 * BORDERSIZE);
        h = (0.65 * safezoneH) + (6 * BORDERSIZE);
    };
    class OuterBG_F1: OuterBG1 {
        style = ST_FRAME;
    };
    class InnerBG1: OuterBG1 {
        colorBackground[] = COLOR_GREEN;
        x = (0.2 * safezoneW + safezoneX) - (BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (1.5 * BORDERSIZE);
        w = (0.12 * safezoneW) + (2 * BORDERSIZE);
        h = (0.55 * safezoneH) + (3 * BORDERSIZE);
    };
    class InnerBG_F1: InnerBG1 {
        style = ST_FRAME;
    };
    class InnerBG2: OuterBG1 {
        colorBackground[] = COLOR_GREEN;
        x = (0.338 * safezoneW + safezoneX) - (BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (1.5 * BORDERSIZE);
        w = (0.153 * safezoneW) + (2 * BORDERSIZE);
        h = (0.55 * safezoneH) + (3 * BORDERSIZE);
    };
    class InnerBG_F2: InnerBG2 {
        style = ST_FRAME;
    };
    class InnerBG3: OuterBG1 {
        colorBackground[] = COLOR_GREEN;
        x = (0.51 * safezoneW + safezoneX) - (BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (1.5 * BORDERSIZE);
        w = (0.29 * safezoneW) + (2 * BORDERSIZE);
        h = (0.55 * safezoneH) + (3 * BORDERSIZE);
    };
    class InnerBG_F3: InnerBG3 {
        style = ST_FRAME;
    };
    class Header: StdHeader {
        x = 0.2 * safezoneW + safezoneX - (BORDERSIZE);
        y = 0.14 * safezoneH + safezoneY;
        w = 0.6 * safezoneW + ( 2 * BORDERSIZE);
        h = 0.05 * safezoneH - (BORDERSIZE);
        text = $STR_LOGISTIC_HEADER;
    };
    class ButtonHelp: StdButton {
        idc = 758052;
        x = 0.725 * safezoneW + safezoneX;
        y = 0.145 * safezoneH + safezoneY;
        w = 0.055 * safezoneW;
        h = 0.02 * safezoneH;
        text = $STR_LOGI2_HELPBTN;
        tooltip = $STR_LOGI2_TT_HELPBTN;
        action = "private _d = findDisplay 75802; private _show = !(ctrlShown (_d displayCtrl 758051)); {(_d displayCtrl _x) ctrlShow _show} forEach [758050, 758051]; (_d displayCtrl 758098) ctrlShow !_show; KPLIB_logiHelpToggled = true;";
    };
    class ButtonClose: StdButton {
        idc = 75801;
        x = 0.785 * safezoneW + safezoneX;
        y = 0.145 * safezoneH + safezoneY;
        w = 0.015 * safezoneW;
        h = 0.02 * safezoneH;
        text = "X";
        action = "closeDialog 0";
    };

    // ---- left column: convoys --------------------------------------------------------------------------------
    class ListTitle: StdText {
        idc = 758053;
        style = ST_CENTER;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = (0.2 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.12 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_LIST_TITLE;
        tooltip = $STR_LOGI2_TT_LIST;
    };
    class LogisticList: StdListBox {
        idc = 75802;
        x = (0.2 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.225 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.12 * safezoneW) + BORDERSIZE;
        h = (0.475 * safezoneH) + (1.5 * BORDERSIZE);
        shadow = 2;
        tooltip = $STR_LOGI2_TT_LIST;
        onLBSelChanged="";
    };
    class ButtonCreateLogisticGroup: StdButton {
        idc = 75803;
        sizeEx = 0.02 * safezoneH;
        x = (0.2 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.7128 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.055 * safezoneW) + BORDERSIZE;
        h = (0.045 * safezoneH);
        text = $STR_LOGI2_NEW;
        tooltip = $STR_LOGI2_TT_NEW;
        action = "addLogiGroup = 1";
    };
    class ButtonDeleteLogisticGroup: StdButton {
        idc = 75804;
        sizeEx = 0.02 * safezoneH;
        x = (0.265 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.7128 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.055 * safezoneW) + BORDERSIZE;
        h = (0.045 * safezoneH);
        text = $STR_LOGI2_DELETE;
        tooltip = $STR_LOGI2_TT_DELETE;
        action = "deleteLogiGroup = 1";
    };

    // ---- middle column: selected convoy -----------------------------------------------------------------------
    class LogisticName: StdText {
        idc = 75805;
        style = ST_CENTER;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = "";
    };
    class StatusLabel: StdText {
        idc = 75806;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.226 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.035 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_STATUS_LABEL;
        tooltip = $STR_LOGI2_TT_STATUS;
    };
    class Status: StatusLabel {
        idc = 75807;
        style = ST_RIGHT;
        x = (0.372 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.1225 * safezoneW);
        text = "";
    };
    class TimeLabel: StdText {
        idc = 75808;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.249 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.07 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_TIME_LABEL;
        tooltip = $STR_LOGI2_TT_TIME;
    };
    class Time: TimeLabel {
        idc = 75809;
        style = ST_RIGHT;
        x = (0.4145 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.08 * safezoneW);
        text = "";
    };
    class DestinationLabel: StdText {
        idc = 758010;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.272 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.05 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_NEXT;
        tooltip = $STR_LOGI2_TT_NEXT;
    };
    class Destination: DestinationLabel {
        idc = 758011;
        style = ST_RIGHT;
        x = (0.387 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.1075 * safezoneW);
        text = "";
    };
    class LoadedTitle: StdText {
        idc = 758012;
        style = ST_CENTER;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.302 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_CARGO_TITLE;
        tooltip = $STR_LOGI2_TT_CARGO;
    };
    class TruckCountLabel: StdText {
        idc = 758013;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.326 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.07 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_TRUCKS;
        tooltip = $STR_LOGI2_TT_TRUCKS;
    };
    class TruckCount: TruckCountLabel {
        idc = 758014;
        style = ST_RIGHT;
        x = (0.4145 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.08 * safezoneW);
        text = "";
    };
    class LoadedSupplyLabel: StdText {
        idc = 758015;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.347 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.07 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_ONBOARD_SUPPLIES;
        tooltip = $STR_LOGI2_TT_CARGO;
    };
    class LoadedSupply: LoadedSupplyLabel {
        idc = 758016;
        style = ST_RIGHT;
        x = (0.4145 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.08 * safezoneW);
        text = "";
    };
    class LoadedAmmoLabel: StdText {
        idc = 758017;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.368 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.07 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_ONBOARD_AMMO;
        tooltip = $STR_LOGI2_TT_CARGO;
    };
    class LoadedAmmo: LoadedAmmoLabel {
        idc = 758018;
        style = ST_RIGHT;
        x = (0.4145 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.08 * safezoneW);
        text = "";
    };
    class LoadedFuelLabel: StdText {
        idc = 758019;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.389 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.07 * safezoneW);
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_ONBOARD_FUEL;
        tooltip = $STR_LOGI2_TT_CARGO;
    };
    class LoadedFuel: LoadedFuelLabel {
        idc = 758020;
        style = ST_RIGHT;
        x = (0.4145 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        w = (0.08 * safezoneW);
        text = "";
    };
    class ButtonBuyTruck: StdButton {
        idc = 758021;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.416 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.0725 * safezoneW) + BORDERSIZE;
        h = (0.022 * safezoneH);
        text = $STR_LOGI2_BUY;
        tooltip = $STR_LOGI2_TT_BUY;
        action = "buyLogiTruck = 1";
    };
    class ButtonSellTruck: StdButton {
        idc = 758022;
        x = (0.4185 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.416 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.0725 * safezoneW) + BORDERSIZE;
        h = (0.022 * safezoneH);
        text = $STR_LOGI2_SELL;
        tooltip = $STR_LOGI2_TT_SELL;
        action = "sellLogiTruck = 1";
    };

    // ---- route: place A ------------------------------------------------------------------------------------------
    class ATitle: StdText {
        idc = 758023;
        style = ST_CENTER;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.452 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_A_TITLE;
        tooltip = $STR_LOGI2_TT_A;
    };
    class ACombo: StdCombo {
        idc = 758024;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.476 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        tooltip = $STR_LOGI2_TT_PLACE;
    };
    class ASuppLabel: StdText {
        idc = 758040;
        style = ST_CENTER;
        sizeEx = 0.016 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.499 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = 0.049 * safezoneW;
        h = (0.018 * safezoneH);
        text = $STR_LOGI2_SUPPLIES;
    };
    class AAmmoLabel: ASuppLabel {
        idc = 758041;
        x = (0.3895 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        text = $STR_LOGI2_AMMO;
    };
    class AFuelLabel: ASuppLabel {
        idc = 758042;
        x = (0.441 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        text = $STR_LOGI2_FUEL;
    };
    class ASupp: StdEdit {
        idc = 758025;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.518 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = 0.049 * safezoneW;
        h = (0.022 * safezoneH);
        text = "";
        tooltip = $STR_LOGI2_TT_AMOUNT_A;
        action = "";
        autocomplete = "";
    };
    class AAmmo: ASupp {
        idc = 758026;
        x = (0.3895 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
    };
    class AFuel: ASupp {
        idc = 758027;
        x = (0.441 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
    };

    // ---- route: place B ------------------------------------------------------------------------------------------
    class BTitle: StdText {
        idc = 758028;
        style = ST_CENTER;
        colorBackground[] = COLOR_BLACK_ALPHA;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.55 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = $STR_LOGI2_B_TITLE;
        tooltip = $STR_LOGI2_TT_B;
    };
    class BCombo: StdCombo {
        idc = 758029;
        sizeEx = 0.018 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.574 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        tooltip = $STR_LOGI2_TT_PLACE;
    };
    class BSuppLabel: ASuppLabel {
        idc = 758043;
        y = (0.597 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
    };
    class BAmmoLabel: AAmmoLabel {
        idc = 758044;
        y = (0.597 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
    };
    class BFuelLabel: AFuelLabel {
        idc = 758045;
        y = (0.597 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
    };
    class BSupp: ASupp {
        idc = 758030;
        y = (0.616 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        tooltip = $STR_LOGI2_TT_AMOUNT_B;
    };
    class BAmmo: BSupp {
        idc = 758031;
        x = (0.3895 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
    };
    class BFuel: BSupp {
        idc = 758032;
        x = (0.441 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
    };
    // fixed place names, shown instead of the combo boxes while a route is set
    class ALabel: StdText {
        idc = 758033;
        style = ST_CENTER;
        sizeEx = 0.018 * safezoneH;
        colorBackground[] = COLOR_GREEN_NOALPHA;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.476 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.02 * safezoneH);
        text = "";
        tooltip = $STR_LOGI2_TT_FIXED;
    };
    class BLabel: ALabel {
        idc = 758034;
        y = (0.574 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
    };
    class RouteInfo: KPLIB_LogiStructured {
        idc = 758046;
        size = 0.0165 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.646 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.062 * safezoneH);
    };
    class ButtonSaveLogistic: StdButton {
        idc = 758080;
        sizeEx = 0.02 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.7128 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.021 * safezoneH);
        text = $STR_LOGI2_SAVE;
        tooltip = $STR_LOGI2_TT_SAVE;
        action = "saveConvoySettings = 1";
    };
    class ButtonAbortLogistic: StdButton {
        idc = 758081;
        sizeEx = 0.02 * safezoneH;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.7368 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.021 * safezoneH);
        text = $STR_LOGI2_ABORT;
        tooltip = $STR_LOGI2_TT_ABORT;
        action = "convoyStandby = 1";
    };
    // shown in the middle column while there is no convoy
    class EmptyHint: KPLIB_LogiStructured {
        idc = 758047;
        x = (0.338 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.3 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.153 * safezoneW) + BORDERSIZE;
        h = (0.2 * safezoneH);
    };

    // ---- right column: map; help page on top of the middle and right column --------------------------------------
    class LogisticMap: kndr_MapControl {
        idc = 758098;
        x = (0.51 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.29 * safezoneW) + BORDERSIZE;
        h = (0.55 * safezoneH) + (1.5 * BORDERSIZE);
    };
    class HelpBG: StdBG {
        idc = 758050;
        colorBackground[] = {0.08, 0.09, 0.07, 0.98};
        x = (0.338 * safezoneW + safezoneX) - (BORDERSIZE);
        y = (0.2 * safezoneH + safezoneY) - (1.5 * BORDERSIZE);
        w = (0.462 * safezoneW) + (2 * BORDERSIZE);
        h = (0.55 * safezoneH) + (3 * BORDERSIZE);
    };
    class HelpText: KPLIB_LogiStructured {
        idc = 758051;
        size = 0.0175 * safezoneH;
        x = (0.345 * safezoneW + safezoneX) - (0.5 * BORDERSIZE);
        y = (0.205 * safezoneH + safezoneY) - (0.75 * BORDERSIZE);
        w = (0.45 * safezoneW) + BORDERSIZE;
        h = (0.54 * safezoneH) + (1.5 * BORDERSIZE);
    };
    class ButtonClose2: StdButton {
        idc = 758099;
        x = 0.455 * safezoneW + safezoneX;
        y = 0.77 * safezoneH + safezoneY;
        w = 0.09 * safezoneW;
        h = 0.035 * safezoneH;
        text = $STR_CLOSE;
        action = "closeDialog 0";
    };
};
