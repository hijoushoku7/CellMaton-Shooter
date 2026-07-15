// shooter.c — Panic Shooter for GBA
// StarWarsルール(234/2/4)を使ったシューティングゲーム
// ベアメタル実装、Mode 3(240x160 直色)

// ==================== 型定義・レジスタ ====================

typedef unsigned char  u8;
typedef unsigned short u16;
typedef volatile unsigned short h;

#define VRAM 0x06000000
#define ALL  0x04000000
#define KEY  0x04000130

// ==================== 定数 ====================

#define SCREEN_W      240
#define SCREEN_H      160
#define CELL          4
#define GRID_W        60
#define GRID_H        40
#define STEP_INTERVAL 30
#define MOVE_INTERVAL  4

#define KEY_A     0x0001
#define KEY_B     0x0002
#define KEY_RIGHT 0x0010
#define KEY_LEFT  0x0020
#define KEY_UP    0x0040
#define KEY_DOWN  0x0080

#define RGB15(r,g,b) ((u16)((r) | ((g) << 5) | ((b) << 10)))
#define COL_DEAD   RGB15( 0,  0, 15)
#define COL_DY1    RGB15(15,  0,  0)
#define COL_DY2    RGB15(31, 15,  0)
#define COL_ALIVE  RGB15(31, 31, 31)
#define COL_PLAYER RGB15( 0, 31,  0)
#define COL_GOAL   RGB15( 0, 28, 28)
#define COL_BLACK  RGB15( 0,  0,  0)
#define COL_RED    RGB15(31,  4,  4)
#define COL_GOLD   RGB15(31, 28,  4)

// ゲーム状態
#define STATE_PLAY  0
#define STATE_GOAL  1
#define STATE_DEAD  2

// ゴールゾーン (上壁の穴: cx=25〜34, cy=0〜1)
#define GOAL_X1  25
#define GOAL_X2  34
#define GOAL_Y1   0
#define GOAL_Y2   4

// ==================== グローバル変数 ====================

volatile u8 grid[GRID_H][GRID_W];
volatile u8 next_grid[GRID_H][GRID_W];

typedef struct {
    int cx, cy;
    int old_cx, old_cy;
    int alive;
} Player;

Player player;
int game_state;
int move_timer;

// ==================== プロトタイプ宣言 ====================

void draw_point(int x, int y, u16 color);
void drawBack(u16 color);
void vsync(void);
u16  read_keys(void);
u16  state_to_color(u8 s);
void draw_cell(int cx, int cy, u8 state);

void ca_init(void);
u8   ca_get(int cx, int cy);
void ca_set(int cx, int cy, u8 state);
int  ca_count_alive(int cx, int cy);
void ca_step(void);
void ca_render_all(void);

int  arrow_dx(int i);
int  arrow_dy(int i);
void player_init(int cx, int cy);
void player_erase(void);
void player_update(u16 keys);
void player_draw(void);
void player_shoot(void);
int  player_check_hit(void);
int  player_in_goal(void);

void place_triple_cross(int cx, int cy);
void place_triple_cross_v(int cx, int cy);
void place_kotei2(int cx, int cy);
void place_kotei3(int cx, int cy);
void place_kotei5(int cx, int cy);
void stage_load(void);
void walls_apply(void);

void fill_rect(int x, int y, int w, int ht, u16 color);
void draw_goal_zone(void);
void show_goal_screen(void);
void show_dead_screen(void);
void game_restart(void);

// ==================== メインループ ====================

int main(void) {
    h *disp;
    int frame;
    u16 prev_keys;
    u16 keys, edge;

    disp = (h*)ALL;
    *disp = 0x0F03;

    game_restart();

    frame = 0;
    prev_keys = 0;

    while (1) {
        vsync();

        keys = read_keys();
        edge = keys & ~prev_keys;

        if (game_state == STATE_PLAY) {
            player_update(keys);

            if (edge & KEY_A)
                player_shoot();

            if (++frame >= STEP_INTERVAL) {
                frame = 0;
                ca_step();
                walls_apply();
                draw_goal_zone();
                if (player_check_hit()) {
                    player.alive = 0;
                    game_state = STATE_DEAD;
                    show_dead_screen();
                }
            }

            if (player_in_goal()) {
                game_state = STATE_GOAL;
                show_goal_screen();
            }

            if (game_state == STATE_PLAY) {
                player_erase();
                player_draw();
            }
        } else {
            // ゴール or 死亡画面: Aボタンでリスタート
            if (edge & KEY_A) {
                game_restart();
                frame = 0;
            }
        }

        prev_keys = keys;
    }

    return 0;
}

