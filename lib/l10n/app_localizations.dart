import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'ZCargo'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get logout;

  /// No description provided for @orders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get orders;

  /// No description provided for @orderDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get orderDetails;

  /// No description provided for @tracking.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الشحنة'**
  String get tracking;

  /// No description provided for @wallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get wallet;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get profile;

  /// No description provided for @refreshLocation.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الموقع'**
  String get refreshLocation;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @noOrders.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get noOrders;

  /// No description provided for @status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get status;

  /// No description provided for @reference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get reference;

  /// No description provided for @pickup.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام'**
  String get pickup;

  /// No description provided for @dropoff.
  ///
  /// In ar, this message translates to:
  /// **'التسليم'**
  String get dropoff;

  /// No description provided for @weight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get weight;

  /// No description provided for @lastUpdate.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث'**
  String get lastUpdate;

  /// No description provided for @driverTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلاتي'**
  String get driverTrips;

  /// No description provided for @dispatcherBoard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الحركة'**
  String get dispatcherBoard;

  /// No description provided for @adminDashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة العمليات'**
  String get adminDashboard;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، جرّب تاني'**
  String get errorGeneric;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة، سجّل الدخول من جديد'**
  String get sessionExpired;

  /// No description provided for @permissions.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحيات'**
  String get permissions;

  /// No description provided for @role.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get role;

  /// No description provided for @company.
  ///
  /// In ar, this message translates to:
  /// **'الشركة'**
  String get company;

  /// No description provided for @notConfigured.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق مش قادر يتصل دلوقتي. جرّب تاني بعد شوية.'**
  String get notConfigured;

  /// No description provided for @live.
  ///
  /// In ar, this message translates to:
  /// **'مباشر'**
  String get live;

  /// No description provided for @noPosition.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موقع بعد'**
  String get noPosition;

  /// No description provided for @cod.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عند الاستلام'**
  String get cod;

  /// No description provided for @noCollections.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحصيلات'**
  String get noCollections;

  /// No description provided for @expected.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع'**
  String get expected;

  /// No description provided for @collected.
  ///
  /// In ar, this message translates to:
  /// **'المحصّل'**
  String get collected;

  /// No description provided for @shortfall.
  ///
  /// In ar, this message translates to:
  /// **'نقص في النقدية'**
  String get shortfall;

  /// No description provided for @settlementPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة التسوية'**
  String get settlementPreview;

  /// No description provided for @commission.
  ///
  /// In ar, this message translates to:
  /// **'العمولة'**
  String get commission;

  /// No description provided for @handlingFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم المناولة'**
  String get handlingFee;

  /// No description provided for @netToCompany.
  ///
  /// In ar, this message translates to:
  /// **'صافي الشركة'**
  String get netToCompany;

  /// No description provided for @holdDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام الحجز'**
  String get holdDays;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @collect.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل التحصيل'**
  String get collect;

  /// No description provided for @handover.
  ///
  /// In ar, this message translates to:
  /// **'تسليم النقدية'**
  String get handover;

  /// No description provided for @transactions.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get transactions;

  /// No description provided for @noTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات'**
  String get noTransactions;

  /// No description provided for @available.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get available;

  /// No description provided for @held.
  ///
  /// In ar, this message translates to:
  /// **'المحجوز'**
  String get held;

  /// No description provided for @creditLimit.
  ///
  /// In ar, this message translates to:
  /// **'حد الائتمان'**
  String get creditLimit;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب محفظة لهذا المستخدم'**
  String get noAccount;

  /// No description provided for @noTrips.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رحلات'**
  String get noTrips;

  /// No description provided for @truck.
  ///
  /// In ar, this message translates to:
  /// **'الشاحنة'**
  String get truck;

  /// No description provided for @nextAction.
  ///
  /// In ar, this message translates to:
  /// **'الإجراء التالي'**
  String get nextAction;

  /// No description provided for @cargo.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get cargo;

  /// No description provided for @price.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get price;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لمتابعة شحناتك'**
  String get loginSubtitle;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا صحيحًا'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر 6 أحرف على الأقل'**
  String get invalidPassword;

  /// No description provided for @secureLogin.
  ///
  /// In ar, this message translates to:
  /// **'دخول آمن — لا نحفظ كلمة السر على الجهاز'**
  String get secureLogin;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك'**
  String get greeting;

  /// No description provided for @activeShipments.
  ///
  /// In ar, this message translates to:
  /// **'شحنات نشطة'**
  String get activeShipments;

  /// No description provided for @shipmentUnit.
  ///
  /// In ar, this message translates to:
  /// **'شحنة'**
  String get shipmentUnit;

  /// No description provided for @inTransit.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get inTransit;

  /// No description provided for @delivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get delivered;

  /// No description provided for @recentOrders.
  ///
  /// In ar, this message translates to:
  /// **'أحدث الطلبات'**
  String get recentOrders;

  /// No description provided for @noOrdersHint.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ طلبًا جديدًا ليظهر هنا'**
  String get noOrdersHint;

  /// No description provided for @orderValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الطلب'**
  String get orderValue;

  /// No description provided for @priceOnQuote.
  ///
  /// In ar, this message translates to:
  /// **'السعر عند التسعير'**
  String get priceOnQuote;

  /// No description provided for @route.
  ///
  /// In ar, this message translates to:
  /// **'المسار'**
  String get route;

  /// No description provided for @shipmentDetails.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الشحنة'**
  String get shipmentDetails;

  /// No description provided for @liveTracking.
  ///
  /// In ar, this message translates to:
  /// **'تتبع مباشر'**
  String get liveTracking;

  /// No description provided for @distanceToNext.
  ///
  /// In ar, this message translates to:
  /// **'للمحطة القادمة'**
  String get distanceToNext;

  /// No description provided for @speed.
  ///
  /// In ar, this message translates to:
  /// **'السرعة'**
  String get speed;

  /// No description provided for @openStreetMap.
  ///
  /// In ar, this message translates to:
  /// **'OpenStreetMap'**
  String get openStreetMap;

  /// No description provided for @expectedToCollect.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع تحصيله'**
  String get expectedToCollect;

  /// No description provided for @collectionUnit.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل'**
  String get collectionUnit;

  /// No description provided for @todayTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلات اليوم'**
  String get todayTrips;

  /// No description provided for @myTrips.
  ///
  /// In ar, this message translates to:
  /// **'رحلاتي'**
  String get myTrips;

  /// No description provided for @noActionAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد إجراء متاح'**
  String get noActionAvailable;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @languageSheetHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار لغة القوائم والشاشات المترجمة.'**
  String get languageSheetHint;

  /// No description provided for @languageEnglishSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get languageEnglishSoon;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك'**
  String get welcomeBack;

  /// No description provided for @loginHeroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لمتابعة شحناتك ورحلاتك.'**
  String get loginHeroSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get forgotPassword;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @newToZcargo.
  ///
  /// In ar, this message translates to:
  /// **'جديد على زد كارجو؟'**
  String get newToZcargo;

  /// No description provided for @clientAccount.
  ///
  /// In ar, this message translates to:
  /// **'حساب عميل'**
  String get clientAccount;

  /// No description provided for @joinAsDriver.
  ///
  /// In ar, this message translates to:
  /// **'انضم كسواق'**
  String get joinAsDriver;

  /// No description provided for @homeTab.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTab;

  /// No description provided for @trackShipmentTab.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الشحنة'**
  String get trackShipmentTab;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get editProfile;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الاسم ورقم الهاتف'**
  String get editProfileSubtitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب، العناوين، الإشعارات، الدعم'**
  String get settingsSubtitle;

  /// No description provided for @appGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليل التطبيق'**
  String get appGuide;

  /// No description provided for @appGuideSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف يعمل، والصور وتراخيصها'**
  String get appGuideSubtitle;

  /// No description provided for @myDocuments.
  ///
  /// In ar, this message translates to:
  /// **'مستنداتي'**
  String get myDocuments;

  /// No description provided for @accountType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get accountType;

  /// No description provided for @roleClient.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get roleClient;

  /// No description provided for @roleCompanyManager.
  ///
  /// In ar, this message translates to:
  /// **'مدير شركة'**
  String get roleCompanyManager;

  /// No description provided for @rolePlatformOperator.
  ///
  /// In ar, this message translates to:
  /// **'مشغّل المنصة'**
  String get rolePlatformOperator;

  /// No description provided for @rolePartnerDriver.
  ///
  /// In ar, this message translates to:
  /// **'سائق شريك'**
  String get rolePartnerDriver;

  /// No description provided for @welcomeFallback.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك'**
  String get welcomeFallback;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @signOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In ar, this message translates to:
  /// **'هتحتاج تسجل دخول تاني عشان تشوف شحناتك.'**
  String get signOutBody;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @notificationsOn.
  ///
  /// In ar, this message translates to:
  /// **'مفعّلة'**
  String get notificationsOn;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get details;

  /// No description provided for @statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get statusDraft;

  /// No description provided for @statusQuoted.
  ///
  /// In ar, this message translates to:
  /// **'تم التسعير'**
  String get statusQuoted;

  /// No description provided for @statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get statusConfirmed;

  /// No description provided for @statusScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدولة'**
  String get statusScheduled;

  /// No description provided for @statusAssigned.
  ///
  /// In ar, this message translates to:
  /// **'تم تعيين الشحنة'**
  String get statusAssigned;

  /// No description provided for @statusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get statusInProgress;

  /// No description provided for @statusDriverEnRoute.
  ///
  /// In ar, this message translates to:
  /// **'السائق في الطريق للاستلام'**
  String get statusDriverEnRoute;

  /// No description provided for @statusAtPickup.
  ///
  /// In ar, this message translates to:
  /// **'عند نقطة الاستلام'**
  String get statusAtPickup;

  /// No description provided for @statusLoaded.
  ///
  /// In ar, this message translates to:
  /// **'تم التحميل'**
  String get statusLoaded;

  /// No description provided for @statusInTransit.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get statusInTransit;

  /// No description provided for @statusAtDropoff.
  ///
  /// In ar, this message translates to:
  /// **'عند نقطة التسليم'**
  String get statusAtDropoff;

  /// No description provided for @statusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get statusDelivered;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get statusCompleted;

  /// No description provided for @statusFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت'**
  String get statusFailed;

  /// No description provided for @statusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get statusClosed;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get statusCancelled;

  /// No description provided for @statusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التحصيل'**
  String get statusPending;

  /// No description provided for @statusCollected.
  ///
  /// In ar, this message translates to:
  /// **'تم التحصيل'**
  String get statusCollected;

  /// No description provided for @statusSettled.
  ///
  /// In ar, this message translates to:
  /// **'تمت التسوية'**
  String get statusSettled;

  /// No description provided for @statusShort.
  ///
  /// In ar, this message translates to:
  /// **'نقص في النقدية'**
  String get statusShort;

  /// No description provided for @statusRefused.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get statusRefused;

  /// No description provided for @statusReturned.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get statusReturned;

  /// No description provided for @statusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف'**
  String get statusUnknown;

  /// No description provided for @ticketOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get ticketOpen;

  /// No description provided for @ticketAnswered.
  ///
  /// In ar, this message translates to:
  /// **'تم الرد'**
  String get ticketAnswered;

  /// No description provided for @ticketClosed.
  ///
  /// In ar, this message translates to:
  /// **'مقفولة'**
  String get ticketClosed;

  /// No description provided for @noCompanyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مش مربوط بشركة'**
  String get noCompanyTitle;

  /// No description provided for @noCompanyBody.
  ///
  /// In ar, this message translates to:
  /// **'دخلت بنجاح، لكن حسابك لسه مش مربوط بشركة على زد كارجو. الطلبات والشحنات بتحتاج شركة مربوطة.'**
  String get noCompanyBody;

  /// No description provided for @noCompanyHint.
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم أو مسؤول الشركة عشان يربط حسابك، وبعدها سجّل دخول تاني.'**
  String get noCompanyHint;

  /// No description provided for @signedInAs.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل بـ'**
  String get signedInAs;

  /// No description provided for @collectionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} تحصيل'**
  String collectionsCount(int count);

  /// No description provided for @driverStageScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدولة'**
  String get driverStageScheduled;

  /// No description provided for @driverStageAssigned.
  ///
  /// In ar, this message translates to:
  /// **'مُسندة لك'**
  String get driverStageAssigned;

  /// No description provided for @driverStageEnRoute.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق للاستلام'**
  String get driverStageEnRoute;

  /// No description provided for @driverStageAtPickup.
  ///
  /// In ar, this message translates to:
  /// **'عند الاستلام'**
  String get driverStageAtPickup;

  /// No description provided for @driverStageLoaded.
  ///
  /// In ar, this message translates to:
  /// **'تم التحميل'**
  String get driverStageLoaded;

  /// No description provided for @driverStageInTransit.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get driverStageInTransit;

  /// No description provided for @driverStageAtDropoff.
  ///
  /// In ar, this message translates to:
  /// **'عند التسليم'**
  String get driverStageAtDropoff;

  /// No description provided for @driverStageDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get driverStageDelivered;

  /// No description provided for @driverStageCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get driverStageCompleted;

  /// No description provided for @driverStageClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get driverStageClosed;

  /// No description provided for @driverStageCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get driverStageCancelled;

  /// No description provided for @driverStageFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت'**
  String get driverStageFailed;

  /// No description provided for @driverActionEnRoute.
  ///
  /// In ar, this message translates to:
  /// **'قبول الرحلة والتحرك'**
  String get driverActionEnRoute;

  /// No description provided for @driverActionAtPickup.
  ///
  /// In ar, this message translates to:
  /// **'وصلت نقطة الاستلام'**
  String get driverActionAtPickup;

  /// No description provided for @driverActionLoaded.
  ///
  /// In ar, this message translates to:
  /// **'تم التحميل'**
  String get driverActionLoaded;

  /// No description provided for @driverActionStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء الرحلة'**
  String get driverActionStart;

  /// No description provided for @driverActionAtDropoff.
  ///
  /// In ar, this message translates to:
  /// **'وصلت نقطة التسليم'**
  String get driverActionAtDropoff;

  /// No description provided for @driverActionDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التسليم'**
  String get driverActionDelivered;

  /// No description provided for @driverActionFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت الرحلة'**
  String get driverActionFailed;

  /// No description provided for @driverActionCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get driverActionCancel;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsSectionAccount;

  /// No description provided for @settingsProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get settingsProfile;

  /// No description provided for @settingsNameUnset.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدد الاسم'**
  String get settingsNameUnset;

  /// No description provided for @settingsEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get settingsEmail;

  /// No description provided for @settingsPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get settingsPhone;

  /// No description provided for @settingsPhoneMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يُضف'**
  String get settingsPhoneMissing;

  /// No description provided for @settingsSectionService.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get settingsSectionService;

  /// No description provided for @settingsAddresses.
  ///
  /// In ar, this message translates to:
  /// **'العناوين المحفوظة'**
  String get settingsAddresses;

  /// No description provided for @settingsAddressesSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام والتسليم'**
  String get settingsAddressesSubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsNotifications;

  /// No description provided for @settingsUnread.
  ///
  /// In ar, this message translates to:
  /// **'{count} غير مقروء'**
  String settingsUnread(int count);

  /// No description provided for @settingsNoNew.
  ///
  /// In ar, this message translates to:
  /// **'لا جديد'**
  String get settingsNoNew;

  /// No description provided for @settingsNotifPrefs.
  ///
  /// In ar, this message translates to:
  /// **'تفضيلات الإشعارات'**
  String get settingsNotifPrefs;

  /// No description provided for @settingsNotifPrefsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار اللي يوصلك وإيه لأ'**
  String get settingsNotifPrefsSubtitle;

  /// No description provided for @settingsSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get settingsSupport;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تذاكر ومتابعة'**
  String get settingsSupportSubtitle;

  /// No description provided for @settingsSectionApp.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get settingsSectionApp;

  /// No description provided for @settingsGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليل التطبيق'**
  String get settingsGuide;

  /// No description provided for @settingsGuideSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف يعمل، والصور وتراخيصها'**
  String get settingsGuideSubtitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageValue.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsLanguageValue;

  /// No description provided for @settingsLanguageValueEn.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsLanguageValueEn;

  /// No description provided for @settingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف نستخدم بياناتك'**
  String get settingsPrivacySubtitle;

  /// No description provided for @settingsTerms.
  ///
  /// In ar, this message translates to:
  /// **'شروط الاستخدام'**
  String get settingsTerms;

  /// No description provided for @settingsTermsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'شروط خدمة زد كارجو'**
  String get settingsTermsSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن زد كارجو'**
  String get settingsAbout;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار 1.1.0'**
  String get settingsAboutSubtitle;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي للحساب والبيانات'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب؟'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'هيتحذف حسابك على زد كارجو نهائيًا مع الملف والبيانات المرتبطة بالتطبيق، ومش هتقدر تسجّل دخول بنفس البريد. الشحنات الجارية أو السجلات المحاسبية قد تُحفظ للمدة اللي يطلبها القانون زي ما موضّح في سياسة الخصوصية.'**
  String get settingsDeleteAccountBody;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsDeleteAccountFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الحساب ({code}). جرّب تاني أو كلّم الدعم.'**
  String settingsDeleteAccountFailed(String code);

  /// No description provided for @settingsSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get settingsSignOut;

  /// No description provided for @settingsOpenLinkFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الرابط'**
  String get settingsOpenLinkFailed;

  /// No description provided for @legalTermsBody.
  ///
  /// In ar, this message translates to:
  /// **'زد كارجو خدمة شحن ولوجستيات للشركات والأفراد داخل مصر.\n\nباستخدامك للتطبيق توافق على طلب ومتابعة الشحنات بحسن نية، وإدخال بيانات استلام وتسليم صحيحة، وتسوية المستحقات بالتحصيل عند التسليم أو تسوية الشركة حسب الاتفاق مع زد كارجو.\n\nعلى السائقين والشركاء رفع مستندات تحقق صحيحة فقط. صور وفيديوهات إثبات الشحنة تُستخدم لتأكيد الاستلام والتسليم.\n\nيحق لزد كارجو إيقاف الحسابات اللي بتسيء استخدام الخدمة أو بتقدّم مستندات مزوّرة أو بتخالف القانون. التوفر والأسعار وأوقات النقل قد تختلف حسب المسار والظروف.\n\nلتفاصيل الخصوصية راجع سياسة الخصوصية. لأي سؤال عن الحساب أو الفوترة استخدم الدعم من التطبيق.'**
  String get legalTermsBody;

  /// No description provided for @clientHomeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك'**
  String get clientHomeGreeting;

  /// No description provided for @clientHomeGreetingName.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String clientHomeGreetingName(String name);

  /// No description provided for @clientHomePrompt.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي محتاج تشحنه النهاردة؟'**
  String get clientHomePrompt;

  /// No description provided for @clientHomeServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get clientHomeServices;

  /// No description provided for @clientHomeHeroFallback.
  ///
  /// In ar, this message translates to:
  /// **'خدمات نقل وشحن البضائع'**
  String get clientHomeHeroFallback;

  /// No description provided for @clientHomeServiceFurniture.
  ///
  /// In ar, this message translates to:
  /// **'نقل أثاث'**
  String get clientHomeServiceFurniture;

  /// No description provided for @clientHomeServiceFurnitureSub.
  ///
  /// In ar, this message translates to:
  /// **'من وإلى باب البيت'**
  String get clientHomeServiceFurnitureSub;

  /// No description provided for @clientHomeServiceGovernorates.
  ///
  /// In ar, this message translates to:
  /// **'شحن محافظات'**
  String get clientHomeServiceGovernorates;

  /// No description provided for @clientHomeServiceGovernoratesSub.
  ///
  /// In ar, this message translates to:
  /// **'بين كل المحافظات'**
  String get clientHomeServiceGovernoratesSub;

  /// No description provided for @clientHomeServiceParcel.
  ///
  /// In ar, this message translates to:
  /// **'شحن طرد'**
  String get clientHomeServiceParcel;

  /// No description provided for @clientHomeServiceParcelSub.
  ///
  /// In ar, this message translates to:
  /// **'طرود صغيرة'**
  String get clientHomeServiceParcelSub;

  /// No description provided for @clientHomeServiceFreight.
  ///
  /// In ar, this message translates to:
  /// **'شحن بضائع'**
  String get clientHomeServiceFreight;

  /// No description provided for @clientHomeServiceFreightSub.
  ///
  /// In ar, this message translates to:
  /// **'حمولات تجارية'**
  String get clientHomeServiceFreightSub;

  /// No description provided for @clientHomeServiceTracking.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الشحنة'**
  String get clientHomeServiceTracking;

  /// No description provided for @clientHomeServiceTrackingSub.
  ///
  /// In ar, this message translates to:
  /// **'موقع مباشر'**
  String get clientHomeServiceTrackingSub;

  /// No description provided for @clientHomeServiceSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get clientHomeServiceSupport;

  /// No description provided for @clientHomeServiceSupportSub.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get clientHomeServiceSupportSub;

  /// No description provided for @clientHomeIntlShipping.
  ///
  /// In ar, this message translates to:
  /// **'شحن دولي'**
  String get clientHomeIntlShipping;

  /// No description provided for @clientHomeIntlShippingSub.
  ///
  /// In ar, this message translates to:
  /// **'من وإلى مصر — سعر ومدة متوقعة'**
  String get clientHomeIntlShippingSub;

  /// No description provided for @clientHomeOrderNow.
  ///
  /// In ar, this message translates to:
  /// **'لطلب شحنة الآن'**
  String get clientHomeOrderNow;

  /// No description provided for @statusAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متاحة'**
  String get statusAvailable;

  /// No description provided for @statusOnTrip.
  ///
  /// In ar, this message translates to:
  /// **'في رحلة'**
  String get statusOnTrip;

  /// No description provided for @statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActive;

  /// No description provided for @statusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get statusSuspended;

  /// No description provided for @createOrderTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب شحن جديد'**
  String get createOrderTitle;

  /// No description provided for @createRouteIntl.
  ///
  /// In ar, this message translates to:
  /// **'مسار الشحنة'**
  String get createRouteIntl;

  /// No description provided for @createRouteDomestic.
  ///
  /// In ar, this message translates to:
  /// **'الاستلام والتسليم'**
  String get createRouteDomestic;

  /// No description provided for @createCargoSection.
  ///
  /// In ar, this message translates to:
  /// **'الحمولة'**
  String get createCargoSection;

  /// No description provided for @createIntlSection.
  ///
  /// In ar, this message translates to:
  /// **'الشحن الدولي'**
  String get createIntlSection;

  /// No description provided for @createExtraSection.
  ///
  /// In ar, this message translates to:
  /// **'بيانات إضافية'**
  String get createExtraSection;

  /// No description provided for @createShippingMode.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الشحن'**
  String get createShippingMode;

  /// No description provided for @modeSea.
  ///
  /// In ar, this message translates to:
  /// **'بحري'**
  String get modeSea;

  /// No description provided for @modeAir.
  ///
  /// In ar, this message translates to:
  /// **'جوي'**
  String get modeAir;

  /// No description provided for @createSeaRate.
  ///
  /// In ar, this message translates to:
  /// **'45 ج.م/كجم'**
  String get createSeaRate;

  /// No description provided for @createAirRate.
  ///
  /// In ar, this message translates to:
  /// **'320 ج.م/كجم'**
  String get createAirRate;

  /// No description provided for @createIncoterm.
  ///
  /// In ar, this message translates to:
  /// **'شروط التسليم'**
  String get createIncoterm;

  /// No description provided for @createClientRef.
  ///
  /// In ar, this message translates to:
  /// **'مرجع داخلي (اختياري)'**
  String get createClientRef;

  /// No description provided for @createCargoDesc.
  ///
  /// In ar, this message translates to:
  /// **'وصف البضاعة (اختياري)'**
  String get createCargoDesc;

  /// No description provided for @createCargoDescHint.
  ///
  /// In ar, this message translates to:
  /// **'أثاث مكتبي مفكك'**
  String get createCargoDescHint;

  /// No description provided for @createSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الطلب وتسعيره'**
  String get createSubmit;

  /// No description provided for @createPricingIntl.
  ///
  /// In ar, this message translates to:
  /// **'السعر بيتحسب من الوزن الحجمي والشحن والجمارك والمستندات، وبتشوف التفاصيل بعد الإرسال.'**
  String get createPricingIntl;

  /// No description provided for @createPricingDomestic.
  ///
  /// In ar, this message translates to:
  /// **'السعر بيتحسب من المسافة ونوع العربية والإضافات، وبتشوف التفاصيل بعد الإرسال.'**
  String get createPricingDomestic;

  /// No description provided for @createNoAddresses.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عناوين محفوظة. أضف عنواناً بإحداثياته ليُحسب المسار.'**
  String get createNoAddresses;

  /// No description provided for @createAddAddress.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عنوان'**
  String get createAddAddress;

  /// No description provided for @createPickupAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الاستلام'**
  String get createPickupAddress;

  /// No description provided for @createDropoffAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان التسليم'**
  String get createDropoffAddress;

  /// No description provided for @createPickupRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر عنوان الاستلام'**
  String get createPickupRequired;

  /// No description provided for @createDropoffRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر عنوان التسليم'**
  String get createDropoffRequired;

  /// No description provided for @createTruckClass.
  ///
  /// In ar, this message translates to:
  /// **'فئة الشاحنة'**
  String get createTruckClass;

  /// No description provided for @createTruckClassRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر فئة الشاحنة'**
  String get createTruckClassRequired;

  /// No description provided for @createOriginCountry.
  ///
  /// In ar, this message translates to:
  /// **'بلد المنشأ'**
  String get createOriginCountry;

  /// No description provided for @createDestCountry.
  ///
  /// In ar, this message translates to:
  /// **'بلد الوصول'**
  String get createDestCountry;

  /// No description provided for @createDestCountryHint.
  ///
  /// In ar, this message translates to:
  /// **'السعودية'**
  String get createDestCountryHint;

  /// No description provided for @createOriginCity.
  ///
  /// In ar, this message translates to:
  /// **'مدينة الشحن'**
  String get createOriginCity;

  /// No description provided for @createOriginCityHint.
  ///
  /// In ar, this message translates to:
  /// **'الإسكندرية'**
  String get createOriginCityHint;

  /// No description provided for @createDestCity.
  ///
  /// In ar, this message translates to:
  /// **'مدينة الوصول'**
  String get createDestCity;

  /// No description provided for @createDestCityHint.
  ///
  /// In ar, this message translates to:
  /// **'جدة'**
  String get createDestCityHint;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get requiredField;

  /// No description provided for @volumeM3.
  ///
  /// In ar, this message translates to:
  /// **'الحجم (م³)'**
  String get volumeM3;

  /// No description provided for @createWeightInvalid.
  ///
  /// In ar, this message translates to:
  /// **'وزن غير صحيح'**
  String get createWeightInvalid;

  /// No description provided for @createVolumeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'حجم غير صحيح'**
  String get createVolumeInvalid;

  /// No description provided for @createNeedsCooling.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج تبريد'**
  String get createNeedsCooling;

  /// No description provided for @createNeedsCoolingHint.
  ///
  /// In ar, this message translates to:
  /// **'شاحنة مبردة ورسوم تبريد'**
  String get createNeedsCoolingHint;

  /// No description provided for @createScopeDomestic.
  ///
  /// In ar, this message translates to:
  /// **'داخل مصر'**
  String get createScopeDomestic;

  /// No description provided for @createScopeIntl.
  ///
  /// In ar, this message translates to:
  /// **'شحن دولي'**
  String get createScopeIntl;

  /// No description provided for @createResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الطلب'**
  String get createResultTitle;

  /// No description provided for @createOrderNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get createOrderNo;

  /// No description provided for @createReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get createReference;

  /// No description provided for @createChargeableWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن الحجمي'**
  String get createChargeableWeight;

  /// No description provided for @createFreight.
  ///
  /// In ar, this message translates to:
  /// **'الشحن'**
  String get createFreight;

  /// No description provided for @createCustoms.
  ///
  /// In ar, this message translates to:
  /// **'الجمارك'**
  String get createCustoms;

  /// No description provided for @createDocs.
  ///
  /// In ar, this message translates to:
  /// **'المستندات'**
  String get createDocs;

  /// No description provided for @createModeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطريقة'**
  String get createModeLabel;

  /// No description provided for @createDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة'**
  String get createDistance;

  /// No description provided for @createBaseFare.
  ///
  /// In ar, this message translates to:
  /// **'أجرة أساس'**
  String get createBaseFare;

  /// No description provided for @createDistanceFare.
  ///
  /// In ar, this message translates to:
  /// **'أجرة المسافة'**
  String get createDistanceFare;

  /// No description provided for @createWeightFare.
  ///
  /// In ar, this message translates to:
  /// **'أجرة الوزن'**
  String get createWeightFare;

  /// No description provided for @createCoolingFee.
  ///
  /// In ar, this message translates to:
  /// **'تبريد'**
  String get createCoolingFee;

  /// No description provided for @createTaxPercent.
  ///
  /// In ar, this message translates to:
  /// **'ضريبة ({percent}%)'**
  String createTaxPercent(String percent);

  /// No description provided for @createTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get createTotal;

  /// No description provided for @createQuoteIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئ الطلب لكن التسعير لم يكتمل ({error}).'**
  String createQuoteIncomplete(String error);

  /// No description provided for @createViewOrder.
  ///
  /// In ar, this message translates to:
  /// **'عرض الطلب'**
  String get createViewOrder;

  /// No description provided for @createErrDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة غير متاحة: العنوان المحفوظ لا يحتوي إحداثيات. أضف العنوان بإحداثياته من صفحة العناوين.'**
  String get createErrDistance;

  /// No description provided for @createErrCargo.
  ///
  /// In ar, this message translates to:
  /// **'الوزن والحجم مطلوبان وأكبر من صفر.'**
  String get createErrCargo;

  /// No description provided for @createErrNetwork.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت. اتأكد من الشبكة وجرّب تاني.'**
  String get createErrNetwork;

  /// No description provided for @createErrGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إنشاء الطلب ({code}).'**
  String createErrGeneric(String code);

  /// No description provided for @createAddressJoin.
  ///
  /// In ar, this message translates to:
  /// **'{city}، {country}'**
  String createAddressJoin(String city, String country);

  /// No description provided for @createOriginCountryDefault.
  ///
  /// In ar, this message translates to:
  /// **'مصر'**
  String get createOriginCountryDefault;

  /// No description provided for @unitKg.
  ///
  /// In ar, this message translates to:
  /// **'{value} كجم'**
  String unitKg(String value);

  /// No description provided for @unitKm.
  ///
  /// In ar, this message translates to:
  /// **'{value} كم'**
  String unitKm(String value);

  /// No description provided for @moneyEgp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String moneyEgp(String amount);

  /// No description provided for @createErrWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن أكبر من سعة الشاحنة المختارة. اختر شاحنة أكبر أو قلّل الحمولة. الشحن الزائد على مسؤولية العميل دون أدنى مسؤولية على الشركة.'**
  String get createErrWeight;

  /// No description provided for @createErrVolume.
  ///
  /// In ar, this message translates to:
  /// **'الحجم أكبر من سعة الشاحنة المختارة. اختر شاحنة أكبر أو قلّل الحجم. الشحن الزائد على مسؤولية العميل دون أدنى مسؤولية على الشركة.'**
  String get createErrVolume;

  /// No description provided for @createErrCooling.
  ///
  /// In ar, this message translates to:
  /// **'الشاحنة المختارة مش مبردة. اختر شاحنة مبردة أو ألغِ التبريد.'**
  String get createErrCooling;

  /// No description provided for @adminAccessDenied.
  ///
  /// In ar, this message translates to:
  /// **'مكتب العمليات مقصور على أدمن المنصة'**
  String get adminAccessDenied;

  /// No description provided for @adminAccessDeniedHint.
  ///
  /// In ar, this message translates to:
  /// **'حسابك مش مفعّل كمدير. كلّم صاحب الحساب لو المفروض يكون عندك الصلاحية دي.'**
  String get adminAccessDeniedHint;

  /// No description provided for @adminOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get adminOrders;

  /// No description provided for @adminFleet.
  ///
  /// In ar, this message translates to:
  /// **'الأسطول'**
  String get adminFleet;

  /// No description provided for @adminCustomers.
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get adminCustomers;

  /// No description provided for @adminMoney.
  ///
  /// In ar, this message translates to:
  /// **'النقدية'**
  String get adminMoney;

  /// No description provided for @adminRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get adminRefresh;

  /// No description provided for @adminTodayRevenue.
  ///
  /// In ar, this message translates to:
  /// **'إيراد اليوم'**
  String get adminTodayRevenue;

  /// No description provided for @adminTodayVolume.
  ///
  /// In ar, this message translates to:
  /// **'حجم اليوم'**
  String get adminTodayVolume;

  /// No description provided for @adminLastSevenDays.
  ///
  /// In ar, this message translates to:
  /// **'حجم آخر ٧ أيام'**
  String get adminLastSevenDays;

  /// No description provided for @adminCodTitle.
  ///
  /// In ar, this message translates to:
  /// **'النقدية عند الاستلام'**
  String get adminCodTitle;

  /// No description provided for @adminNeedsAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباه'**
  String get adminNeedsAttention;

  /// No description provided for @adminQuickTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات سريعة'**
  String get adminQuickTools;

  /// No description provided for @adminSystemState.
  ///
  /// In ar, this message translates to:
  /// **'حالة النظام'**
  String get adminSystemState;

  /// No description provided for @adminOrdersLabel.
  ///
  /// In ar, this message translates to:
  /// **'طلب'**
  String get adminOrdersLabel;

  /// No description provided for @adminTripsLabel.
  ///
  /// In ar, this message translates to:
  /// **'رحلة'**
  String get adminTripsLabel;

  /// No description provided for @adminCompletedLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get adminCompletedLabel;

  /// No description provided for @adminCommissionLabel.
  ///
  /// In ar, this message translates to:
  /// **'عمولة'**
  String get adminCommissionLabel;

  /// No description provided for @adminPendingPayoutsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعويضات'**
  String get adminPendingPayoutsLabel;

  /// No description provided for @adminOwedToShippers.
  ///
  /// In ar, this message translates to:
  /// **'مستحق للشاحنين'**
  String get adminOwedToShippers;

  /// No description provided for @adminDriverShortages.
  ///
  /// In ar, this message translates to:
  /// **'نقص عند السائقين'**
  String get adminDriverShortages;

  /// No description provided for @adminAwaitingSettlement.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر التسوية'**
  String get adminAwaitingSettlement;

  /// No description provided for @adminLedgerBalanced.
  ///
  /// In ar, this message translates to:
  /// **'الدفتر متوازن'**
  String get adminLedgerBalanced;

  /// No description provided for @adminLedgerImbalance.
  ///
  /// In ar, this message translates to:
  /// **'الدفتر غير متوازن'**
  String get adminLedgerImbalance;

  /// No description provided for @adminSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم الطلب، اللوحة، السائق أو المسار'**
  String get adminSearchHint;

  /// No description provided for @adminAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get adminAll;

  /// No description provided for @adminScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدول'**
  String get adminScheduled;

  /// No description provided for @adminAssigned.
  ///
  /// In ar, this message translates to:
  /// **'معيّن'**
  String get adminAssigned;

  /// No description provided for @adminInTransit.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get adminInTransit;

  /// No description provided for @adminDelivered.
  ///
  /// In ar, this message translates to:
  /// **'مسلَّم'**
  String get adminDelivered;

  /// No description provided for @adminCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get adminCancelled;

  /// No description provided for @adminNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get adminNewest;

  /// No description provided for @adminHighestValue.
  ///
  /// In ar, this message translates to:
  /// **'الأعلى قيمة'**
  String get adminHighestValue;

  /// No description provided for @adminVisibleOrders.
  ///
  /// In ar, this message translates to:
  /// **'ظاهر'**
  String get adminVisibleOrders;

  /// No description provided for @adminVisibleValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الظاهر'**
  String get adminVisibleValue;

  /// No description provided for @adminUnassigned.
  ///
  /// In ar, this message translates to:
  /// **'بلا تعيين'**
  String get adminUnassigned;

  /// No description provided for @adminNoOrders.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بهذه التصفية'**
  String get adminNoOrders;

  /// No description provided for @adminNoOrdersHint.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الحالة أو امسح البحث'**
  String get adminNoOrdersHint;

  /// No description provided for @adminAssign.
  ///
  /// In ar, this message translates to:
  /// **'تعيين'**
  String get adminAssign;

  /// No description provided for @adminChangeStatus.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الحالة'**
  String get adminChangeStatus;

  /// No description provided for @adminDetails.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get adminDetails;

  /// No description provided for @adminNoTrip.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رحلة لهذا الطلب بعد، فلا يمكن التعيين ولا تغيير الحالة'**
  String get adminNoTrip;

  /// No description provided for @adminAssignTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعيين شاحنة وسائق'**
  String get adminAssignTitle;

  /// No description provided for @adminTruck.
  ///
  /// In ar, this message translates to:
  /// **'الشاحنة'**
  String get adminTruck;

  /// No description provided for @adminDriver.
  ///
  /// In ar, this message translates to:
  /// **'السائق'**
  String get adminDriver;

  /// No description provided for @adminConfirmAssign.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التعيين'**
  String get adminConfirmAssign;

  /// No description provided for @adminOverrideTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير حالة الرحلة'**
  String get adminOverrideTitle;

  /// No description provided for @adminReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب التغيير (٣ أحرف على الأقل)'**
  String get adminReason;

  /// No description provided for @adminReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سببًا واضحًا قبل التنفيذ'**
  String get adminReasonRequired;

  /// No description provided for @adminApply.
  ///
  /// In ar, this message translates to:
  /// **'تنفيذ'**
  String get adminApply;

  /// No description provided for @adminDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get adminDone;

  /// No description provided for @adminTrucks.
  ///
  /// In ar, this message translates to:
  /// **'الشاحنات'**
  String get adminTrucks;

  /// No description provided for @adminDrivers.
  ///
  /// In ar, this message translates to:
  /// **'السائقون'**
  String get adminDrivers;

  /// No description provided for @adminTruckClasses.
  ///
  /// In ar, this message translates to:
  /// **'فئات الشاحنات'**
  String get adminTruckClasses;

  /// No description provided for @adminDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المستندات'**
  String get adminDocuments;

  /// No description provided for @adminUtilisation.
  ///
  /// In ar, this message translates to:
  /// **'التشغيل'**
  String get adminUtilisation;

  /// No description provided for @adminRevenue.
  ///
  /// In ar, this message translates to:
  /// **'الإيراد'**
  String get adminRevenue;

  /// No description provided for @adminOnTime.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام بالموعد'**
  String get adminOnTime;

  /// No description provided for @adminEarnings.
  ///
  /// In ar, this message translates to:
  /// **'المستحقات'**
  String get adminEarnings;

  /// No description provided for @adminRating.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get adminRating;

  /// No description provided for @adminSuspend.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get adminSuspend;

  /// No description provided for @adminActivate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get adminActivate;

  /// No description provided for @adminNoFleet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شاحنات في الأسطول'**
  String get adminNoFleet;

  /// No description provided for @adminNoDrivers.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سائقون'**
  String get adminNoDrivers;

  /// No description provided for @adminNoTypes.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات شاحنات'**
  String get adminNoTypes;

  /// No description provided for @adminBaseFare.
  ///
  /// In ar, this message translates to:
  /// **'أجرة أساسية'**
  String get adminBaseFare;

  /// No description provided for @adminPerKm.
  ///
  /// In ar, this message translates to:
  /// **'لكل كيلومتر'**
  String get adminPerKm;

  /// No description provided for @adminPerTonOverFirst.
  ///
  /// In ar, this message translates to:
  /// **'لكل طن زائد'**
  String get adminPerTonOverFirst;

  /// No description provided for @adminCoolingFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم تبريد'**
  String get adminCoolingFee;

  /// No description provided for @adminCapacity.
  ///
  /// In ar, this message translates to:
  /// **'السعة'**
  String get adminCapacity;

  /// No description provided for @adminRefrigerated.
  ///
  /// In ar, this message translates to:
  /// **'مبرد'**
  String get adminRefrigerated;

  /// No description provided for @adminNoPricing.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قاعدة تسعير لهذه الفئة'**
  String get adminNoPricing;

  /// No description provided for @adminTotalReceivable.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المستحقات'**
  String get adminTotalReceivable;

  /// No description provided for @adminOverLimit.
  ///
  /// In ar, this message translates to:
  /// **'متجاوز الحد'**
  String get adminOverLimit;

  /// No description provided for @adminCreditLimit.
  ///
  /// In ar, this message translates to:
  /// **'حد الائتمان'**
  String get adminCreditLimit;

  /// No description provided for @adminReceivable.
  ///
  /// In ar, this message translates to:
  /// **'المستحق'**
  String get adminReceivable;

  /// No description provided for @adminNoCustomers.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات عملاء'**
  String get adminNoCustomers;

  /// No description provided for @adminOwnerCompany.
  ///
  /// In ar, this message translates to:
  /// **'شركة'**
  String get adminOwnerCompany;

  /// No description provided for @adminOwnerClient.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get adminOwnerClient;

  /// No description provided for @adminOwnerDriver.
  ///
  /// In ar, this message translates to:
  /// **'سائق'**
  String get adminOwnerDriver;

  /// No description provided for @adminOwnerPlatform.
  ///
  /// In ar, this message translates to:
  /// **'المنصة'**
  String get adminOwnerPlatform;

  /// No description provided for @adminExpected.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع'**
  String get adminExpected;

  /// No description provided for @adminCollected.
  ///
  /// In ar, this message translates to:
  /// **'المحصّل'**
  String get adminCollected;

  /// No description provided for @adminNet.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get adminNet;

  /// No description provided for @adminSettle.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get adminSettle;

  /// No description provided for @adminShortfall.
  ///
  /// In ar, this message translates to:
  /// **'نقص نقدية'**
  String get adminShortfall;

  /// No description provided for @adminNoCollections.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحصيلات'**
  String get adminNoCollections;

  /// No description provided for @adminSettleConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تسوية هذا التحصيل إلى محفظة الشاحن؟'**
  String get adminSettleConfirm;

  /// No description provided for @adminCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get adminCancel;

  /// No description provided for @adminPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحصيل'**
  String get adminPending;

  /// No description provided for @adminSettled.
  ///
  /// In ar, this message translates to:
  /// **'مسوّى'**
  String get adminSettled;

  /// No description provided for @adminShortStatus.
  ///
  /// In ar, this message translates to:
  /// **'نقص'**
  String get adminShortStatus;

  /// No description provided for @adminCollectedStatus.
  ///
  /// In ar, this message translates to:
  /// **'محصَّل'**
  String get adminCollectedStatus;

  /// No description provided for @adminStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get adminStatusLabel;

  /// No description provided for @adminCompany.
  ///
  /// In ar, this message translates to:
  /// **'الشركة'**
  String get adminCompany;

  /// No description provided for @adminDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة'**
  String get adminDistance;

  /// No description provided for @adminWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get adminWeight;

  /// No description provided for @adminAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get adminAmount;

  /// No description provided for @adminPlate.
  ///
  /// In ar, this message translates to:
  /// **'اللوحة'**
  String get adminPlate;

  /// No description provided for @adminTruckClass.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get adminTruckClass;

  /// No description provided for @sheetDeliveryProof.
  ///
  /// In ar, this message translates to:
  /// **'إثبات التسليم'**
  String get sheetDeliveryProof;

  /// No description provided for @sheetReceiverName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستلم'**
  String get sheetReceiverName;

  /// No description provided for @sheetNoteOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get sheetNoteOptional;

  /// No description provided for @sheetOpeningCamera.
  ///
  /// In ar, this message translates to:
  /// **'بنفتح الكاميرا...'**
  String get sheetOpeningCamera;

  /// No description provided for @sheetTakePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة التسليم'**
  String get sheetTakePhoto;

  /// No description provided for @sheetPhotoTaken.
  ///
  /// In ar, this message translates to:
  /// **'صورة اتالتقطت — غيّرها'**
  String get sheetPhotoTaken;

  /// No description provided for @sheetConfirmDelivery.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التسليم'**
  String get sheetConfirmDelivery;

  /// No description provided for @sheetRoadIssue.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في الطريق'**
  String get sheetRoadIssue;

  /// No description provided for @sheetDetailsOptional.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل (اختياري)'**
  String get sheetDetailsOptional;

  /// No description provided for @sheetSendOperator.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمشغّل'**
  String get sheetSendOperator;

  /// No description provided for @sheetTripFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت الرحلة'**
  String get sheetTripFailed;

  /// No description provided for @sheetPickReason.
  ///
  /// In ar, this message translates to:
  /// **'اختر السبب. الإغلاق نهائي ولا يمكن الرجوع عنه من التطبيق.'**
  String get sheetPickReason;

  /// No description provided for @sheetConfirmFailure.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التعذّر'**
  String get sheetConfirmFailure;

  /// No description provided for @sheetCashCollection.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل نقدي'**
  String get sheetCashCollection;

  /// No description provided for @sheetAmountDue.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب تحصيله'**
  String get sheetAmountDue;

  /// No description provided for @sheetAmountReceived.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم (ج.م)'**
  String get sheetAmountReceived;

  /// No description provided for @sheetAmountMatches.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ مطابق'**
  String get sheetAmountMatches;

  /// No description provided for @sheetShortTitle.
  ///
  /// In ar, this message translates to:
  /// **'نقص {amount}'**
  String sheetShortTitle(String amount);

  /// No description provided for @sheetShortMsg.
  ///
  /// In ar, this message translates to:
  /// **'سيُسجَّل التحصيل كنقص في النقدية ويراجعه المشغّل.'**
  String get sheetShortMsg;

  /// No description provided for @sheetOverTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكبر من المطلوب بـ {amount}'**
  String sheetOverTitle(String amount);

  /// No description provided for @sheetOverMsg.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تسجيل أكثر من المبلغ المطلوب. أعد العدّ.'**
  String get sheetOverMsg;

  /// No description provided for @sheetConfirmCollection.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التحصيل'**
  String get sheetConfirmCollection;

  /// No description provided for @tripSyncedActions.
  ///
  /// In ar, this message translates to:
  /// **'تم تنفيذ {count} إجراء كان مستني الشبكة'**
  String tripSyncedActions(int count);

  /// No description provided for @tripNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الرحلة غير موجودة'**
  String get tripNotFound;

  /// No description provided for @tripRoute.
  ///
  /// In ar, this message translates to:
  /// **'المسار'**
  String get tripRoute;

  /// No description provided for @tripStartNav.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الملاحة'**
  String get tripStartNav;

  /// No description provided for @tripTruck.
  ///
  /// In ar, this message translates to:
  /// **'الشاحنة'**
  String get tripTruck;

  /// No description provided for @tripTruckUnset.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get tripTruckUnset;

  /// No description provided for @tripStages.
  ///
  /// In ar, this message translates to:
  /// **'مراحل الرحلة'**
  String get tripStages;

  /// No description provided for @tripShareLocation.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الموقع'**
  String get tripShareLocation;

  /// No description provided for @tripPickupProof.
  ///
  /// In ar, this message translates to:
  /// **'إثبات استلام الشحنة'**
  String get tripPickupProof;

  /// No description provided for @tripPendingActions.
  ///
  /// In ar, this message translates to:
  /// **'في {count} إجراء متسجل على الجهاز مستني الشبكة'**
  String tripPendingActions(int count);

  /// No description provided for @tripSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get tripSyncNow;

  /// No description provided for @tripClosed.
  ///
  /// In ar, this message translates to:
  /// **'الرحلة مغلقة'**
  String get tripClosed;

  /// No description provided for @tripClosedMsg.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إجراءات متاحة. تواصل مع المشغّل لو في خطأ.'**
  String get tripClosedMsg;

  /// No description provided for @tripCollectTitle.
  ///
  /// In ar, this message translates to:
  /// **'حصّل {amount} نقداً'**
  String tripCollectTitle(String amount);

  /// No description provided for @tripCollectMsg.
  ///
  /// In ar, this message translates to:
  /// **'التسليم تم. سجّل المبلغ المستلم لإغلاق التحصيل.'**
  String get tripCollectMsg;

  /// No description provided for @tripCollectionRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل التحصيل'**
  String get tripCollectionRecorded;

  /// No description provided for @tripNotAuthorized.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مفوّض بالتحصيل'**
  String get tripNotAuthorized;

  /// No description provided for @tripCollectFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل التحصيل'**
  String get tripCollectFailed;

  /// No description provided for @tripHandCash.
  ///
  /// In ar, this message translates to:
  /// **'سلّم المبلغ للمشغّل وسيسجّله. صلاحية التحصيل لم تُفعَّل لحساب السائق بعد.'**
  String get tripHandCash;

  /// No description provided for @tripOfflineQueueFailed.
  ///
  /// In ar, this message translates to:
  /// **'الشبكة مقطوعة وتعذر تسجيل الإجراء على الجهاز. جرّب تاني.'**
  String get tripOfflineQueueFailed;

  /// No description provided for @tripOfflineQueued.
  ///
  /// In ar, this message translates to:
  /// **'الشبكة مقطوعة. سجّلنا \"{to}\" على الجهاز وهيتنفذ لما الشبكة ترجع.'**
  String tripOfflineQueued(String to);

  /// No description provided for @tripOfflineQueuedProof.
  ///
  /// In ar, this message translates to:
  /// **'الشبكة مقطوعة. سجّلنا \"{to}\" وصورة التسليم على الجهاز وهتتنفذ لما الشبكة ترجع.'**
  String tripOfflineQueuedProof(String to);

  /// No description provided for @tripIssueSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال المشكلة للمشغّل'**
  String get tripIssueSent;

  /// No description provided for @tripIssueFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال المشكلة ({code})'**
  String tripIssueFailed(String code);

  /// No description provided for @tripRefuseTitle.
  ///
  /// In ar, this message translates to:
  /// **'العميل رفض الدفع؟'**
  String get tripRefuseTitle;

  /// No description provided for @tripRefuseBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُسجَّل رفض التحصيل ويراجعه المشغّل. لا يمكن التراجع من التطبيق.'**
  String get tripRefuseBody;

  /// No description provided for @tripBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get tripBack;

  /// No description provided for @tripConfirmRefuse.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الرفض'**
  String get tripConfirmRefuse;

  /// No description provided for @tripRefusalRecorded.
  ///
  /// In ar, this message translates to:
  /// **'سُجِّل رفض التحصيل'**
  String get tripRefusalRecorded;

  /// No description provided for @tripErrTransition.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال غير مسموح من الحالة الحالية.'**
  String get tripErrTransition;

  /// No description provided for @tripErrNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. لم يتغير شيء.'**
  String get tripErrNetwork;

  /// No description provided for @tripErrForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك صلاحية على هذه الرحلة.'**
  String get tripErrForbidden;

  /// No description provided for @tripRecordCollection.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل التحصيل {amount}'**
  String tripRecordCollection(String amount);

  /// No description provided for @tripCustomerRefused.
  ///
  /// In ar, this message translates to:
  /// **'العميل رفض الدفع'**
  String get tripCustomerRefused;

  /// No description provided for @tripCouldNotComplete.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت الرحلة'**
  String get tripCouldNotComplete;

  /// No description provided for @tripRoadIssue.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة في الطريق'**
  String get tripRoadIssue;

  /// No description provided for @guideTitle.
  ///
  /// In ar, this message translates to:
  /// **'دليل التطبيق'**
  String get guideTitle;

  /// No description provided for @guideIntro.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق شحن للشركات: تطلب الشحنة، تتابعها على الخريطة، وتُسوّى بالتحصيل النقدي عند التسليم أو تسوية الشركة.'**
  String get guideIntro;

  /// No description provided for @guideHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف يعمل التطبيق'**
  String get guideHowTitle;

  /// No description provided for @guideScreensTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشاشات'**
  String get guideScreensTitle;

  /// No description provided for @guideMoneyTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل والتسوية'**
  String get guideMoneyTitle;

  /// No description provided for @guidePhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصور وتراخيصها'**
  String get guidePhotosTitle;

  /// No description provided for @guideStep1T.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الشحنة'**
  String get guideStep1T;

  /// No description provided for @guideStep1B.
  ///
  /// In ar, this message translates to:
  /// **'أدخل موقع الاستلام والتسليم، وزن البضاعة ونوعها، ثم أرسل الطلب.'**
  String get guideStep1B;

  /// No description provided for @guideStep2T.
  ///
  /// In ar, this message translates to:
  /// **'استلم السعر'**
  String get guideStep2T;

  /// No description provided for @guideStep2B.
  ///
  /// In ar, this message translates to:
  /// **'يصلك إجمالي السعر قبل التأكيد، ويظهر الطلب في قائمة طلباتك.'**
  String get guideStep2B;

  /// No description provided for @guideStep3T.
  ///
  /// In ar, this message translates to:
  /// **'تُعيَّن الشاحنة'**
  String get guideStep3T;

  /// No description provided for @guideStep3B.
  ///
  /// In ar, this message translates to:
  /// **'تُربط الشحنة بشاحنة وسائق، ويظهر رقم الرحلة في تفاصيل الطلب.'**
  String get guideStep3B;

  /// No description provided for @guideStep4T.
  ///
  /// In ar, this message translates to:
  /// **'تابع على الخريطة'**
  String get guideStep4T;

  /// No description provided for @guideStep4B.
  ///
  /// In ar, this message translates to:
  /// **'موقع الشاحنة يتحدث أولًا بأول مع المحطات والمسافة المتبقية.'**
  String get guideStep4B;

  /// No description provided for @guideStep5T.
  ///
  /// In ar, this message translates to:
  /// **'التسليم والحساب'**
  String get guideStep5T;

  /// No description provided for @guideStep5B.
  ///
  /// In ar, this message translates to:
  /// **'عند التسليم تُحصَّل قيمة الشحنة نقدًا أو تُسوَّى على حساب الشركة.'**
  String get guideStep5B;

  /// No description provided for @guideScr1T.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get guideScr1T;

  /// No description provided for @guideScr1B.
  ///
  /// In ar, this message translates to:
  /// **'كل شحناتك بحالة كل واحدة، مع بحث وترتيب.'**
  String get guideScr1B;

  /// No description provided for @guideScr2T.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get guideScr2T;

  /// No description provided for @guideScr2B.
  ///
  /// In ar, this message translates to:
  /// **'المسار، الوزن، التاريخ، المبلغ، والرحلة المرتبطة.'**
  String get guideScr2B;

  /// No description provided for @guideScr3T.
  ///
  /// In ar, this message translates to:
  /// **'التتبع'**
  String get guideScr3T;

  /// No description provided for @guideScr3B.
  ///
  /// In ar, this message translates to:
  /// **'خريطة حيّة للشاحنة، المحطات، والمسافة المتبقية.'**
  String get guideScr3B;

  /// No description provided for @guideScr4T.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل'**
  String get guideScr4T;

  /// No description provided for @guideScr4B.
  ///
  /// In ar, this message translates to:
  /// **'مبالغ التحصيل عند التسليم وحالة تسويتها.'**
  String get guideScr4B;

  /// No description provided for @guideScr5T.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get guideScr5T;

  /// No description provided for @guideScr5B.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الشركة، الصلاحيات، وهذه الصفحة.'**
  String get guideScr5B;

  /// No description provided for @guideScr6T.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get guideScr6T;

  /// No description provided for @guideScr6B.
  ///
  /// In ar, this message translates to:
  /// **'افتح تذكرة وتابع مع زد كارجو.'**
  String get guideScr6B;

  /// No description provided for @guideMoney1T.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل عند التسليم'**
  String get guideMoney1T;

  /// No description provided for @guideMoney1B.
  ///
  /// In ar, this message translates to:
  /// **'السائق يحصّل المبلغ المتفق عليه عند تسليم الشحنة.'**
  String get guideMoney1B;

  /// No description provided for @guideMoney2T.
  ///
  /// In ar, this message translates to:
  /// **'تسوية الشركة'**
  String get guideMoney2T;

  /// No description provided for @guideMoney2B.
  ///
  /// In ar, this message translates to:
  /// **'مديرو الشركة يسجّلون ويُسوّون التحصيلات لحساب الشاحن.'**
  String get guideMoney2B;

  /// No description provided for @guideMoney3T.
  ///
  /// In ar, this message translates to:
  /// **'السجلات'**
  String get guideMoney3T;

  /// No description provided for @guideMoney3B.
  ///
  /// In ar, this message translates to:
  /// **'حالة التحصيل تظل ظاهرة حتى تُسجَّل التسوية في التطبيق.'**
  String get guideMoney3B;

  /// No description provided for @guideLicenceNote.
  ///
  /// In ar, this message translates to:
  /// **'صور التطبيق من ويكيميديا كومنز وPexels. الصور المذكورة أدناه برخصة CC BY أو CC BY-SA وتتطلب ذكر المؤلف والرخصة والمصدر، وهذا ما توثّقه هذه القائمة.'**
  String get guideLicenceNote;

  /// No description provided for @guideDeeds.
  ///
  /// In ar, this message translates to:
  /// **'نصوص الرخص'**
  String get guideDeeds;

  /// No description provided for @createRecipientSection.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المستلم'**
  String get createRecipientSection;

  /// No description provided for @createRecipientName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستلم (اختياري)'**
  String get createRecipientName;

  /// No description provided for @createRecipientPhone.
  ///
  /// In ar, this message translates to:
  /// **'موبايل المستلم (اختياري)'**
  String get createRecipientPhone;

  /// No description provided for @createRecipientHint.
  ///
  /// In ar, this message translates to:
  /// **'السواق بيكلم المستلم على الرقم ده لما يوصل.'**
  String get createRecipientHint;

  /// No description provided for @createScheduleTitle.
  ///
  /// In ar, this message translates to:
  /// **'موعد التحميل'**
  String get createScheduleTitle;

  /// No description provided for @createScheduleNone.
  ///
  /// In ar, this message translates to:
  /// **'أقرب وقت متاح'**
  String get createScheduleNone;

  /// No description provided for @createSchedulePick.
  ///
  /// In ar, this message translates to:
  /// **'اختار اليوم والساعة'**
  String get createSchedulePick;

  /// No description provided for @createScheduleHint.
  ///
  /// In ar, this message translates to:
  /// **'لو محدّدتش موعد، الطلب بيتعرض على السواقين على طول.'**
  String get createScheduleHint;

  /// No description provided for @createScheduleClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح الموعد'**
  String get createScheduleClear;

  /// No description provided for @createSchedulePicked.
  ///
  /// In ar, this message translates to:
  /// **'التحميل'**
  String get createSchedulePicked;

  /// No description provided for @createSchedulePast.
  ///
  /// In ar, this message translates to:
  /// **'الوقت اللي اختارته فات، اختار وقت جاي.'**
  String get createSchedulePast;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
