# خطة تطبيق ZCargo للهواتف (Flutter) — النسخة الكاملة

> الحالة: مسودة تنفيذية أولى، مكتوبة بعد قراءة كاملة لمشروع ZSpeed المرجعي وبعد بناء الـAPI الحي لـZCargo (92 مسارًا).
> المرجع البرمجي: `zcargo` (Node/TypeScript + PostgreSQL على Supabase) — التطبيق لا يتكلم مع قاعدة البيانات مباشرة، بل مع الـAPI فقط.
> اللغة الافتراضية للتطبيق: العربية (RTL)، والإنجليزية كلغة ثانية.

---

## 1. قرارات معمارية أساسية

| القرار | التفصيل | السبب |
| --- | --- | --- |
| تطبيق واحد لكل الأدوار | تطبيق Flutter واحد، والتنقل يتغير حسب دور المستخدم وصلاحياته | طلب صاحب المشروع: تطبيق واحد لا خمسة |
| `flutter_bloc` + `get_it` | نفس نمط ZSpeed: `Cubit` لكل شاشة، وحقن تبعيات مركزي في `core/di/locator.dart` (بلا توليد كود) | النمط مجرَّب في ZSpeed، وبدون `build_runner` تبقى دورة البناء أسرع |
| `dio` للشبكة | بدل `http` المستخدم في ZSpeed | اعتراضات (interceptors) جاهزة للتوكين والتجديد وإعادة المحاولة والسجلات |
| `Result<T>` مغلق | `Success` / `Err` بدل الاستثناءات في طبقة البيانات | نفس نمط ZSpeed، وأخطاء صريحة تصل للـCubit |
| الـAPI مصدر الحقيقة | كل حساب مالي (محفظة، COD، كشف حساب) يقرأ من الـAPI فقط | القواعد المالية مطبقة في قاعدة البيانات، لا يجوز تكرارها في التطبيق |
| لا أسرار في التطبيق | لا مفاتيح Firebase admin ولا SMTP ولا أسرار قاعدة بيانات في الريبو أو التطبيق | التطبيق يستخدم فقط `anon key` العام لـSupabase للدخول |
| Offline-first محدود | الطلبات تُحفظ في طابور محلي وتُرسل عند عودة الشبكة، مع `Idempotency-Key` | منع تكرار الطلبات والمدفوعات عند إعادة الإرسال |

---

## 2. ما نأخذه من ZSpeed وما نبنيه من الصفر

| العنصر في ZSpeed | القرار | ملاحظة |
| --- | --- | --- |
| هيكل `lib/features/<feature>/{cubit,datasource,model,repository,view,widgets}` | يُنسخ كنمط | نظيف ومناسب |
| `core/navigation/navigation_policy.dart` + `route_guard.dart` | يُنسخ ويُعاد كتابته لصلاحيات ZCargo | الفكرة: خريطة مسار ← هوية صفحة ← أدوار مسموحة |
| `core/result/result.dart` (`Success`/`Err`) | يُنسخ كما هو | بلا اعتماديات |
| `core/errors/failures.dart` | يُنسخ ويُوسَّع بأكواد أخطاء الـAPI | الأكواد موجودة في `docs/API.md` |
| `core/services/connectivity_service.dart` + `offline_queue_service.dart` | يُنسخ ويُعاد ربطه بـdio + idempotency | الطابور في ZSpeed مرتبط بـFirestore |
| `core/localization` (ar/en + `l10n.yaml`) | يُنسخ | عربي أولًا |
| `core/theme` (light/dark + `theme_cubit`) | يُنسخ مع هوية ZCargo | ألوان جديدة |
| `flutter_map` + `geolocator` للتتبع | يُنسخ | ZSpeed تستخدمه لتتبع السائق |
| `flutter_local_notifications` + `firebase_messaging` | يُنسخ | يحتاج مشروع Firebase خاص بـZCargo لاحقًا |
| `lib/features/{restaurant,restaurant_owner,cart,stories,pharmacy_chat,review}` | **لا يُنسخ** | خاص بتوصيل الأكل |
| `lib/features/{payment,payment_settings}` | يُعاد بناؤه | ZSpeed تدفع لبوابات أكل؛ ZCargo محفظة + COD |
| كل `*FirebaseDatasource` | **لا يُنسخ** | ZCargo يقرأ من REST API لا من Firestore |
| `functions/` (Cloud Functions) | **لا يُنسخ** | الخادم موجود بالفعل بـNode/Fastify |
| `frontweb/` (لوحة ويب) | لا يُنسخ الآن | لوحة الويب مشروع منفصل لاحقًا |

