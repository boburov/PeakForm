import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_common.dart';
import 'dashboard_screen.dart';
import 'onboarding_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = AuthService();

  bool _obscure = true;
  bool _loading = false;

  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final c in [_fullNameCtrl, _usernameCtrl, _emailCtrl, _passwordCtrl]) {
      c.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canSubmit =>
      _fullNameCtrl.text.trim().isNotEmpty &&
      _usernameCtrl.text.trim().isNotEmpty &&
      _emailCtrl.text.trim().isNotEmpty &&
      _passwordCtrl.text.isNotEmpty;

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
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (username.length < 3) {
      _snack('Foydalanuvchi nomi kamida 3 ta belgi');
      return;
    }
    if (!email.contains('@')) {
      _snack('Email formati noto\'g\'ri');
      return;
    }
    if (password.length < 6) {
      _snack('Parol kamida 6 ta belgidan iborat bo\'lsin');
      return;
    }
    _runAuth(() => _auth.register(
          username: username,
          email: email,
          password: password,
        ));
  }

  void _googleSignIn() => _runAuth(() => _auth.loginWithGoogle());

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
      height: 200 + topInset,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Stack(
          children: [
            // Orqaga tugmasi
            Positioned(
              left: 8,
              top: 8,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.chevron_left, size: 24),
                label: const Text(
                  'Orqaga',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            // Logo + nom
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 30),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    AuthLogoBadge(size: 64),
                    SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'PeakForm',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Hisob yarating',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
            'PeakForm\'ga qo\'shiling',
            style: TextStyle(
              color: AppColors.black,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Fitnes sayohatingizni bugun boshlang',
            style: TextStyle(color: AppColors.hint, fontSize: 15),
          ),
          const SizedBox(height: 24),
          AuthGoogleButton(onPressed: _loading ? null : _googleSignIn),
          const SizedBox(height: 24),
          const AuthDivider(label: 'yoki email bilan'),
          const SizedBox(height: 24),
          TextField(
            controller: _fullNameCtrl,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: authFieldDecoration(
              hint: 'To\'liq ism',
              icon: Icons.person_outline,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _usernameCtrl,
            textInputAction: TextInputAction.next,
            decoration: authFieldDecoration(
              hint: 'Foydalanuvchi nomi',
              icon: Icons.alternate_email,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: authFieldDecoration(
              hint: 'Email',
              icon: Icons.mail_outline,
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
          const SizedBox(height: 22),
          AuthPrimaryButton(
            label: 'Hisob yaratish',
            enabled: _canSubmit,
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          _termsText(),
          const SizedBox(height: 20),
          _loginLink(),
        ],
      ),
    );
  }

  Widget _termsText() {
    return Center(
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          text: 'Ro\'yxatdan o\'tish orqali siz ',
          style: const TextStyle(color: AppColors.hint, fontSize: 13),
          children: const [
            TextSpan(
              text: 'Foydalanish shartlari',
              style: TextStyle(
                color: AppColors.headerTop,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: ' va '),
            TextSpan(
              text: 'Maxfiylik siyosati',
              style: TextStyle(
                color: AppColors.headerTop,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: 'ga rozilik bildirasiz'),
          ],
        ),
      ),
    );
  }

  Widget _loginLink() {
    return Center(
      child: GestureDetector(
        onTap: _loading ? null : () => Navigator.of(context).maybePop(),
        child: Text.rich(
          TextSpan(
            text: 'Hisobingiz bormi? ',
            style: const TextStyle(color: AppColors.hint, fontSize: 15),
            children: const [
              TextSpan(
                text: 'Kirish',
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
