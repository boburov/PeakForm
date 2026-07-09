import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_common.dart';
import 'dashboard_screen.dart';
import 'onboarding_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();

  bool _obscure = true;
  bool _loading = false;

  final _loginCtrl = TextEditingController(); // email yoki username
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loginCtrl.addListener(_onChanged);
    _passwordCtrl.addListener(_onChanged);
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canSubmit =>
      _loginCtrl.text.trim().isNotEmpty && _passwordCtrl.text.isNotEmpty;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _onSuccess(AuthUser user) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => user.onboardingCompleted
            ? DashboardScreen(user: user)
            : OnboardingScreen(user: user),
      ),
    );
  }

  Future<void> _runAuth(Future<AuthResult> Function() action) async {
    setState(() => _loading = true);
    try {
      final result = await action();
      _onSuccess(result.user);
    } on AuthException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Kutilmagan xatolik yuz berdi');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit() {
    final login = _loginCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (login.isEmpty) {
      _snack('Email yoki foydalanuvchi nomini kiriting');
      return;
    }
    if (password.length < 6) {
      _snack('Parol kamida 6 ta belgidan iborat bo\'lsin');
      return;
    }
    _runAuth(() => _auth.login(login: login, password: password));
  }

  void _googleSignIn() => _runAuth(() => _auth.loginWithGoogle());

  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(topInset),
              _form(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Yuqoridagi to'q sariq sarlavha ──────────────────────────
  Widget _header(double topInset) {
    return AuthHeader(
      height: 250 + topInset,
      child: Padding(
        padding: EdgeInsets.only(top: topInset + 24, bottom: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            AuthLogoBadge(),
            SizedBox(height: 14),
            Text(
              'PeakForm',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Shaxsiy fitnes hamrohingiz',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Oq forma qismi ──────────────────────────────────────────
  Widget _form() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Xush kelibsiz',
            style: TextStyle(
              color: AppColors.black,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sayohatingizni davom ettirish uchun kiring',
            style: TextStyle(color: AppColors.hint, fontSize: 15),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _loginCtrl,
            textInputAction: TextInputAction.next,
            decoration: authFieldDecoration(
              hint: 'Foydalanuvchi nomi yoki email',
              icon: Icons.alternate_email,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: authFieldDecoration(
              hint: 'Parol',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.hint,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {},
              child: const Text(
                'Parolni unutdingizmi?',
                style: TextStyle(
                  color: AppColors.headerTop,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(
            label: 'Kirish',
            enabled: _canSubmit,
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 24),
          const AuthDivider(label: 'yoki davom eting'),
          const SizedBox(height: 24),
          AuthGoogleButton(onPressed: _loading ? null : _googleSignIn),
          const SizedBox(height: 24),
          _registerLink(),
        ],
      ),
    );
  }

  Widget _registerLink() {
    return Center(
      child: GestureDetector(
        onTap: _loading ? null : _goToRegister,
        child: Text.rich(
          TextSpan(
            text: 'Hisobingiz yo\'qmi? ',
            style: const TextStyle(color: AppColors.hint, fontSize: 15),
            children: const [
              TextSpan(
                text: 'Ro\'yxatdan o\'tish',
                style: TextStyle(
                  color: AppColors.headerTop,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
