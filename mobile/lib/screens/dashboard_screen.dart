import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/auth_user.dart';
import '../models/stats.dart';
import '../services/auth_service.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/charts.dart';
import 'login_screen.dart';
import 'sleep_screen.dart';
import 'steps_screen.dart';
import 'water_screen.dart';

class DashboardScreen extends StatefulWidget {
  final AuthUser user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _stats = StatsService();
  int _navIndex = 0;

  TodayStats? _today;
  List<DayStat> _week = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _today == null;
      _error = null;
    });
    try {
      final results = await Future.wait([_stats.today(), _stats.week()]);
      if (!mounted) return;
      setState(() {
        _today = results[0] as TodayStats;
        _week = results[1] as List<DayStat>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Ma\'lumotni yuklab bo\'lmadi. Server ishlayotganini tekshiring.';
      });
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    _load();
  }

  String get _firstName {
    final u = widget.user.username;
    if (u.isEmpty) return 'Foydalanuvchi';
    return u[0].toUpperCase() + u.substring(1);
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgBottom],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: RefreshIndicator(
                onRefresh: _load,
                color: AppColors.orange,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(),
                      const SizedBox(height: 20),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.only(top: 120),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_error != null)
                        _errorBox()
                      else
                        ..._content(),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: _bottomNav(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorBox() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.hint),
          const SizedBox(height: 12),
          Text(_error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.hint)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _load,
            style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
            child: const Text('Qayta urinish'),
          ),
        ],
      ),
    );
  }

  List<Widget> _content() {
    final t = _today!;
    return [
      _dateSelector(),
      const SizedBox(height: 18),
      _stepsCard(t),
      const SizedBox(height: 16),
      _metricsRowOne(t),
      const SizedBox(height: 16),
      _metricsRowTwo(t),
      const SizedBox(height: 24),
      _quickLogHeader(),
      const SizedBox(height: 14),
      _quickLogCards(),
    ];
  }

  // ── Header ───────────────────────────────────────────────────
  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Xayrli tong,',
                  style: TextStyle(color: AppColors.hint, fontSize: 15)),
              const SizedBox(height: 2),
              Text('$_firstName 👋',
                  style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 26,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        _circleButton(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  size: 24, color: AppColors.black),
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: _logout,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppShadows.soft,
              gradient: const LinearGradient(
                colors: [Color(0xFF5B6DA8), Color(0xFF2B2F45)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: widget.user.avatarUrl != null
                ? ClipOval(
                    child: Image.network(widget.user.avatarUrl!,
                        width: 48, height: 48, fit: BoxFit.cover),
                  )
                : Text(_firstName[0],
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
          ),
        ),
      ],
    );
  }

  Widget _circleButton({required Widget child}) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: AppShadows.soft,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  // ── Sana tanlagich (bezak) ──────────────────────────────────
  Widget _dateSelector() {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return d;
    });
    const names = ['Yak', 'Dush', 'Sesh', 'Chor', 'Pay', 'Jum', 'Shan'];
    return SizedBox(
      height: 78,
      child: Row(
        children: List.generate(days.length, (i) {
          final d = days[i];
          final selected = i == days.length - 1; // bugun
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == days.length - 1 ? 0 : 8),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? AppColors.orange : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(names[d.weekday % 7],
                        style: TextStyle(
                            fontSize: 11,
                            color:
                                selected ? Colors.white70 : AppColors.hint)),
                    const SizedBox(height: 4),
                    Text('${d.day}',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppColors.black)),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Qadamlar kartasi ────────────────────────────────────────
  Widget _stepsCard(TodayStats t) {
    return AppCard(
      onTap: () => _open(StepsScreen(user: widget.user, initial: t)),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_walk_rounded,
                  color: AppColors.stepsGreen, size: 22),
              const SizedBox(width: 6),
              const Text('Qadamlar',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, color: AppColors.hint),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(_fmt(t.steps),
                  style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black)),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('qadam',
                    style: TextStyle(color: AppColors.hint, fontSize: 14)),
              ),
              const SizedBox(width: 16),
              Text(t.km.toStringAsFixed(2),
                  style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black)),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('km',
                    style: TextStyle(color: AppColors.hint, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _stepsChart(),
        ],
      ),
    );
  }

  Widget _stepsChart() {
    if (_week.isEmpty) return const SizedBox(height: 92);
    final maxSteps = _week
        .map((e) => e.steps)
        .fold<int>(1, (p, e) => e > p ? e : p);
    const maxBarH = 58.0;

    return LayoutBuilder(
      builder: (context, c) {
        final n = _week.length;
        final slot = c.maxWidth / n;
        final activeIndex = _week.indexWhere((e) => e.isToday);
        final activeSteps =
            activeIndex >= 0 ? _week[activeIndex].steps : 0;
        const pillW = 62.0;
        final centerX = slot * ((activeIndex < 0 ? n - 1 : activeIndex) + 0.5);
        final pillLeft =
            (centerX - pillW / 2).clamp(0.0, c.maxWidth - pillW);

        return Column(
          children: [
            SizedBox(
              height: maxBarH + 34,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(
                      height: maxBarH,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(n, (i) {
                          final e = _week[i];
                          final h = maxSteps <= 0
                              ? 0.0
                              : (e.steps / maxSteps) * maxBarH;
                          return Expanded(
                            child: Center(
                              child: h <= 1
                                  ? const SizedBox.shrink()
                                  : Container(
                                      width: 18,
                                      height: h,
                                      decoration: BoxDecoration(
                                        color: e.isToday
                                            ? AppColors.stepsBarActive
                                            : AppColors.stepsBarLight,
                                        borderRadius:
                                            BorderRadius.circular(7),
                                      ),
                                    ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  if (activeSteps > 0)
                    Positioned(
                      left: pillLeft,
                      top: 0,
                      child: Container(
                        width: pillW,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(_fmt(activeSteps),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: _week
                  .map((e) => Expanded(
                        child: Center(
                          child: Text(e.label,
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    e.isToday ? AppColors.black : AppColors.hint,
                                fontWeight: e.isToday
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              )),
                        ),
                      ))
                  .toList(),
            ),
          ],
        );
      },
    );
  }

  // ── Metrik kartalar ─────────────────────────────────────────
  Widget _metricsRowOne(TodayStats t) {
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.caloriesOrange,
            title: 'Kaloriya',
            value: _fmt(t.calories),
            unit: 'kkal',
            visual: ArcGauge(
              progress: (t.calories / 3000).clamp(0, 1).toDouble(),
              color: AppColors.caloriesOrange,
              trackColor: AppColors.caloriesTrack,
              rotationDeg: 45,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _metricCard(
            onTap: () => _open(WaterScreen(stats: t)),
            icon: Icons.water_drop_rounded,
            iconColor: AppColors.waterBlue,
            title: 'Suv',
            value: _fmt(t.waterRecommendedMl),
            unit: 'ml / kun',
            visual: ArcGauge(
              progress: (t.waterRecommendedMl / 4000).clamp(0, 1).toDouble(),
              color: AppColors.waterBlue,
              trackColor: AppColors.waterTrack,
              rotationDeg: -45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricsRowTwo(TodayStats t) {
    final bmi = widget.user.bmi;
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            onTap: () => _open(SleepScreen(initial: t)),
            icon: Icons.nightlight_round,
            iconColor: AppColors.sleepAmber,
            title: 'Uyqu',
            value: t.sleepHoursLabel,
            unit: 'soat',
            visual: const SleepBars(),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _metricCard(
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.weightGreen,
            title: 'Vazn',
            value: widget.user.weightKg?.toStringAsFixed(0) ?? '—',
            unit: bmi != null ? 'BMI ${bmi.value.toStringAsFixed(1)}' : 'kg',
            visual: const WeightLine(),
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String unit,
    required Widget visual,
    VoidCallback? onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black)),
                    const SizedBox(height: 2),
                    Text(unit,
                        style: TextStyle(color: AppColors.hint, fontSize: 12)),
                  ],
                ),
              ),
              SizedBox(height: 52, child: Center(child: visual)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Quick Log ───────────────────────────────────────────────
  Widget _quickLogHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Tezkor yozuv',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.black)),
        Text('Barchasi',
            style: TextStyle(
                color: AppColors.orange,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _quickLogCards() {
    final t = _today;
    final items = <(IconData, Color, String, VoidCallback?)>[
      (
        Icons.water_drop_rounded,
        AppColors.waterBlue,
        'Suv tavsiyasi',
        t == null ? null : () => _open(WaterScreen(stats: t)),
      ),
      (
        Icons.directions_walk_rounded,
        AppColors.stepsGreen,
        'Qadam qo\'shish',
        t == null ? null : () => _open(StepsScreen(user: widget.user, initial: t)),
      ),
      (
        Icons.nightlight_round,
        AppColors.sleepAmber,
        'Uyquni yozish',
        t == null ? null : () => _open(SleepScreen(initial: t)),
      ),
    ];
    return SizedBox(
      height: 66,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final it = items[i];
          return AppCard(
            onTap: it.$4,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            radius: 18,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: it.$2.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(it.$1, color: it.$2, size: 20),
                ),
                const SizedBox(width: 12),
                Text(it.$3,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Pastki navigatsiya (liquid glass) ───────────────────────
  Widget _bottomNav() {
    const icons = [
      LucideIcons.house,
      LucideIcons.trophy,
      LucideIcons.map,
      LucideIcons.calendar,
      LucideIcons.user,
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF3A3A3A).withValues(alpha: 0.62),
                const Color(0xFF262626).withValues(alpha: 0.72),
              ],
            ),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.18), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 26,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.22),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(icons.length, (i) {
                  final active = i == _navIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _navIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: active
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.orangeLight,
                                  AppColors.orange
                                ],
                              )
                            : null,
                        border: active
                            ? Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 1)
                            : null,
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color:
                                      AppColors.orange.withValues(alpha: 0.4),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(icons[i],
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.65),
                          size: 24),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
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
