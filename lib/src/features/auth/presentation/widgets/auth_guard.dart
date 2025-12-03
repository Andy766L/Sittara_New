import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A widget that acts as a guard for authenticated routes.
///
/// It checks for a valid user session with Supabase. If a session exists,
/// it displays the child widget. If not, it redirects the user to the
/// login screen after the current frame is built.
class AuthGuard extends StatelessWidget {
  final Widget child;

  const AuthGuard({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    // Get the current session from Supabase
    final session = Supabase.instance.client.auth.currentSession;

    // If there is no active session, redirect to the login page.
    if (session == null) {
      // We use addPostFrameCallback to ensure the navigation happens
      // after the build process is complete, preventing build errors.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (route) => false);
        }
      });

      // While redirecting, show a loading indicator.
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If a session exists, display the protected child widget.
    return child;
  }
}
