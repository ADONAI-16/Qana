import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_themes.dart';
import 'theme/favorites_notifier.dart';
import 'theme/theme_notifier.dart';
import 'theme/user_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeNotifier = await ThemeNotifier.load();
  final userSession = await UserSession.load();
  final favoritesNotifier = await FavoritesNotifier.load();

  runApp(
    FavoritesScope(
      notifier: favoritesNotifier,
      child: UserSessionScope(
        session: userSession,
        child: ThemeNotifierScope(
          notifier: themeNotifier,
          child: FictionLibraryApp(themeNotifier: themeNotifier),
        ),
      ),
    ),
  );
}

class FictionLibraryApp extends StatelessWidget {
  final ThemeNotifier themeNotifier;

  const FictionLibraryApp({super.key, required this.themeNotifier});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fiction Library',
          theme: lightTheme, // used when mode == ThemeMode.light
          darkTheme: darkTheme, // used when mode == ThemeMode.dark
          themeMode: mode, // controlled by ThemeNotifier
          home: const WelcomeScreen(),
        );
      },
    );
  }
}