// ==================== ゲーム再初期化 ====================

void game_restart(void) {
    drawBack(COL_DEAD);
    ca_init();
    walls_apply();
    vsync();
    stage_load();
    ca_render_all();
    draw_goal_zone();
    player_init(GRID_W / 2, GRID_H - 5);
    player_draw();
    game_state = STATE_PLAY;
}

// ==================== 描画 ====================

void draw_point(int x, int y, u16 color) {
    h *xy;
    if (x < 0 || x >= SCREEN_W || y < 0 || y >= SCREEN_H) return;
    xy = (h*)(VRAM + (240 * y + x) * 2);
    *xy = color;
}

void drawBack(u16 color) {
    h *p;
    int i;
    p = (h*)VRAM;
    for (i = 0; i < 240 * 160; i++) {
        *p = color;
        p++;
    }
}

void fill_rect(int x, int y, int w, int ht, u16 color) {
    int ix, iy;
    for (iy = 0; iy < ht; iy++)
        for (ix = 0; ix < w; ix++)
            draw_point(x + ix, y + iy, color);
}

void vsync(void) {
    volatile unsigned short *vcount = (volatile unsigned short *)0x04000006;
    while (*vcount >= 160) {}
    while (*vcount  < 160) {}
}

u16 read_keys(void) {
    h *kp;
    kp = (h*)KEY;
    return (~(*kp)) & 0x03FF;
}

u16 state_to_color(u8 s) {
    if (s == 3) return COL_ALIVE;
    if (s == 2) return COL_DY2;
    if (s == 1) return COL_DY1;
    return COL_DEAD;
}

void draw_cell(int cx, int cy, u8 state) {
    u16 col;
    int px, py, dx, dy;
    col = state_to_color(state);
    px = cx * CELL;
    py = cy * CELL;
    for (dy = 0; dy < CELL; dy++)
        for (dx = 0; dx < CELL; dx++)
            draw_point(px + dx, py + dy, col);
}

// ==================== ゴールゾーン ====================

void draw_goal_zone(void) {
    int cx, cy, px, py, dx, dy;
    for (cy = GOAL_Y1; cy <= GOAL_Y2; cy++) {
        for (cx = GOAL_X1; cx <= GOAL_X2; cx++) {
            if (ca_get(cx, cy) != 3) {
                px = cx * CELL;
                py = cy * CELL;
                for (dy = 0; dy < CELL; dy++)
                    for (dx = 0; dx < CELL; dx++)
                        draw_point(px + dx, py + dy, COL_GOAL);
            }
        }
    }
}

int player_in_goal(void) {
    int i, cx, cy;
    if (!player.alive) return 0;
    for (i = 0; i < 5; i++) {
        cx = player.cx + arrow_dx(i);
        cy = player.cy + arrow_dy(i);
        if (cx < GOAL_X1 || cx > GOAL_X2 ||
            cy < GOAL_Y1 || cy > GOAL_Y2)
            return 0;
    }
    return 1;
}

// ==================== ゴール画面 ====================

void show_goal_screen(void) {
    drawBack(COL_BLACK);
    fill_rect(0, 0,             SCREEN_W, 20, COL_GOLD);
    fill_rect(0, SCREEN_H - 20, SCREEN_W, 20, COL_GOLD);
}

// ==================== 死亡画面 ====================

void show_dead_screen(void) {
    drawBack(COL_BLACK);
    fill_rect(0, 0,             SCREEN_W, 20, COL_RED);
    fill_rect(0, SCREEN_H - 20, SCREEN_W, 20, COL_RED);
}

// ==================== CA エンジン ====================

void ca_init(void) {
    int x, y;
    for (y = 0; y < GRID_H; y++)
        for (x = 0; x < GRID_W; x++) {
            grid[y][x] = 0;
            next_grid[y][x] = 0;
        }
}

u8 ca_get(int cx, int cy) {
    if (cx < 0 || cx >= GRID_W || cy < 0 || cy >= GRID_H) return 0;
    return grid[cy][cx];
}

void ca_set(int cx, int cy, u8 state) {
    if (cx < 0 || cx >= GRID_W || cy < 0 || cy >= GRID_H) return;
    grid[cy][cx] = state;
}

int ca_count_alive(int cx, int cy) {
    int count = 0;
    int dx, dy;
    for (dy = -1; dy <= 1; dy++)
        for (dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            if (ca_get(cx + dx, cy + dy) == 3) count++;
        }
    return count;
}