---

## 3. هيكل المجلدات

```
app/
  lib/
    main.dart
    app.dart                     # MaterialApp + GoRouter + ThemeCubit + LocaleCubit
    core/
      api/
        api_client.dart          # dio + interceptors (auth, retry, logging, errors)
        api_exception.dart       # تحويل أخطاء الـAPI إلى استثناءات مفهومة
        endpoints.dart           # ثوابت المسارات (مطابقة لـroutes.ts)
      auth/
        auth_repository.dart     # Supabase Auth: دخول/خروج/تجديد
        token_store.dart         # flutter_secure_storage
        session_cubit.dart       # حالة الجلسة: مجهول/مسجل/منتهي
      config/
        env.dart                 # API_BASE_URL, SUPABASE_URL, SUPABASE_ANON_KEY (من --dart-define)
      errors/failures.dart
      localization/              # ar/en
      navigation/
        app_router.dart
        navigation_policy.dart   # مسار ← صفحة ← أدوار
        route_guard.dart
      result/result.dart
      services/
        connectivity_service.dart
        offline_queue_service.dart
        notification_service.dart
        location_service.dart
      theme/ (light, dark, theme_cubit)
      widgets/ (أزرار، حالات فراغ/خطأ/تحميل، حقول، بطاقات)
    features/
      auth/            # دخول، نسيت كلمة السر
      orders/          # إنشاء طلب، قائمة، تفاصيل، عرض سعر
      trips/           # رحلة، تتبع مباشر، إجراءات السائق
      wallet/          # محفظة الشركة، شحن، حركات، كشف حساب
      checkout/        # دفع مسبق أو عند الاستلام
      cod/             # تحصيل، تسليم نقدية
      fleet/           # شاحنات وسائقون (منسّق)
      statements/      # كشوف حساب الشركة
      analytics/       # لوحات الأدمن
      admin/           # إدارة الحسابات، الرحلات، الأعلام، سجل التدقيق
      profile/         # حسابي، إعدادات، لغة، إشعارات
  test/
  pubspec.yaml
```

---

## 4. قواعد الطبقات

1. `view` لا يعرف شيئًا عن الشبكة: يقرأ الحالة من `Cubit` ويرسل أحداثًا.
2. `Cubit` يستدعي `Repository` فقط، ويعيد حالة مغلقة: `initial / loading / success / failure`.
3. `Repository` يحوّل نماذج الـAPI إلى كيانات المجال، ويعيد `Result<T>`.
4. `ApiClient` هو المكان الوحيد الذي يعرف مسارات HTTP، ويضيف: التوكين، `Idempotency-Key`، إعادة المحاولة، مهلة، تحويل الأخطاء.
5. لا منطق مالي في التطبيق: كل مبلغ معروض يأتي من الـAPI (`/v1/wallets`, `/v1/checkout/quote`, `/v1/cod/:id/preview`, `/v1/trips/:id/settlement-preview`).

---

## 5. الأدوار والتنقل

| الدور في الـAPI | من هو | المسار الأول بعد الدخول | التبويبات |
| --- | --- | --- | --- |
| `client` | موظف شركة شحن/تاجر | `orders` | طلباتي، المحفظة، الكشوف، حسابي |
| `driver` | سائق | `driver/trips` | رحلاتي، تحصيلات COD، حسابي |
| `dispatcher` (صلاحية) | منسّق حركة | `dispatcher/board` | لوحة الحركة، الشاحنات، السائقون |
| `admin` | أدمن الشركة/المنصة | `admin/dashboard` | لوحة، طلبات، رحلات، حسابات، مالية، تقارير |
| `company_admin` (صلاحية) | مدير الشركة | `wallet` | المحفظة، الكشوف، المستخدمون |

> ملاحظة: الـAPI يفرّق بين ثلاثة أدوار في التوكين (`admin`, `client`, `driver`) ويضيف صلاحيات دقيقة عبر `/v1/me/permissions`. الشاشات تُبنى على الصلاحيات لا على الدور وحده، حتى يظهر «المنسّق» و«مدير الشركة» كصلاحيات داخل `client` أو `admin`.

