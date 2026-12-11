class ScamKeywords {
  // 1. قائمة عبارات وكلمات التحذير الشائعة في رسائل الاحتيال
  static const List<String> warningPhrases = [
    // عبارات الجوائز والربح الوهمي
    'مبروك',
    'ألف مبروك',
    'لقد فزت',
    'جائزة مالية',
    'سحب عشوائي',
    'استلم جائزتك',

    // عبارات الاستعجال والاتصال
    'نرجو الاتصال',
    'يرجى الاتصال فوراً',
    'اتصل بنا الآن',
    'تواصل معنا على الرقم',
    'عاجل جداً',

    // عبارات انتحال البنوك والجهات الرسمية
    'تم إيقاف حسابك',
    'تم تجميد البطاقة',
    'تحديث البيانات البنكية',
    'رمز التحقق',
    'لا تشارك الرمز',
    'إيقاف الخدمات',
    'سداد فاتورة',
    'شحنة معلقة',
    'اضغط على الرابط',
  ];

  // 2. خدمات اختصار الروابط ونطاقات التضليل الشائعة
  static const List<String> suspiciousUrlPatterns = [
    'bit.ly',
    'tinyurl.com',
    'goo.gl',
    't.co',
    'is.gd',
    'buff.ly',
    'ow.ly',
    'cutt.ly',
    'shorturl',
    'get-qr.com',
    'ngrok',
    '.xyz',
    '.top',
    '.click',
    '.tk',
    '.ml',
  ];

  /// دالة شاملة تفحص النص (المصطلحات التحذيرية + الروابط)
  /// وترجع قائمة بجميع أسباب التحذير المكتشفة
  static List<String> detectAllWarnings(String messageText) {
    final List<String> warnings = [];

    // فحص المصطلحات التحذيرية
    warnings.addAll(detectMatches(messageText));

    // فحص الروابط داخل الرسالة
    warnings.addAll(detectSuspiciousLinks(messageText));

    return warnings;
  }

  /// فحص المصطلحات التحذيرية فقط
  static List<String> detectMatches(String messageText) {
    final normalizedText = _normalizeArabic(messageText);
    final List<String> found = [];

    for (final phrase in warningPhrases) {
      if (normalizedText.contains(_normalizeArabic(phrase))) {
        found.add('عبارة تحذيرية: $phrase');
      }
    }
    return found;
  }

  /// استخراج الروابط من النص وفحص خطورتها
  static List<String> detectSuspiciousLinks(String messageText) {
    final List<String> linkWarnings = [];

    // تعبير نمطي لالتقاط أي رابط في النص (http أو https أو www)
    final urlRegex = RegExp(
      r'((https?:\/\/|www\.)[^\s]+)',
      caseSensitive: false,
    );

    final matches = urlRegex.allMatches(messageText);

    for (final match in matches) {
      final url = match.group(0) ?? '';
      final lowerUrl = url.toLowerCase();

      // تحذير عام من وجود رابط في الرسالة
      linkWarnings.add('رابط مرفق: $url');

      // 1. فحص إذا كان الرابط غير مشفر (http بدون s)
      if (lowerUrl.startsWith('http://')) {
        linkWarnings.add('رابط غير مشفر (HTTP)');
      }

      // 2. فحص إذا كان رابطاً مختصراً أو ذا نطاق مشبوه
      for (final pattern in suspiciousUrlPatterns) {
        if (lowerUrl.contains(pattern)) {
          linkWarnings.add('رابط مختصر أو نطاق مشبوه ($pattern)');
          break;
        }
      }

      // 3. فحص إذا كان الرابط يستخدم عنوان IP بدلاً من اسم موقع
      final ipRegex = RegExp(r'https?:\/\/\d{1,3}(\.\d{1,3}){3}');
      if (ipRegex.hasMatch(lowerUrl)) {
        linkWarnings.add('رابط يستخدم عنوان IP مباشر');
      }
    }

    return linkWarnings;
  }

  /// توحيد الحروف العربية لضمان التقاط الكلمة بجميع أشكالها الإملائية
  static String _normalizeArabic(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[\u064B-\u065F]'), '')
        .trim();
  }
}