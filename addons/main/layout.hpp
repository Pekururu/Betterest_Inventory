// 1920 x 1080 reference canvas mapped onto Arma's 4:3 UI base.
// Horizontal scale caps on ultrawide displays to preserve square slots.
#define BINV_STR_RAW(v) #v
#define BINV_STR(v) BINV_STR_RAW(v)
#define BINV_DX ((safeZoneW min (safeZoneH * 1.33333333)) / 1920)
#define BINV_DY (safeZoneH / 1080)

// CBA setting, evaluated when the display opens: 0 Betterest, 1 Vanilla, 2 AIO. XEH_preInit guarantees a value.
// Launcher and sidearm rows, traded when the player swaps them.
#define BINV_SWAP (parseNumber (missionNamespace getVariable 'betterest_inv_swapWeapons'))
#define BINV_LAUNCHER (2 + BINV_SWAP)
#define BINV_SIDEARM (3 - BINV_SWAP)
// Expressions stay comma-free because they pass through macro arguments.
#define BINV_LAYOUT (missionNamespace getVariable 'betterest_inv_layout')
// Each is 1 in its own layout and 0 in the others.
#define BINV_IS_VANILLA (BINV_LAYOUT * (2 - BINV_LAYOUT))
#define BINV_IS_AIO (BINV_LAYOUT * (BINV_LAYOUT - 1) / 2)
#define BINV_MIX(a,b,c) ((a) + ((b) - (a)) * BINV_IS_VANILLA + ((c) - (a)) * BINV_IS_AIO)

#define BINV_RECT(left,top,width,height) \
    x = BINV_STR(safeZoneX + safeZoneW / 2 + ((left) - 960) * BINV_DX); \
    y = BINV_STR(safeZoneY + (top) * BINV_DY); \
    w = BINV_STR((width) * BINV_DX); \
    h = BINV_STR((height) * BINV_DY)
// Betterest rectangle, then Vanilla, then AIO.
#define BINV_TRIO(l,t,w0,h0,vl,vt,vw,vh,al,at,aw,ah) BINV_RECT(BINV_MIX(l,vl,al),BINV_MIX(t,vt,at),BINV_MIX(w0,vw,aw),BINV_MIX(h0,vh,ah))
#define BINV_BETTEREST_ONLY(l,t,w0,h0) BINV_TRIO(l,t,w0,h0,l,t,0,0,l,t,0,0)
#define BINV_VANILLA_ONLY(l,t,w0,h0) BINV_TRIO(l,t,0,0,l,t,w0,h0,l,t,0,0)
#define BINV_AIO_ONLY(l,t,w0,h0) BINV_TRIO(l,t,0,0,l,t,0,0,l,t,w0,h0)
#define BINV_NOT_BETTEREST(vl,vt,vw,vh,al,at,aw,ah) BINV_TRIO(vl,vt,0,0,vl,vt,vw,vh,al,at,aw,ah)

// Betterest: four columns.
#define BINV_COL_W 312
#define BINV_GAP 6
#define BINV_SPAN (4 * BINV_COL_W + 3 * BINV_GAP)
#define BINV_COL(i) (960 - BINV_SPAN / 2 + (i) * (BINV_COL_W + BINV_GAP))
#define BINV_CENTER(i,width) (BINV_COL(i) + (BINV_COL_W - (width)) / 2)
#define BINV_BAR_H 3
#define BINV_BOTTOM_H 9
#define BINV_GEAR 59
#define BINV_WEAPON_W 204
#define BINV_PART_W(n) ((BINV_WEAPON_W + 2) / (n) - 2)

// Vanilla: RscDisplayInventory grid coordinates at 34 px per unit.
#define BINV_U 34
#define BINV_VX(u) (280 + (u) * BINV_U)
#define BINV_VY(v) (115 + (v) * BINV_U)
#define BINV_VTAB(i) BINV_VX(11.35 + (i) * 3.75)
#define BINV_VTAB_W 119
#define BINV_VWEAPON(i) BINV_VY(0.5 + (i) * 5.5)
#define BINV_VPART_W(n) (408 / (n) - 3.4)
#define BINV_VHEAD_H 30

