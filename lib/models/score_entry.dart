import 'package:flutter/foundation.dart';

@immutable
class ScoreEntry {
  const ScoreEntry({
    required this.userId,
    required this.displayName,
    required this.score,
    required this.timestamp,
    this.themeId,
  });

  final String userId;
  final String displayName;
  final int score;
  final DateTime timestamp;
  final String? themeId;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'displayName': displayName,
        'score': score,
        'timestamp': timestamp.toIso8601String(),
        if (themeId != null) 'themeId': themeId,
      };

  factory ScoreEntry.fromJson(Map<String, dynamic> json) {
    return ScoreEntry(
      userId: json['userId'] as String,
      displayName: json['displayName'] as String,
      score: json['score'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      themeId: json['themeId'] as String?,
    );
  }
}
