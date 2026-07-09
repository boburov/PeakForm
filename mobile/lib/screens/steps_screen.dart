import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../models/stats.dart';
import '../services/pedometer_service.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

class StepsScreen extends StatefulWidget {
  final AuthUser user;
  final TodayStats initial;
  const StepsScreen({super.key, required this.user, required this.initial});

  @override
  State<StepsScreen> createState() => _StepsScreenState();
}

enum _SensorState { off, active, unavailable, denied }

class _StepsScreenState extends State<StepsScreen> {
  final _stats = StatsService();
  final _ped = PedometerService();

  late TodayStats _t = widget.initial;
  int? _sensorSteps;
  _SensorState _sensor = _SensorState.off;
  bool _busy = false;

  @override
  void dispose() {
    _ped.dispose();
    super.dispose();
  }

  Future<void> _enableSensor() async {
    final granted = await _ped.requestPermission();
    if (!granted) {
      setState(() => _sensor = _SensorState.denied);
      return;
    }
    _ped.dailySteps.listen((steps) {
      if (!mounted) return;
      setState(() {
        _sensorSteps = steps;
        _sensor = _SensorState.active;
      });
    });
    await _ped.start(onError: (_) {
      if (mounted) setState(() => _sensor = _SensorState.unavailable);
    });
    if (mounted && _sensor == _SensorState.off) {
      setState(() => _sensor = _SensorState.active);
    }
  }

  Future<void> _apply(Future<TodayStats> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await action();
      if (mounted) setState(() => _t = updated);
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
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        foregroundColor: AppColors.black,
        title:
            const Text('Qadamlar', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  const Icon(Icons.directions_walk_rounded,
                      color: AppColors.stepsGreen, size: 40),
                  const SizedBox(height: 10),
                  Text(_fmt(_t.steps),
                      style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black)),
                  Text('bugungi qadamlar',
                      style: TextStyle(color: AppColors.hint)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _stat('${_t.km.toStringAsFixed(2)} km', 'masofa'),
                      Container(width: 1, height: 34, color: const Color(0xFFEDEDED)),
                      _stat('${_fmt(_t.calories)} kkal', 'kaloriya'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sensorCard(),
            const SizedBox(height: 20),
            const Text('Qo\'lda qo\'shish',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              children: [
                _addBtn(500),
                const SizedBox(width: 12),
                _addBtn(1000),
                const SizedBox(width: 12),
                _addBtn(2000),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _customAdd,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Color(0xFFE0E0E0)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.edit_outlined,
                  color: AppColors.black, size: 18),
              label: const Text('Boshqa miqdor',
                  style: TextStyle(color: AppColors.black)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.black)),
        Text(label, style: TextStyle(color: AppColors.hint, fontSize: 13)),
      ],
    );
  }

  Widget _sensorCard() {
    String text;
    IconData icon;
    Color color;
    switch (_sensor) {
      case _SensorState.active:
        text = _sensorSteps == null
            ? 'Sensor yoqildi. Qadamlar kutilmoqda…'
            : 'Sensor: ${_fmt(_sensorSteps!)} qadam (kun boshidan)';
        icon = Icons.sensors_rounded;
        color = AppColors.stepsGreen;
        break;
      case _SensorState.unavailable:
        text = 'Bu qurilmada qadam sensori mavjud emas (emulyator).';
        icon = Icons.sensors_off_rounded;
        color = AppColors.hint;
        break;
      case _SensorState.denied:
        text = 'Ruxsat berilmadi. Sozlamalardan ruxsat bering.';
        icon = Icons.lock_outline_rounded;
        color = AppColors.caloriesOrange;
        break;
      case _SensorState.off:
        text = 'Qadamlarni avtomatik sanash uchun sensorni yoqing.';
        icon = Icons.sensors_rounded;
        color = AppColors.hint;
        break;
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text,
                    style: TextStyle(color: AppColors.black, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_sensor == _SensorState.active && _sensorSteps != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _busy
                    ? null
                    : () => _apply(
                        () => _stats.addSteps(_sensorSteps!, mode: 'set')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepsGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Sensordan sinxronlash',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            )
          else if (_sensor == _SensorState.off ||
              _sensor == _SensorState.denied)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _enableSensor,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppColors.stepsGreen),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Sensorni yoqish',
                    style: TextStyle(
                        color: AppColors.stepsGreen,
                        fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _addBtn(int steps) {
    return Expanded(
      child: ElevatedButton(
        onPressed:
            _busy ? null : () => _apply(() => _stats.addSteps(steps, mode: 'add')),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.stepsGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text('+${_fmt(steps)}',
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _customAdd() async {
    final ctrl = TextEditingController();
    final steps = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Qadamlar soni'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'masalan: 1500'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Bekor')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.stepsGreen),
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(ctrl.text.trim())),
            child: const Text('Qo\'shish'),
          ),
        ],
      ),
    );
    if (steps != null && steps > 0) {
      _apply(() => _stats.addSteps(steps, mode: 'add'));
    }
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