void ca_step(void) {
    int x, y, count;
    u8 s, n;

    for (y = 0; y < GRID_H; y++) {
        for (x = 0; x < GRID_W; x++) {
            count = ca_count_alive(x, y);
            s = grid[y][x];
            if (s == 0) {
                n = (count == 2) ? 3 : 0;
            } else if (s == 3) {
                n = (count == 3 || count == 4 ||count == 5) ? 3 : 2;
            } else {
                n = s - 1;
            }
            next_grid[y][x] = n;
        }
    }

    for (y = 0; y < GRID_H; y++) {
        for (x = 0; x < GRID_W; x++) {
            if (next_grid[y][x] != grid[y][x])
                draw_cell(x, y, next_grid[y][x]);
            grid[y][x] = next_grid[y][x];
        }
    }
}

void ca_render_all(void) {
    int x, y;
    for (y = 0; y < GRID_H; y++)
        for (x = 0; x < GRID_W; x++)
            draw_cell(x, y, grid[y][x]);
}

// ==================== 自機 ====================

int arrow_dx(int i) {
    if (i == 1) return -1;
    if (i == 3) return  1;
    return 0;
}

int arrow_dy(int i) {
    if (i == 0) return -1;
    if (i == 4) return  1;
    return 0;
}

void player_init(int cx, int cy) {
    player.cx     = cx;
    player.cy     = cy;
    player.old_cx = cx;
    player.old_cy = cy;
    player.alive  = 1;
    move_timer    = 0;
}

void player_erase(void) {
    int i, cx, cy;
    for (i = 0; i < 5; i++) {
        cx = player.old_cx + arrow_dx(i);
        cy = player.old_cy + arrow_dy(i);
        draw_cell(cx, cy, ca_get(cx, cy));
    }
}

void player_update(u16 keys) {
    if (!player.alive) return;
    player.old_cx = player.cx;
    player.old_cy = player.cy;

    // 移動クールダウン: MOVE_INTERVALフレームに1回だけ移動
    if (move_timer > 0) {
        move_timer--;
        return;
    }

    if (keys & (KEY_LEFT | KEY_RIGHT | KEY_UP | KEY_DOWN)) {
        move_timer = MOVE_INTERVAL;
        if ((keys & KEY_LEFT)  && player.cx > 1)          player.cx--;
        if ((keys & KEY_RIGHT) && player.cx < GRID_W - 2) player.cx++;
        if ((keys & KEY_UP)    && player.cy > 0)            player.cy--;
        if ((keys & KEY_DOWN)  && player.cy < GRID_H - 2) player.cy++;
    }
}

void player_draw(void) {
    int i, dx, dy, px, py;
    if (!player.alive) return;
    for (i = 0; i < 5; i++) {
        px = (player.cx + arrow_dx(i)) * CELL;
        py = (player.cy + arrow_dy(i)) * CELL;
        for (dy = 0; dy < CELL; dy++)
            for (dx = 0; dx < CELL; dx++)
                draw_point(px + dx, py + dy, COL_PLAYER);
    }
}

void player_shoot(void) {
    int tx, ty;
    if (!player.alive) return;
    tx = player.cx;
    ty = player.cy - 4;
    if (ty < 1) return;
    ca_set(tx,   ty+1,   1); draw_cell(tx,   ty+1,   1);
    ca_set(tx+1, ty+1,   1); draw_cell(tx+1, ty+1,   1);
    ca_set(tx,   ty,   2); draw_cell(tx,   ty,   2);
    ca_set(tx+1, ty,   2); draw_cell(tx+1, ty,   2);
    ca_set(tx,   ty-1, 3); draw_cell(tx,   ty-1, 3);
    ca_set(tx+1, ty-1, 3); draw_cell(tx+1, ty-1, 3);
}

int player_check_hit(void) {
    int i;
    for (i = 0; i < 5; i++) {
        if (ca_get(player.cx + arrow_dx(i),
                   player.cy + arrow_dy(i)) == 3)
            return 1;
    }
    return 0;
}

// ==================== ステージ ====================

// 3連十字・横 (9x3): kotei1.md 参照
// .■..■..■.
// ■■■■■■■■■
// .■..■..■.
void place_triple_cross(int cx, int cy) {
    int i;
    for (i = 0; i < 9; i++)
        ca_set(cx + i, cy + 1, 3);
    ca_set(cx + 1, cy,     3);
    ca_set(cx + 4, cy,     3);
    ca_set(cx + 7, cy,     3);
    ca_set(cx + 1, cy + 2, 3);
    ca_set(cx + 4, cy + 2, 3);
    ca_set(cx + 7, cy + 2, 3);
}