---

## 6. الشاشات والتدفقات

### 6.1 عميل الشحن (client / company_admin)

| الشاشة | الوظيفة | المسار في التطبيق | الـAPI |
| --- | --- | --- | --- |
| تسجيل الدخول | بريد + كلمة سر | `/login` | Supabase Auth |
| إنشاء طلب | عنوان الاستلام والتسليم، نوع الشاحنة، الوزن، الحجم، التبريد | `/orders/new` | `POST /v1/orders` |
| عرض السعر | سعر متوقع قبل التأكيد | نفس الشاشة (BottomSheet) | `POST /v1/pricing/quote` |
| قائمة الطلبات | حالة كل طلب، فلترة | `/orders` | `GET /v1/orders` |
| تفاصيل الطلب | المسار، الشاحنة، الرحلة، أزرار الإجراء | `/orders/:id` | `GET /v1/orders/:id` |
| تتبع مباشر | الخريطة وموقع الشاحنة | `/tracking/:tripId` | `GET /v1/trips/:id/tracking` + `positions` |
| الدفع | مسبق من المحفظة أو عند الاستلام | `/checkout/:orderId` | `POST /v1/checkout/quote` ثم `confirm` |
| المحفظة | الرصيد، المتاح، المحجوز، حد الائتمان | `/wallet` | `GET /v1/wallets/:accountId` |
| شحن المحفظة | مبلغ + طريقة دفع | `/wallet/topup` | `POST /v1/wallets/:accountId/topup` |
| حركات المحفظة | سجل بترقيم صفحات | `/wallet/transactions` | `GET /v1/wallets/:accountId/transactions` |
| كشف الحساب | كشف دوري وطباعته/مشاركته | `/statement` | `GET /v1/accounts/:id/statement` |
| الشحنات المرتجعة | تسجيل رحلة عودة | `/orders/:id/return` | `POST /v1/return-legs` |
| حسابي | بيانات الشركة، الخروج | `/profile` | `GET /v1/me/permissions` |

### 6.2 السائق (driver)

| الشاشة | الوظيفة | المسار | الـAPI |
| --- | --- | --- | --- |
| رحلاتي | رحلات اليوم مقسمة حسب الحالة | `/driver/trips` | `GET /v1/driver/trips` |
| تفاصيل الرحلة | العناوين، العميل، الإجراء المتاح | `/trips/:id` | `GET /v1/trips/:id` |
| الإجراء التالي | بدء/وصول/تحميل/تسليم/إغلاق | نفس الشاشة | `GET /v1/trips/:id/actions` ثم `POST .../transition` |
| بث الموقع | إرسال الموقع أثناء الرحلة | خدمة خلفية | `POST /v1/trips/:id/positions` |
| تحصيل COD | تأكيد المبلغ المحصّل | `/trips/:id/cod` | `POST /v1/cod/:id/preview` ثم `collect` |
| تسليم النقدية | تسليم ما حصّله للخزينة | `/driver/handover` | `POST /v1/cod/:id/settle` |

### 6.3 منسّق الحركة (dispatcher)

| الشاشة | الوظيفة | المسار | الـAPI |
| --- | --- | --- | --- |
| لوحة الحركة | طلبات بلا رحلة، رحلات مفتوحة | `/dispatcher/board` | `GET /v1/orders`, `GET /v1/admin/orders` |
| التعيين | ربط رحلة بشاحنة وسائق | `/trips/:id/assign` | `POST /v1/trips/:id/assign` |
| الشاحنات | قائمة وأسطول وإضافة | `/fleet/trucks` | `GET/POST /v1/fleet/trucks` |
| السائقون | حالة السائق | `/fleet/drivers` | `GET /v1/fleet/drivers` |
| تتبع الكل | خريطة الرحلات النشطة | `/dispatcher/map` | `GET /v1/trips/:id/positions` |
| التعاقد مع عودة | مطابقة رحلات العودة | `/matches` | `GET/POST /v1/orders/:id/matches` |

### 6.4 أدمن المنصة

