import 'package:flutter/material.dart';

/// This screen is a fallback for the authentication flow.
/// In the modern PKCE flow, Supabase handles the session automatically
/// and the onAuthStateChange listener in main.dart will navigate to the
/// correct screen. This screen is kept as a safeguard in case of
/// redirection from older email links.
class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  @override
  void initState() {
    super.initState();
    // After the authentication is processed by the Supabase client,
    // the auth listener in main.dart will handle navigation.
    // If somehow we land here, we can try to manually trigger a splash screen check.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/splash', (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Finalizando inicio de sesión...'),
          ],
        ),
      ),
    );
  }
}
