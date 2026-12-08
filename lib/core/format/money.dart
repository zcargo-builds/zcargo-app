/// صيغة الفلوس اللي العميل يشوفها.
///
/// أكواد العملة (EGP/USD) مكانها في الـAPI والتقارير، والعميل بيقرا رمز.
/// الأرقام لاتينية زي باقي التطبيق، والرمز عربي.
String currencySymbol(String code) => switch (code.toUpperCase()) {
      'EGP' => 'ج.م',
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      'SAR' => 'ر.س',
      'AED' => 'د.إ',
      'KWD' => 'د.ك',
      'QAR' => 'ر.ق',
      'BHD' => 'د.ب',
      'OMR' => 'ر.ع',
      'JOD' => 'د.أ',
      'LYD' => 'د.ل',
      _ => code.toUpperCase(),
    };

/// مبلغ جاهز للعرض: 1155.23 ج.م
String moneyLabel(double amount, {String currency = 'EGP'}) =>
    '${amount.toStringAsFixed(2)} ${currencySymbol(currency)}';