| الشاشة | الوظيفة | الـAPI |
| --- | --- | --- |
| لوحة المعلومات | إيراد، حجم، حالة النظام | `GET /v1/analytics/summary`, `GET /v1/finance/overview` |
| تحليلات يومية | رسم بياني | `GET /v1/analytics/daily` |
| الأسطول والسائقون | أداء | `GET /v1/analytics/fleet`, `/drivers` |
| الحسابات | إنشاء/تعطيل حساب شركة | `GET/POST /v1/accounts`, `POST /v1/admin/accounts/:id/status` |
| الحسابات والتسويات | مستحقات | `GET /v1/finance/receivables` |
| الدفعات | نوايا الدفع وتسويتها | `GET /v1/payments/intents`, `POST .../capture`, `.../refund` |
| التسويات (payouts) | صرف مستحقات شركة/سائق | `GET/POST /v1/payouts`, `POST /v1/payouts/:id/pay` |
| المحاسب: ميزان المراجعة | فحص الدفاتر | `GET /v1/ledger/trial-balance`, `/health` |
| قواعد التسعير | إدارة القواعد | `GET/POST /v1/pricing/rules` |
| الرحلات | تجاوز إداري | `POST /v1/admin/trips/:id/override` |
| الأعلام (Flags) | تشغيل/إيقاف ميزات | `GET/POST /v1/admin/flags` |
| سجل التدقيق | من فعل ماذا | `GET /v1/admin/audit` |
| وصول PII | من قرأ بيانات حساسة | `GET /v1/admin/pii-access` |
| مفاتيح الـAPI | إصدار وإلغاء | `GET/POST/DELETE /v1/api-tokens` |
| الصلاحيات | منح وسحب | `GET/POST /v1/rbac/grants`, `POST /v1/rbac/grants/revoke` |

---

## 7. عميل الـAPI

- العنوان الأساسي من `--dart-define=API_BASE_URL=...` (لا يُكتب في الكود).
- كل طلب يحمل `Authorization: Bearer <access_token>`.
- كل مسار مالي يحمل `Idempotency-Key` (UUID v4 يُولَّد في التطبيق ويُحفظ مع العملية حتى تنجح).
- الأخطاء: `{ "error": "...", "message": "..." }` وتُحوَّل إلى `ApiException(code, statusCode, details)`.
- ترقيم الصفحات: `limit` + `cursor` أو `offset` حسب المسار.

### جدول المسارات (92 مسارًا، مطابق لـ`src/http/routes*.ts`)

