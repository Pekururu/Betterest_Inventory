#define _ARMA_
#include "palette.hpp"
#include "layout.hpp"

#if __has_include("\idi\acre\addons\main\script_component.hpp")
    #define BINV_CARGO_RADIOS
#else
    #if __has_include("\z\tre\addons\main\script_component.hpp")
        #define BINV_CARGO_RADIOS
    #endif
#endif

#define BINV_SLOT_LAYER(name,rect) \
    class BinvBg_##name: BinvSlotBg { rect; }; \
    class BinvFrame_##name: BinvFrame { rect; }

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
    colorBackground[] = {BINV_SLOT,1};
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
        class Binv_BodyBg: RscText { idc = -1; BINV_BODY; colorBackground[] = {BINV_MAIN,0.97}; };
        class Binv_BodyFrame: BinvFrame { BINV_BODY; };
        class Binv_TitleFrame: BinvFrame { BINV_TITLE; };

        class Binv_UniformPanel: BinvLabel { BINV_RECT(BINV_COL(1),373,BINV_COL_W,64); colorBackground[] = {BINV_PANEL,1}; };
        class Binv_VestPanel: BinvLabel { BINV_RECT(BINV_COL(2),373,BINV_COL_W,64); colorBackground[] = {BINV_PANEL,1}; };
        class Binv_BackpackPanel: BinvLabel { BINV_RECT(BINV_COL(3),373,BINV_COL_W,64); colorBackground[] = {BINV_PANEL,1}; };

        class Binv_TrackGround: BinvLabel { BINV_RECT(BINV_COL(0),907,BINV_COL_W,BINV_BOTTOM_H); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackTotal: BinvLabel { BINV_RECT(BINV_COL(1),907,BINV_SPAN - BINV_COL_W - BINV_GAP,BINV_BOTTOM_H); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackUniform: BinvLabel { BINV_LOAD(1); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackVest: BinvLabel { BINV_LOAD(2); colorBackground[] = {BINV_EDGE,1}; };
        class Binv_TrackBackpack: BinvLabel { BINV_LOAD(3); colorBackground[] = {BINV_EDGE,1}; };

        class Binv_ListBgGround: RscText { idc = -1; colorBackground[] = {BINV_PANEL,1}; BINV_LIST(0); };
        class Binv_ListBgUniform: RscText { idc = -1; colorBackground[] = {BINV_PANEL,1}; BINV_LIST(1); };
        class Binv_ListBgVest: RscText { idc = -1; colorBackground[] = {BINV_PANEL,1}; BINV_LIST(2); };
        class Binv_ListBgBackpack: RscText { idc = -1; colorBackground[] = {BINV_PANEL,1}; BINV_LIST(3); };

        BINV_SLOT_LAYER(Primary,BINV_WEAPON(1));
        BINV_SLOT_LAYER(PrimaryMuzzle,BINV_PART(1,0,6));
        BINV_SLOT_LAYER(PrimaryBipod,BINV_PART(1,1,6));
        BINV_SLOT_LAYER(PrimaryPointer,BINV_PART(1,2,6));
        BINV_SLOT_LAYER(PrimaryOptic,BINV_PART(1,3,6));
        BINV_SLOT_LAYER(PrimaryMagGL,BINV_PART(1,4,6));
        BINV_SLOT_LAYER(PrimaryMag,BINV_PART(1,5,6));

        BINV_SLOT_LAYER(Launcher,BINV_WEAPON(2));
        BINV_SLOT_LAYER(LauncherMuzzle,BINV_PART(2,0,5));
        BINV_SLOT_LAYER(LauncherBipod,BINV_PART(2,1,5));
        BINV_SLOT_LAYER(LauncherPointer,BINV_PART(2,2,5));
        BINV_SLOT_LAYER(LauncherOptic,BINV_PART(2,3,5));
        BINV_SLOT_LAYER(LauncherMag,BINV_PART(2,4,5));

        BINV_SLOT_LAYER(Handgun,BINV_WEAPON(3));
        BINV_SLOT_LAYER(HandgunMuzzle,BINV_PART(3,0,5));
        BINV_SLOT_LAYER(HandgunBipod,BINV_PART(3,1,5));
        BINV_SLOT_LAYER(HandgunPointer,BINV_PART(3,2,5));
        BINV_SLOT_LAYER(HandgunOptic,BINV_PART(3,3,5));
        BINV_SLOT_LAYER(HandgunMag,BINV_PART(3,4,5));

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
        BINV_SLOT_LAYER(Radio,BINV_TOOL(2));
        #endif
        BINV_SLOT_LAYER(Compass,BINV_TOOL(3));
        BINV_SLOT_LAYER(Watch,BINV_TOOL(4));
    };

    class controls
    {
        class TitleBackground: RscText { colorBackground[] = {BINV_PANEL,1}; BINV_TITLE; };
        class RankBackground: RscText { colorBackground[] = {BINV_PANEL,1}; BINV_RANK; };
        class RankPicture: RscPicture { colorText[] = {BINV_ACCENT,1}; BINV_RANK; };
        class PlayersName: RscText { colorText[] = {BINV_TEXT,1}; BINV_RECT(BINV_COL(0),158,0,0); };

        class Binv_Equipment: BinvLabel { idc = 9400; BINV_RECT(BINV_CENTER(0,164),210,164,26); text = "EQUIPMENT"; style = 2; sizeEx = BINV_STR(16 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_Weapon1: BinvLabel { idc = 9401; BINV_RECT(BINV_COL(1),210,BINV_COL_W,26); style = 2; sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Weapon2: BinvLabel { idc = 9402; BINV_RECT(BINV_COL(2),210,BINV_COL_W,26); style = 2; sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Weapon3: BinvLabel { idc = 9403; BINV_RECT(BINV_COL(3),210,BINV_COL_W,26); style = 2; sizeEx = BINV_STR(19 * BINV_DY); };

        class Binv_UniformType: BinvLabel { BINV_RECT(BINV_COL(1) + 74,376,BINV_COL_W - 84,17); text = "UNIFORM"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_UniformName: BinvLabel { idc = 9404; BINV_RECT(BINV_COL(1) + 74,393,BINV_COL_W - 84,25); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_VestType: BinvLabel { BINV_RECT(BINV_COL(2) + 74,376,BINV_COL_W - 84,17); text = "VEST"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_VestName: BinvLabel { idc = 9405; BINV_RECT(BINV_COL(2) + 74,393,BINV_COL_W - 84,25); sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_BackpackType: BinvLabel { BINV_RECT(BINV_COL(3) + 74,376,BINV_COL_W - 84,17); text = "BACKPACK"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_BackpackName: BinvLabel { idc = 9406; BINV_RECT(BINV_COL(3) + 74,393,BINV_COL_W - 84,25); sizeEx = BINV_STR(19 * BINV_DY); };

        class Binv_Name: BinvLabel { idc = 9410; BINV_RECT(BINV_COL(0) + 37,158,BINV_COL_W - 42,45); sizeEx = BINV_STR(23 * BINV_DY); };
        class Binv_Weight: BinvLabel { idc = 9411; BINV_RECT(BINV_COL(3),158,BINV_COL_W - 45,45); style = 1; sizeEx = BINV_STR(19 * BINV_DY); };
        class Binv_Search: BinvEdit { idc = 9412; BINV_RECT(BINV_COL(1),166,BINV_COL_W - 28,29); text = ""; tooltip = "Search all containers (Ctrl+F). Esc clears."; };
        class Binv_Clear: BinvButton { idc = 9413; BINV_RECT(BINV_COL(1) + BINV_COL_W - 28,166,28,29); text = "X"; tooltip = "Clear search"; };
        class Binv_Hint: BinvLabel { idc = 9414; BINV_RECT(BINV_COL(1) + 5,166,BINV_COL_W - 40,29); text = "Search all containers    Ctrl+F"; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_SECONDARY,1}; };
        class Binv_Status: BinvLabel { idc = 9415; BINV_RECT(BINV_COL(2),158,BINV_COL_W,45); style = 2; sizeEx = BINV_STR(15 * BINV_DY); colorText[] = {BINV_ACCENT,1}; };

        class ButtonBack: RscActiveText
        {
            color[] = {BINV_TEXT,1};
            colorActive[] = {BINV_INVALID,1};
            BINV_RECT(BINV_COL(3) + BINV_COL_W - 22,171,19,19);
        };

        class GroundLoad: RscProgress
        {
            colorBar[] = {BINV_ACCENT,1};
            colorExtBar[] = {BINV_INVALID,1};
            colorFrame[] = {BINV_EDGE,0};
            BINV_RECT(BINV_COL(0),907,BINV_COL_W,BINV_BOTTOM_H);
        };
        class TotalLoad: GroundLoad
        {
            BINV_RECT(BINV_COL(1),907,BINV_SPAN - BINV_COL_W - BINV_GAP,BINV_BOTTOM_H);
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
            BINV_LIST(0);
        };
        class SoldierContainer: GroundContainer { BINV_LIST(0); };
        class UniformContainer: GroundContainer { BINV_LIST(1); };
        class VestContainer: UniformContainer { BINV_LIST(2); };
        class BackpackContainer: UniformContainer { BINV_LIST(3); };

        class GroundTab: RscActiveText
        {
            color[] = {BINV_TEXT,1};
            colorActive[] = {BINV_ACCENT,1};
            colorBackground[] = {BINV_SLOT,1};
            colorBackgroundSelected[] = {BINV_ACCENT,0.36};
            style = 2;
            shadow = 0;
            sizeEx = BINV_STR(17 * BINV_DY);
            BINV_RECT(BINV_COL(0),373,BINV_COL_W / 2 - 1,30);
        };
        class SoldierTab: GroundTab
        {
            BINV_RECT(BINV_COL(0) + BINV_COL_W / 2 + 1,373,BINV_COL_W / 2 - 1,30);
        };

        class Binv_GroundLabel: BinvLabel { idc = 9420; text = "Ground"; style = 2; BINV_RECT(BINV_COL(0),373,BINV_COL_W / 2 - 1,30); };
        class Binv_CrateLabel: Binv_GroundLabel { idc = 9421; text = "Container"; BINV_RECT(BINV_COL(0) + BINV_COL_W / 2 + 1,373,BINV_COL_W / 2 - 1,30); };
        class Binv_GroundLine: BinvLabel { idc = 9422; colorBackground[] = {BINV_ACCENT,1}; BINV_RECT(BINV_COL(0),401,BINV_COL_W / 2 - 1,2); };
        class Binv_CrateLine: Binv_GroundLine { idc = 9423; BINV_RECT(BINV_COL(0) + BINV_COL_W / 2 + 1,401,BINV_COL_W / 2 - 1,2); };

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
            BINV_RECT(BINV_COL(0),407,BINV_COL_W,30);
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

        class SlotSecondary: SlotPrimary { BINV_WEAPON(2); };
        class SlotSecondaryMuzzle: SlotPrimary { BINV_PART(2,0,5); };
        class SlotSecondaryUnderBarrel: SlotPrimary { BINV_PART(2,1,5); };
        class SlotSecondaryFlashlight: SlotPrimary { BINV_PART(2,2,5); };
        class SlotSecondaryOptics: SlotPrimary { BINV_PART(2,3,5); };
        class SlotSecondaryMagazine: SlotPrimary { BINV_PART(2,4,5); };

        class SlotHandgun: SlotPrimary { BINV_WEAPON(3); };
        class SlotHandgunMuzzle: SlotPrimary { BINV_PART(3,0,5); };
        class SlotHandgunUnderBarrel: SlotPrimary { BINV_PART(3,1,5); };
        class SlotHandgunFlashlight: SlotPrimary { BINV_PART(3,2,5); };
        class SlotHandgunOptics: SlotPrimary { BINV_PART(3,3,5); };
        class SlotHandgunMagazine: SlotPrimary { BINV_PART(3,4,5); };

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
        class SlotRadio: SlotPrimary { BINV_TOOL(2); };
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
        class UniformTab: GroundTab { w = "0"; h = "0"; };
        class VestTab: UniformTab { w = "0"; h = "0"; };
        class BackpackTab: UniformTab { w = "0"; h = "0"; };

        #if __has_include("\exile_client\bootstrap\fn_postInit.sqf")
            #include "compat_exile.hpp"
        #endif
    };
};
