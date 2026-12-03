# تطبيق ZCargo (Flutter)

تطبيق واحد لكل أدوار ZCargo: عميل الشحن، السائق، منسّق الحركة، مدير الشركة، أدمن المنصة.
يتكلم مع الـAPI الحي (Node/Fastify) ولا يتصل بقاعدة البيانات مباشرة.

## التشغيل

```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080 \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

- `API_BASE_URL`: عنوان الـAPI. للمحاكي الأندرويدي `10.0.2.2` يعني `localhost` على الجهاز.
- `SUPABASE_URL` و`SUPABASE_ANON_KEY`: مشروع Supabase الخاص بـZCargo. **لا** يُستخدم مفتاح `service_role` في التطبيق، ولا أي مفتاح من مشروع ZSpeed.

بدون `SUPABASE_URL` يعمل التطبيق ويظهر شاشة الدخول مع رسالة أن الإعدادات غير مضبوطة.

## الفحص والاختبارات

```bash
flutter analyze
flutter test
```

## البنية

```
lib/
  core/           api, auth, config, di, navigation, result, theme, widgets
  features/       auth, orders, trips, home, profile
  l10n/           app_ar.arb, app_en.arb
```

## صور الشاشات

`test/golden/goldens/` تحتوي صور الشاشات المرسومة فعليًا (390×844) عبر `flutter test --update-goldens test/golden`.
البيانات فيها من `lib/core/demo/demo_data.dart` لأن الـAPI لم يُنشر بعد.

الخطة الكاملة (بالعربي) في `docs/FLUTTER_PLAN_AR.md`.
