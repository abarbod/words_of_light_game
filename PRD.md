# PRD.md — كلمات النور (Block Blast Arabic)
# Product Requirements Document v2

---

## 1. Product Summary

**Name:** كلمات النور (Kalimaat Al Noor — "Words of Light")
**Type:** Hyper-casual puzzle game
**Platforms:** Android (primary), iOS (secondary)
**Engine:** Flutter 3.x + Flame 1.x
**Audience:** Arabic-speaking mobile gamers, GCC + MENA + Muslim diaspora
**Monetization:** Hybrid — AdMob (rewarded + interstitial) + one-time IAP cosmetics

A culturally resonant Arabic-skinned block-fitting puzzle. Gameplay mechanic is proven
(Block Blast: 366M downloads, #1 casual game 2024–2025). Differentiation is total:
Islamic geometric tile art, Arabic calligraphy aesthetics, full RTL UI, Arabic-Indic
numerals, Ramadan seasonal mode. 41% of GCC users only play Arabic-available games.
No quality competitor exists in this exact slot.

---

## 2. Problem Statement

Block Blast has 366M downloads with no quality Arabic variant.
The GCC gaming market is $5.14B (2026) growing at 12.66% CAGR.
Player spending in MENA jumped 18% YoY — fastest-growing region globally.
Saudi Arabia's Vision 2030 explicitly funds games reflecting local culture.
Gap: zero production-quality, culturally resonant, Arabic-native block puzzle game.

---

## 3. Target Users

| Segment | Detail |
|---|---|
| Primary | Arabic-speaking casual gamers, 16–40, KSA / UAE / Kuwait / Qatar |
| Secondary | Egyptian + Moroccan market (largest Arabic populations) |
| Tertiary | Muslim diaspora: UK, US, France, Malaysia, Indonesia |
| Device | Android mid-to-high (Samsung Galaxy A/S series dominant in GCC) |
| Session | Short bursts 5–15 min, commute / waiting / before sleep |
| Spend behavior | GCC users have high ARPU, prefer one-time IAP over subscriptions |

---

## 4. Core Gameplay Loop

```
App open
  → Resume active board (8×8 grid)
  → 3 block pieces shown in tray at bottom
  → Player drags piece to valid board position
  → Piece placed → cells fill with tile art
  → Full row OR column → clear animation + score
  → Combo: multiple clears simultaneously → multiplier float-up
  → New piece replaces used one instantly
  → Loop continues until no valid placement exists
  → Game over screen → score + leaderboard + replay CTA
```

No timer. No lives. No energy. Pure spatial skill loop.

---

## 5. Game Mechanics (Exact Specification)

### 5.1 Board
- Size: 8×8 grid, fixed
- Cell states: `empty` | `filled(themeId)`
- Filled cells render active theme tile art
- Grid lines: subtle, low contrast, non-distracting

### 5.2 Piece System
- 3 pieces displayed in tray at all times
- Shapes: all standard polyomino shapes (1–5 cells) — L, T, S, Z, I, square, single, plus
- **No rotation** (same as Block Blast — intentional simplicity)
- Drag from tray → ghost preview on board → release to place
- Piece placeable only if ALL its cells land on empty board cells within bounds
- All 3 pieces from a set must be placed before a new set of 3 generates
- If none of the 3 can be placed anywhere → game over

### 5.3 Clearing
- Complete full row → entire row clears
- Complete full column → entire column clears
- Both trigger in same placement → combo
- Combo multiplier: ×2 (2 lines), ×3 (3 lines), ×4 (4+ lines)
- Multiplier shown in large Arabic-Indic numerals with gold burst animation

### 5.4 Scoring
```
Cell placed:       +1 point
Row cleared:       +10 × row width (8) = +80 per row
Column cleared:    +10 × col height (8) = +80 per column
Combo multiplier:  applied to clear points (not placement points)
High score:        persisted locally, synced to Firestore leaderboard
```

### 5.5 Game Over & Continue
- Triggered: none of the current 3 pieces fit anywhere on board
- Soft game over: "Continue?" prompt appears immediately
- Continue: player watches 30s rewarded ad → 5 random filled cells removed → resume
- Hard limit: max 1 continue per game session
- After continue exhausted or declined → hard game over screen

### 5.6 Piece Generation Algorithm
- Weighted random — weight toward shapes that fit current board state
- Constraint: never generate 3 simultaneous pieces all impossible to place
- Daily challenge: seeded RNG from server date → same sequence for all players

---

## 6. Visual Design System

### 6.1 Theme Architecture
Each theme = full skin: tile images + background + color palette + sound pack

| Theme ID | Arabic Name | Art Style | Unlock |
|---|---|---|---|
| `zellige` | زليج | Moroccan mosaic geometric tiles | Default, free |
| `qufi` | كوفي | Kufic calligraphy letters as tile shapes | 500 pts OR IAP |
| `ottoman` | عثماني | Ottoman arabesque floral | IAP $0.99 |
| `ramadan` | رمضان | Crescent / lantern / star, warm gold | Seasonal auto-unlock |
| `desert` | الصحراء | Sand dune silhouettes, sunset palette | IAP $0.99 |
| `modern` | عصري | Clean geometric, teal/white minimalist | IAP $0.99 |

### 6.2 Default Palette (Zellige)
```dart
// lib/utils/app_colors.dart
static const background    = Color(0xFF0D3B38);
static const gridLine      = Color(0xFF1A5C57);
static const emptyCell     = Color(0xFF0F4440);
static const filledBase    = Color(0xFFC9A84C);  // gold
static const clearFlash    = Color(0xFFFFFFFF);
static const textPrimary   = Color(0xFFF5F0E8);
static const accent        = Color(0xFFE8B84B);
static const scoreGold     = Color(0xFFFFD700);
```

### 6.3 Typography
- Font: **Tajawal** (Google Fonts) — Arabic + Latin, clean geometric
- Arabic-Indic numerals when locale is Arabic — requires manual conversion via util
- Font sizes from constants only — zero magic numbers in widget code
- Min tap target: 48×48 dp on all interactive elements (WCAG + Material guideline)
- Contrast ratio ≥ 4.5:1 for all text on background

### 6.4 Animation Spec
| Event | Mechanic | Duration | System |
|---|---|---|---|
| Piece placed | Cell fill pop scale 0.8→1.0 + alpha fade in | 80ms | Flame Effect |
| Row/column clear | Cells flash white → scale out → disappear | 300ms | Flame Effect |
| Combo float | Gold Arabic numeral (×٢) rises + fades | 600ms | Flame Effect |
| Game over dim | Board overlays darken to 40% | 400ms | Flame Effect |
| Score card rise | Slides from bottom of screen | 350ms | flutter_animate |
| Theme reveal | Full-screen shimmer left-to-right | 800ms | flutter_animate |
| UI transitions | Screen fades, button presses | 150–200ms | flutter_animate |

Rule: Flame `Effect` system for anything inside the game canvas.
`flutter_animate` for Flutter widget overlays and screen transitions ONLY. Never mix.

---

## 7. Screen Map

```
SplashScreen (500ms logo + preload)
  → HomeScreen
      ├── [العب / Play]      → GameScreen
      │     ├── PauseOverlay
      │     └── GameOverOverlay
      │           ├── [واصل / Continue] → RewardedAdFlow → resume
      │           ├── [لعبة جديدة]     → reset GameScreen
      │           └── [الرئيسية]       → HomeScreen
      ├── [المتصدرون]        → LeaderboardScreen (global + weekly tabs)
      ├── [السمات / Themes]  → ThemeStoreScreen
      │     └── [شراء]       → IAPFlow → unlock + apply
      └── [الإعدادات]        → SettingsScreen
            ├── Language: AR / EN
            ├── Sound: On / Off
            ├── Music: On / Off
            ├── Numbers: Arabic-Indic / Western
            ├── Calendar: Hijri / Gregorian
            └── إزالة الإعلانات → IAPFlow (remove_ads)
```

---

## 8. Monetization

### Philosophy
No pay-to-win. No energy gates. No loot boxes. No manipulation.
GCC Arabic gaming communities are active on Twitter/X and vocal about predatory games.
One wave of negative reviews kills ASO permanently. Design for fairness.

### 8.1 Ad Integration (AdMob)
| Format | Trigger | Frequency Cap |
|---|---|---|
| Interstitial | After game over screen | Max every 2nd game over |
| Rewarded | "Continue" after game over | Player-initiated, on demand |
| Rewarded | "Hint" button (shows valid placement) | Player-initiated, on demand |
| Banner | **Disabled** — ruins aesthetic | N/A |

Load ads at app start. Preload next ad immediately after each show.
ALWAYS check `remove_ads` purchase status before showing any ad.

### 8.2 IAP Products
| Product ID | Description | Price |
|---|---|---|
| `remove_ads` | Remove all interstitial ads permanently | $2.99 |
| `theme_ottoman` | Ottoman arabesque theme pack | $0.99 |
| `theme_desert` | Desert sunset theme pack | $0.99 |
| `theme_modern` | Modern minimalist Arabic theme pack | $0.99 |
| `bundle_all_themes` | All 3 premium themes (saves $1) | $1.99 |
| `ramadan_pack` | Ramadan seasonal theme (limited time) | $1.49 |

All IAP: one-time purchases. No subscriptions. No recurring charges.
Implement `restorePurchases()` — required by Apple App Store guidelines.

---

## 9. Retention Features

### Daily Challenge
- Fixed board, same worldwide, seeded from Firestore date document
- Resets midnight UTC+3 (Riyadh time)
- Separate daily leaderboard
- 7-day streak → Qufi tile set unlocked permanently

### Leaderboard
- Local high score: `shared_preferences` (offline-capable)
- Global: Firestore anonymous auth (no login friction)
- Tabs: Weekly | All-Time | Friends (v2)

### Ramadan Mode
- Auto-activates on Ramadan dates (Hijri calendar check)
- Board skin: lanterns, crescents, stars, warm gold palette
- Home screen: iftar countdown widget
- Share card: "رمضان مبارك" branding
- Special Ramadan leaderboard during the month

### Share Score
- Native share sheet (Arabic score card image)
- Includes deep link back to app
- Generated client-side using Flutter's `renderRepaintBoundary`

---

## 10. Localization

| Locale | Priority | Notes |
|---|---|---|
| Arabic (ar) | Primary | RTL, Arabic-Indic numerals, full translation |
| English (en) | Fallback | LTR, western numerals |

Rules:
- All user-visible strings in `.arb` files — zero hardcoded strings in widgets
- No string concatenation — use parameterized ICU messages
- Arabic-Indic numerals: manual conversion required (Tajawal does not auto-convert)
- RTL verified after every UI change
- Hijri calendar: display only, no game logic impact

---

## 11. Technical Stack

| Layer | Package | Notes |
|---|---|---|
| Framework | flutter 3.x | RTL native, single codebase |
| Game engine | flame ^1.x | 2D loop, component system, Flame Effects |
| State (UI) | flutter_riverpod ^2.x + riverpod_generator | @riverpod codegen, auto-dispose |
| Navigation | go_router ^14.x | Type-safe routes, deep links |
| Immutable models | freezed ^2.x + json_serializable | State + Firestore models |
| Backend | firebase_core + cloud_firestore | Leaderboard, daily challenge |
| Auth | firebase_auth | Anonymous only for v1 |
| Analytics | firebase_analytics | Custom events from day 1 |
| Ads | google_mobile_ads | AdMob, interstitial + rewarded |
| IAP | in_app_purchase | Flutter official, iOS + Android |
| Audio | audioplayers ^6.x | SFX + ambient music |
| UI animations | flutter_animate ^4.x | Widget-layer only |
| Fonts | google_fonts ^6.x | Tajawal |
| Local storage | shared_preferences ^2.x | Score, settings, ad counter |
| Collections | collection ^1.x | firstWhereOrNull etc. |
| Linting | very_good_analysis ^6.x | Strict lint |

---

## 12. Analytics Events (Day 1 Required)

| Event | Parameters |
|---|---|
| `game_start` | theme_id, mode (infinite/daily) |
| `game_over` | score, pieces_placed, lines_cleared, duration_sec |
| `continue_tapped` | score_at_time |
| `ad_rewarded_complete` | ad_type (continue/hint) |
| `ad_interstitial_shown` | game_number |
| `iap_initiated` | product_id |
| `iap_complete` | product_id |
| `theme_unlocked` | theme_id, method (score/iap) |
| `daily_challenge_complete` | score, rank |
| `share_tapped` | score |

---

## 13. Store Submission

### Android
- Package name: `com.kalimaatnoor.blockblast`
- Target SDK: 34, Min SDK: 21
- Primary locale: ar-SA
- Category: Puzzle / Casual
- Content rating: Everyone

### iOS
- Bundle ID: `com.kalimaatnoor.blockblast`
- Min iOS: 14.0
- Primary locale: ar-SA
- Category: Games > Puzzle
- Age rating: 4+

### ASO Keywords (Arabic)
```
بلوك بلاست, العاب بازل, العاب اسلامية, لعبة الكتل,
العاب بدون نت, العاب رمضان, بازل عربي, العاب ذكاء
```

---

## 14. Launch Sequence

| Phase | Market | Goal |
|---|---|---|
| Soft launch | Saudi Arabia only | Fix crashes + first 200 reviews |
| GCC expansion | UAE, Kuwait, Qatar, Bahrain | 1K installs |
| Ramadan campaign | All GCC + themed update | 5K spike |
| North Africa | Egypt, Morocco | 10K cumulative |
| Diaspora | UK, US, FR, MY, ID | Global Arabic market |

---

## 15. Success Metrics — Month 1

| Metric | Target |
|---|---|
| Play Store installs | 1,000+ |
| Day 1 retention | ≥ 40% |
| Day 7 retention | ≥ 20% |
| Avg session length | ≥ 8 min |
| Crash-free sessions | ≥ 99% |
| Play Store rating | ≥ 4.2 ★ |
| Rewarded ad fill (GCC) | ≥ 80% |
| IAP conversion | ≥ 1.5% |

---

## 16. Out of Scope (v1)

Real-time multiplayer, cloud save, iPad layout, push notifications,
level editor, social login, in-game chat, blockchain, web version.