// AIO: three full-height panels at x 32, 706 and 1307, each with a 10 px inset.
#define BINV_AWEAPON(i) (163 + ((i) - 1) * 203)
#define BINV_APART_W(n) (560 / (n) - 4)
// Worn container sections: top edges 91, 329, 606 and list heights 195, 234, 351 (5, 6 and 9 rows).
#define BINV_AY(i) (91 + ((i) - 1) * (238 + ((i) - 2) * 19.5))
#define BINV_AH(i) (195 + ((i) - 1) * (39 + ((i) - 2) * 39))

#define BINV_BODY BINV_TRIO(BINV_COL(0) - 8,203,BINV_SPAN + 16,718,BINV_VX(1),BINV_VY(1),12 * BINV_U,23 * BINV_U,32,81,576,929)
#define BINV_BODY2 BINV_NOT_BETTEREST(BINV_VX(14.6),BINV_VY(2),24.4 * BINV_U,22 * BINV_U,706,81,580,929)
#define BINV_BODY3 BINV_AIO_ONLY(1307,81,581,929)
#define BINV_FOOTER BINV_AIO_ONLY(32,1025,1856,39)
#define BINV_TITLE BINV_TRIO(BINV_COL(0) - 8,158,BINV_SPAN + 16,45,BINV_VX(14.6),BINV_VY(1),24.4 * BINV_U,BINV_U,0,0,1920,63)
#define BINV_RANK BINV_TRIO(BINV_COL(0) + 5,170,21,21,BINV_VX(14.6) + 13,BINV_VY(1) + 7,21,21,34,21,21,21)

#define BINV_LIST_EXTERNAL BINV_TRIO(BINV_COL(0),443,BINV_COL_W,459,BINV_VX(1.5),BINV_VY(3.7),11 * BINV_U,18.4 * BINV_U,716,166,560,789)
#define BINV_LIST(i) BINV_TRIO(BINV_COL(i),443,BINV_COL_W,459,BINV_VX(15.1),BINV_VY(6) + BINV_VHEAD_H + 1,11 * BINV_U,14 * BINV_U - BINV_VHEAD_H - 1,1448,BINV_AY(i) + 36,430,BINV_AH(i))

#define BINV_HEAD(i) BINV_TRIO(BINV_CENTER(0,4 * BINV_GEAR + 24) + (i) * (BINV_GEAR + 8),246,BINV_GEAR,BINV_GEAR,BINV_VX(26.6 + (i) * 3),BINV_VY(2.5),2.9 * BINV_U,2.9 * BINV_U,42 + (i) * 140,777,136,126)
// The radio slot is shorter in AIO when TFAR puts its button below it.
#define BINV_TOOL_H(i,aioH) BINV_TRIO(BINV_CENTER(0,232) + (i) * 48,331,40,35,BINV_VX(15.1 + (i) * 2.22),BINV_VY(20.1),2.12 * BINV_U,2 * BINV_U,42 + (i) * 112,912,108,aioH)
#define BINV_TOOL(i) BINV_TOOL_H(i,87)
#define BINV_CARD(i) BINV_TRIO(BINV_COL(i),373,BINV_COL_W,64,BINV_VTAB(i),BINV_VY(2.5),BINV_VTAB_W,BINV_VTAB_W,1317,BINV_AY(i),561,34)
#define BINV_BAG(i) BINV_TRIO(BINV_COL(i) + 3,376,BINV_GEAR,BINV_GEAR,BINV_VTAB(i),BINV_VY(2.5) + 3,BINV_VTAB_W,80,1317,BINV_AY(i) + 36,123,123)
#define BINV_BAG_TYPE(i) BINV_TRIO(BINV_COL(i) + 74,376,BINV_COL_W - 84,17,BINV_VTAB(i),BINV_VY(2.5) + 85,BINV_VTAB_W,17,1322,BINV_AY(i),110,29)
#define BINV_BAG_NAME(i) BINV_TRIO(BINV_COL(i) + 74,393,BINV_COL_W - 84,25,BINV_VX(15.1) + 6,BINV_VY(6),11 * BINV_U - 62,BINV_VHEAD_H,1448,BINV_AY(i),355,29)
#define BINV_LOAD(i) BINV_TRIO(BINV_COL(i) + 78,423,BINV_COL_W - 93,BINV_BAR_H,BINV_VTAB(i) + 9,BINV_VY(2.5) + 107,BINV_VTAB_W - 18,4,1317,BINV_AY(i) + 30,561,4)
#define BINV_LOAD_GROUND BINV_TRIO(BINV_COL(0),907,BINV_COL_W,BINV_BOTTOM_H,BINV_VX(1.5),BINV_VY(23.5) - 7,11 * BINV_U,7,716,992,560,7)
#define BINV_LOAD_TOTAL BINV_TRIO(BINV_COL(1),907,BINV_SPAN - BINV_COL_W - BINV_GAP,BINV_BOTTOM_H,BINV_VX(15.1),BINV_VY(23.5) - 7,23.4 * BINV_U,7,42,145,556,7)