| الطريقة | المسار | من يستخدمه في التطبيق |
| --- | --- | --- |
| `POST` | `/v1/orders` | عميل |
| `GET` | `/v1/orders` | عميل / منسّق |
| `GET` | `/v1/orders/:id` | عميل / منسّق |
| `POST` | `/v1/orders/:id/quote` | عميل |
| `POST` | `/v1/orders/:id/trips` | عميل |
| `GET` | `/v1/admin/orders` | أدمن المنصة |
| `GET` | `/v1/trips/:id` | عميل / منسّق / سائق |
| `GET` | `/v1/trips/:id/actions` | عميل / منسّق / سائق |
| `POST` | `/v1/trips/:id/assign` | منسّق / سائق |
| `POST` | `/v1/trips/:id/transition` | منسّق / سائق |
| `GET` | `/v1/driver/trips` | سائق |
| `POST` | `/v1/trips/:id/positions` | سائق |
| `GET` | `/v1/trips/:id/tracking` | عميل / منسّق |
| `GET` | `/v1/trips/:id/positions` | عميل / منسّق |
| `POST` | `/v1/return-legs` | منسّق / عميل |
| `GET` | `/v1/return-legs` | منسّق / عميل |
| `GET` | `/v1/orders/:id/matches` | عميل / منسّق |
| `POST` | `/v1/orders/:id/matches` | عميل |
| `POST` | `/v1/matches/:id/respond` | منسّق / عميل |
| `GET` | `/v1/fleet/truck-types` | أدمن / منسّق |
| `GET` | `/v1/fleet/trucks` | أدمن / منسّق |
| `POST` | `/v1/fleet/trucks` | أدمن / منسّق |
| `GET` | `/v1/fleet/drivers` | أدمن / منسّق |
| `POST` | `/internal/notifications/drain` | داخلي (مهمة مجدولة) |
| `GET` | `/v1/me/permissions` | كل الأدوار |
| `GET` | `/v1/rbac/roles` | أدمن المنصة / محاسب |
| `GET` | `/v1/rbac/permissions` | أدمن المنصة / محاسب |
| `GET` | `/v1/rbac/grants/:profileId` | أدمن المنصة / محاسب |
| `POST` | `/v1/rbac/grants` | أدمن المنصة / محاسب |
| `POST` | `/v1/rbac/grants/revoke` | أدمن المنصة / محاسب |
| `GET` | `/v1/accounts` | أدمن المنصة / محاسب |
| `POST` | `/v1/accounts` | أدمن المنصة / محاسب |
| `GET` | `/v1/accounts/:id` | أدمن المنصة / محاسب |
| `GET` | `/v1/accounts/:id/statement` | أدمن المنصة / محاسب |
| `GET` | `/v1/ledger/trial-balance` | أدمن المنصة / محاسب |
| `GET` | `/v1/ledger/health` | أدمن المنصة / محاسب |
| `POST` | `/v1/ledger/entries` | أدمن المنصة / محاسب |
| `GET` | `/v1/finance/receivables` | أدمن المنصة / محاسب |
| `GET` | `/v1/trips/:id/settlement-preview` | عميل / منسّق / سائق |
| `POST` | `/v1/trips/:id/settle` | عميل / منسّق / سائق |
| `POST` | `/v1/payments/intents` | عميل / محاسب |
| `GET` | `/v1/payments/intents` | عميل / محاسب |
| `GET` | `/v1/payments/intents/:id` | عميل / محاسب |
| `GET` | `/v1/payments/intents/:id/events` | عميل / محاسب |
| `POST` | `/v1/payments/intents/:id/authorize` | عميل / محاسب |
| `POST` | `/v1/payments/intents/:id/capture` | عميل / محاسب |
| `POST` | `/v1/payments/intents/:id/refund` | عميل / محاسب |
| `POST` | `/internal/payments/webhook` | داخلي (مهمة مجدولة) |
| `GET` | `/v1/payouts` | أدمن المنصة / محاسب |
| `POST` | `/v1/payouts` | أدمن المنصة / محاسب |
| `POST` | `/v1/payouts/:id/pay` | أدمن المنصة / محاسب |
| `GET` | `/v1/analytics/daily` | أدمن المنصة / محاسب |
| `GET` | `/v1/analytics/fleet` | أدمن المنصة / محاسب |
| `GET` | `/v1/analytics/drivers` | أدمن المنصة / محاسب |
| `GET` | `/v1/analytics/summary` | أدمن المنصة / محاسب |
| `GET` | `/v1/pricing/rules` | أدمن المنصة / محاسب |
| `POST` | `/v1/pricing/rules` | أدمن المنصة / محاسب |
| `POST` | `/v1/pricing/quote` | أدمن المنصة / محاسب |
| `POST` | `/v1/admin/accounts/:id/status` | أدمن المنصة |
| `POST` | `/v1/admin/trips/:id/override` | أدمن المنصة |
| `POST` | `/v1/admin/companies/:id/active` | أدمن المنصة |
| `POST` | `/v1/admin/drivers/:id/status` | أدمن المنصة |
| `GET` | `/v1/admin/flags` | أدمن المنصة |
| `POST` | `/v1/admin/flags` | أدمن المنصة |
| `GET` | `/v1/admin/audit` | أدمن المنصة |
| `GET` | `/v1/wallets/:accountId` | عميل (ومحفظته) / أدمن |
| `GET` | `/v1/wallets/:accountId/transactions` | عميل (ومحفظته) / أدمن |
| `GET` | `/v1/wallets/:accountId/statement` | عميل (ومحفظته) / أدمن |
| `POST` | `/v1/wallets/:accountId/topup` | عميل (ومحفظته) / أدمن |
| `POST` | `/v1/wallets/:accountId/charge` | عميل (ومحفظته) / أدمن |
| `POST` | `/v1/wallets/:accountId/payout` | عميل (ومحفظته) / أدمن |
| `POST` | `/v1/checkout/quote` | عميل |
| `GET` | `/v1/checkout` | عميل |
| `GET` | `/v1/checkout/:id` | عميل |
| `POST` | `/v1/checkout/:id/start` | عميل |
| `POST` | `/v1/checkout/:id/confirm` | عميل |
| `POST` | `/v1/checkout/:id/cancel` | عميل |
| `POST` | `/v1/cod` | عميل / محاسب |
| `GET` | `/v1/cod` | عميل / محاسب |
| `GET` | `/v1/cod/exposure` | عميل / محاسب |
| `GET` | `/v1/cod/:id` | عميل / محاسب |
| `POST` | `/v1/cod/:id/preview` | عميل / محاسب |
| `POST` | `/v1/cod/:id/collect` | عميل + سائق |
| `POST` | `/v1/cod/:id/mark` | عميل + سائق |
| `POST` | `/v1/cod/:id/settle` | عميل / محاسب |
| `POST` | `/v1/orders/:id/pii` | عميل |
| `GET` | `/v1/orders/:id/pii` | عميل / منسّق |
| `GET` | `/v1/admin/pii-access` | أدمن المنصة |
| `POST` | `/v1/api-tokens` | أدمن المنصة / محاسب |
| `GET` | `/v1/api-tokens` | أدمن المنصة / محاسب |
| `DELETE` | `/v1/api-tokens/:id` | أدمن المنصة / محاسب |
| `GET` | `/v1/finance/overview` | أدمن المنصة / محاسب |

