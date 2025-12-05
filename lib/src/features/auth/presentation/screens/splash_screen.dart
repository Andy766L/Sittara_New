import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_24/src/shared/theme/app_theme.dart'; // Importa el nuevo tema

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _animationController.forward();

    _redirect();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _redirect() async {
    // Espera un poco para que la animación sea visible y la inicialización de la app termine
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final session = Supabase.instance.client.auth.currentSession;
    final user = session?.user;

    if (user == null) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    try {
      // Verifica si el perfil existe
      final response = await Supabase.instance.client
          .from('profiles')
          .select('id')
          .eq('id', user.id)
          .single();

      if (!mounted) return;

      // Si .single() no lanza excepción, el perfil existe
      Navigator.of(context).pushReplacementNamed('/home');

    } on PostgrestException catch (e) {
      if (!mounted) return;

      if (e.code == 'PGRST116') { // "Not a single row" - El perfil no existe
        Navigator.of(context).pushReplacementNamed('/create-profile');
      } else {
        // Otro error de base de datos, mejor ir a login
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (!mounted) return;
      // Cualquier otro error, ir a login por seguridad
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: _fadeAnimation,
              child: Image.asset(
                'assets/images/Sittara.png', // Asegúrate que esta ruta es correcta
                width: 200,
              ),
            ),
            const SizedBox(height: 40),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lightTheme.colorScheme.primary),
            ),
             const SizedBox(height: 20),
            Text(
              'Preparando una experiencia única...',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary.withOpacity(0.8),
              )
            ),
          ],
        ),
      ),
    );
  }
}