/// أدوات تنسيق مشتركة لشاشات مكتب العمليات (أرقام، تواريخ، مسافات).
class AdminFormat {
  const AdminFormat._();

  static const List<String> _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _weekdaysShort = ['اثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];

  static const List<String> _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// 486300.0 → «486,300»
  static String thousands(num value) {
    final rounded = value.round();
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return rounded < 0 ? '-$buffer' : buffer.toString();
  }

  /// 3775.5 → «3,775.50 ج.م»
  static String money(num value) => '${_twoDecimals(value)} ج.م';

  /// مبلغ بعملة السطر نفسها — الدولار والريال والدينار مش جنيه، واللي بيتعرض
  /// بعملته مايتقالش عليه ج.م.
  static String moneyIn(num value, String currency) =>
      '${_twoDecimals(value)} ${currencyLabel(currency)}';

  static String currencyLabel(String code) => switch (code.toUpperCase()) {
        'EGP' => 'ج.م',
        'USD' => r'$',
        'SAR' => 'ر.س',
        'LYD' => 'د.ل',
        _ => code,
      };

  /// رقم من غير عملة، لحقول الإدخال (٤٨.٥ مش «٤٨.٥٠ ج.م»).
  static String plain(num value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  static String _twoDecimals(num value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    return '${thousands(int.parse(parts[0]))}.${parts[1]}';
  }

  /// 225 → «225 كم»
  static String km(double? value) =>
      value == null ? '—' : '${thousands(value)} كم';

  /// 6400 → «6.4 طن» أو «900 كجم» للأوزان الصغيرة.
  static String weight(double? kg) {
    if (kg == null) return '—';
    if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)} طن';
    return '${thousands(kg)} كجم';
  }

  static String percent(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(0)}%';

  static String today(DateTime now) =>
      '${_weekdays[now.weekday - 1]} ${now.day} ${_months[now.month - 1]} ${now.year}';

  static String weekdayShort(DateTime day) => _weekdaysShort[day.weekday - 1];

  static String dayMonth(DateTime day) => '${day.day} ${_months[day.month - 1]}';

  /// «قبل ٣ ساعات» بلا مبالغة: تعرض الوقت نفسه إن كان اليوم.
  static String time(DateTime? value) {
    if (value == null) return '—';
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour < 12 ? 'ص' : 'م';
    return '$hour:$minute $period';
  }
}
