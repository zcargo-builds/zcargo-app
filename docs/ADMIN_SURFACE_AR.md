# سطح الأدمن (مكتب العمليات) — `lib/features/admin`

فرع `feature/admin`، فوق الأساس المشترك `a205b0c`. كل شيء هنا يقرأ ويكتب من
الـAPI الحقيقي المبني في `umar-essayed/zcargo`؛ لا رقم مالي محسوب في التطبيق.

## الشاشات

| الشاشة | الملف | ما تحمله |
| --- | --- | --- |
| لوحة العمليات | `view/admin_dashboard_page.dart` | إيراد اليوم، حجم اليوم، رسم آخر ٧ أيام، تعرّض النقدية، الاستثناءات، مفاتيح التشغيل |
| الطلبات | `view/admin_orders_page.dart` | بحث، شرائح حالة، ترتيب (الأحدث/الأعلى قيمة)، كثافة عرض، وكل كارت بوزن ومسافة ومبلغ ولوحة وسائق |
| ورقة الطلب | `view/admin_order_sheet.dart` | تعيين شاحنة وسائق، وتغيير حالة الرحلة بسبب إلزامي |
| الأسطول | `view/admin_fleet_page.dart` | الشاحنات بأدائها، السائقون بحالتهم، وفئات الشاحنات بأسعارها |
| العملاء | `view/admin_customers_page.dart` | حدود الائتمان، المستحقات، التجاوزات، تعليق/تفعيل بسبب |
| النقدية | `view/admin_money_page.dart` | تعرّض COD، النقص، وتسوية التحصيل إلى محفظة الشاحن |

## الربط بالـAPI

| الاستدعاء | المسار | يُستخدم في |
| --- | --- | --- |
| ملخص مالي + تعرّض COD | `GET /v1/finance/overview` | اللوحة، النقدية |
| تحليلات يومية | `GET /v1/analytics/daily?from=&to=` | رسم اللوحة |
| طلبات عبر الشركات | `GET /v1/admin/orders?limit=` | الطلبات |
| أداء الأسطول | `GET /v1/analytics/fleet` | الأسطول |
| أداء السائقين | `GET /v1/analytics/drivers` | الأسطول |
| فئات الشاحنات | `GET /v1/fleet/truck-types` | الأسطول |
| قواعد التسعير | `GET /v1/pricing/rules` | أسعار فئات الشاحنات |
| مستحقات العملاء | `GET /v1/finance/receivables` | العملاء |
| تحصيلات COD | `GET /v1/cod?limit=&status=` | النقدية |
| تعيين رحلة | `POST /v1/trips/:id/assign` | ورقة الطلب |
| تجاوز حالة رحلة | `POST /v1/admin/trips/:id/override` | ورقة الطلب |
| حالة سائق | `POST /v1/admin/drivers/:id/status` | الأسطول |
| حالة حساب | `POST /v1/admin/accounts/:id/status` | العملاء |
| تسوية تحصيل | `POST /v1/cod/:id/settle` | النقدية |

كل تغيير إداري يرسل `reason` (٣ أحرف على الأقل) لأن الخادم يرفض بدونه ويكتب
`audit_log` — الواجهة تفرض السبب قبل الإرسال، ولا تعرض زرًا بلا سبب.

## التركيب والحارس

`AdminSurface` هو نقطة الدخول: يقرأ الدور من `SessionCubit` (أي من claims التوكين
القادمة من الـAPI)، فإن لم يكن `platformAdmin` عرض شاشة منع وليس السطح. لا يوجد
مفتاح محلي ولا شاشة تجريبية تفتح مكتب العمليات. ثم يبني `ApiAdminRepository` على
`ApiClient` المسجَّل في `core/di/locator.dart` ويعرض `AdminShell` بتبويباته الخمسة.
لا حاجة لتعديل `core/di/locator.dart`، وعنوان الـAPI يأتي من `Env.apiBaseUrl`
(`--dart-define=API_BASE_URL=...`) لا من قيمة مكتوبة في الكود.

## لا بيانات وهمية في التطبيق

`lib/` لا يحتوي أي بيانات عرض: كل قائمة وكل رقم يقرأ من الـAPI. البيانات
التجريبية الوحيدة موجودة في `test/support/admin_demo.dart` لأجل اللقطات
والاختبارات، ولا تُستورد من كود التطبيق. وقاعدة البيانات فارغة الآن، فما يظهر
فعليًا هو الحالات الفارغة المصمَّمة (أرقام صفرية وشارة فراغ في اللوحة، وحالة
فارغة في كل قائمة).

الخطوة الوحيدة الباقية على مالك الغلاف الرئيسي: في
`lib/features/home/view/home_shell.dart`، حالة `PageIdentity.adminDashboard`
تعرض حاليًا `OrdersPage`؛ تُستبدل بـ`const AdminSurface()`.

## ما هو مبني وما هو مؤجل

- مبني ويعمل: كل ما في الجدول أعلاه، مع حالات تحميل وخطأ وفراغ مصمَّمة داخل الصفحة.
- مؤجل بقرار من الخادم: إنشاء رحلة من طلب. `POST /v1/orders/:id/trips` مسار عميل
  بشركة، والأدمن بلا شركة، فالورقة تقول ذلك صراحة بدل زر يفشل.
- فجوة في الخادم: لا يوجد مسار أسطول عبر الشركات (`/v1/fleet/trucks` يشترط
  `companyId`)، فشاشة الأسطول تقرأ من `analytics/fleet` و`analytics/drivers`.

## الاختبارات

- `test/admin/admin_models_test.dart` — قراءة ردود الـAPI الفعلية (أعمدة
  `fn_analytics_daily` و`fn_analytics_fleet` و`fn_analytics_drivers`).
- `test/admin/admin_orders_cubit_test.dart` — التصفية والبحث والترتيب والكثافة.
- `test/golden/admin_screens_test.dart` — ٦ لقطات ٣٩٠×٨٤٤ بالخط الحقيقي.
- `test/admin/admin_guard_test.dart` — عميل ومدير شركة لا يصلان للسطح، وأدمن المنصة يصل.
