// Colors shared by config arrays and SQF. fnc_colors builds binv_palette from the player's settings.
// config.cpp defines BINV_CONFIG: Arma evaluates string array entries when the display opens.
#ifdef BINV_CONFIG
#define BINV_CHANNEL(i,c) BINV_STR(((missionNamespace getVariable 'binv_palette') select i) select c)
#define BINV_FADE BINV_STR(1 - (missionNamespace getVariable 'betterest_inv_transparency'))
#define BINV_BODY_FADE BINV_STR(0.97 * (1 - (missionNamespace getVariable 'betterest_inv_transparency')))
#else
#define BINV_CHANNEL(i,c) ((binv_palette select i) select c)
#define BINV_FADE (1 - betterest_inv_transparency)
#endif
#define BINV_SHADE(i) BINV_CHANNEL(i,0),BINV_CHANNEL(i,1),BINV_CHANNEL(i,2)

#define BINV_MAIN BINV_SHADE(0)
#define BINV_PANEL BINV_SHADE(1)
#define BINV_SLOT BINV_SHADE(2)
#define BINV_EDGE BINV_SHADE(3)
#define BINV_ACCENT BINV_SHADE(4)
#define BINV_TEXT BINV_SHADE(5)
#define BINV_SECONDARY BINV_SHADE(6)
#define BINV_PREVIEW BINV_SHADE(7)
// Fixed, so "does not fit" reads the same in every palette.
#define BINV_INVALID 0.83922,0.41961,0.39608
// Weight warning. Fixed for the same reason.
#define BINV_HEAVY 1,0.90196,0.2
#define BINV_OVERLOADED 1,0.33333,0.29804
