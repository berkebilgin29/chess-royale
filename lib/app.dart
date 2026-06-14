import 'package:flutter/material.dart';
import 'theme/chess2_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/main_menu_screen.dart';
import 'screens/matchmaking_screen.dart';
import 'screens/draft_screen.dart';
import 'screens/placement_screen.dart';
import 'screens/battle_screen.dart';
import 'screens/result_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/arena_screen.dart';

/// Root application widget for chess2.
class Chess2App extends StatelessWidget {
  const Chess2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'chess2',
      debugShowCheckedModeBanner: false,
      theme: Chess2Theme.materialTheme,
      initialRoute: '/',
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments as Map<String, dynamic>? ?? {};
    Widget page;

    switch (settings.name) {
      case '/':
        page = const SplashScreen();
        break;
      case '/main_menu':
        page = const MainMenuScreen();
        break;
      case '/matchmaking':
        page = MatchmakingScreen(args: args.isNotEmpty ? args : null);
        break;
      case '/draft':
        page = DraftScreen(args: args.isNotEmpty ? args : null);
        break;
      case '/placement':
        page = PlacementScreen(args: args);
        break;
      case '/battle':
        page = BattleScreen(args: args);
        break;
      case '/result':
        page = ResultScreen(args: args);
        break;
      case '/profile':
        page = const ProfileScreen();
        break;
      case '/how_to_play':
        page = const HowToPlayScreen();
        break;
      case '/settings':
        page = const SettingsScreen();
        break;
      case '/arena':
        page = const ArenaScreen();
        break;
      default:
        page = const SplashScreen();
    }

    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: Chess2Theme.animNormal,
    );
  }
}