> إضافة إلى `GET /health` (بلا مصادقة، لفحص الاتصال قبل شاشة الدخول).

---

## 8. المصادقة والتجديد

1. الدخول عبر Supabase Auth (بريد/كلمة سر) باستخدام `anon key` العام فقط.
2. `access_token` (JWT) يُحفظ في `flutter_secure_storage`، والـ`refresh_token` معه.
3. `AuthInterceptor` يضيف التوكين لكل طلب؛ عند `401` يستدعي `refreshSession()` مرة واحدة ويعيد الطلب، وإن فشل يخرج المستخدم إلى شاشة الدخول.
4. التوكين يحمل `sub` (معرّف الملف الشخصي) و`user_role` و`company_id`؛ الـAPI يقرأها ويطبّق العزل بين الشركات.
5. `/v1/me/permissions` يُقرأ بعد الدخول لتحديد التبويبات والشاشات المسموحة.
6. لا تُخزَّن كلمات السر ولا المفاتيح في الكود أو الريبو.

## 9. العمل دون اتصال وإعادة المحاولة

- `ConnectivityService` يراقب الشبكة ويحوّل التطبيق إلى وضع القراءة فقط عند الانقطاع (يُعرض شريط أعلى الشاشة).
- القراءات تُخزَّن مؤقتًا في الذاكرة + `shared_preferences` لآخر قائمة طلبات ورصيد (عرض فقط، مع وقت آخر تحديث).
- الكتابات (إنشاء طلب، تحويل رحلة، تحصيل COD) تُوضع في `OfflineQueue` مع `Idempotency-Key` وتُنفَّذ بالترتيب عند عودة الشبكة.
- إعادة المحاولة: 3 محاولات مع تأخير متزايد (1s, 3s, 7s) لأخطاء الشبكة و`5xx` فقط؛ لا إعادة محاولة على `4xx`.
- كل عملية في الطابور تُعلَّم بحالتها: معلّقة / نجحت / فشلت، وتظهر للمستخدم في شاشة «عمليات معلّقة».

## 10. الإشعارات

- `firebase_messaging` + `flutter_local_notifications` (نفس نمط ZSpeed).
- يحتاج مشروع Firebase خاص بـZCargo (لا نستخدم مشروع ZSpeed ولا مفاتيحه).
- الفئات: تغيّر حالة الرحلة، وصول الشاحنة، تحصيل COD، رفض/قبول عرض، انخفاض رصيد المحفظة، نتيجة تسوية.
- الخادم يجهّز الإشعارات في جدول `notifications` ويُفرّغها عبر `POST /internal/notifications/drain`؛ التطبيق يسجّل `device token` عند الدخول.

## 11. المال في واجهة المستخدم

| الحالة | ما يراه المستخدم | مصدر الرقم |
| --- | --- | --- |
| رصيد المحفظة | المتاح، المحجوز، حد الائتمان | `GET /v1/wallets/:accountId` |
| دفع مسبق | مبلغ الطلب قبل التأكيد | `POST /v1/checkout/quote` |
| دفع عند الاستلام | مبلغ التحصيل المتوقع + رسوم | `POST /v1/cod/:id/preview` |
| تحصيل السائق | إدخال المبلغ المحصّل فعليًا | `POST /v1/cod/:id/collect` |
| تسوية الشحنة | عمولة + رسوم مناولة + صافي | `GET /v1/trips/:id/settlement-preview` |
| كشف الحساب | حركات مرتبة برقم سطر | `GET /v1/accounts/:id/statement` |

