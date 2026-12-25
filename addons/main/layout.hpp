// 1920 x 1080 reference canvas mapped onto Arma's 4:3 UI base.
// Horizontal scale caps on ultrawide displays to preserve square slots.
#define BINV_STR_RAW(v) #v
#define BINV_STR(v) BINV_STR_RAW(v)
#define BINV_DX ((safeZoneW min (safeZoneH * 1.33333333)) / 1920)
#define BINV_DY (safeZoneH / 1080)
#define BINV_RECT(left,top,width,height) \
    x = BINV_STR(safeZoneX + safeZoneW / 2 + ((left) - 960) * BINV_DX); \
    y = BINV_STR(safeZoneY + (top) * BINV_DY); \
    w = BINV_STR((width) * BINV_DX); \
    h = BINV_STR((height) * BINV_DY)

#define BINV_COL_W 312
#define BINV_GAP 6
#define BINV_SPAN (4 * BINV_COL_W + 3 * BINV_GAP)
#define BINV_COL(i) (960 - BINV_SPAN / 2 + (i) * (BINV_COL_W + BINV_GAP))
#define BINV_CENTER(i,width) (BINV_COL(i) + (BINV_COL_W - (width)) / 2)
#define BINV_LIST(i) BINV_RECT(BINV_COL(i),443,BINV_COL_W,459)
#define BINV_BODY BINV_RECT(BINV_COL(0) - 8,203,BINV_SPAN + 16,718)
#define BINV_TITLE BINV_RECT(BINV_COL(0) - 8,158,BINV_SPAN + 16,45)
#define BINV_RANK BINV_RECT(BINV_COL(0) + 5,170,21,21)
#define BINV_BAR_H 3
#define BINV_BOTTOM_H 9
#define BINV_GEAR 59
#define BINV_HEAD(i) BINV_RECT(BINV_CENTER(0,4 * BINV_GEAR + 24) + (i) * (BINV_GEAR + 8),246,BINV_GEAR,BINV_GEAR)
#define BINV_TOOL(i) BINV_RECT(BINV_CENTER(0,232) + (i) * 48,331,40,35)
#define BINV_BAG(i) BINV_RECT(BINV_COL(i) + 3,376,BINV_GEAR,BINV_GEAR)
#define BINV_LOAD(i) BINV_RECT(BINV_COL(i) + 78,423,BINV_COL_W - 93,BINV_BAR_H)
#define BINV_WEAPON_W 204
#define BINV_WEAPON(i) BINV_RECT(BINV_CENTER(i,BINV_WEAPON_W),246,BINV_WEAPON_W,74)
#define BINV_PART_W(n) ((BINV_WEAPON_W + 2) / (n) - 2)
#define BINV_PART(i,j,n) BINV_RECT(BINV_CENTER(i,BINV_WEAPON_W) + (j) * (BINV_PART_W(n) + 2),322,BINV_PART_W(n),30)
#define BINV_SW BINV_RECT(BINV_COL(0) + 250,214,58,18)
#define BINV_LR BINV_RECT(BINV_CENTER(3,60),353,60,18)
#define BINV_GRID ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)
#define BINV_FONT BINV_STR((0.78 * BINV_GRID) min (17 * BINV_DY))
#define BINV_ROW BINV_STR((1.6 * BINV_GRID) min (39 * BINV_DY))
