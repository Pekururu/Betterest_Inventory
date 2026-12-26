#define _ARMA_
#define BINV_CONFIG
#include "palette.hpp"
#include "layout.hpp"

#if __has_include("\idi\acre\addons\main\script_component.hpp")
    #define BINV_CARGO_RADIOS
#else
    #if __has_include("\z\tre\addons\main\script_component.hpp")
        #define BINV_CARGO_RADIOS
    #endif
#endif

#if __has_include("\z\tfar\addons\core\script_component.hpp")
    #define BINV_RADIO BINV_TOOL_H(2,63)
#else
    #define BINV_RADIO BINV_TOOL(2)
#endif

#define BINV_SLOT_LAYER(name,rect) \
    class BinvBg_##name: BinvSlotBg { rect; }; \
    class BinvFrame_##name: BinvFrame { rect; }

// Shortcut hint: a key label with its description beside it.
#define BINV_HINT(name,left,width,key,noteWidth,note) \
    class Binv_HintKey_##name: BinvLabel { BINV_AIO_ONLY(left,1033,width,23); style = 2; text = key; sizeEx = BINV_STR(15 * BINV_DY); colorBackground[] = {BINV_SLOT,1}; }; \
    class Binv_HintNote_##name: BinvLabel { BINV_AIO_ONLY(left + width + 6,1033,noteWidth,23); text = note; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; }

class CfgPatches
{
    class betterest_inv_main
    {
        name = "Betterest Inventory";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.0;
        requiredAddons[] = {
            "A3_Characters_F",
            "A3_Ui_F",
            "cba_common",
            "cba_events",
            "cba_keybinding",
            "cba_main",
            "cba_settings",
            "cba_ui",
            "cba_xeh"
        };
        author = "Pek";
    };

    #if __has_include("\z\ace\addons\inventory\script_component.hpp")
    class betterest_inv_compat_ace
    {
        name = "Betterest Inventory - ACE Compat";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.0;
        requiredAddons[] = {"ace_inventory"};
        author = "Pek";
    };
    #endif

    #if __has_include("\exile_client\bootstrap\fn_postInit.sqf")
    class betterest_inv_compat_exile
    {
        name = "Betterest Inventory - Exile Compat";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.0;
        requiredAddons[] = {"exile_client"};
        author = "Pek";
    };
    #endif
};

class CfgUserActions
{
    class betterest_inv_stack_5
    {
        displayName = "Stack Move Hold Key: 5 Items";
        tooltip = "Hold while dragging to transfer up to 5 matching items.";
        onActivate = "";
        onDeactivate = "";
        onAnalog = "";
        analogChangeThreshold = 1;
    };
    class betterest_inv_stack_all
    {
        displayName = "Stack Move Hold Key: All Items";
        tooltip = "Hold while dragging to transfer all matching items that fit.";
        onActivate = "";
        onDeactivate = "";
        onAnalog = "";
        analogChangeThreshold = 1;
    };
};

class UserActionGroups
{
    class betterest_inv_controls
    {
        name = "Betterest Inventory";
        isAddon = 1;
        group[] = {"betterest_inv_stack_5", "betterest_inv_stack_all"};
    };
};

class CfgDefaultKeysPresets
{
    class Arma2
    {
        class Mappings
        {
            betterest_inv_stack_5[] = {0x2A};
            betterest_inv_stack_all[] = {0x1D};
        };
    };
};

// Prevent ACE inventory DisplayLoad setup from competing with custom layout/weight handling.
#if __has_include("\z\ace\addons\inventory\script_component.hpp")
class Extended_DisplayLoad_EventHandlers
{
    class RscDisplayInventory
    {
        ace_inventory = "";
    };
};
#endif

class Extended_PreStart_EventHandlers
{
    class betterest_inv_main
    {
        init = "call compile preprocessFileLineNumbers '\x\betterest_inv\addons\main\XEH_preStart.sqf'";
    };
};
class Extended_PreInit_EventHandlers
{
    class betterest_inv_main
    {
        init = "call compile preprocessFileLineNumbers '\x\betterest_inv\addons\main\XEH_preInit.sqf'";
    };
};
class Extended_PostInit_EventHandlers
{
    class betterest_inv_main
    {
        init = "call compile preprocessFileLineNumbers '\x\betterest_inv\addons\main\XEH_postInit.sqf'";
    };
};
class Extended_InventoryOpened_EventHandlers
{
    class CAManBase
    {
        betterest_inv_main = "_this call betterest_inv_main_fnc_onOpen";
    };
};

