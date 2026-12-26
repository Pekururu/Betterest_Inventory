// Cleanroom soft-compatibility layout for Exile Mod inventory controls.
// Hides Exile's legacy opaque background panels and aligns active pop-tabs/action
// controls neatly below the panels, or in the footer of the AIO layout.
class ExileContainerLoadBackground: RscText { w = "0"; h = "0"; };
class ExilePlayerLoadBackground: RscText { w = "0"; h = "0"; };
class ExileEquipmentLoadBackground: RscText { w = "0"; h = "0"; };
class ExternalContainerBackground: RscPicture { w = "0"; h = "0"; };
class PlayerContainerBackground: ExternalContainerBackground { w = "0"; h = "0"; };
class ExileSecondaryBackground: RscText { w = "0"; h = "0"; };
class ExileHandgunBackground: RscText { w = "0"; h = "0"; };
class ExilePrimaryBackground: RscText { w = "0"; h = "0"; };
class ExileItemsBackground: RscText { w = "0"; h = "0"; };
class ContainerCaptionBackground: RscText { w = "0"; h = "0"; };
class ExileButtonClose: RscButtonMenu { w = "0"; h = "0"; };

class ExileButtonTakeAll: RscButtonMenu
{
    BINV_RECT(BINV_MIX(BINV_COL(0),BINV_COL(0),39),BINV_MIX(929,937,1031),152,28);
};
class ExileButtonCombineMags: RscButtonMenu
{
    BINV_RECT(BINV_MIX(BINV_COL(0) + 160,BINV_COL(0) + 160,199),BINV_MIX(929,937,1031),152,28);
};
class ExileContainerPopTabsBackground: RscText
{
    BINV_RECT(BINV_MIX(BINV_COL(1),BINV_COL(1),716),BINV_MIX(929,937,1031),120,28);
    colorBackground[] = {BINV_PANEL,BINV_FADE};
};
class ExileContainerPopTabs: RscStructuredText
{
    BINV_RECT(BINV_MIX(BINV_COL(1),BINV_COL(1),716),BINV_MIX(932,940,1034),120,25);
};
class ExileTakePopTabsInput: RscEdit
{
    BINV_RECT(BINV_MIX(BINV_COL(1) + 124,BINV_COL(1) + 124,844),BINV_MIX(929,937,1031),76,28);
    colorBackground[] = {BINV_SLOT,0.95};
};
class ExileTakePopTabsButton: RscButton
{
    BINV_RECT(BINV_MIX(BINV_COL(1) + 204,BINV_COL(1) + 204,928),BINV_MIX(929,937,1031),36,28);
};
class ExilePutPopTabsButton: RscButton
{
    BINV_RECT(BINV_MIX(BINV_COL(2),BINV_COL(2),1317),BINV_MIX(929,937,1031),36,28);
};
class ExilePutPopTabsInput: RscEdit
{
    BINV_RECT(BINV_MIX(BINV_COL(2) + 40,BINV_COL(2) + 40,1361),BINV_MIX(929,937,1031),76,28);
    colorBackground[] = {BINV_SLOT,0.95};
};
class ExilePlayerPopTabsBackground: RscText
{
    BINV_RECT(BINV_MIX(BINV_COL(2) + 120,BINV_COL(2) + 120,1449),BINV_MIX(929,937,1031),120,28);
    colorBackground[] = {BINV_PANEL,BINV_FADE};
};
class ExilePlayerPopTabs: RscStructuredText
{
    BINV_RECT(BINV_MIX(BINV_COL(2) + 120,BINV_COL(2) + 120,1449),BINV_MIX(932,940,1034),120,25);
};
