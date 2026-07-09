import 'dart:async';

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Telefon qadam sensori bilan ishlaydi.
///
/// Sensor yig'ilma qadamni (qurilma yoqilganidan beri) beradi. Kunlik
/// qadamni olish uchun kun boshidagi "baseline" qiymatini saqlab, undan
/// ayirib hisoblaymiz. Emulyatorda sensor bo'lmasa, xatolik oqimi keladi.
class PedometerService {
  static const _dateKey = 'ped_baseline_date';
  static const _valueKey = 'ped_baseline_value';

  StreamSubscription<StepCount>? _sub;
  final _controller = StreamController<int>.broadcast();

  /// Kunlik qadamlar oqimi
  Stream<int> get dailySteps => _controller.stream;

  static String _today() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<bool> requestPermission() async {
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  /// Sensorni tinglashni boshlaydi. Sensor yo'q bo'lsa onError chaqiriladi.
  Future<void> start({void Function(Object error)? onError}) async {
    await stop();
    _sub = Pedometer.stepCountStream.listen(
      (event) async {
        final daily = await _dailyFromCumulative(event.steps);
        if (!_controller.isClosed) _controller.add(daily);
      },
      onError: (e) => onError?.call(e),
      cancelOnError: false,
    );
  }

  Future<int> _dailyFromCumulative(int cumulative) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _today();
    final storedDate = prefs.getString(_dateKey);
    var baseline = prefs.getInt(_valueKey) ?? cumulative;

    if (storedDate != today || cumulative < baseline) {
      // Yangi kun yoki qurilma qayta yoqilgan → baseline yangilanadi
      baseline = cumulative;
      await prefs.setString(_dateKey, today);
      await prefs.setInt(_valueKey, baseline);
    }

    final daily = cumulative - baseline;
    return daily < 0 ? 0 : daily;
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}