class RscFrame;
class RscText;
class RscListBox;
class RscActiveText;
class RscProgress;
class RscPicture;
class RscCombo;
class RscButtonMenu;
class RscStructuredText;
class RscEdit;
class RscButton;

class BinvSlotBg: RscText
{
    idc = -1;
    colorBackground[] = {BINV_SLOT,BINV_FADE};
};
class BinvFrame: RscFrame
{
    idc = -1;
    colorText[] = {BINV_EDGE,0.65};
    colorBackground[] = {0,0,0,0};
};
class BinvLabel: RscText
{
    idc = -1;
    colorBackground[] = {0,0,0,0};
    colorText[] = {BINV_TEXT,1};
    shadow = 0;
    font = "RobotoCondensed";
    sizeEx = BINV_STR(17 * BINV_DY);
};
class BinvButton: RscButton
{
    font = "RobotoCondensed";
    shadow = 0;
    colorText[] = {BINV_TEXT,1};
    colorBackground[] = {BINV_SLOT,1};
    colorBackgroundActive[] = {BINV_EDGE,1};
    colorFocused[] = {BINV_EDGE,1};
    colorShadow[] = {0,0,0,0};
    sizeEx = BINV_STR(16 * BINV_DY);
};
class BinvBadge: BinvLabel
{
    style = 2;
    colorText[] = {BINV_MAIN,1};
    colorBackground[] = {BINV_ACCENT,1};
    sizeEx = BINV_STR(14 * BINV_DY);
};
class BinvAccentButton: BinvButton
{
    colorText[] = {BINV_ACCENT,1};
};
class BinvRadioButton: BinvButton
{
    text = "Open";
    sizeEx = BINV_STR(13 * BINV_DY);
    colorText[] = {BINV_ACCENT,1};
    colorBackground[] = {BINV_SLOT,1};
    colorBackgroundActive[] = {BINV_EDGE,1};
    colorFocused[] = {BINV_SLOT,1};
};
class BinvScrim: RscButton
{
    text = "";
    colorText[] = {0,0,0,0};
    colorBackground[] = {0,0,0,0};
    colorBackgroundActive[] = {0,0,0,0};
    colorFocused[] = {0,0,0,0};
    colorShadow[] = {0,0,0,0};
    colorBorder[] = {0,0,0,0};
    colorDisabled[] = {0,0,0,0};
    colorBackgroundDisabled[] = {0,0,0,0};
    borderSize = 0;
    soundEnter[] = {"",0,1};
    soundPush[] = {"",0,1};
    soundClick[] = {"",0,1};
    soundEscape[] = {"",0,1};
};
class BinvEdit: RscEdit
{
    font = "RobotoCondensed";
    shadow = 0;
    sizeEx = BINV_STR(16 * BINV_DY);
    colorText[] = {BINV_TEXT,1};
    colorSelection[] = {BINV_ACCENT,0.42};
    colorBackground[] = {BINV_SLOT,1};
};

// CBA's item context menu (Repack Magazines). fnc_itemMenu draws it below this invisible list.
class cba_ui_ItemContextMenu: RscListBox
{
    font = "RobotoCondensed";
    shadow = 0;
    sizeEx = BINV_FONT;
    sizeEx2 = BINV_FONT;
    rowHeight = BINV_MENU_ROW;
    // Plain numbers: CBA passes these two straight to lbSetColor.
    colorText[] = {0.90196,0.91373,0.90980,1};
    colorDisabled[] = {0.67059,0.70980,0.70980,0.6};
    colorSelectBackground[] = {0,0,0,0};
    colorSelectBackground2[] = {0,0,0,0};
    colorBackground[] = {0,0,0,0};
};

class RscDisplayInventory
{
    class Colors
    {
        dragValidBgr[] = {BINV_ACCENT,0.32};
        dragInvalidBgr[] = {BINV_INVALID,0.45};
        dragValidBar[] = {BINV_ACCENT,1};
        dragInvalidBar[] = {BINV_INVALID,1};
        progressBar[] = {BINV_ACCENT,1};
        progressBarBgr[] = {BINV_EDGE,1};
        highlight[] = {BINV_ACCENT,0.45};
    };

