
import 'package:untitled/screens/settingsScreen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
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
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:untitled/services/notificationService.dart';
import 'package:untitled/services/authState.dart';
import 'package:untitled/widgets/race_results_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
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
    // Attendre la vérification de l'authentification
    if (authState.isLoading) {
      return null;
    }

    // Autoriser les écrans de récupération sans connexion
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

    // Utilisateur non connecté
    if (!loggedIn) {
      if (loggingIn || registering) {
        return null;
      }

      return '/login';
    }

    // Utilisateur connecté mais configuration non terminée
    if (!setupCompleted) {
      if (settingUpFavorites) {
        return null;
      }

      return '/favorites-setup';
    }

    // Utilisateur connecté et configuration terminée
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

    // Écouter les liens entrants, y compris au démarrage
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingLink,
      onError: (error) {
        debugPrint('APP LINK ERROR: $error');
      },
    );
  }

  void _handleIncomingLink(Uri uri) {
    debugPrint('APP LINK RECEIVED: $uri');

    // Vérifier qu'il s'agit du lien de réinitialisation
    if (uri.scheme != 'poleposition' ||
        uri.host != 'reset-password') {
      return;
    }

    final token = uri.queryParameters['token'];

    if (token == null || token.isEmpty) {
      debugPrint('RESET PASSWORD: Token manquant');
      return;
    }

    // Ouvrir l'écran de réinitialisation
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
        ),
        useMaterial3: true,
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