#define BINV_WEAPON(i) BINV_TRIO(BINV_CENTER(i,BINV_WEAPON_W),246,BINV_WEAPON_W,74,BINV_VX(26.6),BINV_VWEAPON(i),11.9 * BINV_U,3 * BINV_U,42,BINV_AWEAPON(i),556,138)
#define BINV_WEAPON_NAME(i) BINV_TRIO(BINV_COL(i),210,BINV_COL_W,26,BINV_VX(26.6) + 6,BINV_VWEAPON(i) + 3,11.9 * BINV_U - 12,24,48,BINV_AWEAPON(i) + 5,544,24)
#define BINV_PART(i,j,n) BINV_TRIO(BINV_CENTER(i,BINV_WEAPON_W) + (j) * (BINV_PART_W(n) + 2),322,BINV_PART_W(n),30,BINV_VX(26.6) + (j) * (BINV_VPART_W(n) + 3.4),BINV_VWEAPON(i) + 3.1 * BINV_U,BINV_VPART_W(n),2 * BINV_U,42 + (j) * (BINV_APART_W(n) + 4),BINV_AWEAPON(i) + 141,BINV_APART_W(n),53)

#define BINV_TAB_GROUND BINV_TRIO(BINV_COL(0),373,BINV_COL_W / 2 - 1,30,BINV_VX(1.5),BINV_VY(1.5),5.5 * BINV_U,BINV_U,716,91,279,34)
#define BINV_TAB_CRATE BINV_TRIO(BINV_COL(0) + BINV_COL_W / 2 + 1,373,BINV_COL_W / 2 - 1,30,BINV_VX(7),BINV_VY(1.5),5.5 * BINV_U,BINV_U,997,91,279,34)
#define BINV_LINE_GROUND BINV_TRIO(BINV_COL(0),401,BINV_COL_W / 2 - 1,2,BINV_VX(1.5),BINV_VY(2.5) - 2,5.5 * BINV_U,2,716,123,279,2)
#define BINV_LINE_CRATE BINV_TRIO(BINV_COL(0) + BINV_COL_W / 2 + 1,401,BINV_COL_W / 2 - 1,2,BINV_VX(7),BINV_VY(2.5) - 2,5.5 * BINV_U,2,997,123,279,2)
#define BINV_FILTER BINV_TRIO(BINV_COL(0),407,BINV_COL_W,30,BINV_VX(1.5),BINV_VY(2.6),11 * BINV_U,BINV_U,716,128,560,34)

#define BINV_SW BINV_TRIO(BINV_COL(0) + 250,214,58,18,BINV_VX(19.54) + 7,BINV_VY(22.1) - 21,58,18,266,978,108,21)
#define BINV_LR BINV_TRIO(BINV_CENTER(3,60),353,60,18,BINV_VTAB(3) + 29.5,BINV_VY(2.5) + 63,60,18,1317,BINV_AY(3) + 162,123,24)

// Settings button: sits left of the close button in every layout.
#define BINV_PICK(left,top,width,height) BINV_TRIO(BINV_COL(3) + 253 + (left),167 + (top),width,height,BINV_VX(39) - 63 + (left),BINV_VY(1) + 3 + (top),width,height,1803 + (left),18 + (top),width,height)

#define BINV_GRID ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)
#define BINV_FONT BINV_STR((0.78 * BINV_GRID) min (17 * BINV_DY))
#define BINV_ROW BINV_STR((1.6 * BINV_GRID) min (39 * BINV_DY))
// fnc_itemMenu repeats this height.
#define BINV_MENU_ROW BINV_STR((0.95 * BINV_GRID) min (22 * BINV_DY))