    class ControlsBackground
    {
        class Binv_BodyBg: RscText { idc = -1; BINV_BODY; colorBackground[] = {BINV_MAIN,BINV_BODY_FADE}; };
        class Binv_BodyFrame: BinvFrame { BINV_BODY; };
        class Binv_PlayerBg: RscText { idc = -1; BINV_BODY2; colorBackground[] = {BINV_MAIN,BINV_BODY_FADE}; };
        class Binv_PlayerFrame: BinvFrame { BINV_BODY2; };
        class Binv_GearBg: RscText { idc = -1; BINV_BODY3; colorBackground[] = {BINV_MAIN,BINV_BODY_FADE}; };
        class Binv_GearFrame: BinvFrame { BINV_BODY3; };
        class Binv_FooterBg: RscText { idc = -1; BINV_FOOTER; colorBackground[] = {BINV_MAIN,BINV_BODY_FADE}; };
        class Binv_FooterFrame: BinvFrame { BINV_FOOTER; };
        class Binv_TitleFrame: BinvFrame { BINV_TITLE; };

        class Binv_UniformPanel: BinvLabel { idc = 9435; BINV_CARD(1); colorBackground[] = {BINV_PANEL,BINV_FADE}; };
        class Binv_VestPanel: BinvLabel { idc = 9436; BINV_CARD(2); colorBackground[] = {BINV_PANEL,BINV_FADE}; };
        class Binv_BackpackPanel: BinvLabel { idc = 9437; BINV_CARD(3); colorBackground[] = {BINV_PANEL,BINV_FADE}; };

        class Binv_GroundLoadPanel: BinvLabel { BINV_NOT_BETTEREST(BINV_VX(1.5),BINV_VY(22.5),11 * BINV_U,BINV_U,716,965,560,34); colorBackground[] = {BINV_PANEL,BINV_FADE}; };
        class Binv_TotalLoadPanel: BinvLabel { BINV_NOT_BETTEREST(BINV_VX(15.1),BINV_VY(22.5),23.4 * BINV_U,BINV_U,42,91,556,61); colorBackground[] = {BINV_PANEL,BINV_FADE}; };
        class Binv_OpenPanel: BinvLabel { BINV_VANILLA_ONLY(BINV_VX(15.1),BINV_VY(6),11 * BINV_U,BINV_VHEAD_H); colorBackground[] = {BINV_SLOT,BINV_FADE}; };

        class Binv_TrackGround: BinvLabel { BINV_LOAD_GROUND; colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackTotal: BinvLabel { BINV_LOAD_TOTAL; colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackUniform: BinvLabel { BINV_LOAD(1); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackVest: BinvLabel { BINV_LOAD(2); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackBackpack: BinvLabel { BINV_LOAD(3); colorBackground[] = {BINV_EDGE,1}; };

        class Binv_ListBgGround: RscText { idc = -1; colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_LIST_EXTERNAL; };
        class Binv_ListBgUniform: RscText { idc = -1; colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_LIST(1); };
        class Binv_ListBgVest: RscText { idc = -1; colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_LIST(2); };
        class Binv_ListBgBackpack: RscText { idc = -1; colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_LIST(3); };

        BINV_SLOT_LAYER(Primary,BINV_WEAPON(1));
        BINV_SLOT_LAYER(PrimaryMuzzle,BINV_PART(1,0,6));
        BINV_SLOT_LAYER(PrimaryBipod,BINV_PART(1,1,6));
        BINV_SLOT_LAYER(PrimaryPointer,BINV_PART(1,2,6));
        BINV_SLOT_LAYER(PrimaryOptic,BINV_PART(1,3,6));
        BINV_SLOT_LAYER(PrimaryMagGL,BINV_PART(1,4,6));
        BINV_SLOT_LAYER(PrimaryMag,BINV_PART(1,5,6));

        BINV_SLOT_LAYER(Launcher,BINV_WEAPON(BINV_LAUNCHER));
        BINV_SLOT_LAYER(LauncherMuzzle,BINV_PART(BINV_LAUNCHER,0,5));
        BINV_SLOT_LAYER(LauncherBipod,BINV_PART(BINV_LAUNCHER,1,5));
        BINV_SLOT_LAYER(LauncherPointer,BINV_PART(BINV_LAUNCHER,2,5));
        BINV_SLOT_LAYER(LauncherOptic,BINV_PART(BINV_LAUNCHER,3,5));
        BINV_SLOT_LAYER(LauncherMag,BINV_PART(BINV_LAUNCHER,4,5));

