# ZCargo — الترجمة (i18n)

آخر تحديث: 2026-12-04 02:45 EET

## الحالة الحالية

- البنية شغالة: `l10n.yaml` + `lib/l10n/app_ar.arb` + `lib/l10n/app_en.arb`، والتوليد بـ`flutter gen-l10n` (الملفات المولّدة متتبَّعة في git).
- مفاتيح الترجمة: **181 مفتاح** في كل لغة، ومتطابقة (نفس المفاتيح، ولا نص فارغ) — محروس باختبار.
- التطبيق مقفول على العربية: `lib/app.dart` يمرر `Locale('ar')` و`TextDirection.rtl`. ده مقصود لحد ما تغطية الإنجليزية تبقى كافية.
- اللي لسه جوّه الكود: **1379 سطر فيه نص عربي** في **139 ملف** (بعد ترحيل مراحل السواق وأزرار إجراءاته، وحالة COD المتوقعة). الترجمة الحقيقية لسه في أولها، والبنية جاهزة.

## القاموس المشترك

`lib/core/l10n/status_labels.dart` هو المكان الوحيد لنصوص الحالات:

- `statusLabel(l10n, status)` — كل حالات الـAPI (طلب/رحلة/COD/تحصيل) من الـarb.
- `statusLabelOf(context, status)` — نفس الحاجة من أي widget.
- `ticketStatusLabel(l10n, status)` / `ticketStatusLabelOf(context, status)` — حالات تذاكر الدعم.

قبل كده كانت الحالات مكتوبة عربي جوّه الملف ده + نسخة تانية جوّه `AdminTicket` + نسخة تالتة في `DriverStage`. اتشالت التانيتين وبقى مصدر واحد.

## الحراسة

`test/l10n_test.dart` بيفشل لو:

1. أي حالة من حالات الـAPI مالهاش نص في ar أو en، أو وقعت على `statusUnknown`.
2. مفاتيح ar و en اختلفت، أو فيه مفتاح بنص فارغ.
3. حالات تذاكر الدعم مالهاش ترجمة.

## تقرير التغطية

```
dart run tool/i18n_coverage.dart
```

بيطبع عدد المفاتيح، وعدد الملفات والأسطر اللي فيها نص عربي داخل الكود، وأعلى 15 ملف.

## ترتيب الترحيل المقترح

| الملف | أسطر عربية |
| --- | --- |
| `features/admin/view/admin_strings.dart` | 103 |
| `features/client/view/create_order_page.dart` | 68 |
| `features/driver/view/driver_sheets.dart` | 46 |
| `features/driver/view/driver_trip_detail_page.dart` | 44 |
| `features/driver/view/driver_trips_page.dart` | 32 |
| `features/driver/model/driver_stage.dart` | ✅ اترحّل |
| `features/profile/view/settings_page.dart` | ✅ اترحّل |
| `features/client/view/client_home_page.dart` | ✅ اترحّل |
| `core/offline/offline_queue.dart` | 22 |

`admin_strings.dart` هو أول واحد: كل نصوص لوحة الأدمن مجمّعة فيه أصلاً، فتحويله لـarb خطوة واحدة كبيرة وواضحة.

## ليه مفيش زر تغيير لغة في الإعدادات

لأن en مغطي 111 مفتاح مقابل 1134 سطر لسه جوّه الكود. لو فتحنا التبديل الآن، المستخدم هيشوف شاشة نصها إنجليزي ونصها عربي — ده أسوأ من عربي كامل. الشرط قبل فتح الزر: تغطية الإنجليزية تغطي الشاشات الظاهرة للمستخدم (كل النصوص في `client/` و`driver/` و`profile/` على الأقل)، وساعتها `app.dart` يقرأ اللغة من إعداد محفوظ بدل `Locale('ar')` الثابت.

## قواعد للنص الجديد

1. أي نص واجهة جديد يتكتب مفتاح في `app_ar.arb` + `app_en.arb`، ويُقرأ بـ`AppLocalizations.of(context)`.
2. ممنوع نص عربي حرفي جوّه widget جديد. لو مضطر مؤقتًا، سجّله في التودو إنه لسه.
3. البيانات نفسها (أسماء شركات، مراجع، أرقام لوحات) تفضل زي ما هي بـLTR — مش نص واجهة.
4. أي حالة جديدة من الـAPI تتضاف في `status_labels.dart` + arb + `apiStatuses` في الاختبار.
