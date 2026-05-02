import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words_of_light_game/widgets/score_display.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('ar')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('ScoreDisplay renders score 0 in Arabic-Indic when ar', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const ScoreDisplay()));
    await tester.pump();
    // Initial score is 0 → '٠' in Arabic-Indic.
    expect(find.text('٠'), findsWidgets);
  });

  testWidgets('ScoreDisplay renders Western 0 when en locale', (tester) async {
    await tester.pumpWidget(
      _wrap(const ScoreDisplay(), locale: const Locale('en')),
    );
    await tester.pump();
    expect(find.text('0'), findsWidgets);
  });
}
