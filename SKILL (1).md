---
name: flutter-code-review
description: >
  Code review checklist for Flutter/Dart. Activate before committing any feature:
  checks widget architecture, state management, null safety, RTL support,
  performance, testing, and security. Use after writing new code to self-audit.
---

# Flutter Code Review Checklist — Block Blast Arabic

## Run Before Every Commit
```bash
dart format lib/ test/
flutter analyze        # must be zero warnings
flutter test           # must all pass
```

## Architecture
- [ ] Business logic NOT in widgets — in Riverpod Notifiers or pure functions
- [ ] Services injected via Riverpod — not created internally with `final x = SomeService()`
- [ ] Flame game logic (board_logic.dart) has zero Flame imports
- [ ] No circular dependencies between providers

## Dart Quality
- [ ] No `!` bang operator — use `?.`, `??`, or pattern matching
- [ ] No `dynamic` types — explicit type annotations everywhere
- [ ] No `print()` — use `dart:developer` `log()`
- [ ] No unused `async` — functions without `await` should not be `async`
- [ ] No mutable state exposed in public APIs — return unmodifiable views
- [ ] `final` for locals, `const` for compile-time values

## Widget Layer
- [ ] `build()` methods under 80 lines and pure (no async, no subscriptions)
- [ ] Widget decomposition uses classes, not `_build*()` methods
- [ ] `const` constructors used everywhere possible
- [ ] No `setState` — all state in Riverpod
- [ ] `context.mounted` checked after every `await`

## State
- [ ] No boolean flag soup — sealed classes for mutually exclusive states
- [ ] State objects immutable — `copyWith()` only, never mutate in place
- [ ] `==` and `hashCode` correct (via freezed or Equatable)
- [ ] Loading / success / error modeled as distinct sealed variants

## RTL / Arabic
- [ ] No hardcoded `TextDirection.ltr` anywhere
- [ ] All strings in `.arb` files — zero hardcoded Arabic/English in widgets
- [ ] Numbers for display pass through `toArabicNumerals()` when locale = Arabic
- [ ] UI tested in both RTL (ar) and LTR (en) modes
- [ ] No string concatenation of localized text — parameterized ICU messages

## Performance
- [ ] No sorting/filtering/mapping in `build()` — compute in provider
- [ ] `ListView.builder` for any list that could exceed 10 items
- [ ] Flame assets loaded in `onLoad()` — never in `render()` or `update()`
- [ ] No `Opacity` widget in animations — use `AnimatedOpacity` or Flame effects
- [ ] `RepaintBoundary` around Flame `GameWidget`

## Firebase
- [ ] Anonymous auth ensured before any Firestore write
- [ ] All Firestore calls wrapped in try/catch with graceful offline fallback
- [ ] No Firebase config keys in Dart source — in `google-services.json` only
- [ ] Security rules set: leaderboard readable publicly, writable only with auth

## Ads & IAP
- [ ] `remove_ads` purchase checked before every interstitial show
- [ ] Interstitial frequency cap enforced (every 2nd game over)
- [ ] Test ad unit IDs used in all non-production builds
- [ ] `restorePurchases()` implemented (Apple requirement)
- [ ] IAP gates cosmetics ONLY — never gameplay

## Security
- [ ] API keys NOT in Dart source — use `--dart-define` or `google-services.json`
- [ ] No secrets in git — `.gitignore` covers `google-services.json`, `*.keystore`
- [ ] User input validated before Firestore writes

## Testing
- [ ] `board_logic.dart` functions have unit tests for all edge cases
- [ ] New Riverpod notifier logic tested with `ProviderContainer`
- [ ] Widget tests exist for all overlays (GameOver, Pause, etc.)
- [ ] All tests pass in both `ar` and `en` locale
