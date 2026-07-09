# PeakForm

Username/parol va Google orqali autentifikatsiyaga ega boshlang'ich loyiha.

- `server/` — **NestJS** backend (TypeORM + SQLite, JWT).
- `mobile/` — **Flutter** mobil ilova (login ekrani, o'zbek tilida).

## Tuzilma

```
PeakForm/
├── server/          NestJS API
│   └── src/
│       ├── auth/    register / login / google / me
│       └── users/   User entity va service
└── mobile/          Flutter ilova
    └── lib/
        ├── screens/     login, onboarding, dashboard, water, steps, sleep
        ├── services/    auth_service, stats_service, pedometer_service
        ├── models/      auth_user (profil+BMI), stats
        ├── widgets/     google_logo, app_card, charts (gauge/bar/line)
        ├── theme/       app_theme (ranglar + soyalar)
        └── config.dart  API manzili va Google client ID
```

## API endpointlari

| Metod | Yo'l                  | Tavsif                                             |
|-------|-----------------------|----------------------------------------------------|
| POST  | `/auth/register`      | `{ username, email, password }` → token + user     |
| POST  | `/auth/login`         | `{ login, password }` (login = email yoki username)|
| POST  | `/auth/google`        | `{ idToken }` (Flutter google_sign_in'dan)         |
| GET   | `/auth/me`            | Joriy foydalanuvchi (profil + BMI)                 |
| GET   | `/users/me`           | Joriy foydalanuvchi (profil + BMI)                 |
| PATCH | `/users/me/profile`   | `{ heightCm, weightKg, age }` → onboarding, BMI    |
| GET   | `/stats/today`        | Bugungi qadam/km/kaloriya/suv/uyqu + me'yorlar     |
| GET   | `/stats/week`         | Grafik uchun oxirgi 9 kun qadamlari                |
| POST  | `/stats/steps`        | `{ value, mode }` — mode: `add` (qo'lda) / `set` (sensor) |
| POST  | `/stats/sleep`        | `{ minutes }` — uyquni yozish                      |

> **Suv** qo'lda kiritilmaydi — kunlik me'yor **AI (Gemini)** tomonidan avtomatik
> belgilanadi. **Kaloriya** ham AI orqali avtomatik hisoblanadi. Ikkalasi ham
> `/stats/today` javobida keladi (`waterRecommendedMl`, `calories`, `aiNote`,
> `aiPowered`).

Barcha `/users/*` va `/stats/*` endpointlari `Authorization: Bearer <token>` talab qiladi.

### Hisob-kitob formulalari (`server/src/health/health-calc.ts` — yagona manba)

- **BMI** = vazn / bo'y²; kategoriya (Kam vazn / Normal / Ortiqcha / Semizlik).
- **Masofa (km)** = qadam × qadam_uzunligi; qadam_uzunligi = bo'y × 0.415.
- **Kaloriya** = qadam × 0.04 × (vazn / 70).
- **Suv me'yori** va **kaloriya** — birinchi navbatda **AI (Gemini)** hisoblaydi
  (profil + faollik asosida). AI ishlamasa yoki `GEMINI_API_KEY` bo'sh bo'lsa,
  formulaga qaytadi: suv = ml/kg × vazn + faollik (18–55: 35, 56–65: 30, 65+: 25,
  <18: 40 ml/kg; har 1000 qadamga +100 ml); kaloriya = Mifflin BMR × 1.2 + qadam.
- **Uyqu tavsiyasi** yoshga qarab har xil (masalan yosh kattalar: 7–9 soat, keksalar: 7–8 soat).

### AI (Gemini) integratsiyasi

- `server/src/ai/ai-health.service.ts` — Gemini REST API'ni chaqiradi (strukturaviy
  JSON: `waterMl`, `calories`, `note`), natijani keshlaydi va xatoda formulaga qaytadi.
- API kaliti **faqat serverda** (`GEMINI_API_KEY`), mobil ilovaga chiqarilmaydi.
  `.env` git'ga kirmaydi (`.gitignore`).
- Model `GEMINI_MODEL` orqali (standart: `gemini-2.5-flash`).

## 1. Serverni ishga tushirish

```bash
cd server
cp .env.example .env          # kalitlarni sozlang
npm install
npm run start:dev             # http://localhost:3000
```

`.env` ichida:
- `JWT_SECRET` — productionda albatta o'zgartiring.
- `GOOGLE_CLIENT_IDS` — Google **Web** client ID (vergul bilan bir nechta bo'lishi mumkin).

## 2. Flutter ilovani ishga tushirish

```bash
cd mobile
flutter pub get
flutter run
```

`lib/config.dart` da:
- `apiBaseUrl` — Android emulyator uchun `10.0.2.2`, iOS simulyator uchun `localhost`
  avtomatik tanlanadi. Haqiqiy telefonda kompyuteringizning lokal IP'sini yozing.
- `googleServerClientId` — Google **Web** client ID (server bilan bir xil bo'lishi shart).

## 3. Google Sign-In sozlash (majburiy, Google tugmasi uchun)

1. [Google Cloud Console](https://console.cloud.google.com/) → loyiha yarating.
2. **APIs & Services → Credentials** bo'limida OAuth client ID yarating:
   - **Web application** → uning ID'sini `GOOGLE_CLIENT_IDS` (server) va
     `googleServerClientId` (Flutter) ga qo'ying.
   - **Android** → paket nomi `com.fitbol` va telefon/emulyator SHA-1'ni qo'shing
     (`cd mobile/android && ./gradlew signingReport`).
   - **iOS** → bundle ID `com.fitbol`.
3. **iOS** uchun `mobile/ios/Runner/Info.plist` ga URL scheme (reversed client ID)
   qo'shing — [google_sign_in iOS setup](https://pub.dev/packages/google_sign_in_ios).

Google sozlanmaguncha email/parol orqali kirish to'liq ishlaydi.

## Eslatma (boshlang'ich sozlama)

- SQLite + `synchronize: true` faqat development uchun qulay — productionda
  migration'ga o'ting.
- Android'da `usesCleartextTraffic="true"` va CORS `origin: true` — development
  qulayligi uchun; productionda cheklang.
