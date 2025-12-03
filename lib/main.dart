import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'dart:developer';

import 'src/features/supabase_initializer.dart';
import 'src/features/auth/presentation/screens/login_screen.dart';
import 'src/features/auth/presentation/screens/auth_callback_screen.dart';
import 'src/features/auth/presentation/screens/splash_screen.dart';
import 'src/features/auth/registration_screen.dart';
import 'src/features/auth/presentation/screens/create_profile_screen.dart';
import 'src/features/home/presentation/screens/menu_screen.dart';
import 'src/features/home/presentation/screens/home_screen.dart';
import 'src/features/home/presentation/screens/bistrola57_screen.dart';
import 'src/features/home/presentation/screens/opiniones_screen.dart';
import 'src/features/home/presentation/screens/notificaciones_screen.dart';
import 'src/features/location_request_screen.dart';
import 'src/features/nearby_restaurants_screen.dart';
import 'src/features/reserva/reserva_page.dart';
import 'src/pages/reservation_confirmation_page.dart';
import 'src/pages/registration_confirmation_page.dart';
import 'src/features/auth/presentation/widgets/auth_guard.dart';
import 'src/features/distance_provider.dart'; // <-- MISSING IMPORT

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SittaraApp());
}

class SittaraApp extends StatefulWidget {
  const SittaraApp({super.key});

  @override
  State<SittaraApp> createState() => _SittaraAppState();
}

class _SittaraAppState extends State<SittaraApp> {
  late final Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      log("Initializing app...", name: "INIT");
      await dotenv.load(fileName: ".env");
      log("dotenv loaded", name: "INIT");
      await SupabaseInitializer.initialize();
      log("Supabase initialized", name: "INIT");

      // Listen to auth state changes and handle deep links
      _setupAuthListener();

      log("App initialization complete.", name: "INIT");
    } catch (e) {
      log("Error during app initialization: $e", name: "INIT");
      rethrow;
    }
  }

  void _setupAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        // When user signs in, redirect to home directly
        navigatorKey.currentState
            ?.pushNamedAndRemoveUntil('/home', (route) => false);
      } else if (event == AuthChangeEvent.signedOut) {
        // When user signs out, redirect to login
        navigatorKey.currentState
            ?.pushNamedAndRemoveUntil('/login', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          log("FutureBuilder: waiting", name: "INIT");
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          log("FutureBuilder: error ${snapshot.error}", name: "INIT");
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text(
                    'Error al inicializar la aplicación: ${snapshot.error}'),
              ),
            ),
          );
        }

        log("FutureBuilder: done — loading app", name: "INIT");

        return ChangeNotifierProvider(
          create: (context) {
            final apiKey = dotenv.env['ORS_API_KEY'];
            if (apiKey == null || apiKey.isEmpty) {
              throw Exception('ORS_API_KEY no se encuentra en el archivo .env');
            }
            return DistanceProvider(apiKey: apiKey);
          },
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Sittara',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color.fromARGB(255, 138, 158, 141),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            navigatorKey: navigatorKey,
            initialRoute: '/login',
            routes: {
              // Public routes
              '/splash': (_) => const SplashScreen(),
              '/login': (_) => const LoginScreen(),
              '/registration': (_) => const RegistrationScreen(),
              '/auth-callback': (_) => const AuthCallbackScreen(),

              // Protected routes
              '/create-profile': (_) =>
                  const AuthGuard(child: CreateProfileScreen()),
              '/registration-confirmation': (_) =>
                  const AuthGuard(child: RegistrationConfirmationPage()),
              '/home': (_) => const AuthGuard(child: HomeScreen()),
              '/menu': (_) => const AuthGuard(child: MenuScreen()),
              '/bistrola57': (_) => const AuthGuard(child: Bistrola57Screen()),
              '/opiniones': (_) => const AuthGuard(child: OpinionesScreen()),
              '/notificaciones': (_) =>
                  const AuthGuard(child: NotificacionesScreen()),
              '/location_request': (_) =>
                  const AuthGuard(child: LocationRequestScreen()),
              '/nearby_restaurants': (context) {
                final args = ModalRoute.of(context)?.settings.arguments;
                if (args is Position) {
                  return AuthGuard(
                      child: NearbyRestaurantsScreen(userLocation: args));
                }
                // It's better to redirect to a safe place or show an error in a Scaffold
                return const Scaffold(
                  body: Center(
                    child: Text('Error: Ubicación no proporcionada.'),
                  ),
                );
              },
              '/reserva': (context) {
                final args = ModalRoute.of(context)?.settings.arguments;
                final restaurantName =
                    args is Map ? args['restaurantName'] : null;
                return AuthGuard(
                    child: ReservaPage(restaurantName: restaurantName));
              },
              '/reservation-confirmation': (_) =>
                  const AuthGuard(child: ReservationConfirmationPage()),
            },
          ),
        );
      },
    );
  }
}