قواعد ثابتة: الرسوم تُحسب على المبلغ المتوقع لا المحصّل، ولا يُقبل أي مبلغ صفري في الدفاتر، وإغلاق الكشف يعني رصيدًا سالبًا، وكل مسار مالي يتطلب `Idempotency-Key`.

## 12. التتبع المباشر

- `flutter_map` + `latlong2` + بلاطات OpenStreetMap (مجانية، بلا مفتاح).
- العميل يقرأ `GET /v1/trips/:id/tracking` (آخر موقع + المسار) ويستطلع `positions` كل 15 ثانية أثناء فتح الشاشة فقط.
- السائق يبث `POST /v1/trips/:id/positions` كل 20–30 ثانية أثناء الرحلة النشطة عبر `geolocator` مع مراعاة البطارية.
- لا تتبع في الخلفية في المرحلة الأولى (يحتاج صلاحيات إضافية ومراجعة من المتاجر).

## 13. التوطين والثيم

- `flutter_localizations` + `l10n.yaml`، ملفات `app_ar.arb` و`app_en.arb`، العربية هي الافتراضية و`Directionality` تتبع اللغة.
- الأرقام والعملة: تنسيق `intl` بـ`ar_EG`، العملة جنيه مصري (EGP).
- الثيم: `light` و`dark` مع `theme_cubit`، ألوان ZCargo (أزرق داكن + برتقالي للحركة)، وخط عربي واضح (Cairo أو Tajawal).

## 14. الاختبارات والجودة

- `flutter analyze` بلا تحذيرات.
- اختبارات وحدة لطبقة البيانات: تحويل JSON إلى نماذج، بناء الطلبات، حساب حالات الـCubit (باستخدام `bloc_test`).
- اختبارات ويدجت للشاشات الأساسية (دخول، قائمة طلبات، تفاصيل طلب) بحالات محاكاة (fake repository).
- اختبار تكامل واحد على بيئة تجريبية عند توفر الـAPI.
- لا اختبارات على قاعدة البيانات من التطبيق.

## 15. مراحل التنفيذ

| المرحلة | المحتوى | الحالة |
| --- | --- | --- |
| 1 | سقالة التطبيق + الثيم + التوطين + التنقل + عميل الـAPI | منفَّذ في هذا الريبو |
| 2 | المصادقة (دخول/خروج/تجديد) وربطها بالـAPI | منفَّذ (يحتاج مفاتيح Supabase للتشغيل) |
| 3 | شاشات العميل: قائمة الطلبات، تفاصيل، إنشاء طلب، عرض سعر | قائمة وتفاصيل منفَّذتان؛ الإنشاء في المرحلة التالية |
| 4 | التتبع المباشر على الخريطة | منفَّذ (قراءة فقط) |
| 5 | المحفظة والدفع المسبق وCOD | المرحلة التالية |
| 6 | شاشات السائق والمنسّق | المرحلة التالية |
| 7 | لوحات الأدمن والتقارير | المرحلة التالية |
| 8 | الإشعارات (FCM) | يحتاج مشروع Firebase خاص بـZCargo |

## 16. ما هو منفَّذ ومتحقَّق منه الآن

- الكود في `app/`، ويُفحص بـ`flutter analyze` ويُختبر بـ`flutter test` (النتائج في `docs/VERIFICATION.md` أو تقرير التسليم).
- ما لا يمكن التحقق منه هنا: التشغيل على جهاز/محاكي، الدخول الحقيقي بـSupabase (يحتاج `SUPABASE_URL` و`SUPABASE_ANON_KEY` في `--dart-define`)، وإشعارات FCM (تحتاج مشروع Firebase).

## 17. أسرار موجودة في حزمة ZSpeed ويجب تدويرها

الحزمة المرجعية تحتوي على ملفات مفاتيح حقيقية لمشروع Firebase الخاص بـZSpeed وبيانات SMTP. لم تُنسخ إلى هذا الريبو ولم تُقرأ قيمها. يجب على مالك ZSpeed تدويرها:
- مفتاح حساب خدمة Firebase (ملفان داخل الحزمة).
- بيانات مستخدم SMTP.

لا يجوز استخدام مشروع Firebase الخاص بـZSpeed في ZCargo بأي حال.
