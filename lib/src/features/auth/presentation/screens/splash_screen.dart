import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    // Wait for the widget to be fully built before navigating
    await Future.delayed(Duration.zero);

    if (!mounted) return; // Initial guard

    final session = Supabase.instance.client.auth.currentSession;

    if (session == null) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    // At this point, session is guaranteed non-null.
    // And if session is non-null, session.user is also guaranteed non-null.
    final User user = session.user; // 'user' here is of type User, not User?

    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('id')
          .eq('id', user.id) // user.id is valid
          .single();

      if (!mounted) return; // Guard before using context after await

      // If .single() returns a record, response is guaranteed non-null. Profile exists.
      Navigator.of(context).pushReplacementNamed('/home');
    } on PostgrestException catch (e) {
      if (!mounted) return; // Guard before using context after await

      if (e.code == 'PGRST116') {
        Navigator.of(context).pushReplacementNamed('/create-profile');
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (!mounted) return; // Guard before using context after await
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
