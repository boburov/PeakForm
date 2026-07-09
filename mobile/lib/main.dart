import 'package:flutter/material.dart';

import 'models/auth_user.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PeakFormApp());
}

class PeakFormApp extends StatelessWidget {
  const PeakFormApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PeakForm',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _AuthGate(),
    );
  }
}

/// Ilova ochilganda saqlangan token bo'yicha avtomatik kirishni tekshiradi.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  final _auth = AuthService();
  late Future<AuthUser?> _future;

  @override
  void initState() {
    super.initState();
    _future = _auth.fetchMe();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUser?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user != null) {
          return user.onboardingCompleted
              ? DashboardScreen(user: user)
              : OnboardingScreen(user: user);
        }
        return const LoginScreen();
      },
    );
  }
}
