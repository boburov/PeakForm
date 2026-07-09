import 'package:flutter/material.dart';

import '../models/stats.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

class SleepScreen extends StatefulWidget {
  final TodayStats initial;
  const SleepScreen({super.key, required this.initial});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  final _stats = StatsService();
  late TodayStats _t = widget.initial;
  late double _hours =
      (widget.initial.sleepMinutes ?? widget.initial.sleepGoal.targetMinutes) /
          60;
  bool _busy = false;

  bool get _inRange {
    final m = (_hours * 60).round();
    return m >= _t.sleepGoal.minMinutes && m <= _t.sleepGoal.maxMinutes;
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await _stats.setSleep((_hours * 60).round());
      if (mounted) {
        setState(() => _t = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uyqu saqlandi')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xatolik yuz berdi')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = _t.sleepGoal;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        foregroundColor: AppColors.black,
        title: const Text('Uyqu', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Shaxsiy tavsiya (yoshga qarab)
            AppCard(
              color: AppColors.sleepAmber.withValues(alpha: 0.12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.sleepAmber,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.nightlight_round,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Siz uchun tavsiya',
                            style: TextStyle(
                                color: AppColors.hint, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text('${g.rangeLabel} · ${g.label}',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.black)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
              child: Column(
                children: [
                  Text('Bugungi uyqu',
                      style: TextStyle(color: AppColors.hint)),
                  const SizedBox(height: 8),
                  Text(
                    '${_hours.toStringAsFixed(2)} soat',
                    style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (_inRange ? AppColors.stepsGreen : AppColors.caloriesOrange)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _inRange ? 'Me\'yorda ✓' : 'Me\'yordan tashqarida',
                      style: TextStyle(
                        color: _inRange
                            ? AppColors.stepsGreen
                            : AppColors.caloriesOrange,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.sleepAmber,
                      thumbColor: AppColors.sleepAmber,
                      overlayColor: AppColors.sleepAmber.withValues(alpha: 0.15),
                      inactiveTrackColor: const Color(0xFFEDEDED),
                    ),
                    child: Slider(
                      value: _hours.clamp(3, 12),
                      min: 3,
                      max: 12,
                      divisions: 36,
                      label: '${_hours.toStringAsFixed(2)} soat',
                      onChanged: (v) => setState(() => _hours = v),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('3 soat',
                          style: TextStyle(color: AppColors.hint, fontSize: 12)),
                      Text('12 soat',
                          style: TextStyle(color: AppColors.hint, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _busy ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.black,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Text('Saqlash',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
