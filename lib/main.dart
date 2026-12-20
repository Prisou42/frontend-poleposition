

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:untitled/screens/settingsScreen.dart';
import 'package:untitled/screens/forgotPasswordScreen.dart';
import 'package:untitled/models/drivers.dart';
import 'package:untitled/screens/driverScreenStat.dart';
import 'package:untitled/screens/favorites_page.dart';
import 'package:untitled/screens/loginScreen.dart';
import 'package:untitled/screens/registerScreen.dart';
import 'package:untitled/screens/homeScreen.dart';
import 'package:untitled/screens/scheduleScreen.dart';
import 'package:untitled/screens/scheduleScreenDetails.dart';
import 'package:untitled/screens/standings1Screen.dart';
import 'package:untitled/screens/standingsScreen.dart';
import 'package:untitled/screens/teamScreenStat.dart';
import 'package:untitled/screens/favoritesSetupScreen.dart';
import 'package:untitled/screens/resetPasswordScreen.dart';
import 'package:untitled/services/notifcationService.dart';
import 'package:untitled/services/authState.dart';
import 'package:untitled/widgets/race_results_widget.dart';

import 'firebase_options.dart';

const Color poleBlack = Color(0xFF090909);
const Color poleSurface = Color(0xFF171717);
const Color poleRed = Color(0xFFE10600);
const Color poleWhite = Color(0xFFFFFFFF);
const Color poleGrey = Color(0xFFAAAAAA);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await NotificationService.initialize();

  tzdata.initializeTimeZones();

  await authState.initialize();

  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  refreshListenable: authState,

  redirect: (context, state) {
    if (authState.isLoading) {
      return null;
    }

    if (state.matchedLocation == '/forgot-password' ||
        state.matchedLocation == '/reset-password') {
      return null;
    }

    final loggedIn = authState.isAuthenticated;
    final setupCompleted = authState.favoritesSetupCompleted;

    final location = state.matchedLocation;

    final loggingIn = location == '/login';
    final registering = location == '/register';
    final settingUpFavorites = location == '/favorites-setup';

    if (!loggedIn) {
      if (loggingIn || registering) {
        return null;
      }

      return '/login';
    }

    if (!setupCompleted) {
      if (settingUpFavorites) {
        return null;
      }

      return '/favorites-setup';
    }

    if (loggingIn || registering || settingUpFavorites) {
      return '/';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),

    GoRoute(
      path: '/race-results/:season/:round',
      builder: (context, state) {
        final season = int.parse(
          state.pathParameters['season']!,
        );

        final round = int.parse(
          state.pathParameters['round']!,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Résultats des qualifications'),
          ),
          body: RaceResultsWidget(
            season: season,
            round: round,
          ),
        );
      },
    ),

    GoRoute(
      path: '/favorites-setup',
      builder: (context, state) =>
          const FavoritesSetupScreen(),
    ),

    GoRoute(
      path: '/drivers/:id/stats',
      builder: (context, state) => DriverCareerScreen(
        driverId: int.parse(state.pathParameters['id']!),
      ),
    ),

    GoRoute(
      path: '/teams/:id/historic-stats',
      builder: (context, state) => TeamCareerScreen(
        teamId: int.parse(state.pathParameters['id']!),
      ),
    ),

    GoRoute(
      path: '/forgot-password',
      builder: (context, state) =>
          const ForgotPasswordScreen(),
    ),

    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesPage(),
    ),

    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),

    GoRoute(
      path: '/races',
      builder: (context, state) => const RacesScreen(),
    ),

    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),

    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';

        return ResetPasswordScreen(token: token);
      },
    ),

    GoRoute(
      path: '/drivers-standings',
      builder: (context, state) =>
          const DriversStandingsScreen(),
    ),

    GoRoute(
      path: '/constructors-standings',
      builder: (context, state) =>
          const ConstructorsStandingsScreen(),
    ),

    GoRoute(
      path: '/races/:season/:round',
      builder: (context, state) {
        final season = int.parse(
          state.pathParameters['season']!,
        );

        final round = int.parse(
          state.pathParameters['round']!,
        );

        return RaceDetailsScreen(
          season: season,
          round: round,
        );
      },
    ),
  ],
);

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingLink,
      onError: (error) {
        debugPrint('APP LINK ERROR: $error');
      },
    );
  }

  void _handleIncomingLink(Uri uri) {
    debugPrint('APP LINK RECEIVED: $uri');

    if (uri.scheme != 'poleposition' ||
        uri.host != 'reset-password') {
      return;
    }

    final token = uri.queryParameters['token'];

    if (token == null || token.isEmpty) {
      debugPrint('RESET PASSWORD: Token manquant');
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final resetUri = Uri(
        path: '/reset-password',
        queryParameters: {
          'token': token,
        },
      );

      _router.go(resetUri.toString());
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PolePosition',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,

        scaffoldBackgroundColor: poleBlack,

        colorScheme: const ColorScheme.dark(
          primary: poleRed,
          onPrimary: poleWhite,
          secondary: poleRed,
          onSecondary: poleWhite,
          surface: poleSurface,
          onSurface: poleWhite,
          error: Color(0xFFFF453A),
          onError: poleWhite,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: poleBlack,
          foregroundColor: poleWhite,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: poleWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(
            color: poleWhite,
          ),
        ),

        cardTheme: CardThemeData(
          color: poleSurface,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: poleRed,
            foregroundColor: poleWhite,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: poleWhite,
            side: const BorderSide(
              color: poleRed,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: poleRed,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: poleSurface,
          hintStyle: const TextStyle(
            color: poleGrey,
          ),
          labelStyle: const TextStyle(
            color: poleGrey,
          ),
          prefixIconColor: poleGrey,
          suffixIconColor: poleGrey,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color(0xFF333333),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color(0xFF333333),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: poleRed,
              width: 1.5,
            ),
          ),
        ),

        dividerTheme: const DividerThemeData(
          color: Color(0xFF303030),
          thickness: 1,
        ),

        iconTheme: const IconThemeData(
          color: poleWhite,
        ),

        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: poleWhite),
          bodyMedium: TextStyle(color: poleWhite),
          bodySmall: TextStyle(color: poleGrey),
          titleLarge: TextStyle(
            color: poleWhite,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: poleWhite,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: poleWhite,
            fontWeight: FontWeight.w600,
          ),
        ),

        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: poleRed,
        ),

        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return poleRed;
            }
            return poleGrey;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return poleRed.withValues(alpha: 0.35);
            }
            return poleSurface;
          }),
        ),
      ),

      routerConfig: _router,
    );
  }
}

class SectionPlaceholder extends StatelessWidget {
  final String title;

  const SectionPlaceholder({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          '$title\nBientôt disponible',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
