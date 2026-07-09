import 'dart:io' show Platform;

/// Ilova sozlamalari. Ishga tushirishdan oldin bu qiymatlarni to'ldiring.
class AppConfig {
  /// Backend manzili.
  ///
  /// - Android emulyatorida host mashina = 10.0.2.2
  /// - iOS simulyatorida host mashina = localhost
  /// - Haqiqiy telefonda kompyuteringizning lokal IP manzilini yozing,
  ///   masalan: http://192.168.1.10:3000
  static String get apiBaseUrl {
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }

  /// Google Cloud Console'dagi **Web** OAuth client ID.
  ///
  /// Bu idToken'ning audience'i sifatida ishlatiladi va serverdagi
  /// GOOGLE_CLIENT_IDS bilan mos kelishi kerak.
  /// Bo'sh qolsa, Google bilan kirish ishlamaydi.
  static const String googleServerClientId =
      'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';
}
