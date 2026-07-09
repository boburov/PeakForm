import 'package:flutter/material.dart';

import '../models/stats.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

/// Suv bo'limi — endi qo'lda kiritilmaydi. Kunlik me'yor AI tomonidan
/// avtomatik belgilanadi va shu yerda ko'rsatiladi.
class WaterScreen extends StatelessWidget {
  final TodayStats stats;
  const WaterScreen({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        foregroundColor: AppColors.black,
        title: const Text('Suv', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 34),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.waterBlue.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.water_drop_rounded,
                        color: AppColors.waterBlue, size: 48),
                  ),
                  const SizedBox(height: 18),
                  Text('${_fmt(stats.waterRecommendedMl)} ml',
                      style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black)),
                  Text('kunlik tavsiya etilgan suv',
                      style: TextStyle(color: AppColors.hint, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text('≈ ${(stats.waterRecommendedMl / 250).round()} stakan',
                      style: TextStyle(color: AppColors.waterBlue, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _aiNote(),
            const SizedBox(height: 18),
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.hint, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Bu miqdor bo\'yingiz, vazningiz, yoshingiz va bugungi '
                      'faolligingizga qarab avtomatik belgilanadi. Qo\'lda '
                      'kiritish talab qilinmaydi.',
                      style: TextStyle(
                          color: AppColors.hint, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiNote() {
    if (stats.aiNote.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.waterBlue.withValues(alpha: 0.14),
            AppColors.stepsGreen.withValues(alpha: 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.waterBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('AI maslahati',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                            fontSize: 14)),
                    const SizedBox(width: 6),
                    if (!stats.aiPowered)
                      Text('(formula)',
                          style:
                              TextStyle(color: AppColors.hint, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(stats.aiNote,
                    style: TextStyle(
                        color: AppColors.black, fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
