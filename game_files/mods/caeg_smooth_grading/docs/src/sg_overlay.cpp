// CAEG Smooth Grading - anchor badge drawn in the game's own Dear ImGui (ML_FRAME, render thread).
// If the game's stick panel (the window that shows on / above / below grade after F) can be found by its window
// name, the badge sits in that panel's top-right corner; otherwise it sits above the bottom-centre of the screen.
// Window names are logged once each so the panel can be identified.
#include <windows.h>
#include <cstring>
#include <cstdio>
#include <cmath>
#include "modloader.h"
#include "imgui.h"
#include "imgui_internal.h"

static bool g_alloc;
static unsigned g_seen[256]; static int g_nseen;
static unsigned Hash(const char* s) { unsigned h = 2166136261u; while (*s) { h ^= (unsigned char)*s++; h *= 16777619u; } return h; }
static bool HasI(const char* s, const char* w) {
    size_t n = strlen(w);
    for (; *s; s++) if (!_strnicmp(s, w, n)) return true;
    return false;
}

static void DrawAnchor(ImDrawList* dl, ImVec2 c, float r, ImU32 col, float th) {
    // ring on top, shaft, crossbar, curved arms with points: a simple anchor glyph
    ImVec2 ring(c.x, c.y - r * 0.78f);
    dl->AddCircle(ring, r * 0.2f, col, 16, th);
    dl->AddLine(ImVec2(c.x, ring.y + r * 0.2f), ImVec2(c.x, c.y + r * 0.82f), col, th);
    dl->AddLine(ImVec2(c.x - r * 0.42f, c.y - r * 0.32f), ImVec2(c.x + r * 0.42f, c.y - r * 0.32f), col, th);
    dl->PathArcTo(ImVec2(c.x, c.y + r * 0.1f), r * 0.72f, IM_PI * 0.15f, IM_PI * 0.85f, 20);
    dl->PathStroke(col, 0, th);
    ImVec2 L(c.x + cosf(IM_PI * 0.85f) * r * 0.72f, c.y + r * 0.1f + sinf(IM_PI * 0.85f) * r * 0.72f);
    ImVec2 R(c.x + cosf(IM_PI * 0.15f) * r * 0.72f, c.y + r * 0.1f + sinf(IM_PI * 0.15f) * r * 0.72f);
    dl->AddTriangleFilled(ImVec2(L.x - r * 0.2f, L.y - r * 0.14f), ImVec2(L.x + r * 0.12f, L.y - r * 0.2f), ImVec2(L.x - r * 0.04f, L.y + r * 0.12f), col);
    dl->AddTriangleFilled(ImVec2(R.x + r * 0.2f, R.y - r * 0.14f), ImVec2(R.x - r * 0.12f, R.y - r * 0.2f), ImVec2(R.x + r * 0.04f, R.y + r * 0.12f), col);
}

extern "C" void SgOverlay(const MLApi* ml, int anchored, int ongrade, const char* mod) {
    if (!ml || !ml->ImGui) return;
    MLImGui g; if (!ml->ImGui(&g) || !g.context) return;
    if (!g_alloc) { ImGui::SetAllocatorFunctions((ImGuiMemAllocFunc)g.alloc, (ImGuiMemFreeFunc)g.free, g.user); g_alloc = true; }
    ImGui::SetCurrentContext((ImGuiContext*)g.context);
    ImGuiContext& G = *GImGui;
    ImGuiWindow* panel = nullptr;
    for (int i = 0; i < G.Windows.Size; i++) {
        ImGuiWindow* w = G.Windows[i];
        if (!w || !w->Name) continue;
        if (w->WasActive && !w->Hidden) {
            unsigned h = Hash(w->Name); bool known = false;
            for (int k = 0; k < g_nseen; k++) if (g_seen[k] == h) { known = true; break; }
            if (!known && g_nseen < 256) { g_seen[g_nseen++] = h; ml->Log(mod, "ui window: '%s' at (%.0f, %.0f) size %.0f x %.0f", w->Name, w->Pos.x, w->Pos.y, w->Size.x, w->Size.y); }
            if (!panel && !strcmp(w->Name, "hand reading")) panel = w;   // the game's stick panel (F at a grade stick)
        }
    }
    if (!panel || (!anchored && !ongrade)) return;
    float k = g.scale > 0 ? g.scale : 1.0f;
    float r = 13.0f * k, gap = 8.0f * k;
    ImDrawList* dl = ImGui::GetForegroundDrawList();
    // just outside the panel's right edge, level with ROAD and the height, so nothing of the game's is covered
    float y = panel->Pos.y + panel->Size.y * 0.5f;
    float x = panel->Pos.x + panel->Size.x + gap + r;
    ImVec2 bgA(x - r - 6 * k, y - r - 6 * k);
    int n = (anchored ? 1 : 0) + (ongrade ? 1 : 0);
    ImVec2 bgB(x - r - 6 * k + n * (2 * r) + (n - 1) * gap + 12 * k, y + r + 6 * k);
    dl->AddRectFilled(bgA, bgB, IM_COL32(28, 30, 34, 215), 10 * k);
    if (anchored) {
        ImVec2 c(x, y);
        dl->AddCircleFilled(c, r, IM_COL32(32, 36, 44, 255), 24);
        // gold = anchor and level (L); teal = pass-through (G)
        ImU32 ring = anchored == 2 ? IM_COL32(70, 200, 210, 255) : IM_COL32(230, 190, 70, 255);
        ImU32 ink = anchored == 2 ? IM_COL32(90, 215, 225, 255) : IM_COL32(240, 200, 80, 255);
        dl->AddCircle(c, r, ring, 24, 1.5f * k);
        DrawAnchor(dl, ImVec2(c.x, c.y + r * 0.08f), r * 0.78f, ink, 1.9f * k);
        x += 2 * r + gap;
    }
    if (ongrade) {   // green check: the ground at the stick is on its mark
        ImVec2 c(x, y);
        dl->AddCircleFilled(c, r, IM_COL32(46, 160, 80, 255), 24);
        ImVec2 pts[3] = {ImVec2(c.x - r * 0.45f, c.y + r * 0.02f), ImVec2(c.x - r * 0.1f, c.y + r * 0.38f), ImVec2(c.x + r * 0.5f, c.y - r * 0.35f)};
        dl->AddPolyline(pts, 3, IM_COL32(255, 255, 255, 255), 0, 2.4f * k);
    }
}
