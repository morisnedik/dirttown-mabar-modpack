// CAEG Smooth Grading 1.2.0 - Control Alt Elite Gamers. Dirt Town 0.2.0 (5c25db8fe242), DTML 2.4+.
// Road-mode grade sticks are a chain (vertex vector + int32 index list at tris+0x48) evaluated as straight segments
// by +0x4CA250 -> V-kinks at every stick. We hook all 6 calls to that evaluator (the grade grid at +0xC687F1 and the
// grade hold / guidance at the other 5) and add a smoothing term along the chain: a quadratic B-spline corner
// (Chaikin limit) around every inner stick, from the midpoint of the segment before to the midpoint of the one after,
// scaled by `strength`. The grid and the grade hold use the same numbers, so what you see is what the blade holds.
// Nothing is written: sticks and saves stay stock. Pads (triangulated areas) are left stock in this version.
#include <windows.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include "modloader.h"
#define MOD "caeg_smooth_grading"
#define GAME_ID "5c25db8fe242"
static const MLApi* ml; static uint8_t* g_base;
static volatile int g_on = 1; static volatile int g_pct = 100;
static const int kPct[] = {25, 50, 75, 100};

typedef struct { float x, z, h, pad[3]; } Vtx;     // 0x18-byte area vertex
typedef struct { Vtx* b; Vtx* e; } VVec;
typedef struct { int32_t* b; int32_t* e; } IVec;
#define MAXC 256
// ---------------------------------------------------------------- anchors: L at a stick pins the curve there (exact height, level)
typedef struct { uint32_t id; float x, z; int type; } Anchor;   // type 1 = anchor and level (L), 2 = pass-through (G)
static Anchor g_anc[64]; static volatile int g_nanc; static char g_ancPath[MAX_PATH];
static uint32_t VId(const Vtx* a) { uint32_t u; memcpy(&u, &a->pad[2], 4); return u; }
static int IsAnchored(const Vtx* a) {   // 0 none, 1 level, 2 pass-through
    for (int i = 0; i < g_nanc; i++) { const Anchor* q = &g_anc[i]; if (fabsf(q->x - a->x) < 0.75f && fabsf(q->z - a->z) < 0.75f) return q->type; }
    return 0;
}
static int FindAnchor(float x, float z) { for (int i = 0; i < g_nanc; i++) if (fabsf(g_anc[i].x - x) < 0.75f && fabsf(g_anc[i].z - z) < 0.75f) return i; return -1; }
static void SaveAnchors(void) {
    FILE* f = fopen(g_ancPath, "w"); if (!f) return;
    fprintf(f, "# CAEG Smooth Grading anchors: stick id, x, z and type (1 = anchor and level, 2 = pass-through); written by the mod\n");
    for (int i = 0; i < g_nanc; i++) fprintf(f, "%u %.3f %.3f %d\n", g_anc[i].id, g_anc[i].x, g_anc[i].z, g_anc[i].type);
    fclose(f);
}
static void LoadAnchors(void) {
    FILE* f = fopen(g_ancPath, "r"); if (!f) return; char ln[128]; int n = 0;
    while (fgets(ln, sizeof ln, f) && n < 64) { Anchor a; a.type = 1; if (ln[0] != '#' && sscanf(ln, "%u %f %f %d", &a.id, &a.x, &a.z, &a.type) >= 3) { if (a.type != 2) a.type = 1; g_anc[n++] = a; } }
    fclose(f); g_nanc = n;
}
// one polyline (a run of the index list between negative separators)
static double Lin(const double* H, const double* S, int n, double s) {
    if (s <= 0) return H[0]; if (s >= S[n - 1]) return H[n - 1];
    for (int i = 0; i < n - 1; i++) if (s <= S[i + 1]) { double L = S[i + 1] - S[i]; double t = L > 1e-9 ? (s - S[i]) / L : 0; return H[i] + (H[i + 1] - H[i]) * t; }
    return H[n - 1];
}
static int g_level = 1;
// Ends of a curve (the road's first / last stick, or an anchor): ease from the end stick into the straight slope with a
// cubic Hermite. e = the slope wanted at the end stick (0 = level), use = 0 leaves that end straight.
static double EndEase(double m, double d, double u, double e) {   // u from the end stick (0) to the curve start (1), slopes along u
    double h10 = u * u * u - 2 * u * u + u, h11 = u * u * u - u * u, h01 = 3 * u * u - 2 * u * u * u;
    return d * (e * h10 + m * h11 + m * h01 - m * u);
}
static double Corner(const double* H, const double* S, int n, double s, double k, double e0, int use0, double e1, int use1) {
    if (n == 2) {   // between two ends: Hermite with the end slopes (level, level = smoothstep)
        double L = S[1]; if (L < 1e-6 || (!use0 && !use1)) return 0; double u = s / L; if (u < 0) u = 0; if (u > 1) u = 1;
        double m = (H[1] - H[0]) / L, a0 = use0 ? e0 : m, a1 = use1 ? e1 : m;
        double h10 = u * u * u - 2 * u * u + u, h11 = u * u * u - u * u, h01 = 3 * u * u - 2 * u * u * u;
        return H[0] + L * (a0 * h10 + a1 * h11) + (H[1] - H[0]) * h01 - (H[0] + (H[1] - H[0]) * u);
    }
    for (int j = 1; j < n - 1; j++) {
        double Rl = k * 0.5 * (S[j] - S[j - 1]), Rr = k * 0.5 * (S[j + 1] - S[j]);
        if (Rl + Rr < 1e-6 || s <= S[j] - Rl || s >= S[j] + Rr) continue;
        double x0 = S[j] - Rl, x1 = S[j], x2 = S[j] + Rr, h0 = Lin(H, S, n, x0), h2 = Lin(H, S, n, x2);
        double a = x0 - 2 * x1 + x2, b = 2 * (x1 - x0), c = x0 - s, t;
        if (fabs(a) < 1e-9) t = b != 0 ? -c / b : 0.5; else t = (-b + sqrt(fmax(b * b - 4 * a * c, 0))) / (2 * a);
        if (t < 0) t = 0; if (t > 1) t = 1;
        return (1 - t) * (1 - t) * h0 + 2 * t * (1 - t) * H[j] + t * t * h2 - Lin(H, S, n, s);
    }
    double L0 = S[1] - S[0], d0 = L0 - k * 0.5 * L0;
    if (use0 && d0 > 1e-6 && s > S[0] && s < S[0] + d0) return EndEase((H[1] - H[0]) / L0, d0, (s - S[0]) / d0, e0);
    double Ln = S[n - 1] - S[n - 2], d1 = Ln - k * 0.5 * Ln;
    if (use1 && d1 > 1e-6 && s < S[n - 1] && s > S[n - 1] - d1) return EndEase((H[n - 2] - H[n - 1]) / Ln, d1, (S[n - 1] - s) / d1, -e1);
    return 0;
}
// delta at (x, z): nearest segment of any chain -> arc length -> smoothing term
static double Delta(const Vtx* v, int nv, const int32_t* idx, int ni, double x, double z, double k) {
    double best = 1e30, bestDelta = 0;
    int i = 0;
    while (i < ni) {
        while (i < ni && (idx[i] < 0 || idx[i] >= nv)) i++;
        int j = i; while (j < ni && idx[j] >= 0 && idx[j] < nv) j++;
        int n = j - i; if (n > MAXC) n = MAXC;
        if (n >= 3) {
            double S[MAXC], H[MAXC]; S[0] = 0;
            for (int q = 0; q < n; q++) { const Vtx* a = &v[idx[i + q]]; H[q] = a->h; if (q) { const Vtx* p = &v[idx[i + q - 1]]; S[q] = S[q - 1] + hypot(a->x - p->x, a->z - p->z); } }
            for (int q = 0; q < n - 1; q++) {
                const Vtx *a = &v[idx[i + q]], *b = &v[idx[i + q + 1]];
                double dx = b->x - a->x, dz = b->z - a->z, L2 = dx * dx + dz * dz;
                double t = L2 > 1e-12 ? ((x - a->x) * dx + (z - a->z) * dz) / L2 : 0; if (t < 0) t = 0; if (t > 1) t = 1;
                double px = a->x + dx * t - x, pz = a->z + dz * t - z, d2 = px * px + pz * pz;
                if (d2 < best) {
                    best = d2; double sq = S[q] + t * (S[q + 1] - S[q]);
                    int lo = 0, hi = n - 1;
                    if (g_nanc) {
                        for (int m = q; m >= 1; m--) if (IsAnchored(&v[idx[i + m]])) { lo = m; break; }
                        for (int m = q + 1; m < n - 1; m++) if (IsAnchored(&v[idx[i + m]])) { hi = m; break; }
                    }
                    // slope at each end of this piece: the road's ends and level anchors = level; pass-through anchors =
                    // the slope through the stick from its neighbours (so a steady climb keeps flowing through it)
                    double e0 = 0, e1 = 0; int u0 = g_level, u1 = g_level;
                    if (lo > 0) { u0 = 1; if (IsAnchored(&v[idx[i + lo]]) == 2) e0 = (H[lo + 1] - H[lo - 1]) / fmax(S[lo + 1] - S[lo - 1], 1e-6); }
                    if (hi < n - 1) { u1 = 1; if (IsAnchored(&v[idx[i + hi]]) == 2) e1 = (H[hi + 1] - H[hi - 1]) / fmax(S[hi + 1] - S[hi - 1], 1e-6); }
                    if (lo == 0 && hi == n - 1) bestDelta = Corner(H, S, n, sq, k, 0, g_level, 0, g_level);
                    else { double S2[MAXC]; for (int m = lo; m <= hi; m++) S2[m - lo] = S[m] - S[lo]; bestDelta = Corner(H + lo, S2, hi - lo + 1, sq - S[lo], k, e0, u0, e1, u1); }
                }
            }
        }
        i = j;
    }
    return bestDelta;
}
static void* volatile g_recV[8]; static void* volatile g_recT[8]; static volatile DWORD g_recAt[8];
static void Remember(void* v, void* t) {
    DWORD now = GetTickCount(); int slot = 0; DWORD old = 0xFFFFFFFF;
    for (int i = 0; i < 8; i++) { if (g_recV[i] == v) { g_recAt[i] = now; g_recT[i] = t; return; } if (g_recAt[i] < old) { old = g_recAt[i]; slot = i; } }
    g_recV[slot] = v; g_recT[slot] = t; g_recAt[slot] = now;
}
typedef char (*EvalFn)(void* verts, void* tris, void* cfg, float x, float z, float* h, float* dx, float* dz);
static EvalFn g_orig[6]; static const uint32_t kSite[6] = {0xC687F1, 0xC689C9, 0xC68E47, 0xC68F0C, 0xC68FB6, 0xC691DE};
static volatile LONG g_n[6], g_chain, g_pad; static volatile float g_maxd; static void* volatile g_lastV; static void* volatile g_lastT;
static char Eval(int k, void* verts, void* tris, void* cfg, float x, float z, float* h, float* dhdx, float* dhdz) {
    char r = g_orig[k](verts, tris, cfg, x, z, h, dhdx, dhdz);
    g_n[k]++; g_lastV = verts; g_lastT = tris; Remember(verts, tris);
    if (!r || !g_on || !verts || !tris || !h) return r;
    VVec* vv = (VVec*)verts; IVec* tv = (IVec*)tris; IVec* cv = (IVec*)((uint8_t*)tris + 0x48);
    if (tv->e != tv->b) { g_pad++; return r; }                      // a pad (triangles): stock for now
    if (!vv->b || vv->e <= vv->b || !cv->b || cv->e <= cv->b) return r;
    int nv = (int)(vv->e - vv->b), ni = (int)(cv->e - cv->b); if (nv < 3 || ni < 3) return r;
    double kk = g_pct / 100.0;
    double dd = Delta(vv->b, nv, cv->b, ni, x, z, kk); g_chain++; if (fabs(dd) > g_maxd) g_maxd = (float)fabs(dd);
    *h += (float)dd;
    if (dhdx) *dhdx += (float)((Delta(vv->b, nv, cv->b, ni, x + 0.125, z, kk) - Delta(vv->b, nv, cv->b, ni, x - 0.125, z, kk)) * 4.0);
    if (dhdz) *dhdz += (float)((Delta(vv->b, nv, cv->b, ni, x, z + 0.125, kk) - Delta(vv->b, nv, cv->b, ni, x, z - 0.125, kk)) * 4.0);
    return r;
}
#define E(k) static char E##k(void* v, void* t, void* c, float x, float z, float* h, float* dx, float* dz) { return Eval(k, v, t, c, x, z, h, dx, dz); }
E(0) E(1) E(2) E(3) E(4) E(5)
static void* const kMine[6] = {(void*)E0, (void*)E1, (void*)E2, (void*)E3, (void*)E4, (void*)E5};

