# BridgeHub — Tenders Platform App

Flutter client for **BridgeHub**, a tenders platform connecting companies
that publish tenders with providers who bid on them, plus an admin panel.
The app talks to a Laravel REST API (the backend is a separate project and
is not included in this repository).

## Roles & features

- **Company** — publish and manage tenders, review bids, select a winner,
  upload payment proof, manage attachments, chat with providers.
- **Provider** — browse available tenders, submit and track bids, financial
  dashboard with invoices and transactions, chat with companies.
- **Admin** — dashboard and analytics, user and provider approval,
  financial transactions and payment orders, contracts and reports.
- Arabic (RTL) and English interfaces, notifications, password reset flow.

## Tech

Flutter · BLoC + Provider · Dio · GoRouter · flutter_secure_storage ·
Cairo font. State is split between BLoC (locale), Provider/ChangeNotifier
view-models (chat, bids, admin) and service classes per domain
(`lib/core/services/`), with feature modules under `lib/features/`
(admin, auth, bids, chat, dashboard, financial, notifications, profile,
splash, tenders).

## Running

```bash
flutter pub get
# Production API (default):
flutter run
# Local Laravel backend:
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

The API origin is injected at build time via `--dart-define=API_BASE_URL`
and defaults to `https://bridgehub2026.com`. Never hard-code a local
address in source.

## Verification

```bash
flutter analyze   # no issues
flutter test      # model parsing / copyWith / config unit tests
flutter build web --release
```

Auth tokens are kept in `flutter_secure_storage` (legacy
SharedPreferences tokens are migrated on first read and erased).
Network logging is debug-only and never logs headers or bodies.

---

# BridgeHub — تطبيق منصة المناقصات

عميل Flutter لمنصة **BridgeHub** للمناقصات: شركات تنشر المناقصات،
ومزوّدو خدمة يقدّمون العروض، ولوحة إدارة كاملة. يتصل التطبيق بواجهة
Laravel REST API (الخادم مشروع منفصل وغير موجود في هذا المستودع).

## الأدوار والميزات

- **الشركة**: نشر وإدارة المناقصات، مراجعة العروض واختيار الفائز، رفع
  إثبات الدفع، إدارة المرفقات، ومحادثة المزوّدين.
- **مزوّد الخدمة**: تصفح المناقصات المتاحة، تقديم العروض ومتابعتها،
  لوحة مالية بالفواتير والمعاملات، ومحادثة الشركات.
- **الإدارة**: لوحة مؤشرات وتحليلات، اعتماد المستخدمين والمزوّدين،
  المعاملات المالية وأوامر الدفع، العقود والتقارير.
- واجهة عربية RTL وإنجليزية، إشعارات، واستعادة كلمة المرور.

## التشغيل

```bash
flutter pub get
flutter run
# للخادم المحلي:
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

عنوان الـAPI يُحقن وقت البناء عبر `--dart-define=API_BASE_URL` وافتراضيه
`https://bridgehub2026.com`. توكن الدخول محفوظ في التخزين الآمن،
والتسجيل الشبكي يعمل في وضع التطوير فقط دون رؤوس أو أجسام الطلبات.
