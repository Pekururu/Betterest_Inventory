// Cleanroom soft-compatibility layout for Exile Mod inventory controls.
// Hides Exile's legacy opaque background panels and aligns active pop-tabs/action
// controls neatly below the main 4-column Amber UI body.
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
    BINV_RECT(BINV_COL(0),929,152,28);
};
class ExileButtonCombineMags: RscButtonMenu
{
    BINV_RECT(BINV_COL(0) + 160,929,152,28);
};
class ExileContainerPopTabsBackground: RscText
{
    BINV_RECT(BINV_COL(1),929,120,28);
    colorBackground[] = {BINV_PANEL,0.95};
};
class ExileContainerPopTabs: RscStructuredText
{
    BINV_RECT(BINV_COL(1),932,120,25);
};
class ExileTakePopTabsInput: RscEdit
{
    BINV_RECT(BINV_COL(1) + 124,929,76,28);
    colorBackground[] = {BINV_SLOT,0.95};
};
class ExileTakePopTabsButton: RscButton
{
    BINV_RECT(BINV_COL(1) + 204,929,36,28);
};
class ExilePutPopTabsButton: RscButton
{
    BINV_RECT(BINV_COL(2),929,36,28);
};
class ExilePutPopTabsInput: RscEdit
{
    BINV_RECT(BINV_COL(2) + 40,929,76,28);
    colorBackground[] = {BINV_SLOT,0.95};
};
class ExilePlayerPopTabsBackground: RscText
{
    BINV_RECT(BINV_COL(2) + 120,929,120,28);
    colorBackground[] = {BINV_PANEL,0.95};
};
class ExilePlayerPopTabs: RscStructuredText
{
    BINV_RECT(BINV_COL(2) + 120,932,120,25);
};
