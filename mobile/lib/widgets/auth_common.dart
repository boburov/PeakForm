import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'google_logo.dart';

/// Header pastki chetini o'rtada pastga bo'rtib turadigan egri chiziq bilan kesadi.
class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 36)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 8,
        size.width,
        size.height - 36,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Coral/to'q sariq gradientli header konteyneri (egri pastki chet bilan).
class AuthHeader extends StatelessWidget {
  final double height;
  final Widget child;
  const AuthHeader({super.key, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: HeaderClipper(),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.headerTop, AppColors.headerBottom],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Header ichidagi logo "belgisi" — yumaloq kvadrat ichida Flutter logotipi.
class AuthLogoBadge extends StatelessWidget {
  final double size;
  const AuthLogoBadge({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Center(child: FlutterLogo(size: size * 0.56)),
    );
  }
}

/// Auth maydonlari uchun umumiy dekoratsiya (oq fon, ochiq chegara, prefiks ikonka).
InputDecoration authFieldDecoration({
  required String hint,
  required IconData icon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: AppColors.hint,
      fontSize: 15,
      fontWeight: FontWeight.w500,
    ),
    prefixIcon: Icon(icon, color: AppColors.hint, size: 22),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
    border: border(AppColors.fieldBorder),
    enabledBorder: border(AppColors.fieldBorder),
    focusedBorder: border(AppColors.headerTop, 1.6),
  );
}

/// Asosiy (gradientli) tugma. Faol bo'lmaganda kulrang bo'ladi.
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading;
    return SizedBox(
      height: 58,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: active ? onPressed : null,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: active
                  ? const LinearGradient(
                      colors: [AppColors.headerTop, AppColors.headerBottom],
                    )
                  : null,
              color: active ? null : const Color(0xFFDDDDDD),
            ),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward,
                            color: Colors.white, size: 20),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Google bilan davom etish" tugmasi.
class AuthGoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const AuthGoogleButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.fieldBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GoogleLogo(size: 22),
            SizedBox(width: 12),
            Text(
              'Google bilan davom etish',
              style: TextStyle(
                color: AppColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "yoki ..." ajratuvchi chiziq.
class AuthDivider extends StatelessWidget {
  final String label;
  const AuthDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.fieldBorder, thickness: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: const TextStyle(color: AppColors.hint, fontSize: 14),
          ),
        ),
        const Expanded(
          child: Divider(color: AppColors.fieldBorder, thickness: 1),
        ),
      ],
    );
  }
}
