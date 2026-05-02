import 'dart:math';

import 'package:words_of_light_game/utils/logger.dart';

/// Daily challenge stub.
///
/// PRD §9: same seeded board worldwide, resets midnight UTC+3 (Riyadh).
/// To wire real Firestore-backed seeds:
///   1. Add `cloud_firestore` (see `LeaderboardService` for setup notes).
///   2. Read `daily/{yyyy-MM-dd}` document and parse `seed` field.
///   3. Server cron (Cloud Function) writes a fresh seed each midnight UTC+3.
///   4. Replace the local fallback below with the Firestore read.
///
/// Until then we derive a deterministic seed from the date so the game still
/// has a daily mode that's consistent within one device on a given day.
class DailyChallengeService {
  DailyChallengeService();

  /// Returns a deterministic seed for the given UTC+3 date.
  int seedFor(DateTime now) {
    final riyadh = now.toUtc().add(const Duration(hours: 3));
    final yyyymmdd = riyadh.year * 10000 + riyadh.month * 100 + riyadh.day;
    return yyyymmdd;
  }

  Random rngFor(DateTime now) => Random(seedFor(now));

  Future<int> fetchTodaysSeed() async {
    logMessage(
      'fetchTodaysSeed (stub — using local date)',
      name: 'DailyChallengeService',
    );
    return seedFor(DateTime.now());
  }
}
