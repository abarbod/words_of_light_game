import 'package:words_of_light_game/models/score_entry.dart';
import 'package:words_of_light_game/utils/logger.dart';

/// Firestore leaderboard stub.
///
/// To wire to real Firestore:
///   1. Add `firebase_core: ^3.x`, `cloud_firestore: ^5.x`, `firebase_auth: ^5.x`
///   2. Run `flutterfire configure` to generate `firebase_options.dart`
///   3. Enable Anonymous Auth in Firebase Console → Authentication
///   4. Apply security rules:
///      ```
///      match /scores/{doc} { allow read; allow write: if request.auth != null; }
///      ```
///   5. Replace `submitScore`/`getTopScores` bodies with `FirebaseFirestore`
///      collection reads/writes.
///
/// Until then, this service is local-only — submitScore is a no-op and
/// getTopScores returns an empty list. Local high score persistence is
/// handled by `HighScoreNotifier` independently.
class LeaderboardService {
  LeaderboardService();

  Future<void> submitScore(ScoreEntry entry) async {
    logMessage(
      'submitScore (stub): ${entry.score}',
      name: 'LeaderboardService',
    );
    // TODO(firestore): FirebaseFirestore.instance.collection('scores').add(...);
  }

  Future<List<ScoreEntry>> getTopScores({int limit = 50}) async {
    logMessage('getTopScores (stub) — returning empty',
        name: 'LeaderboardService');
    return const [];
  }
}