// 3連十字・縦 (3x9): 横版を90度回転
// .■.
// ■■■
// .■.
// .■.
// ■■■
// .■.
// .■.
// ■■■
// .■.
void place_triple_cross_v(int cx, int cy) {
    int i;
    for (i = 0; i < 9; i++)
        ca_set(cx + 1, cy + i, 3);
    ca_set(cx,     cy + 1, 3); ca_set(cx + 2, cy + 1, 3);
    ca_set(cx,     cy + 4, 3); ca_set(cx + 2, cy + 4, 3);
    ca_set(cx,     cy + 7, 3); ca_set(cx + 2, cy + 7, 3);
}

// kotei2: 3連十字の左端に縦3列を追加 (10x3)
// ■.■..■..■.
// ■■■■■■■■■■
// ■.■..■..■.
void place_kotei2(int cx, int cy) {
    int i;
    for (i = 0; i < 10; i++)
        ca_set(cx + i, cy + 1, 3);
    ca_set(cx,     cy,     3); ca_set(cx,     cy + 2, 3);
    ca_set(cx + 2, cy,     3); ca_set(cx + 2, cy + 2, 3);
    ca_set(cx + 5, cy,     3); ca_set(cx + 5, cy + 2, 3);
    ca_set(cx + 8, cy,     3); ca_set(cx + 8, cy + 2, 3);
}

// kotei3: 中空ひし形 (5x5)
// ..■..
// .■■■.
// ■■.■■
// .■■■.
// ..■..
void place_kotei3(int cx, int cy) {
    ca_set(cx + 2, cy,     3);
    ca_set(cx + 1, cy + 1, 3); ca_set(cx + 2, cy + 1, 3); ca_set(cx + 3, cy + 1, 3);
    ca_set(cx,     cy + 2, 3); ca_set(cx + 1, cy + 2, 3);
    ca_set(cx + 3, cy + 2, 3); ca_set(cx + 4, cy + 2, 3);
    ca_set(cx + 1, cy + 3, 3); ca_set(cx + 2, cy + 3, 3); ca_set(cx + 3, cy + 3, 3);
    ca_set(cx + 2, cy + 4, 3);
}

// kotei5: 4x5  (kotei5.md 視覚マップ: Y=3, O=2, R=1)
// □ O R □
// O □ Y O
// □ Y Y □
// □ □ Y □
// □ Y O R
void place_kotei5(int cx, int cy) {
    ca_set(cx + 1, cy,     2); ca_set(cx + 2, cy,     1);
    ca_set(cx,     cy + 1, 3); ca_set(cx + 2, cy + 1, 3); ca_set(cx + 3, cy + 1, 2);
    ca_set(cx + 1, cy + 2, 3); ca_set(cx + 2, cy + 2, 3);
    ca_set(cx + 2, cy + 3, 3);
    ca_set(cx + 1, cy + 4, 3); ca_set(cx + 2, cy + 4, 2); ca_set(cx + 3, cy + 4, 1);
}

void stage_load(void) {
    // 射撃必須バリア: kotei1を横並びにしてy=8全幅を覆う
    place_triple_cross( 1, 8);
    place_triple_cross(10, 8);
    place_triple_cross(19, 8);
    place_triple_cross(28, 8);
    place_triple_cross(37, 8);
    place_triple_cross(46, 8);
    place_triple_cross(50, 8);
    // 上段: kotei1 左右
   // place_triple_cross( 3,  4);
    //place_triple_cross(48,  7);
    // 中上段: kotei3 左右
    place_kotei3(14, 11);
    place_kotei3(41, 13);
    // 中段: kotei5 
   // place_kotei5(14, 18);
    // 中段下: kotei2 左右
    place_kotei2(20, 21);
    place_kotei2(36, 21);
    // 中下段: kotei1縦 左右
    place_triple_cross_v( 5, 24);
    place_triple_cross_v( 15, 17);
    //place_triple_cross_v(52, 26);
    // 下段: kotei3 中央左右
    place_kotei3(24, 29);
    place_kotei3(31, 27);
}

void walls_apply(void) {
    int i;
    for (i = 0; i < GRID_W; i++) {
        ca_set(i, GRID_H - 1, 3); draw_cell(i, GRID_H - 1, 3);
    }
    for (i = 0; i < GRID_H - 1; i++) {
        ca_set(0,          i, 3); draw_cell(0,          i, 3);
        ca_set(GRID_W - 1, i, 3); draw_cell(GRID_W - 1, i, 3);
    }
}