        BINV_SLOT_LAYER(Handgun,BINV_WEAPON(BINV_SIDEARM));
        BINV_SLOT_LAYER(HandgunMuzzle,BINV_PART(BINV_SIDEARM,0,5));
        BINV_SLOT_LAYER(HandgunBipod,BINV_PART(BINV_SIDEARM,1,5));
        BINV_SLOT_LAYER(HandgunPointer,BINV_PART(BINV_SIDEARM,2,5));
        BINV_SLOT_LAYER(HandgunOptic,BINV_PART(BINV_SIDEARM,3,5));
        BINV_SLOT_LAYER(HandgunMag,BINV_PART(BINV_SIDEARM,4,5));

        BINV_SLOT_LAYER(Uniform,BINV_BAG(1));
        BINV_SLOT_LAYER(Vest,BINV_BAG(2));
        BINV_SLOT_LAYER(Backpack,BINV_BAG(3));

        BINV_SLOT_LAYER(Headgear,BINV_HEAD(0));
        BINV_SLOT_LAYER(Facewear,BINV_HEAD(1));
        BINV_SLOT_LAYER(NVG,BINV_HEAD(2));
        BINV_SLOT_LAYER(Binocular,BINV_HEAD(3));

        BINV_SLOT_LAYER(Map,BINV_TOOL(0));
        BINV_SLOT_LAYER(GPS,BINV_TOOL(1));
        #ifndef BINV_CARGO_RADIOS
        BINV_SLOT_LAYER(Radio,BINV_RADIO);
        #endif
        BINV_SLOT_LAYER(Compass,BINV_TOOL(3));
        BINV_SLOT_LAYER(Watch,BINV_TOOL(4));
    };

    class controls
    {
        class TitleBackground: RscText { colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_TITLE; };
        class RankBackground: RscText { colorBackground[] = {BINV_PANEL,BINV_FADE}; BINV_RANK; };
        class RankPicture: RscPicture { colorText[] = {BINV_ACCENT,1}; BINV_RANK; };
        class PlayersName: RscText { colorText[] = {BINV_TEXT,1}; BINV_RECT(BINV_COL(0),158,0,0); };

