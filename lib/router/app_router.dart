import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:words_of_light_game/screens/game_screen.dart';
import 'package:words_of_light_game/screens/home_screen.dart';
import 'package:words_of_light_game/screens/leaderboard_screen.dart';
import 'package:words_of_light_game/screens/settings_screen.dart';
import 'package:words_of_light_game/screens/splash_screen.dart';
import 'package:words_of_light_game/screens/theme_store_screen.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppConstants.routeSplash,
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeHome,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: AppConstants.routeGame,
        builder: (_, __) => const GameScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLeaderboard,
        builder: (_, __) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: AppConstants.routeThemes,
        builder: (_, __) => const ThemeStoreScreen(),
      ),
      GoRoute(
        path: AppConstants.routeSettings,
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
}