static int g_want; static volatile int g_dirty; static DWORD g_redrawAt[2];
// the grade grid is cached (+0xE44xxx): it rebuilds when site+0x16D88 no longer equals site+0x1A5C. A NaN there forces it.
static void RebuildGrid(uintptr_t site) { if (!site) return; float nan; uint32_t q = 0x7FC00000; memcpy(&nan, &q, 4); SIZE_T w = 0; WriteProcessMemory(GetCurrentProcess(), (void*)(site + 0x16D88), &nan, 4, &w); }
static int SafeRd(const void* at, void* out, size_t n) { SIZE_T got = 0; return ReadProcessMemory(GetCurrentProcess(), at, out, n, &got) && got == n; }
static void CurveAt(const char* why, float x, float z) {
    DWORD now = GetTickCount();
    for (int r = 0; r < 8; r++) {
        if (!g_recV[r] || !g_recT[r] || now - g_recAt[r] > 5000) continue;
        VVec vv; IVec iv; if (!SafeRd(g_recV[r], &vv, sizeof vv) || !SafeRd((uint8_t*)g_recT[r] + 0x48, &iv, sizeof iv) || !vv.b || !iv.b) continue;
        int nv = (int)(vv.e - vv.b), ni = (int)(iv.e - iv.b); if (nv > MAXC) nv = MAXC; if (ni > MAXC) ni = MAXC; if (nv < 3 || ni < 3) continue;
        Vtx buf[MAXC]; int32_t ix[MAXC]; if (!SafeRd(vv.b, buf, nv * sizeof(Vtx)) || !SafeRd(iv.b, ix, ni * 4)) continue;
        int hit = -1; for (int i = 0; i < nv; i++) if (fabsf(buf[i].x - x) < 0.05f && fabsf(buf[i].z - z) < 0.05f) hit = i;
        if (hit < 0) continue;
        double d = Delta(buf, nv, ix, ni, x, z, g_pct / 100.0);
        ml->Log(MOD, "%s: curve change at the stick %+.3f m (mark %.3f, anchored %d, %d anchors, smoothing %s)", why, d, buf[hit].h, IsAnchored(&buf[hit]), g_nanc, g_on ? "on" : "off");
        return;
    }
    ml->Log(MOD, "%s: stick not in a road chain seen lately", why);
}
static void ToggleAnchor(uintptr_t site) {
    double me[3];
    if (!ml->PlayerPos || !ml->PlayerPos(site, me)) { ml->Toast("Smooth Grading: can't tell where you are"); ml->Log(MOD, "anchor: no player position"); return; }
    DWORD now = GetTickCount(); Vtx best = {0}; double bd = 1e30; int found = 0; int bestR = -1, bestI = -1;
    for (int r = 0; r < 8; r++) {
        if (!g_recV[r] || now - g_recAt[r] > 5000) continue;
        VVec vv; if (!SafeRd(g_recV[r], &vv, sizeof vv) || !vv.b || vv.e <= vv.b) continue;
        int nv = (int)(vv.e - vv.b); if (nv > MAXC) nv = MAXC;
        Vtx buf[MAXC]; if (!SafeRd(vv.b, buf, nv * sizeof(Vtx))) continue;
        for (int i = 0; i < nv; i++) { double dx = buf[i].x - me[0], dz = buf[i].z - me[2], d = dx * dx + dz * dz; if (d < bd) { bd = d; best = buf[i]; found = 1; bestR = r; bestI = i; } }
    }
    char where[96] = "?";
    if (found && g_recT[bestR]) {   // where the stick sits in its road chain: an end or a middle stick
        IVec iv; int32_t ix[MAXC];
        if (SafeRd((uint8_t*)g_recT[bestR] + 0x48, &iv, sizeof iv) && iv.b && iv.e > iv.b) {
            int ni = (int)(iv.e - iv.b); if (ni > MAXC) ni = MAXC;
            if (SafeRd(iv.b, ix, ni * 4)) for (int k = 0; k < ni; k++) if (ix[k] == bestI) {
                int a = k, b = k; while (a > 0 && ix[a - 1] >= 0) a--; while (b < ni - 1 && ix[b + 1] >= 0) b++;
                snprintf(where, sizeof where, "%s, stick %d of %d in the road", (k == a || k == b) ? "end" : "middle", k - a + 1, b - a + 1); break; }
        }
    }
    ml->Log(MOD, "anchor key: stick is %s", where);
    ml->Log(MOD, "anchor key: you at (%.1f, %.1f, %.1f), nearest stick %s %.1f m", me[0], me[1], me[2], found ? "at" : "none", found ? sqrt(bd) : 0.0);
    if (!found || bd > 4.0 * 4.0) { ml->Toast("Smooth Grading: walk up to a grade stick to anchor it"); return; }
    int fi = FindAnchor(best.x, best.z);
    if (fi >= 0 && g_anc[fi].type == 2) { g_anc[fi].type = 1; SaveAnchors(); g_dirty = 1; ml->Toast("Stick anchored and levelled"); ml->Log(MOD, "anchor at (%.1f, %.1f) now levels", best.x, best.z); return; }
    if (fi >= 0) {
        g_anc[fi] = g_anc[g_nanc - 1]; g_nanc--; SaveAnchors(); g_dirty = 1;
        ml->Toast("Stick un-anchored"); ml->Log(MOD, "anchor removed at (%.1f, %.1f) h %.2f", best.x, best.z, best.h); return;
    }
    if (g_nanc >= 64) { ml->Toast("Smooth Grading: 64 anchors is the limit"); return; }
    Anchor a = {VId(&best), best.x, best.z, 1}; g_anc[g_nanc] = a; g_nanc++; SaveAnchors(); g_dirty = 1;
    ml->Toast("Stick anchored and levelled"); ml->Log(MOD, "anchor added at (%.1f, %.1f) h %.2f", best.x, best.z, best.h); CurveAt("anchor", best.x, best.z);
}
void SgOverlay(const MLApi* ml, int anchored, int ongrade, const char* mod);
static int NearAnchor(uintptr_t site) {
    if (!g_nanc || !ml->PlayerPos) return 0; double me[3]; if (!ml->PlayerPos(site, me)) return 0;
    for (int i = 0; i < g_nanc; i++) { double dx = g_anc[i].x - me[0], dz = g_anc[i].z - me[2]; if (dx * dx + dz * dz < 4.0 * 4.0) return 1; }
    return 0;
}
// ---------------------------------------------------------------- the game's stick panel (F at a grade stick) + snap to grade (G)
// exe+0x1105680(site, *(u64*)(site+0x1AE4)) = the highlighted stick (vertex: +0 x, +4 z, +8 mark, +0x0C base, +0x10 int offset in steps);
// exe+0x1105bf0(site) = a mark change is in progress (then the pending offset is site+0x1AEC; otherwise the stick's own +0x10); step = site+0x1A3C (0.02 m);
// exe+0xC55680(site, x, z) = ground height there (what the panel compares: "cut / fill ... ground over the mark").
// G presses the game's own mark-height keys (Up / Down) one step at a time until the pending offset equals the ground,
// so the change goes through the game's own path and syncs like any stick edit.
// HiFn(site, the stick you're on: site+0x1AE4 = area index, +0x1AE8 = stick id)
typedef uint8_t* (*HiFn)(uintptr_t, uint64_t); typedef char (*AdjFn)(uintptr_t); typedef float (*GroundFn)(uintptr_t, float, float);
static int g_snapSettle, g_snapRound, g_snapAnchor = 1;
static uint8_t* g_snapV; static int g_snapTarget, g_snapPhase, g_snapLast, g_snapDir, g_snapTries; static DWORD g_snapUntil; static WORD g_vkUp = VK_UP, g_vkDown = VK_DOWN;
static void Tap(WORD vk, int down) {
    INPUT in; memset(&in, 0, sizeof in); in.type = INPUT_KEYBOARD; in.ki.wVk = vk; in.ki.wScan = (WORD)MapVirtualKeyA(vk, 0);
    in.ki.dwFlags = KEYEVENTF_EXTENDEDKEY | (down ? 0 : KEYEVENTF_KEYUP); SendInput(1, &in, sizeof in);
}
static int StickState(uintptr_t site, uint8_t** pv, float* ground, float* mark, float* step, int* cur, int* adj) {
    if (!site) return 0;
    uint64_t key; if (!SafeRd((void*)(site + 0x1AE4), &key, 8)) return 0;
    uint8_t* v = ((HiFn)(g_base + 0x1105680))(site, key); if (!v) return 0;
    float x, z, base; if (!SafeRd(v, &x, 4) || !SafeRd(v + 4, &z, 4) || !SafeRd(v + 0xC, &base, 4) || !SafeRd(v + 8, mark, 4)) return 0;
    float st; if (!SafeRd((void*)(site + 0x1A3C), &st, 4) || !(st > 0.0001f && st < 1.0f)) return 0;
    *adj = ((AdjFn)(g_base + 0x1105BF0))(site) != 0;
    if (*adj) { if (!SafeRd((void*)(site + 0x1AEC), cur, 4)) return 0; } else if (!SafeRd(v + 0x10, cur, 4)) return 0;
    *mark = base + *cur * st; *step = st; *pv = v;
    *ground = ((GroundFn)(g_base + 0xC55680))(site, x, z);
    return 1;
}
static void SnapStart(uintptr_t site) {
    uint8_t* v; float ground, mark, step; int cur, adj;
    if (!StickState(site, &v, &ground, &mark, &step, &cur, &adj)) { ml->Toast("Snap to grade: look at a grade stick first"); return; }
    float base; SafeRd(v + 0xC, &base, 4);
    int target = (int)lroundf((ground - base) / step);
    ml->Log(MOD, "snap: ground %.3f, mark %.3f (base %.3f + %d x %.3f), adjusting %d -> target %d", ground, mark, base, cur, step, adj, target);
    if (target == cur) {   // already on its mark: still anchor it so the curve goes through the mark
        Vtx t; int added = 0;
        if (g_snapAnchor && SafeRd(v, &t, sizeof t)) { int fi = FindAnchor(t.x, t.z); if (fi >= 0) { if (g_anc[fi].type != 2) { g_anc[fi].type = 2; SaveAnchors(); g_dirty = 1; added = 1; } } else if (g_nanc < 64) { Anchor a = {VId(&t), t.x, t.z, 2}; g_anc[g_nanc] = a; g_nanc++; SaveAnchors(); g_dirty = 1; added = 1; } }
        ml->Toast(added ? "Already on grade (anchored pass-through)" : "Already on grade");
        float sx, sz; if (SafeRd(v, &sx, 4) && SafeRd(v + 4, &sz, 4)) CurveAt("snap", sx, sz);
        return;
    }
    g_snapV = v; g_snapTarget = target; g_snapPhase = 0; g_snapLast = cur; g_snapDir = target > cur ? 1 : -1; g_snapTries = 0; g_snapSettle = 0; g_snapRound = 0;
    g_snapUntil = GetTickCount() + 8000;
}
static int g_keySign = 1;   // 1: Up raises the mark (flipped once if the game runs the other way)
static void SnapStep(uintptr_t site) {
    if (!g_snapV) return;
    uint8_t* v = 0; float ground, mark, step; int cur = 0, adj = 0;
    int ok = StickState(site, &v, &ground, &mark, &step, &cur, &adj);
    WORD key = (g_snapDir * g_keySign) > 0 ? g_vkUp : g_vkDown;
    if (!ok || v != g_snapV || (LONG)(GetTickCount() - g_snapUntil) > 0) {
        if (g_snapPhase) Tap(key, 0);
        ml->Toast("Snap to grade: stopped"); ml->Log(MOD, "snap: stopped (same stick %d, adjusting %d)", ok && v == g_snapV, adj); g_snapV = 0; return;
    }
    if (g_snapPhase) { Tap(key, 0); g_snapPhase = 0; return; }   // key up on the next frame
    if (cur == g_snapTarget) {
        if (adj) { g_snapSettle = 0; return; }                       // wait until the game has finished the change
        if (++g_snapSettle < 20) return;                             // ~a third of a second
        int stored = 0; SafeRd(g_snapV + 0x10, &stored, 4);
        if (stored != g_snapTarget && g_snapRound < 4) { g_snapRound++; g_snapSettle = 0; ml->Log(MOD, "snap: the game kept %d, going again (round %d)", stored, g_snapRound + 1); return; }
        if (g_snapAnchor) { Vtx t; if (SafeRd(g_snapV, &t, sizeof t)) { int fi = FindAnchor(t.x, t.z); if (fi >= 0) { g_anc[fi].type = 2; SaveAnchors(); } else if (g_nanc < 64) { Anchor a = {VId(&t), t.x, t.z, 2}; g_anc[g_nanc] = a; g_nanc++; SaveAnchors(); } } }
        g_dirty = 1;
        ml->Toast(stored == g_snapTarget ? (g_snapAnchor ? "On grade (anchored pass-through)" : "On grade") : "Snap to grade: the game would not take it");
        ml->Log(MOD, "snap: done, kept %d (target %d), %s", stored, g_snapTarget, g_snapAnchor ? "anchored" : "not anchored"); { float sx, sz; if (SafeRd(g_snapV, &sx, 4) && SafeRd(g_snapV + 4, &sz, 4)) CurveAt("snap", sx, sz); }
        g_snapV = 0; return;
    }
    g_snapSettle = 0;
    if (g_snapTries > 0 && abs(g_snapTarget - cur) > abs(g_snapTarget - g_snapLast)) { g_keySign = -g_keySign; ml->Log(MOD, "snap: the keys run the other way, flipped"); }
    if (++g_snapTries > 4000) { g_snapV = 0; return; }
    g_snapDir = g_snapTarget > cur ? 1 : -1; g_snapLast = cur;
    Tap((g_snapDir * g_keySign) > 0 ? g_vkUp : g_vkDown, 1); g_snapPhase = 1;
}
static void PanelFlags(uintptr_t site, int* anchored, int* ongrade) {
    *anchored = *ongrade = 0;
    uint8_t* v; float ground, mark, step; int cur, adj;
    if (!StickState(site, &v, &ground, &mark, &step, &cur, &adj)) return;
    Vtx t; if (SafeRd(v, &t, sizeof t)) *anchored = IsAnchored(&t);
    float tol; if (!SafeRd((void*)(site + 0x119F4), &tol, 4) || !(tol > 0 && tol < 1)) tol = step * 0.5f;   // the panel's own on-grade tolerance
    *ongrade = fabsf(ground - mark) <= tol;
}
static void Toast(void) { char t[64]; if (g_on) snprintf(t, sizeof t, "Smooth Grading: on, %d%%", g_pct); else snprintf(t, sizeof t, "Smooth Grading: off (stock)"); ml->Toast(t); }
static void OnFrame(uintptr_t site) {
    if (g_dirty) { g_dirty = 0; RebuildGrid(site); if (g_dirty != 2) { DWORD t = GetTickCount(); g_redrawAt[0] = t + 700; g_redrawAt[1] = t + 2000; } }
    for (int i = 0; i < 2; i++) if (g_redrawAt[i] && (LONG)(GetTickCount() - g_redrawAt[i]) >= 0) { g_redrawAt[i] = 0; RebuildGrid(site); }
    if (g_want) {
        g_want = 0; int n = 0;
        for (int k = 0; k < 6; k++) {
            if (ml->HookCall(MOD, kSite[k], 0x4CA250, kMine[k], (void**)&g_orig[k]) && g_orig[k]) { n++; continue; }
            g_orig[k] = (EvalFn)(g_base + 0x4CA250); ml->Log(MOD, "hook %d NOT in (+0x%X)", k, kSite[k]);
        }
        ml->Log(MOD, "%d of 6 grade hooks in; smoothing %s, strength %d%%", n, g_on ? "on" : "off", g_pct); g_dirty = 1;
    }
#ifdef DIAG
    static DWORD last; DWORD now = GetTickCount();
    if (now - last > 10000) {
        last = now;
        ml->Log(MOD, "status: %s %d%%, evals %ld %ld %ld %ld %ld %ld, chain %ld, pad %ld, biggest change %.3f m", g_on ? "on" : "off", g_pct, g_n[0], g_n[1], g_n[2], g_n[3], g_n[4], g_n[5], g_chain, g_pad, g_maxd);
        VVec* vv = (VVec*)g_lastV; IVec* cv = g_lastT ? (IVec*)((uint8_t*)g_lastT + 0x48) : 0;
        if (vv && cv && vv->b && vv->e > vv->b) {
            int nv = (int)(vv->e - vv->b); char t[400]; int o = 0;
            for (int i = 0; i < nv && i < 12; i++) o += snprintf(t + o, sizeof t - o, " (%.1f,%.1f h %.2f)", vv->b[i].x, vv->b[i].z, vv->b[i].h);
            ml->Log(MOD, "status: %d sticks%s, chain list %d entries", nv, t, cv->b ? (int)(cv->e - cv->b) : 0);
        }
        for (int i = 0; i < 6; i++) g_n[i] = 0; g_chain = g_pad = 0; g_maxd = 0;
    }
#endif
    int modeKey = ml->KeyPressed(MOD, "mode key"), strKey = ml->KeyPressed(MOD, "strength key");
    int sh = GetAsyncKeyState(VK_SHIFT) & 0x8000;
    if (strKey) { int i = 0; while (i < 4 && kPct[i] != g_pct) i++; g_pct = kPct[(i + 1) % 4]; char v[8]; snprintf(v, sizeof v, "%d", g_pct); ml->SetSetting(MOD, "strength", v); g_on = 1; ml->SetSetting(MOD, "smoothing", "on"); Toast(); g_dirty = 1; return; }
    { int an, og; PanelFlags(site, &an, &og); SgOverlay(ml, an, og, MOD); }
    SnapStep(site);
    if (ml->KeyPressed(MOD, "anchor key")) ToggleAnchor(site);
    if (ml->KeyPressed(MOD, "snap key") && !g_snapV) SnapStart(site);
    if (modeKey && !sh) { g_on = !g_on; ml->SetSetting(MOD, "smoothing", g_on ? "on" : "off"); Toast(); g_dirty = 1; }
}
BOOL WINAPI DllMain(HINSTANCE h, DWORD why, LPVOID r) {
    (void)r;
    if (why != DLL_PROCESS_ATTACH) return TRUE;
    DisableThreadLibraryCalls(h);
    if (!(ml = MLBind())) return TRUE;
    ml->Log(MOD, "CAEG Smooth Grading 1.2.0, loader %s (API %d)", ml->loader_version ? ml->loader_version : "?", ml->version);
    g_base = (uint8_t*)GetModuleHandleA(NULL);
    if (ml->version < 3 || !ml->game_id || strcmp(ml->game_id, GAME_ID)) { ml->Log(MOD, "game id is not %s: off", GAME_ID); return TRUE; }
    char v[16];
    if (ml->Setting(MOD, "smoothing", v, sizeof v) > 0) g_on = _stricmp(v, "off") != 0;
    if (ml->Setting(MOD, "strength", v, sizeof v) > 0) { int p = atoi(v); if (p >= 5 && p <= 100) g_pct = p; }
    if (ml->Setting(MOD, "snap anchors", v, sizeof v) > 0) g_snapAnchor = strcmp(v, "off") != 0;
    if (ml->Setting(MOD, "level_ends", v, sizeof v) > 0) g_level = strcmp(v, "off") != 0;
    GetModuleFileNameA(h, g_ancPath, sizeof g_ancPath); { char* e = strrchr(g_ancPath, '\\'); if (e) strcpy(e + 1, "anchors.txt"); }
    LoadAnchors(); ml->Log(MOD, "%d anchor(s) loaded", g_nanc);
    g_want = 1;
    if (!ml->Subscribe(MOD, ML_FRAME, (void*)&OnFrame)) ml->Log(MOD, "no frame event");
    return TRUE;
}