        class Binv_Equipment: BinvLabel { idc = 9400; BINV_BETTEREST_ONLY(BINV_CENTER(0,164),210,164,26); text = "EQUIPMENT"; style = 2; sizeEx = BINV_STR(16 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_Weapon1: BinvLabel { idc = 9401; BINV_WEAPON_NAME(1); style = BINV_STR(2 - 2 * BINV_IS_VANILLA - 2 * BINV_IS_AIO); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Weapon2: BinvLabel { idc = 9402; BINV_WEAPON_NAME(BINV_LAUNCHER); style = BINV_STR(2 - 2 * BINV_IS_VANILLA - 2 * BINV_IS_AIO); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Weapon3: BinvLabel { idc = 9403; BINV_WEAPON_NAME(BINV_SIDEARM); style = BINV_STR(2 - 2 * BINV_IS_VANILLA - 2 * BINV_IS_AIO); sizeEx = BINV_STR(19 * BINV_DY); };

        class Binv_UniformType: BinvLabel { idc = 9438; BINV_BAG_TYPE(1); style = BINV_STR(2 * BINV_IS_VANILLA); text = "UNIFORM"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_UniformName: BinvLabel { idc = 9404; BINV_BAG_NAME(1); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_VestType: BinvLabel { idc = 9439; BINV_BAG_TYPE(2); style = BINV_STR(2 * BINV_IS_VANILLA); text = "VEST"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_VestName: BinvLabel { idc = 9405; BINV_BAG_NAME(2); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_BackpackType: BinvLabel { idc = 9440; BINV_BAG_TYPE(3); style = BINV_STR(2 * BINV_IS_VANILLA); text = "BACKPACK"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_BackpackName: BinvLabel { idc = 9406; BINV_BAG_NAME(3); sizeEx = BINV_STR(19 * BINV_DY); };

        class Binv_Name: BinvLabel { idc = 9410; BINV_TRIO(BINV_COL(0) + 37,158,BINV_COL_W - 42,45,BINV_VX(14.6) + 40,BINV_VY(1),134,BINV_U,64,0,500,63); sizeEx = BINV_STR(23 * BINV_DY); };
        class Binv_Weight: BinvLabel { idc = 9411; BINV_TRIO(BINV_COL(3),158,BINV_COL_W - 65,45,BINV_VX(14.6) + 480,BINV_VY(1),280,BINV_U,1545,0,240,63); style = 1; sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Search: BinvEdit { idc = 9412; BINV_TRIO(BINV_COL(1),166,BINV_COL_W - 28,29,BINV_VX(14.6) + 180,BINV_VY(1) + 4,264,26,706,15,547,33); text = ""; tooltip = "Search all containers (Ctrl+F). Esc clears."; };
        class Binv_Clear: BinvButton { idc = 9413; BINV_TRIO(BINV_COL(1) + BINV_COL_W - 28,166,28,29,BINV_VX(14.6) + 444,BINV_VY(1) + 4,26,26,1253,15,33,33); text = "X"; tooltip = "Clear search"; };
        class Binv_Hint: BinvLabel { idc = 9414; BINV_TRIO(BINV_COL(1) + 5,166,BINV_COL_W - 40,29,BINV_VX(14.6) + 185,BINV_VY(1) + 4,254,26,711,15,530,33); text = "Search all containers    Ctrl+F"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_Status: BinvLabel { idc = 9415; BINV_TRIO(BINV_COL(2),158,BINV_COL_W,45,BINV_VX(15.1) + 170,BINV_VY(22.5),23.4 * BINV_U - 240,27,1292,0,250,63); style = 2; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_ACCENT,1}; };

        class ButtonBack: RscActiveText
        {
            color[] = {BINV_TEXT,1};
            colorActive[] = {BINV_INVALID,1};
            BINV_TRIO(BINV_COL(3) + BINV_COL_W - 22,171,19,19,BINV_VX(39) - 26,BINV_VY(1) + 8,19,19,1860,22,19,19);
        };

        class GroundLoad: RscProgress
        {
            colorBar[] = {BINV_ACCENT,1};
            colorExtBar[] = {BINV_INVALID,1};
            colorFrame[] = {BINV_EDGE,0};
            BINV_LOAD_GROUND;
        };
        class TotalLoad: GroundLoad
        {
            BINV_LOAD_TOTAL;
        };
        class UniformLoad: GroundLoad { BINV_LOAD(1); };
        class VestLoad: GroundLoad { BINV_LOAD(2); };
        class BackpackLoad: GroundLoad { BINV_LOAD(3); };

        class GroundContainer: RscListBox
        {
            rowHeight = BINV_ROW;
            sizeEx = BINV_FONT;
            sizeEx2 = BINV_FONT;
            colorText[] = {BINV_TEXT,1};
            colorSelect[] = {BINV_MAIN,1};
            colorSelect2[] = {BINV_MAIN,1};
            colorSelectBackground[] = {BINV_ACCENT,1};
            colorSelectBackground2[] = {BINV_ACCENT,0.85};
            colorBackground[] = {BINV_PANEL,0};
            colorScrollbar[] = {BINV_ACCENT,1};
            itemBackground[] = {BINV_EDGE,0.20};
            BINV_LIST_EXTERNAL;
        };
        class SoldierContainer: GroundContainer { BINV_LIST_EXTERNAL; };
        class UniformContainer: GroundContainer { BINV_LIST(1); };
        class VestContainer: UniformContainer { BINV_LIST(2); };
        class BackpackContainer: UniformContainer { BINV_LIST(3); };

        // Invisible click targets: Binv_GroundLabel and Binv_CrateLabel draw the tabs.
        // Arma draws a clicked tab above its label, so anything visible here would cover it.
        class GroundTab: RscActiveText
        {
            color[] = {0,0,0,0};
            colorActive[] = {0,0,0,0};
            colorText[] = {0,0,0,0};
            colorBackground[] = {0,0,0,0};
            colorBackgroundSelected[] = {0,0,0,0};
            style = 2;
            shadow = 0;
            sizeEx = BINV_STR(17 * BINV_DY);
            BINV_TAB_GROUND;
        };
        class SoldierTab: GroundTab
        {
            BINV_TAB_CRATE;
        };

        class Binv_GroundLabel: BinvLabel { idc = 9420; text = "Ground"; style = 2; BINV_TAB_GROUND; };
        class Binv_CrateLabel: Binv_GroundLabel { idc = 9421; text = "Container"; BINV_TAB_CRATE; };
        class Binv_GroundLine: BinvLabel { idc = 9422; colorBackground[] = {BINV_ACCENT,1}; BINV_LINE_GROUND; };
        class Binv_CrateLine: Binv_GroundLine { idc = 9423; BINV_LINE_CRATE; };

        class GroundFilter: RscCombo
        {
            colorText[] = {BINV_TEXT,1};
            colorSelect[] = {BINV_MAIN,1};
            colorSelect2[] = {BINV_MAIN,1};
            colorSelectBackground[] = {BINV_ACCENT,1};
            colorSelectBackground2[] = {BINV_ACCENT,0.85};
            colorBackground[] = {BINV_SLOT,1};
            colorActive[] = {BINV_ACCENT,1};
            shadow = 0;
            sizeEx = BINV_STR(16 * BINV_DY);
            BINV_FILTER;
        };

        class ContainerMarker: GroundTab { w = "0"; h = "0"; };
        class GroundMarker: ContainerMarker { x = "100"; y = "0"; w = "0.1"; h = "0.1"; };

        class SlotPrimary: GroundTab
        {
            BINV_WEAPON(1);
            colorBackground[] = {BINV_SLOT,0};
            colorBackgroundSelected[] = {BINV_ACCENT,0.32};
            colorActive[] = {BINV_ACCENT,1};
            color[] = {BINV_TEXT,1};
            colorDisabled[] = {1,1,1,0};
            colorText[] = {0,0,0,0};
        };
        class SlotPrimaryMuzzle: SlotPrimary { BINV_PART(1,0,6); };
        class SlotPrimaryUnderBarrel: SlotPrimary { BINV_PART(1,1,6); };
        class SlotPrimaryFlashlight: SlotPrimary { BINV_PART(1,2,6); };
        class SlotPrimaryOptics: SlotPrimary { BINV_PART(1,3,6); };
        class SlotPrimaryMagazineGL: SlotPrimary { BINV_PART(1,4,6); };
        class SlotPrimaryMagazine: SlotPrimary { BINV_PART(1,5,6); };

        class SlotSecondary: SlotPrimary { BINV_WEAPON(BINV_LAUNCHER); };
        class SlotSecondaryMuzzle: SlotPrimary { BINV_PART(BINV_LAUNCHER,0,5); };
        class SlotSecondaryUnderBarrel: SlotPrimary { BINV_PART(BINV_LAUNCHER,1,5); };
        class SlotSecondaryFlashlight: SlotPrimary { BINV_PART(BINV_LAUNCHER,2,5); };
        class SlotSecondaryOptics: SlotPrimary { BINV_PART(BINV_LAUNCHER,3,5); };
        class SlotSecondaryMagazine: SlotPrimary { BINV_PART(BINV_LAUNCHER,4,5); };

        class SlotHandgun: SlotPrimary { BINV_WEAPON(BINV_SIDEARM); };
        class SlotHandgunMuzzle: SlotPrimary { BINV_PART(BINV_SIDEARM,0,5); };
        class SlotHandgunUnderBarrel: SlotPrimary { BINV_PART(BINV_SIDEARM,1,5); };
        class SlotHandgunFlashlight: SlotPrimary { BINV_PART(BINV_SIDEARM,2,5); };
        class SlotHandgunOptics: SlotPrimary { BINV_PART(BINV_SIDEARM,3,5); };
        class SlotHandgunMagazine: SlotPrimary { BINV_PART(BINV_SIDEARM,4,5); };

        class UniformSlot: SlotPrimary { BINV_BAG(1); };
        class VestSlot: SlotPrimary { BINV_BAG(2); };
        class BackpackSlot: SlotPrimary { BINV_BAG(3); };

        class SlotHeadgear: SlotPrimary { BINV_HEAD(0); };
        class SlotGoggles: SlotPrimary { BINV_HEAD(1); };
        class SlotHMD: SlotPrimary { BINV_HEAD(2); };
        class SlotBinoculars: SlotPrimary { BINV_HEAD(3); };

        class SlotMap: SlotPrimary { BINV_TOOL(0); };
        class SlotGPS: SlotPrimary { BINV_TOOL(1); };
        #ifdef BINV_CARGO_RADIOS
        class SlotRadio: SlotPrimary { w = "0"; h = "0"; };
        #else
        class SlotRadio: SlotPrimary { BINV_RADIO; };
        #endif
        class SlotCompass: SlotPrimary { BINV_TOOL(3); };
        class SlotWatch: SlotPrimary { BINV_TOOL(4); };

        #if __has_include("\z\tfar\addons\core\script_component.hpp")
        class BinvTfarSwFrame: BinvFrame { idc = 9430; BINV_SW; };
        class BinvTfarSwBtn: BinvButton
        {
            idc = 9431;
            BINV_SW;
            text = "Open SW";
            sizeEx = BINV_STR(13 * BINV_DY);
            colorDisabled[] = {BINV_TEXT,0.5};
            colorBackgroundDisabled[] = {BINV_PANEL,1};
            action = "[] spawn { if (isNil 'TFAR_RadioSettingsNamespace') exitWith {}; (findDisplay 602) closeDisplay 2; private _t = diag_tickTime + 3; waitUntil { isNull findDisplay 602 || {diag_tickTime > _t} }; if (isNull findDisplay 602 && {!isNil 'TFAR_fnc_haveSWRadio'} && {call TFAR_fnc_haveSWRadio}) then { TF_sw_dialog_radio = call TFAR_fnc_activeSwRadio; call TFAR_fnc_onSwDialogOpen; }; };";
        };
        class BinvTfarLrFrame: BinvFrame { idc = 9432; BINV_LR; };
        class BinvTfarLrBtn: BinvButton
        {
            idc = 9433;
            BINV_LR;
            text = "Open LR";
            sizeEx = BINV_STR(13 * BINV_DY);
            colorDisabled[] = {BINV_TEXT,0.5};
            colorBackgroundDisabled[] = {BINV_PANEL,1};
            action = "[] spawn { (findDisplay 602) closeDisplay 2; private _t = diag_tickTime + 3; waitUntil { isNull findDisplay 602 || {diag_tickTime > _t} }; if (isNull findDisplay 602 && {!isNil 'TFAR_fnc_haveLRRadio'} && {call TFAR_fnc_haveLRRadio}) then { TF_lr_dialog_radio = call TFAR_fnc_activeLrRadio; call TFAR_fnc_onLrDialogOpen; }; };";
        };
        #endif

        class CA_ContainerBackground: RscText { w = "0"; h = "0"; };
        class CA_PlayerBackground: RscText { w = "0"; h = "0"; };
        // Drop targets for the closed containers in the Vanilla layout. Zero-sized in Betterest.
        class UniformTab: GroundTab
        {
            colorBackground[] = {0,0,0,0};
            colorBackgroundSelected[] = {0,0,0,0};
            BINV_VANILLA_ONLY(BINV_VTAB(1),BINV_VY(2.5),BINV_VTAB_W,BINV_VTAB_W);
        };
        class VestTab: UniformTab { BINV_VANILLA_ONLY(BINV_VTAB(2),BINV_VY(2.5),BINV_VTAB_W,BINV_VTAB_W); };
        class BackpackTab: UniformTab { BINV_VANILLA_ONLY(BINV_VTAB(3),BINV_VY(2.5),BINV_VTAB_W,BINV_VTAB_W); };

        class Binv_OpenLine: BinvLabel { idc = 9441; BINV_VANILLA_ONLY(BINV_VTAB(1),BINV_VY(2.5),BINV_VTAB_W,2); colorBackground[] = {BINV_ACCENT,1}; };
        class Binv_OpenLoad: BinvLabel { idc = 9442; BINV_VANILLA_ONLY(BINV_VX(26.1) - 56,BINV_VY(6),50,BINV_VHEAD_H); style = 1; colorText[] = {BINV_SECONDARY,1}; };
        class Binv_NoMatches: BinvLabel { idc = 9443; BINV_VANILLA_ONLY(BINV_VX(15.1),BINV_VY(6) + 60,11 * BINV_U,24); style = 2; text = "No matches"; colorText[] = {BINV_SECONDARY,1}; };
        class Binv_UniformBadge: BinvBadge { idc = 9444; BINV_VANILLA_ONLY(BINV_VTAB(1) + 92,BINV_VY(2.5) + 7,21,18); };
        class Binv_VestBadge: BinvBadge { idc = 9445; BINV_VANILLA_ONLY(BINV_VTAB(2) + 92,BINV_VY(2.5) + 7,21,18); };
        class Binv_BackpackBadge: BinvBadge { idc = 9446; BINV_VANILLA_ONLY(BINV_VTAB(3) + 92,BINV_VY(2.5) + 7,21,18); };
        class Binv_GroundLoadLabel: BinvLabel { idc = 9447; BINV_NOT_BETTEREST(BINV_VX(1.5) + 6,BINV_VY(22.5),200,27,722,965,200,27); text = "CONTAINER LOAD"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_GroundLoadValue: BinvLabel { idc = 9448; BINV_NOT_BETTEREST(BINV_VX(12.5) - 56,BINV_VY(22.5),50,27,1220,965,50,27); style = 1; };
        class Binv_TotalLoadLabel: Binv_GroundLoadLabel { idc = 9449; BINV_NOT_BETTEREST(BINV_VX(15.1) + 6,BINV_VY(22.5),160,27,48,91,200,54); text = "CARRIED LOAD"; };
        class Binv_TotalLoadValue: Binv_GroundLoadValue { idc = 9450; BINV_NOT_BETTEREST(BINV_VX(38.5) - 56,BINV_VY(22.5),50,27,542,91,50,54); };

        // AIO only: load percentages, empty search results and the shortcut row.
        class Binv_UniformNoMatches: Binv_NoMatches { idc = 9460; BINV_AIO_ONLY(1448,BINV_AY(1) + 52,430,24); };
        class Binv_VestNoMatches: Binv_NoMatches { idc = 9461; BINV_AIO_ONLY(1448,BINV_AY(2) + 52,430,24); };
        class Binv_BackpackNoMatches: Binv_NoMatches { idc = 9462; BINV_AIO_ONLY(1448,BINV_AY(3) + 52,430,24); };
        class Binv_UniformLoadValue: BinvLabel { idc = 9456; BINV_AIO_ONLY(1812,BINV_AY(1),61,29); style = 1; colorText[] = {BINV_SECONDARY,1}; };
        class Binv_VestLoadValue: Binv_UniformLoadValue { idc = 9457; BINV_AIO_ONLY(1812,BINV_AY(2),61,29); };
        class Binv_BackpackLoadValue: Binv_UniformLoadValue { idc = 9458; BINV_AIO_ONLY(1812,BINV_AY(3),61,29); };
        #if __has_include("\exile_client\bootstrap\fn_postInit.sqf")
        #else
        BINV_HINT(Five,47,99,"Shift + drag",80,"Up to 5");
        BINV_HINT(All,239,92,"Ctrl + drag",98,"All that fit");
        BINV_HINT(Quantity,443,86,"Alt + drag",128,"Choose quantity");
        BINV_HINT(Find,671,74,"Ctrl + F",73,"Search");
        BINV_HINT(Weapon,832,122,"Hover a weapon",220,"Highlight compatible items");
        #endif

        // The button is transparent and last: Arma draws a focused button above its neighbours.
        class Binv_LayoutPlate: BinvLabel { idc = 9455; BINV_PICK(0,0,29,27); colorBackground[] = {BINV_SLOT,1}; };
        class Binv_LayoutIcon1: BinvLabel { idc = 9452; BINV_PICK(6,6,6,15); colorBackground[] = {BINV_SECONDARY,1}; };
        class Binv_LayoutIcon2: Binv_LayoutIcon1 { idc = 9453; BINV_PICK(14,6,9,7); };
        class Binv_LayoutIcon3: Binv_LayoutIcon1 { idc = 9454; BINV_PICK(14,15,9,6); };
        class Binv_Layout: BinvButton
        {
            idc = 9451;
            BINV_PICK(0,0,29,27);
            text = "";
            tooltip = "Inventory settings";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {BINV_ACCENT,0.25};
            colorFocused[] = {0,0,0,0};
        };

        #if __has_include("\exile_client\bootstrap\fn_postInit.sqf")
            #include "compat_exile.hpp"
        #endif
    };
};
