import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final AuthUser user;
  const OnboardingScreen({super.key, required this.user});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _auth = AuthService();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.user.heightCm != null) {
      _heightCtrl.text = widget.user.heightCm!.toStringAsFixed(0);
    }
    if (widget.user.weightKg != null) {
      _weightCtrl.text = widget.user.weightKg!.toStringAsFixed(0);
    }
    if (widget.user.age != null) _ageCtrl.text = widget.user.age!.toString();
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  double? get _height => double.tryParse(_heightCtrl.text.replaceAll(',', '.'));
  double? get _weight => double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
  int? get _age => int.tryParse(_ageCtrl.text);

  ({double value, String label, Color color})? get _bmi {
    final h = _height, w = _weight;
    if (h == null || w == null || h <= 0) return null;
    final m = h / 100;
    final v = w / (m * m);
    String label;
    Color color;
    if (v < 18.5) {
      label = 'Kam vazn';
      color = AppColors.waterBlue;
    } else if (v < 25) {
      label = 'Normal';
      color = AppColors.stepsGreen;
    } else if (v < 30) {
      label = 'Ortiqcha vazn';
      color = AppColors.sleepAmber;
    } else {
      label = 'Semizlik';
      color = AppColors.caloriesOrange;
    }
    return (value: v, label: label, color: color);
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _submit() async {
    final h = _height, w = _weight, a = _age;
    if (h == null || h < 80 || h > 250) {
      return _snack('Bo\'yni to\'g\'ri kiriting (80–250 sm)');
    }
    if (w == null || w < 20 || w > 400) {
      return _snack('Vaznni to\'g\'ri kiriting (20–400 kg)');
    }
    if (a == null || a < 5 || a > 120) {
      return _snack('Yoshni to\'g\'ri kiriting (5–120)');
    }

    setState(() => _loading = true);
    try {
      final updated =
          await _auth.updateProfile(heightCm: h, weightKg: w, age: a);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DashboardScreen(user: updated)),
      );
    } on AuthException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Kutilmagan xatolik');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _bmi;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Bir oz o\'zingiz\nhaqingizda',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bu ma\'lumotlar qadam, suv va uyqu me\'yorlarini shaxsan siz uchun hisoblashda kerak bo\'ladi.',
                style: TextStyle(color: AppColors.hint, fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 28),
              _field(
                controller: _heightCtrl,
                label: 'Bo\'yingiz',
                suffix: 'sm',
                icon: Icons.height_rounded,
              ),
              const SizedBox(height: 16),
              _field(
                controller: _weightCtrl,
                label: 'Vazningiz',
                suffix: 'kg',
                icon: Icons.monitor_weight_outlined,
              ),
              const SizedBox(height: 16),
              _field(
                controller: _ageCtrl,
                label: 'Yoshingiz',
                suffix: 'yosh',
                icon: Icons.cake_outlined,
                integer: true,
              ),
              const SizedBox(height: 24),
              _bmiCard(bmi),
              const SizedBox(height: 28),
              SizedBox(
                height: 58,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('Davom etish',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String suffix,
    required IconData icon,
    bool integer = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType:
          TextInputType.numberWithOptions(decimal: !integer, signed: false),
      onChanged: (_) => setState(() {}),
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.hint),
        prefixIcon: Icon(icon, color: AppColors.coral),
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFEAEAEA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.coral, width: 1.5),
        ),
      ),
    );
  }

  Widget _bmiCard(({double value, String label, Color color})? bmi) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tana massasi indeksi (BMI)',
                  style: TextStyle(color: AppColors.hint, fontSize: 13)),
              const SizedBox(height: 8),
              Text(
                bmi == null ? '—' : bmi.value.toStringAsFixed(1),
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black),
              ),
            ],
          ),
          const Spacer(),
          if (bmi != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: bmi.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                bmi.label,
                style: TextStyle(
                    color: bmi.color, fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }
}
