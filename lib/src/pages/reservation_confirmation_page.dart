import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math' hide log; // ocultamos log() de math
import 'dart:developer'; // usamos log() de developer

class ReservationConfirmationPage extends StatefulWidget {
  const ReservationConfirmationPage({super.key});

  @override
  State<ReservationConfirmationPage> createState() =>
      _ReservationConfirmationPageState();
}

class _ReservationConfirmationPageState
    extends State<ReservationConfirmationPage> {
  late ConfettiController _confettiController;
  // final EmailService _emailService = EmailService(); // Deshabilitado por ahora

  // Datos del usuario desde Supabase
  String _userName = 'Estimado Cliente'; // Mensaje genérico para reserva
  String _userEmail = ''; // No necesario para el mensaje de reserva
  bool _isLoading = true; // Para mostrar un indicador de carga si es necesario
  // DateTime? _createdAt; // No necesario para el mensaje de reserva

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();

    // No necesitamos cargar datos de usuario detallados para una confirmación de reserva
    // Solo mostramos un mensaje genérico
    _isLoading = false; // Ya no necesitamos cargar datos

    // _loadUserData(); // No es necesario para confirmación de reserva
    // _sendConfirmationEmail(); // No es necesario para confirmación de reserva (sería un email de registro)
  }

  /// Carga los datos del usuario desde Supabase (simplificado para reserva)
  /// Solo se mantiene si necesitamos algo como el nombre del usuario
  Future<void> _loadUserData() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user != null) {
        if (user.email != null) {
          _userEmail = user.email!;
          _userName = user.email!
              .split('@')[0]; // Usar parte del email como nombre predeterminado
        }

        // Intenta obtener el nombre completo del perfil si existe
        try {
          final profileResponse = await supabase
              .from('profiles')
              .select('full_name')
              .eq('id', user.id)
              .single();

          if (profileResponse['full_name'] != null) {
            _userName = profileResponse['full_name'] as String;
          }
        } catch (e) {
          log('Error al obtener el perfil para confirmación: $e');
        }
      }
    } catch (e) {
      log('Error al cargar datos del usuario para confirmación: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Envía el correo de confirmación al usuario (deshabilitado/modificado para reserva)
  /// Esta función estaba pensada para correos de registro. Si se quiere un email de reserva,
  /// se necesitaría una lógica diferente (pasar datos de la reserva, etc.).
  Future<void> _sendConfirmationEmail() async {
    // Implementar lógica de envío de email de confirmación de reserva si es necesario
    // Por ahora, no hace nada, para evitar enviar emails de registro por error.
    log('Envío de email de confirmación de reserva deshabilitado por ahora.');
  }

  // /// Formatea la fecha de creación del usuario (ya no es necesario)
  // String _formatDate(DateTime date) {
  //   final months = [
  //     'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  //     'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
  //   ];
  //   return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  // }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pinkColor = Color(0xffff0080);
    const textShadow = [
      Shadow(
        blurRadius: 10.0,
        color: Colors.black,
        offset: Offset(2.0, 2.0),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              minBlastForce: 20,
              maxBlastForce: 50,
              emissionFrequency: 0.05,
              numberOfParticles: 15,
              gravity: 0.1,
              colors: const [
                Colors.pink,
                Colors.white,
                Colors.pinkAccent,
              ],
            ),
          ),
          SafeArea(
            child: Center(
              child: _isLoading
                  ? const CircularProgressIndicator(
                      color: pinkColor,
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          const Text(
                            '🎉 ¡Reserva Confirmada! 🎉',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: pinkColor,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              shadows: textShadow,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Mostrar nombre completo personalizado del usuario (si se carga)
                          Text(
                            '¡Hola, $_userName!',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: pinkColor,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              shadows: textShadow,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Hiciste una reserva en Sittara 🥳🥳',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              shadows: textShadow,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Ya no se muestra el email o la fecha de registro aquí
                          const SizedBox(height: 40),
                          FractionallySizedBox(
                            widthFactor: 0.6,
                            child: Image.asset(
                              'assets/images/Sittararemove.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 50),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pinkColor,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 50, vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              elevation: 5,
                            ),
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/home', // Ir a la pantalla de inicio
                                (route) => false,
                              );
                            },
                            child: const Text(
                              'Ir a Inicio',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
