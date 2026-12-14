import 'package:flutter_tts/flutter_tts.dart';
import 'scam_keywords.dart';
import 'dart:async';
import 'package:notification_listener_service/notification_event.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:notification_listener_service/notification_event.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const AmanApp());
}
Future<bool> requestMicPermission(BuildContext context, bool isArabic) async {
  var status = await Permission.microphone.status;
  if (!status.isGranted) {
    status = await Permission.microphone.request();
  }

  if (status.isGranted) {
    return true;
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'يرجى السماح بإذن الميكروفون من إعدادات التطبيق لاستخدام الإدخال الصوتي.'
              : 'Please allow microphone permission in app settings for voice input.',
        ),
        action: SnackBarAction(
          label: isArabic ? 'الإعدادات' : 'Settings',
          onPressed: () => openAppSettings(),
        ),
      ),
    );
  }
  return false;
}
class AmanColors {
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color softMintBg = Color(0xFFF3FAF6);
  static const Color mintCard = Color(0xFFE6F6EC);
  static const Color navyText = Color(0xFF1E293B);
  static const Color mutedSlate = Color(0xFF475569);
  static const Color dangerRed = Color(0xFFDC2626);
}

class ScanRecord {
  final String type;
  final String summary;
  final int riskScore;
  final DateTime timestamp;

  ScanRecord({
    required this.type,
    required this.summary,
    required this.riskScore,
    required this.timestamp,
  });
}

class QuizQuestion {
  final String message;
  final bool isScam;
  final String explanation;

  const QuizQuestion({
    required this.message,
    required this.isScam,
    required this.explanation,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({required this.text, required this.isUser});
}

class AmanStrings {
  final bool isArabic;

  const AmanStrings(this.isArabic);

  String get appTitle => isArabic ? 'أمان - AMAN' : 'AMAN - أمان';
  String get tagline => isArabic
      ? 'نكتشف الخطر قبل أن تقع فيه'
      : 'We Detect the Threat Before You Fall For It';
  String get login => isArabic ? 'تسجيل الدخول' : 'Sign In';
  String get guest => isArabic ? 'الدخول كزائر' : 'Continue as Guest';
  String get home => isArabic ? 'الرئيسية' : 'Home';
  String get shield => isArabic ? 'الدرع' : 'Shield';
  String get scan => isArabic ? 'الفحص' : 'Scan';
  String get history => isArabic ? 'السجل' : 'History';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get heroTitle => isArabic
      ? 'مرحباً بك - أنت محمي الآن مع أمان'
      : 'Welcome - You Are Protected with AMAN';
  String get heroSubtitle => isArabic
      ? 'افحص الرسائل والروابط والصور قبل التفاعل معها'
      : 'Scan messages, links, and images before interacting';
  String get assistantTitle =>
      isArabic ? 'المساعد الذكي (Gemini AI)' : 'Smart Assistant (Gemini AI)';
  String get assistantSubtitle => isArabic
      ? 'اسأل مستشارك الأمني عن أي رسالة أو اتصال مشبوه فوراً'
      : 'Ask your security advisor about suspicious messages or calls';
  String get aboutTitle =>
      isArabic ? 'نبذة تعريفية عن التطبيق' : 'About AMAN App';
  String get aboutSubtitle => isArabic
      ? 'تعرف على فكرة أمان وأهدافه في الحماية الرقمية'
      : 'Learn about AMAN’s mission and digital protection';
  String get seniorModeTitle =>
      isArabic ? 'الوضع المبسط لكبار السن' : 'Senior Simple Mode';
  String get seniorModeSubtitle => isArabic
      ? 'تكبير الخط وتبسيط الواجهة لسهولة الاستخدام'
      : 'Larger text and simplified layout for ease of use';
  String get langToggleLabel => isArabic ? 'EN' : 'AR';
}

class AmanWatermarkBackground extends StatelessWidget {
  final Widget child;

  const AmanWatermarkBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Opacity(
                opacity: 0.06,
                child: Image.asset(
                  'assets/logo.png',
                  width: 240,
                  height: 240,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.shield,
                    size: 210,
                    color: AmanColors.primaryGreen,
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class AmanApp extends StatefulWidget {
  const AmanApp({super.key});

  @override
  State<AmanApp> createState() => _AmanAppState();
}

class _AmanAppState extends State<AmanApp> {
  bool isArabic = true;
  bool seniorMode = false;
  bool smartShieldEnabled = true;
  bool familyAlertsEnabled = true;
  final List<String> trustedContacts = ['0501234567 (الابن)'];

  final List<ScanRecord> history = [
    ScanRecord(
      type: 'رسالة نصية',
      summary: 'مبروك لقد ربحت جائزة.. اضغط هنا',
      riskScore: 88,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ScanRecord(
      type: 'رابط',
      summary: 'https://aman.sa/verify',
      riskScore: 12,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  void toggleLanguage() {
    setState(() => isArabic = !isArabic);
  }

  void addRecord(ScanRecord record) {
    setState(() {
      history.insert(0, record);
    });
  }

  void clearHistory() {
    setState(() {
      history.clear();
    });
  }

  void addTrustedContact(String contact) {
    setState(() {
      trustedContacts.add(contact);
    });
  }

  void removeTrustedContact(int index) {
    setState(() {
      trustedContacts.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final double scale = seniorMode ? 1.22 : 1.0;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AmanColors.primaryGreen,
      primary: AmanColors.primaryGreen,
      onPrimary: Colors.white,
      secondary: AmanColors.darkGreen,
      surface: AmanColors.softMintBg,
      onSurface: AmanColors.navyText,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: isArabic ? 'أمان - AMAN' : 'AMAN',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AmanColors.softMintBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: AmanColors.softMintBg,
          foregroundColor: AmanColors.navyText,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white.withOpacity(0.95),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AmanColors.mintCard, width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AmanColors.primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AmanColors.darkGreen,
            side: const BorderSide(color: AmanColors.primaryGreen, width: 1.4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
        );
      },
      home: SplashScreen(
        isArabic: isArabic,
        onToggleLanguage: toggleLanguage,
        seniorMode: seniorMode,
        onToggleSeniorMode: (val) => setState(() => seniorMode = val),
        smartShieldEnabled: smartShieldEnabled,
        onToggleSmartShield: (val) => setState(() => smartShieldEnabled = val),
        familyAlertsEnabled: familyAlertsEnabled,
        onToggleFamilyAlerts: (val) => setState(() => familyAlertsEnabled = val),
        trustedContacts: trustedContacts,
        onAddContact: addTrustedContact,
        onRemoveContact: removeTrustedContact,
        history: history,
        onAddRecord: addRecord,
        onClearHistory: clearHistory,
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final bool seniorMode;
  final ValueChanged<bool> onToggleSeniorMode;
  final bool smartShieldEnabled;
  final ValueChanged<bool> onToggleSmartShield;
  final bool familyAlertsEnabled;
  final ValueChanged<bool> onToggleFamilyAlerts;
  final List<String> trustedContacts;
  final ValueChanged<String> onAddContact;
  final ValueChanged<int> onRemoveContact;
  final List<ScanRecord> history;
  final ValueChanged<ScanRecord> onAddRecord;
  final VoidCallback onClearHistory;

  const SplashScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.seniorMode,
    required this.onToggleSeniorMode,
    required this.smartShieldEnabled,
    required this.onToggleSmartShield,
    required this.familyAlertsEnabled,
    required this.onToggleFamilyAlerts,
    required this.trustedContacts,
    required this.onAddContact,
    required this.onRemoveContact,
    required this.history,
    required this.onAddRecord,
    required this.onClearHistory,
  });

  void goHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShellScreen(
          isArabic: isArabic,
          onToggleLanguage: onToggleLanguage,
          seniorMode: seniorMode,
          onToggleSeniorMode: onToggleSeniorMode,
          smartShieldEnabled: smartShieldEnabled,
          onToggleSmartShield: onToggleSmartShield,
          familyAlertsEnabled: familyAlertsEnabled,
          onToggleFamilyAlerts: onToggleFamilyAlerts,
          trustedContacts: trustedContacts,
          onAddContact: onAddContact,
          onRemoveContact: onRemoveContact,
          history: history,
          onAddRecord: onAddRecord,
          onClearHistory: onClearHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(isArabic);

    return Scaffold(
      body: AmanWatermarkBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: OutlinedButton(
                    onPressed: onToggleLanguage,
                    child: Text(s.langToggleLabel),
                  ),
                ),
                const Spacer(),
                Image.asset(
                  'assets/logo.png',
                  height: 125,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.shield,
                    size: 110,
                    color: AmanColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.appTitle,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AmanColors.navyText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: AmanColors.mutedSlate),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => goHome(context),
                    child: Text(s.login),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => goHome(context),
                    child: Text(s.guest),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final bool seniorMode;
  final ValueChanged<bool> onToggleSeniorMode;
  final bool smartShieldEnabled;
  final ValueChanged<bool> onToggleSmartShield;
  final bool familyAlertsEnabled;
  final ValueChanged<bool> onToggleFamilyAlerts;
  final List<String> trustedContacts;
  final ValueChanged<String> onAddContact;
  final ValueChanged<int> onRemoveContact;
  final List<ScanRecord> history;
  final ValueChanged<ScanRecord> onAddRecord;
  final VoidCallback onClearHistory;

  const MainShellScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.seniorMode,
    required this.onToggleSeniorMode,
    required this.smartShieldEnabled,
    required this.onToggleSmartShield,
    required this.familyAlertsEnabled,
    required this.onToggleFamilyAlerts,
    required this.trustedContacts,
    required this.onAddContact,
    required this.onRemoveContact,
    required this.history,
    required this.onAddRecord,
    required this.onClearHistory,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int currentIndex = 0;

  void openScanWithText(String initialType, {String? presetText}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanCenterScreen(
          isArabic: widget.isArabic,
          initialType: initialType,
          initialText: presetText,
          onAddRecord: widget.onAddRecord,
        ),
      ),
    );
  }

  void openFamilyShield() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SmartShieldTab(
          isArabic: widget.isArabic,
          alertsEnabled: widget.familyAlertsEnabled,
          onToggleAlerts: widget.onToggleFamilyAlerts,
          contacts: widget.trustedContacts,
          onAddContact: widget.onAddContact,
          onRemoveContact: widget.onRemoveContact,
        ),
      ),
    );
  }

  void openSmartAssistant() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SmartAssistantScreen(isArabic: widget.isArabic),
      ),
    );
  }

  void openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
   builder: (_) => AboutProjectScreen(isArabic: widget.isArabic),
      ),
    );
  }

  void openShareForScan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShareForScanScreen(
          isArabic: widget.isArabic,
          onSendToScan: (text) => openScanWithText('رسالة', presetText: text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(widget.isArabic);

    final pages = [
      HomeDashboardTab(
        isArabic: widget.isArabic,
        onOpenScanType: (initialType) => openScanWithText(initialType),
        onOpenAwareness: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AwarenessScreen(isArabic: widget.isArabic),
            ),
          );
        },
        onOpenQuiz: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AwarenessQuizScreen(isArabic: widget.isArabic),
            ),
          );
        },
        onOpenFamilyShield: openFamilyShield,
        onOpenSmartAssistant: openSmartAssistant,
        onOpenAbout: openAbout,
        onOpenShareForScan: openShareForScan,
        onOpenClosing: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClosingScreen(
                isArabic: widget.isArabic,
                onBackToHome: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                  setState(() => currentIndex = 0);
                },
              ),
            ),
          );
        },
      ),
      SmartShieldTab(
          isArabic: widget.isArabic,
          alertsEnabled: true,
          onToggleAlerts: (_) {},
          contacts: const [],
          onAddContact: (_) {},
          onRemoveContact: (_) {},
        ),
      ScanCenterScreen(
        isArabic: widget.isArabic,
        initialType: 'رسالة',
        onAddRecord: widget.onAddRecord,
      ),
      HistoryScreen(
        isArabic: widget.isArabic,
        history: widget.history,
        onClearHistory: widget.onClearHistory,
      ),
      SettingsTab(
        isArabic: widget.isArabic,
        onToggleLanguage: widget.onToggleLanguage,
        seniorMode: widget.seniorMode,
        onToggleSeniorMode: widget.onToggleSeniorMode,
        onOpenFamilyShield: openFamilyShield,
        onOpenAbout: openAbout,
        onOpenShareForScan: openShareForScan,
        onOpenClosing: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClosingScreen(
                isArabic: widget.isArabic,
                onBackToHome: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                  setState(() => currentIndex = 0);
                },
              ),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: widget.onToggleLanguage,
            child: Text(
              s.langToggleLabel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AmanColors.darkGreen,
              ),
            ),
          ),
          IconButton(
            tooltip: s.assistantTitle,
            icon: const Icon(Icons.smart_toy_outlined, color: AmanColors.darkGreen),
            onPressed: openSmartAssistant,
          ),
        ],
      ),
      body: AmanWatermarkBackground(child: pages[currentIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AmanColors.mintCard,
        selectedIndex: currentIndex,
        onDestinationSelected: (idx) => setState(() => currentIndex = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: AmanColors.darkGreen),
            label: s.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.security_outlined),
            selectedIcon: const Icon(Icons.security, color: AmanColors.darkGreen),
            label: s.shield,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            selectedIcon: const Icon(Icons.search, color: AmanColors.darkGreen),
            label: s.scan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            selectedIcon: const Icon(Icons.history, color: AmanColors.darkGreen),
            label: s.history,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings, color: AmanColors.darkGreen),
            label: s.settings,
          ),
        ],
      ),
    );
  }
}

class HomeDashboardTab extends StatelessWidget {
  final bool isArabic;
  final ValueChanged<String> onOpenScanType;
  final VoidCallback onOpenAwareness;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenFamilyShield;
  final VoidCallback onOpenSmartAssistant;
  final VoidCallback onOpenAbout;
  final VoidCallback onOpenShareForScan;
  final VoidCallback onOpenClosing;

  const HomeDashboardTab({
    super.key,
    required this.isArabic,
    required this.onOpenScanType,
    required this.onOpenAwareness,
    required this.onOpenQuiz,
    required this.onOpenFamilyShield,
    required this.onOpenSmartAssistant,
    required this.onOpenAbout,
    required this.onOpenShareForScan,
    required this.onOpenClosing,
  });

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(isArabic);
    final items = [
      (isArabic ? 'فحص رسالة' : 'Scan Message', Icons.chat_bubble_outline, 'رسالة'),
      (isArabic ? 'فحص رابط' : 'Scan Link', Icons.link, 'رابط'),
      (isArabic ? 'فحص صورة' : 'Scan Image', Icons.image_outlined, 'صورة'),
      (isArabic ? 'درع العائلة' : 'Family Shield', Icons.family_restroom, 'عائلة'),
      (isArabic ? 'التوعية الأمنية' : 'Awareness', Icons.menu_book_outlined, 'توعية'),
      (isArabic ? 'اختبر وعيك' : 'Security Quiz', Icons.sports_esports_outlined, 'لعبة'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AmanColors.mintCard,
          child: ListTile(
            leading: const Icon(Icons.verified_user, color: AmanColors.primaryGreen, size: 36),
            title: Text(
              s.heroTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText),
            ),
            subtitle: Text(
              s.heroSubtitle,
              style: const TextStyle(color: AmanColors.mutedSlate),
            ),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenSmartAssistant,
          child: Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AmanColors.mintCard,
                child: const Icon(Icons.smart_toy_outlined, color: AmanColors.primaryGreen),
              ),
              title: Text(
                s.assistantTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText),
              ),
              subtitle: Text(
                s.assistantSubtitle,
                style: const TextStyle(color: AmanColors.mutedSlate),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AmanColors.darkGreen),
            ),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenAbout,
          child: Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AmanColors.mintCard,
                child: const Icon(Icons.info_outline, color: AmanColors.primaryGreen),
              ),
              title: Text(
                s.aboutTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText),
              ),
              subtitle: Text(
                s.aboutSubtitle,
                style: const TextStyle(color: AmanColors.mutedSlate),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AmanColors.darkGreen),
            ),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (_, i) {
            final item = items[i];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                if (item.$3 == 'توعية') {
                  onOpenAwareness();
                } else if (item.$3 == 'لعبة') {
                  onOpenQuiz();
                } else if (item.$3 == 'عائلة') {
                  onOpenFamilyShield();
                } else {
                  onOpenScanType(item.$3);
                }
              },
              child: Card(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$2, size: 32, color: AmanColors.primaryGreen),
                    const SizedBox(height: 8),
                    Text(
                      item.$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onOpenShareForScan,
          icon: const Icon(Icons.share_outlined),
          label: Text(isArabic ? 'مشاركة رسالة للفحص السريع' : 'Share Message for Quick Scan'),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: onOpenClosing,
          icon: const Icon(Icons.shield_moon_outlined, color: AmanColors.darkGreen),
          label: Text(
            isArabic ? 'عرض الشاشة الختامية لتطبيق أمان' : 'View AMAN Closing Screen',
            style: const TextStyle(color: AmanColors.darkGreen),
          ),
        ),
      ],
    );
  }
}

class AboutAmanScreen extends StatelessWidget {
  final bool isArabic;

  const AboutAmanScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(isArabic);
    final pillars = isArabic
        ? [
            ('فحص ذكي متعدد الوسائط', 'تحليل الرسائل النصية والروابط والصور لرصد مؤشرات الاحتيال والتصيد قبل التفاعل معها.'),
            ('حماية كبار السن والأسرة', 'توفير واجهة مبسطة بخط واضح وميزة درع العائلة لتنبيه الأقارب عند رصد تهديد عالي الخطورة.'),
            ('مساعد أمني وتوعية مستمرة', 'إرشاد فوري عبر المساعد الذكي ولعبة اختبر وعيك لرفع الوعي الرقمي بأسلوب سهل ومباشر.'),
          ]
        : [
            ('Multi-Channel Smart Scanning', 'Analyzes messages, links, and images to detect phishing and fraud indicators early.'),
            ('Senior & Family Protection', 'Offers a simplified interface and Family Shield alerts for trusted contacts on high-risk threats.'),
            ('Smart Advisor & Awareness', 'Provides instant guidance via Smart Assistant and interactive quizzes to build digital awareness.'),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(s.aboutTitle)),
      body: AmanWatermarkBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: AmanColors.mintCard,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/logo.png',
                      height: 84,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.shield,
                        size: 72,
                        color: AmanColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.appTitle,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AmanColors.navyText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isArabic
                          ? 'تطبيق أمان هو منظومة حماية استباقية تهدف إلى كشف محاولات الاحتيال الرقمي والروابط والرسائل المشبوهة قبل وقوع الضرر، مع اهتمام خاص بتسهيل الاستخدام لكبار السن وربطهم بأسرتهم.'
                          : 'AMAN is a proactive protection app designed to detect digital fraud, suspicious links, and scam messages before harm occurs, with a simplified experience for seniors and family alerts.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AmanColors.navyText, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isArabic ? 'محاور عمل التطبيق:' : 'Key Pillars:',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AmanColors.navyText),
            ),
            const SizedBox(height: 10),
            ...pillars.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: AmanColors.primaryGreen),
                  title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                  subtitle: Text(p.$2, style: const TextStyle(color: AmanColors.mutedSlate)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SmartAssistantScreen extends StatefulWidget {
  final bool isArabic;

  const SmartAssistantScreen({super.key, required this.isArabic});

  @override
  State<SmartAssistantScreen> createState() => _SmartAssistantScreenState();
}

class _SmartAssistantScreenState extends State<SmartAssistantScreen> {
  final TextEditingController msgController = TextEditingController();
  late final List<ChatMessage> messages;
  bool sending = false;
  bool listeningVoice = false;
  int? speakingIndex;
  Timer? speakTimer;
  final FlutterTts _flutterTts = FlutterTts();

  static const String apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  @override
  void initState() {
    super.initState();
    messages = [
      ChatMessage(
        text: widget.isArabic
            ? 'أهلاً بك! أنا مساعدك الأمني الذكي في أمان. اكتب سؤالك أو استخدم الإدخال الصوتي وسأساعدك فوراً.'
            : 'Welcome! I am your AMAN security assistant. Type or use voice input for instant help.',
        isUser: false,
      ),
    ];
  }

  @override
  void dispose() {
    speakTimer?.cancel();
    _flutterTts.stop();
    msgController.dispose();
    super.dispose();
  }

  List<String> get quickPrompts => widget.isArabic
      ? const [
          'وصلتني رسالة من البنك تطلب OTP',
          'كيف أعرف أن الرابط مزيف؟',
          'اتصل بي شخص يدّعي أنه من الدعم الفني',
        ]
      : const [
          'Got a bank message asking for OTP',
          'How do I spot a fake link?',
          'Caller claims to be tech support',
        ];

  List<String> _checkScamWarnings(String text) {
    if (text.trim().isEmpty) return [];
    return ScamKeywords.detectAllWarnings(text);
  }

  String _detectRiskLevel(String text, List<String> warnings) {
    final q = text.toLowerCase();

    const highRiskWords = [
      'otp',
      'رمز التحقق',
      'كلمة المرور',
      'الرقم السري',
      'بطاقة',
      'فيزا',
      'مدى',
      'cvv',
      'تحويل',
      'إيقاف الحساب',
      'تجميد',
      'نفاذ',
      'أبشر',
      'محكمة',
      'مخالفة',
    ];

    final hasHighRisk = warnings.isNotEmpty ||
        highRiskWords.any((word) => q.contains(word.toLowerCase()));

    if (hasHighRisk) {
      return 'danger';
    }

    const mediumRiskWords = [
      'http',
      'www',
      '.com',
      '.ly',
      'رابط',
      'مكافأة',
      'جائزة',
      'عاجل',
      'تحديث',
      'مكالمة',
      'دعم',
      'link',
      'urgent',
      'verify',
      'prize',
    ];

    final hasMediumRisk =
        mediumRiskWords.any((word) => q.contains(word.toLowerCase()));
    if (hasMediumRisk) {
      return 'suspicious';
    }

    return 'safe';
  }

  ({Color color, Color bgColor, String title, IconData icon}) _riskStyle(
    String level,
  ) {
    switch (level) {
      case 'danger':
        return (
          color: const Color(0xFFC62828),
          bgColor: const Color(0xFFFFEBEE),
          title: widget.isArabic ? 'تنبيه خطير جداً' : 'High Risk Alert',
          icon: Icons.gpp_bad_rounded,
        );
      case 'suspicious':
        return (
          color: const Color(0xFFD98200),
          bgColor: const Color(0xFFFFF8E1),
          title: widget.isArabic ? 'تنبيه: محتوى مشبوه' : 'Suspicious Content',
          icon: Icons.warning_amber_rounded,
        );
      default:
        return (
          color: const Color(0xFF1E7E34),
          bgColor: const Color(0xFFE8F5E9),
          title: widget.isArabic ? 'الوضع آمن' : 'Safe Status',
          icon: Icons.verified_user_rounded,
        );
    }
  }

  Future<void> _speakText(String text, int index) async {
    if (speakingIndex == index) {
      speakTimer?.cancel();
      await _flutterTts.stop();
      if (mounted) {
        setState(() => speakingIndex = null);
      }
      return;
    }

    speakTimer?.cancel();
    await _flutterTts.stop();

    final cleanText = text.replaceAll('⚠️', '').replaceAll('•', ' ').trim();
    if (cleanText.isEmpty) return;

    if (widget.isArabic) {
      final langs = await _flutterTts.getLanguages;
      String chosenLang = 'ar-SA';
      if (langs is List) {
        final list = langs.map((e) => e.toString()).toList();
        if (list.contains('ar-SA')) {
          chosenLang = 'ar-SA';
        } else {
          chosenLang = list.firstWhere(
            (l) => l.toLowerCase().startsWith('ar'),
            orElse: () => 'ar-SA',
          );
        }
      }
      await _flutterTts.setLanguage(chosenLang);
    } else {
      await _flutterTts.setLanguage('en-US');
    }

    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);

    if (mounted) {
      setState(() => speakingIndex = index);
    }

    _flutterTts.setCompletionHandler(() {
      speakTimer?.cancel();
      if (mounted) {
        setState(() => speakingIndex = null);
      }
    });

    _flutterTts.setCancelHandler(() {
      speakTimer?.cancel();
      if (mounted) {
        setState(() => speakingIndex = null);
      }
    });

    await _flutterTts.speak(cleanText);
  }

  Future<void> readReplyAloud(int index, String text) async {
    await _speakText(text, index);
  }

  void toggleVoiceInput() async {
    final allowed = await requestMicPermission(context, widget.isArabic);
    if (!allowed) return;
    if (listeningVoice) {
      setState(() => listeningVoice = false);
      return;
    }

    SystemSound.play(SystemSoundType.click);
    setState(() => listeningVoice = true);

    final sampleSpeech = widget.isArabic
        ? 'وصلتني رسالة تطلب رمز التحقق OTP وتقول إن الحساب سيُوقف'
        : 'I received a message asking for an OTP code saying my account will be suspended';

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.mic,
                  color: AmanColors.primaryGreen,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.isArabic ? 'الإدخال الصوتي جاهز' : 'Voice Input Ready',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AmanColors.navyText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.isArabic
                  ? 'يمكنكِ استخدام ميكروفون لوحة المفاتيح للتحدث مباشرة، أو إدراج عبارة صوتية تجريبية:'
                  : 'Use your keyboard mic to speak or insert a sample voice phrase:',
              style: const TextStyle(color: AmanColors.mutedSlate),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  msgController.text = sampleSpeech;
                  listeningVoice = false;
                });
              },
              icon: const Icon(Icons.record_voice_over),
              label: Text(
                widget.isArabic
                    ? 'إدراج نص صوتي تجريبي'
                    : 'Insert Sample Voice Text',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => listeningVoice = false);
              },
              child: Text(widget.isArabic ? 'حسناً' : 'Done'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      if (mounted) setState(() => listeningVoice = false);
    });
  }

  String localSecurityFallback(String question) {
    final q = question.toLowerCase();
    if (widget.isArabic) {
      if (q.contains('otp') || q.contains('رمز') || q.contains('البنك')) {
        return 'تنبيه مهم: البنوك والجهات الرسمية لا تطلب رمز التحقق (OTP) أو الرقم السري أبداً. تجاهل الرسالة ولا تشارك الرمز مع أي شخص.';
      }
      if (q.contains('رابط') || q.contains('مزيف') || q.contains('http')) {
        return 'تأكد من اسم النطاق الرسمي للجهة، وتجنب الروابط المختصرة (مثل bit.ly) أو الروابط التي تطلب تحديث بياناتك بشكل عاجل.';
      }
      if (q.contains('اتصل') || q.contains('مكالمة') || q.contains('الدعم')) {
        return 'أنهِ المكالمة فوراً إذا طلب المتصل بيانات بنكية أو تحميل تطبيق للتحكم عن بُعد، وتواصل أنت عبر الرقم الرسمي المعتمد للجهة.';
      }
      return 'نصيحة أمان: لا تتعجل في اتخاذ أي إجراء مالي أو مشاركة بياناتك الشخصية، ويمكنك فحص أي نص أو رابط في تبويب "الفحص" للتأكد منه.';
    } else {
      if (q.contains('otp') || q.contains('bank') || q.contains('code')) {
        return 'Important: Banks and official entities never ask for your OTP or PIN. Do not share the code or click embedded links.';
      }
      if (q.contains('link') || q.contains('fake') || q.contains('http')) {
        return 'Verify the official domain carefully and avoid shortened links (such as bit.ly) or urgent credential requests.';
      }
      return 'Safety tip: Pause before taking urgent action or sharing personal details, and scan the message in the Scan tab.';
    }
  }

  Future<void> sendMessage([String? preset]) async {
    final text = (preset ?? msgController.text).trim();
    if (text.isEmpty || sending) return;

    setState(() {
      messages.add(ChatMessage(text: text, isUser: true));
      if (preset == null) msgController.clear();
      sending = true;
    });

    final warnings = _checkScamWarnings(text);
    final warningBanner = warnings.isNotEmpty
        ? (widget.isArabic
            ? '⚠️ تنبيه أمني: تم رصد مؤشرات احتيال (${warnings.join(' • ')})\n\n'
            : '⚠️ Security Alert: Scam indicators detected (${warnings.join(' • ')})\n\n')
        : '';

    final lower = text.toLowerCase();
    final isAboutAman = lower.contains('أمان') ||
        lower.contains('امان') ||
        lower.contains('فكرة') ||
        lower.contains('البرنامج') ||
        lower.contains('التطبيق') ||
        lower.contains('aman');

    String reply = isAboutAman
        ? (widget.isArabic
            ? 'تطبيق "أمان" هو مشروع تخرج في دبلوم الأمن السيبراني، مستلهم من رؤية السعودية 2030 للاهتمام بكبار السن وحمايتهم من الاحتيال الرقمي.\n\nفكرة البرنامج هي فحص الرسائل والروابط المشبوهة فوراً، وتنبيه المستخدم بلغة بسيطة وقراءة صوتية واضحة.'
            : '"Aman" is a Cybersecurity Diploma graduation project inspired by Saudi Vision 2030 to protect senior citizens from digital fraud by detecting suspicious messages and links.')
        : '$warningBanner${localSecurityFallback(text)}';

    try {
      if (apiKey.isNotEmpty) {
        final model =
            GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);

        final securityNote = warnings.isNotEmpty
            ? (widget.isArabic
                ? 'ملاحظة: النص فيه مؤشرات احتيال (${warnings.join('، ')})، نبّه المستخدم بلطف ووضوح ثم أجب على سؤاله.'
                : 'Note: Potential scam indicators detected (${warnings.join(', ')}). Warn the user clearly and answer their question.')
            : '';

        final prompt = widget.isArabic
            ? '''
أنت المساعد الذكي داخل تطبيق "أمان". أجب على أي سؤال يسأله المستخدم بشكل طبيعي وودود ومباشر، ولا تستخدم ردوداً آلية جامدة.

معلومات عن التطبيق (اذكرها واشرحها إذا سألك المستخدم عن تطبيق أمان أو فكرة البرنامج):
- تطبيق "أمان" هو مشروع تخرج لبرنامج دبلوم الأمن السيبراني.
- يستلهم مستهدفات رؤية السعودية 2030 في جودة الحياة والاهتمام بكبار السن وحمايتهم من الاحتيال الرقمي.
- فكرته الأساسية: فحص الرسائل والروابط المشبوهة فوراً، وتقديم تنبيهات مبسطة وقراءة صوتية واضحة بواجهة سهلة تناسب كبار السن.

$securityNote
رسالة المستخدم: $text
'''
            : '''
You are the smart assistant inside the "Aman" app. Answer any user question naturally, warmly, and directly without robotic templates.

App info (explain this if the user asks about Aman or the app's concept):
- "Aman" is a graduation project for a Cybersecurity Diploma program.
- Inspired by Saudi Vision 2030 to enhance quality of life and protect senior citizens from digital fraud.
- Core concept: instantly scanning suspicious messages and links, and providing simple alerts and clear voice readouts with a senior-friendly interface.

$securityNote
User message: $text
''';

        final response = await model.generateContent([Content.text(prompt)]);
        final aiText = response.text?.trim() ?? '';
        if (aiText.isNotEmpty) {
          reply = warnings.isNotEmpty ? '$warningBanner$aiText' : aiText;
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          messages.add(ChatMessage(text: reply, isUser: false));
          sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isArabic ? 'المساعد الذكي - أمان' : 'Smart Assistant - AMAN',
        ),
Future<void> readReplyAloud(int index, String text) async {
  await _speakText(text, index);
}

    speakTimer?.cancel();
    await _flutterTts.stop();

    final cleanText = text.replaceAll('⚠️', '').replaceAll('•', ' ').trim();
    if (cleanText.isEmpty) return;

    await _flutterTts.setLanguage(widget.isArabic ? 'ar-SA' : 'en-US');
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);

    if (mounted) {
      setState(() => speakingIndex = index);
    }

    _flutterTts.setCompletionHandler(() {
      speakTimer?.cancel();
      if (mounted) {
        setState(() => speakingIndex = null);
      }
    });

    _flutterTts.setCancelHandler(() {
      speakTimer?.cancel();
      if (mounted) {
        setState(() => speakingIndex = null);
      }
    });

    await _flutterTts.speak(cleanText);
  }

  List<String> _checkScamWarnings(String text) {
    if (text.trim().isEmpty) return [];
    return ScamKeywords.detectAllWarnings(text);
  }
  String _detectRiskLevel(String text, List<String> warnings) {
    final q = text.toLowerCase();

    final highRiskWords = [
      'otp',
      'رمز التحقق',
      'كلمة المرور',
      'الرقم السري',
      'بطاقة',
      'فيزا',
      'مدى',
      'cvv',
      'تحويل',
      'إيقاف الحساب',
      'تجميد',
      'نفاذ',
      'أبشر',
      'محكمة',
      'مخالفة',
    ];

    final hasHighRisk = warnings.isNotEmpty ||
        highRiskWords.any((word) => q.contains(word.toLowerCase()));

    if (hasHighRisk) {
      return 'danger'; // أحمر: خطير جداً
    }

    final mediumRiskWords = [
      'http',
      'www',
      '.com',
      '.ly',
      'رابط',
      'مكافأة',
      'جائزة',
      'عاجل',
      'تحديث',
      'مكالمة',
      'دعم',
      'link',
      'urgent',
      'verify',
      'prize',
    ];

    final hasMediumRisk =
        mediumRiskWords.any((word) => q.contains(word.toLowerCase()));
    if (hasMediumRisk) {
      return 'suspicious'; // أصفر: مشبوه / يحتاج تحقق
    }

    return 'safe'; // أخضر: آمن
  }

  ({Color color, Color bgColor, String title, IconData icon}) _riskStyle(
    String level,
  ) {
    switch (level) {
      case 'danger':
        return (
          color: const Color(0xFFC62828), // أحمر واضح
          bgColor: const Color(0xFFFFEBEE),
          title: widget.isArabic ? 'تنبيه خطير جداً' : 'High Risk Alert',
          icon: Icons.gpp_bad_rounded,
        );
      case 'suspicious':
        return (
          color: const Color(0xFFD98200), // أصفر/عنبر واضح
          bgColor: const Color(0xFFFFF8E1),
          title: widget.isArabic ? 'تنبيه: محتوى مشبوه' : 'Suspicious Content',
          icon: Icons.warning_amber_rounded,
        );
      default:
        return (
          color: const Color(0xFF1E7E34), // أخضر أمان
          bgColor: const Color(0xFFE8F5E9),
          title: widget.isArabic ? 'الوضع آمن' : 'Safe Status',
          icon: Icons.verified_user_rounded,
        );
    }
  }

  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  @override
  void initState() {
    super.initState();
    messages = [
      ChatMessage(
        text: widget.isArabic
            ? 'أهلاً بك! أنا مساعدك الأمني الذكي في أمان. اكتب سؤالك أو استخدم الإدخال الصوتي وسأساعدك فوراً.'
            : 'Welcome! I am your AMAN security assistant. Type or use voice input for instant help.',
        isUser: false,
      ),
    ];
  }

  @override
  void dispose() {
    speakTimer?.cancel();
    _flutterTts.stop();
    msgController.dispose();
    super.dispose();
  }

  List<String> get quickPrompts => widget.isArabic
      ? const [
          'وصلتني رسالة من البنك تطلب OTP',
          'كيف أعرف أن الرابط مزيف؟',
          'اتصل بي شخص يدّعي أنه من الدعم الفني',
        ]
      : const [
          'Got a bank message asking for OTP',
          'How do I spot a fake link?',
          'Caller claims to be tech support',
        ];

  void toggleVoiceInput() async {
    final allowed = await requestMicPermission(context, widget.isArabic);
    if (!allowed) return;
    if (listeningVoice) {
      setState(() => listeningVoice = false);
      return;
    }

    SystemSound.play(SystemSoundType.click);
    setState(() => listeningVoice = true);

    final sampleSpeech = widget.isArabic
        ? 'وصلتني رسالة تطلب رمز التحقق OTP وتقول إن الحساب سيُوقف'
        : 'I received a message asking for an OTP code saying my account will be suspended';

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.mic, color: AmanColors.primaryGreen, size: 28),
                const SizedBox(width: 8),
                Text(
                  widget.isArabic ? 'الإدخال الصوتي جاهز' : 'Voice Input Ready',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AmanColors.navyText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.isArabic
                  ? 'يمكنكِ استخدام ميكروفون لوحة المفاتيح للتحدث مباشرة، أو إدراج عبارة صوتية تجريبية:'
                  : 'Use your keyboard mic to speak or insert a sample voice phrase:',
              style: const TextStyle(color: AmanColors.mutedSlate),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  msgController.text = sampleSpeech;
                  listeningVoice = false;
                });
              },
              icon: const Icon(Icons.record_voice_over),
              label: Text(
                widget.isArabic ? 'إدراج نص صوتي تجريبي' : 'Insert Sample Voice Text',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => listeningVoice = false);
              },
              child: Text(widget.isArabic ? 'حسناً' : 'Done'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      if (mounted) setState(() => listeningVoice = false);
    });
  }

  void readReplyAloud(int index, String text) {
    speakTimer?.cancel();
    if (speakingIndex == index) {
      setState(() => speakingIndex = null);
      return;
    }
    SystemSound.play(SystemSoundType.alert);
    setState(() => speakingIndex = index);
    speakTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && speakingIndex == index) {
        setState(() => speakingIndex = null);
      }
    });
  }

  String localSecurityFallback(String question) {
    final q = question.toLowerCase();
    if (widget.isArabic) {
      if (q.contains('otp') || q.contains('رمز') || q.contains('البنك')) {
        return 'تنبيه مهم: البنوك والجهات الرسمية لا تطلب رمز التحقق (OTP) أو الرقم السري أبداً. تجاهل الرسالة ولا تشارك الرمز مع أي شخص.';
      }
      if (q.contains('رابط') || q.contains('مزيف') || q.contains('http')) {
        return 'تأكد من اسم النطاق الرسمي للجهة، وتجنب الروابط المختصرة (مثل bit.ly) أو الروابط التي تطلب تحديث بياناتك بشكل عاجل.';
      }
      if (q.contains('اتصل') || q.contains('مكالمة') || q.contains('الدعم')) {
        return 'أنهِ المكالمة فوراً إذا طلب المتصل بيانات بنكية أو تحميل تطبيق للتحكم عن بُعد، وتواصل أنت عبر الرقم الرسمي المعتمد للجهة.';
      }
      return 'نصيحة أمان: لا تتعجل في اتخاذ أي إجراء مالي أو مشاركة بياناتك الشخصية، ويمكنك فحص أي نص أو رابط في تبويب "الفحص" للتأكد منه.';
    } else {
      if (q.contains('otp') || q.contains('bank') || q.contains('code')) {
        return 'Important: Banks and official entities never ask for your OTP or PIN. Do not share the code or click embedded links.';
      }
      if (q.contains('link') || q.contains('fake') || q.contains('http')) {
        return 'Verify the official domain carefully and avoid shortened links (such as bit.ly) or urgent credential requests.';
      }
      return 'Safety tip: Pause before taking urgent action or sharing personal details, and scan the message in the Scan tab.';
    }
  }

  Future<void> sendMessage([String? preset]) async {
    final text = (preset ?? msgController.text).trim();
    if (text.isEmpty || sending) return;

    setState(() {
      messages.add(ChatMessage(text: text, isUser: true));
      if (preset == null) msgController.clear();
      sending = true;
    });

    final warnings = _checkScamWarnings(text);
    final warningBanner = warnings.isNotEmpty
        ? (widget.isArabic
            ? '⚠️ تنبيه أمني: تم رصد مؤشرات احتيال (${warnings.join(' • ')})\n\n'
            : '⚠️ Security Alert: Scam indicators detected (${warnings.join(' • ')})\n\n')
        : '';

    final lower = text.toLowerCase();
    final isAboutAman = lower.contains('أمان') ||
        lower.contains('امان') ||
        lower.contains('فكرة') ||
        lower.contains('البرنامج') ||
        lower.contains('التطبيق') ||
        lower.contains('aman');

    String reply = isAboutAman
        ? (widget.isArabic
            ? 'تطبيق "أمان" هو مشروع تخرج في دبلوم الأمن السيبراني، مستلهم من رؤية السعودية 2030 للاهتمام بكبار السن وحمايتهم من الاحتيال الرقمي.\n\nفكرة البرنامج هي فحص الرسائل والروابط المشبوهة فوراً، وتنبيه المستخدم بلغة بسيطة وقراءة صوتية واضحة.'
            : '"Aman" is a Cybersecurity Diploma graduation project inspired by Saudi Vision 2030 to protect senior citizens from digital fraud by detecting suspicious messages and links.')
        : '$warningBanner${localSecurityFallback(text)}';

    try {
      if (apiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);

        final securityNote = warnings.isNotEmpty
            ? (widget.isArabic
                ? 'ملاحظة: النص فيه مؤشرات احتيال (${warnings.join('، ')})، نبّه المستخدم بلطف ووضوح ثم أجب على سؤاله.'
                : 'Note: Potential scam indicators detected (${warnings.join(', ')}). Warn the user clearly and answer their question.')
            : '';

        final prompt = widget.isArabic
            ? '''
أنت المساعد الذكي داخل تطبيق "أمان". أجب على أي سؤال يسأله المستخدم بشكل طبيعي وودود ومباشر، ولا تستخدم ردوداً آلية جامدة.

معلومات عن التطبيق (اذكرها واشرحها إذا سألك المستخدم عن تطبيق أمان أو فكرة البرنامج):
- تطبيق "أمان" هو مشروع تخرج لبرنامج دبلوم الأمن السيبراني.
- يستلهم مستهدفات رؤية السعودية 2030 في جودة الحياة والاهتمام بكبار السن وحمايتهم من الاحتيال الرقمي.
- فكرته الأساسية: فحص الرسائل والروابط المشبوهة فوراً، وتقديم تنبيهات مبسطة وقراءة صوتية واضحة بواجهة سهلة تناسب كبار السن.

$securityNote
رسالة المستخدم: $text
'''
            : '''
You are the smart assistant inside the "Aman" app. Answer any user question naturally, warmly, and directly without robotic templates.

App info (explain this if the user asks about Aman or the app's concept):
- "Aman" is a graduation project for a Cybersecurity Diploma program.
- Inspired by Saudi Vision 2030 to enhance quality of life and protect senior citizens from digital fraud.
- Core concept: instantly scanning suspicious messages and links, and providing simple alerts and clear voice readouts with a senior-friendly interface.

$securityNote
User message: $text
''';

        final response = await model.generateContent([Content.text(prompt)]);
        final aiText = response.text?.trim() ?? '';
        if (aiText.isNotEmpty) {
          reply = warnings.isNotEmpty ? '$warningBanner$aiText' : aiText;
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          messages.add(ChatMessage(text: reply, isUser: false));
          sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isArabic ? 'المساعد الذكي - أمان' : 'Smart Assistant - AMAN'),
      ),
      body: AmanWatermarkBackground(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: quickPrompts.map((prompt) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8, right: 4),
                    child: ActionChip(
                      backgroundColor: AmanColors.mintCard,
                      label: Text(prompt, style: const TextStyle(color: AmanColors.navyText)),
                      onPressed: () => sendMessage(prompt),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  final isSpeaking = speakingIndex == i;
                  return Align(
                    alignment: m.isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      constraints: const BoxConstraints(maxWidth: 310),
                      decoration: BoxDecoration(
                        color: m.isUser ? AmanColors.primaryGreen : Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16),
                        border: m.isUser ? null : Border.all(color: AmanColors.mintCard, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.text,
                            style: TextStyle(
                              color: m.isUser ? Colors.white : AmanColors.navyText,
                              height: 1.4,
                            ),
                          ),
                          if (!m.isUser) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _speakText(m.text, i),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
                                        size: 18,
                                        color: AmanColors.primaryGreen,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isSpeaking
                                            ? (widget.isArabic ? 'إيقاف' : 'Stop')
                                            : (widget.isArabic ? 'استماع' : 'Listen'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AmanColors.primaryGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () => readReplyAloud(i, m.text),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                                    size: 18,
                                    color: AmanColors.darkGreen,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isSpeaking
                                        ? (widget.isArabic ? 'جاري القراءة...' : 'Reading...')
                                        : (widget.isArabic ? 'قراءة بالصوت' : 'Read Aloud'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AmanColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (sending)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  widget.isArabic ? 'جاري التفكير...' : 'Thinking...',
                  style: const TextStyle(color: AmanColors.mutedSlate),
                ),
              ),
              Builder(
              builder: (context) {
                final lastUserText = messages
                    .lastWhere(
                      (m) => m.isUser,
                      orElse: () => ChatMessage(text: '', isUser: true),
                    )
                    .text;

                final warnings = _checkScamWarnings(lastUserText);
                final level = lastUserText.trim().isEmpty
                    ? 'safe'
                    : _detectRiskLevel(lastUserText, warnings);
                final style = _riskStyle(level);

                return Container(
                  margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: style.bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: style.color, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(style.icon, color: style.color, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          style.title,
                          style: TextStyle(
                            color: style.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  children: [
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: OutlinedButton(
                        onPressed: toggleVoiceInput,
                        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                        child: Icon(listeningVoice ? Icons.mic : Icons.mic_none),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: msgController,
                        onSubmitted: (_) => sendMessage(),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: widget.isArabic
                              ? 'اكتب سؤالك أو استخدم الميكروفون...'
                              : 'Type or use mic...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: FilledButton(
                        onPressed: sending ? null : () => sendMessage(),
                        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Icon(Icons.send),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class SmartShieldTab extends StatefulWidget {
  final bool isArabic;
  final bool alertsEnabled;
  final ValueChanged<bool> onToggleAlerts;
  final List<String> contacts;
  final ValueChanged<String> onAddContact;
  final ValueChanged<int> onRemoveContact;

  const SmartShieldTab({
    super.key,
    required this.isArabic,
    required this.alertsEnabled,
    required this.onToggleAlerts,
    required this.contacts,
    required this.onAddContact,
    required this.onRemoveContact,
  });

  @override
  State<SmartShieldTab> createState() => _SmartShieldTabState();
}

class _SmartShieldTabState extends State<SmartShieldTab> {
  final TextEditingController contactController = TextEditingController();

  void handleAdd() {
    final value = contactController.text.trim();
    if (value.isNotEmpty) {
      widget.onAddContact(value);
      contactController.clear();
    }
  }

  @override
  void dispose() {
    contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmanWatermarkBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              activeTrackColor: AmanColors.primaryGreen,
              title: Text(
                widget.isArabic ? 'تفعيل تنبيهات العائلة' : 'Enable Family Alerts',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AmanColors.navyText,
                ),
              ),
              subtitle: Text(
                widget.isArabic
                    ? 'إرسال تنبيه عند اكتشاف خطورة مرتفعة'
                    : 'Send alerts on high-risk detections',
              ),
              value: widget.alertsEnabled,
              onChanged: widget.onToggleAlerts,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contactController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                labelText: widget.isArabic
                    ? 'أضيفي رقم موثوق أو اسم قريب'
                    : 'Add trusted phone or relative',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: handleAdd,
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(
                widget.isArabic ? '+ إضافة رقم موثوق' : '+ Add Trusted Contact',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FamilyAlertPreviewScreen(
                      isArabic: widget.isArabic,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.mark_email_unread_outlined),
              label: Text(
                widget.isArabic
                    ? 'معاينة مثال تنبيه درع العائلة'
                    : 'Preview Family Alert',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.isArabic ? 'الأرقام الموثوقة:' : 'Trusted Contacts:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AmanColors.navyText,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(widget.contacts.length, (i) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.phone_in_talk,
                    color: AmanColors.primaryGreen,
                  ),
                  title: Text(
                    widget.contacts[i],
                    style: const TextStyle(color: AmanColors.navyText),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AmanColors.dangerRed,
                    ),
                    onPressed: () => widget.onRemoveContact(i),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class FamilyAlertPreviewScreen extends StatelessWidget {
  final bool isArabic;

  const FamilyAlertPreviewScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'رسالة إلى جهة اتصال موثوقة' : 'Trusted Contact Alert')),
      body: AmanWatermarkBackground(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AmanColors.mintCard,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.family_restroom, color: AmanColors.darkGreen),
                          const SizedBox(width: 8),
                          Text(
                            isArabic ? 'تنبيه أمان العائلي' : 'AMAN Family Alert',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isArabic
                            ? 'تم اكتشاف رسالة مشبوهة على جهاز أحد أفراد عائلتك. للمزيد من التفاصيل، يُرجى فتح التطبيق.'
                            : 'A suspicious message was detected on a family member’s device. Open the app for details.',
                        style: const TextStyle(fontSize: 15, height: 1.5, color: AmanColors.navyText),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isArabic
                    ? 'هذه الرسالة توضيحية لمحاكاة شكل التنبيه المرسل لجهة الاتصال الموثوقة.'
                    : 'Sample preview of the alert sent to a trusted contact.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AmanColors.mutedSlate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShareForScanScreen extends StatefulWidget {
  final bool isArabic;
  final ValueChanged<String> onSendToScan;

  const ShareForScanScreen({super.key, required this.isArabic, required this.onSendToScan});

  @override
  State<ShareForScanScreen> createState() => _ShareForScanScreenState();
}

class _ShareForScanScreenState extends State<ShareForScanScreen> {
  final TextEditingController sharedController = TextEditingController(
    text: 'تم حجز شحنتك، يرجى دفع الرسوم لتأكيد الطلب عبر الرابط: http://bit.ly/3iYr2',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isArabic ? 'مشاركة الرسالة للفحص' : 'Share Message to Scan')),
      body: AmanWatermarkBackground(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AmanColors.mintCard,
                child: ListTile(
                  leading: const Icon(Icons.share, color: AmanColors.primaryGreen, size: 32),
                  title: Text(
                    widget.isArabic
                        ? 'انسخ الرسالة أو لقطة الشاشة وشاركها مع أمان لتحليلها'
                        : 'Copy or share a message with AMAN for analysis',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText),
                  ),
                  subtitle: Text(
                    widget.isArabic
                        ? 'مناسبة لفحص الرسائل الواردة في تطبيقات المراسلة أو iPhone'
                        : 'Useful for messaging apps or iPhone quick checks',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: sharedController,
                maxLines: 4,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  labelText: widget.isArabic ? 'الرسالة المنسوخة للفحص' : 'Copied message to scan',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: () {
                    final text = sharedController.text.trim();
                    if (text.isNotEmpty) {
                      widget.onSendToScan(text);
                    }
                  },
                  icon: const Icon(Icons.security_update_good),
                  label: Text(widget.isArabic ? 'إرسال إلى الفحص الآن' : 'Send to Scan Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ClosingScreen extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onBackToHome;

  const ClosingScreen({super.key, required this.isArabic, required this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(isArabic);

    return Scaffold(
      appBar: AppBar(title: Text(s.appTitle)),
      body: AmanWatermarkBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 120,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.shield,
                    size: 105,
                    color: AmanColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.appTitle,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AmanColors.navyText),
                ),
                const SizedBox(height: 8),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: AmanColors.mutedSlate),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: onBackToHome,
                    child: Text(isArabic ? 'العودة إلى الصفحة الرئيسية' : 'Back to Home'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AwarenessQuizScreen extends StatefulWidget {
  final bool isArabic;

  const AwarenessQuizScreen({super.key, required this.isArabic});

  @override
  State<AwarenessQuizScreen> createState() => _AwarenessQuizScreenState();
}

class _AwarenessQuizScreenState extends State<AwarenessQuizScreen> {
  final List<QuizQuestion> questions = const [
    QuizQuestion(
      message: 'مرحباً، ربحت جائزة قيمة 10,000 ريال.. اضغط هنا الآن!',
      isScam: true,
      explanation: 'احتيالية لأنها تعتمد على إغراء الجوائز وطلب الضغط على رابط غير موثوق.',
    ),
    QuizQuestion(
      message: 'تذكير بموعدك الصحي غداً الساعة 10:00 صباحاً عبر تطبيق صحتي الرسمي.',
      isScam: false,
      explanation: 'آمنة مبدئياً لأنها لا تطلب بيانات سرية أو روابط مشبوهة.',
    ),
    QuizQuestion(
      message: 'تم إيقاف حسابك البنكي مؤقتاً، أدخل رمز التحقق OTP لتنشيطه فوراً.',
      isScam: true,
      explanation: 'احتيالية؛ البنوك والجهات الرسمية لا تطلب رمز التحقق OTP عبر رسائل الروابط.',
    ),
  ];

  int index = 0;
  int score = 0;
  bool? answeredCorrectly;

  void answer(bool choiceScam) {
    if (answeredCorrectly != null) return;
    final correct = (choiceScam == questions[index].isScam);
    setState(() {
      answeredCorrectly = correct;
      if (correct) score++;
    });
  }

  void nextQuestion() {
    setState(() {
      answeredCorrectly = null;
      if (index + 1 < questions.length) {
        index++;
      } else {
        index = 0;
        score = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[index];

    return Scaffold(
      appBar: AppBar(title: Text(widget.isArabic ? 'اختبر وعيك' : 'Awareness Quiz')),
      body: AmanWatermarkBackground(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isArabic
                    ? 'السؤال ${index + 1} من ${questions.length} | النقاط: $score'
                    : 'Question ${index + 1} of ${questions.length} | Score: $score',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.mutedSlate),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        widget.isArabic ? 'هل هذه الرسالة آمنة؟' : 'Is this message safe?',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AmanColors.navyText),
                      ),
                      const SizedBox(height: 14),
                      Text(q.message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: AmanColors.navyText)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: () => answer(true),
                        style: FilledButton.styleFrom(backgroundColor: AmanColors.dangerRed),
                        child: Text(widget.isArabic ? 'احتيالية' : 'Scam'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: () => answer(false),
                        child: Text(widget.isArabic ? 'آمنة' : 'Safe'),
                      ),
                    ),
                  ),
                ],
              ),
              if (answeredCorrectly != null) ...[
                const SizedBox(height: 20),
                Card(
                  color: answeredCorrectly! ? AmanColors.mintCard : AmanColors.dangerRed.withOpacity(0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          answeredCorrectly!
                              ? (widget.isArabic ? 'إجابة صحيحة!' : 'Correct!')
                              : (widget.isArabic ? 'إجابة غير موفقة' : 'Not quite'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: answeredCorrectly! ? AmanColors.darkGreen : AmanColors.dangerRed,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(q.explanation, style: const TextStyle(color: AmanColors.navyText)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: nextQuestion,
                  child: Text(
                    index + 1 < questions.length
                        ? (widget.isArabic ? 'السؤال التالي' : 'Next Question')
                        : (widget.isArabic ? 'إعادة اللعبة' : 'Restart Quiz'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ScanCenterScreen extends StatefulWidget {
  final bool isArabic;
  final String initialType;
  final String? initialText;
  final ValueChanged<ScanRecord> onAddRecord;

  const ScanCenterScreen({
    super.key,
    required this.isArabic,
    required this.initialType,
    this.initialText,
    required this.onAddRecord,
  });

  @override
  State<ScanCenterScreen> createState() => _ScanCenterScreenState();
}

class _ScanCenterScreenState extends State<ScanCenterScreen> {
  late String selectedType;
  late final TextEditingController inputController;
  final ImagePicker picker = ImagePicker();
  Uint8List? pickedBytes;
  bool loading = false;
  String? errorMessage;

  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  @override
  void initState() {
    super.initState();
    selectedType = (widget.initialType == 'توعية') ? 'رسالة' : widget.initialType;
    inputController = TextEditingController(text: widget.initialText ?? '');
  }

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  void openVoiceInputSheet() {
    SystemSound.play(SystemSoundType.click);
    final voiceSamples = widget.isArabic
        ? [
            'مبروك لقد ربحت جائزة مالية اضغط على الرابط الآن',
            'تذكير بموعدك غداً الساعة التاسعة صباحاً',
          ]
        : [
            'Congratulations you won a prize click the link now',
            'Reminder for your appointment tomorrow at 9 AM',
          ];

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.mic, color: AmanColors.primaryGreen, size: 28),
                const SizedBox(width: 8),
                Text(
                  widget.isArabic ? 'الإدخال الصوتي للفحص' : 'Voice Input for Scan',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AmanColors.navyText),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.isArabic
                  ? 'يمكنكِ الضغط على أيقونة الميكروفون في لوحة المفاتيح أو اختيار نص صوتي تجريبي:'
                  : 'Tap your keyboard mic or select a sample voice phrase:',
              style: const TextStyle(color: AmanColors.mutedSlate),
            ),
            const SizedBox(height: 12),
            ...voiceSamples.map(
              (sample) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      selectedType = 'رسالة';
                      inputController.text = sample;
                    });
                  },
                  child: Text(sample, textAlign: TextAlign.center),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickImage() async {
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        pickedBytes = bytes;
        selectedType = 'صورة';
      });
    }
  }

  Future<void> runScan() async {
    final text = inputController.text.trim();
    if (text.isEmpty && pickedBytes == null) {
      setState(() => errorMessage = widget.isArabic
          ? 'أدخلي نصاً أو رابطاً أو اختاري صورة أولاً.'
          : 'Enter text or a link, or pick an image first.');
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      int score = 20;
      String verdict = widget.isArabic ? 'آمن مبدئياً' : 'Likely Safe';
      String advice = widget.isArabic
          ? 'لا توجد مؤشرات احتيال واضحة، ومع ذلك تجنبي مشاركة البيانات الحساسة.'
          : 'No clear scam signs found; avoid sharing sensitive information.';

      final lower = text.toLowerCase();
      if (lower.contains('ربحت') ||
          lower.contains('جائزة') ||
          lower.contains('otp') ||
          lower.contains('تحديث بيانات') ||
          lower.contains('bit.ly') ||
          lower.contains('http://') ||
          lower.contains('won') ||
          lower.contains('prize')) {
        score = 86;
        verdict = widget.isArabic ? 'خطورة مرتفعة - احتمال احتيال' : 'High Risk - Likely Scam';
        advice = widget.isArabic
            ? 'لا تضغطي على أي رابط ولا تشاركي أرقام الحسابات أو رموز التحقق.'
            : 'Do not click any link or share account details or verification codes.';
      }

      if (apiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
        final prompt =
            'قيّم درجة خطورة الاحتيال من 0 إلى 100 للنص التالي وأرجع JSON فقط بالشكل {"score":85,"verdict":"...","advice":"..."}: $text';
        final response = await model.generateContent([Content.text(prompt)]);
        final raw = response.text ?? '';
        final start = raw.indexOf('{');
        final end = raw.lastIndexOf('}');
        if (start != -1 && end != -1 && end > start) {
          final parsed = jsonDecode(raw.substring(start, end + 1)) as Map<String, dynamic>;
          score = (parsed['score'] is num) ? (parsed['score'] as num).round().clamp(0, 100) : score;
          verdict = parsed['verdict']?.toString() ?? verdict;
          advice = parsed['advice']?.toString() ?? advice;
        }
      }

      final summary = text.isNotEmpty
          ? text
          : (widget.isArabic ? 'فحص صورة مرفقة' : 'Attached image scan');
      widget.onAddRecord(
        ScanRecord(
          type: selectedType,
          summary: summary,
          riskScore: score,
          timestamp: DateTime.now(),
        ),
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            isArabic: widget.isArabic,
            score: score,
            verdict: verdict,
            advice: advice,
            contentPreview: summary,
          ),
        ),
      );
    } catch (e) {
      setState(() => errorMessage = widget.isArabic ? 'تعذر إتمام الفحص: $e' : 'Scan failed: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'رسالة', label: Text(widget.isArabic ? 'رسالة' : 'Message')),
            ButtonSegment(value: 'رابط', label: Text(widget.isArabic ? 'رابط' : 'Link')),
            ButtonSegment(value: 'صورة', label: Text(widget.isArabic ? 'صورة' : 'Image')),
          ],
          selected: {selectedType},
          onSelectionChanged: (val) => setState(() => selectedType = val.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: inputController,
          maxLines: 4,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: selectedType == 'رابط'
                ? (widget.isArabic ? 'الصقي الرابط هنا' : 'Paste link here')
                : (widget.isArabic ? 'اكتبي أو الصقي النص المراد فحصه' : 'Enter or paste text to scan'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: openVoiceInputSheet,
                icon: const Icon(Icons.mic_none),
                label: Text(widget.isArabic ? 'إدخال صوتي' : 'Voice Input'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(widget.isArabic ? 'اختيار صورة' : 'Pick Image'),
              ),
            ),
          ],
        ),
        if (pickedBytes != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(pickedBytes!, height: 180, fit: BoxFit.cover),
          ),
        ],
        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(errorMessage!, style: const TextStyle(color: AmanColors.dangerRed)),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: loading ? null : runScan,
            child: Text(
              loading
                  ? (widget.isArabic ? 'جاري التحليل...' : 'Analyzing...')
                  : (widget.isArabic ? 'ابدأ الفحص الشامل' : 'Start Full Scan'),
            ),
          ),
        ),
      ],
    );
  }
}

class ResultScreen extends StatefulWidget {
  final bool isArabic;
  final int score;
  final String verdict;
  final String advice;
  final String contentPreview;

  const ResultScreen({
    super.key,
    required this.isArabic,
    required this.score,
    required this.verdict,
    required this.advice,
    required this.contentPreview,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool readingAloud = false;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String get spokenWarningText {
    if (widget.isArabic) {
      return '${widget.verdict}. مستوى الخطورة ${widget.score} من 100. التوصية: ${widget.advice}';
    } else {
      return '${widget.verdict}. Risk score ${widget.score} out of 100. Advice: ${widget.advice}';
    }
  }

  void toggleReadWarning() {
    timer?.cancel();
    if (readingAloud) {
      setState(() => readingAloud = false);
      return;
    }
    SystemSound.play(widget.score >= 65 ? SystemSoundType.alert : SystemSoundType.click);
    setState(() => readingAloud = true);
    timer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => readingAloud = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool highRisk = widget.score >= 65;
    final Color accent = highRisk ? AmanColors.dangerRed : AmanColors.primaryGreen;

    return Scaffold(
      appBar: AppBar(title: Text(widget.isArabic ? 'نتيجة التحليل' : 'Analysis Result')),
      body: AmanWatermarkBackground(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: accent.withOpacity(0.08),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(highRisk ? Icons.warning_amber_rounded : Icons.check_circle, color: accent, size: 54),
                      const SizedBox(height: 10),
                      Text(
                        widget.isArabic ? 'مستوى الخطورة: ${widget.score} / 100' : 'Risk Score: ${widget.score} / 100',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accent),
                      ),
                      const SizedBox(height: 6),
                      Text(widget.verdict, style: const TextStyle(fontSize: 16, color: AmanColors.navyText)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: toggleReadWarning,
                icon: Icon(readingAloud ? Icons.stop_circle_outlined : Icons.volume_up_outlined),
                label: Text(
                  readingAloud
                      ? (widget.isArabic ? 'إيقاف قراءة التحذير...' : 'Stop Reading Warning...')
                      : (widget.isArabic ? 'قراءة التحذير بالصوت' : 'Read Warning Aloud'),
                ),
              ),
              if (readingAloud) ...[
                const SizedBox(height: 10),
                Card(
                  color: AmanColors.mintCard,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      spokenWarningText,
                      style: const TextStyle(color: AmanColors.navyText, height: 1.4),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                widget.isArabic ? 'التوصية:' : 'Recommendation:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText),
              ),
              const SizedBox(height: 6),
              Text(widget.advice, style: const TextStyle(color: AmanColors.mutedSlate)),
              const SizedBox(height: 16),
              Text(
                widget.isArabic ? 'المحتوى المفحوص:' : 'Scanned Content:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText),
              ),
              const SizedBox(height: 6),
              Text(widget.contentPreview, style: const TextStyle(color: AmanColors.mutedSlate)),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final bool isArabic;
  final List<ScanRecord> history;
  final VoidCallback onClearHistory;

  const HistoryScreen({
    super.key,
    required this.isArabic,
    required this.history,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'سجل الفحوصات' : 'Scan History',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AmanColors.navyText),
              ),
              if (history.isNotEmpty)
                TextButton(
                  onPressed: onClearHistory,
                  child: Text(
                    isArabic ? 'حذف السجل' : 'Clear History',
                    style: const TextStyle(color: AmanColors.dangerRed),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? Center(
                  child: Text(isArabic ? 'لا توجد فحوصات مسجلة حالياً' : 'No scan records yet'),
                )
              : ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (_, i) {
                    final item = history[i];
                    final isRisk = item.riskScore >= 65;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: Icon(
                          isRisk ? Icons.error_outline : Icons.verified_outlined,
                          color: isRisk ? AmanColors.dangerRed : AmanColors.primaryGreen,
                        ),
                        title: Text('${item.type} (${item.riskScore}/100)', style: const TextStyle(color: AmanColors.navyText)),
                        subtitle: Text(item.summary, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class AwarenessScreen extends StatelessWidget {
  final bool isArabic;

  const AwarenessScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final tips = isArabic
        ? const [
            ('علامات الرسائل المزيفة', 'الاستعجال، الجوائز غير المتوقعة، أو طلب أرقام سرية ورموز تحقق.'),
            ('تجنب الروابط المشبوهة', 'تحققي من الرابط دائماً ولا تضغطي على روابط مختصرة مجهولة المصدر.'),
            ('حماية الحسابات', 'لا تشاركي كلمة المرور أو رمز التحقق OTP مع أي شخص يدّعي أنه من جهة رسمية.'),
          ]
        : const [
            ('Fake Message Signs', 'Urgency, unexpected prizes, or requests for PINs and verification codes.'),
            ('Avoid Suspicious Links', 'Always check links and avoid unknown shortened URLs.'),
            ('Protect Accounts', 'Never share passwords or OTP codes with anyone claiming to be official.'),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'التوعية الأمنية' : 'Security Awareness')),
      body: AmanWatermarkBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tips.length,
          itemBuilder: (_, i) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.shield_outlined, color: AmanColors.primaryGreen),
              title: Text(tips[i].$1, style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
              subtitle: Text(tips[i].$2),
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsTab extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final bool seniorMode;
  final ValueChanged<bool> onToggleSeniorMode;
  final VoidCallback onOpenFamilyShield;
  final VoidCallback onOpenAbout;
  final VoidCallback onOpenShareForScan;
  final VoidCallback onOpenClosing;

  const SettingsTab({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.seniorMode,
    required this.onToggleSeniorMode,
    required this.onOpenFamilyShield,
    required this.onOpenAbout,
    required this.onOpenShareForScan,
    required this.onOpenClosing,
  });

  @override
  Widget build(BuildContext context) {
    final s = AmanStrings(isArabic);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.language, color: AmanColors.primaryGreen),
            title: Text(
              isArabic ? 'اللغة / Language' : 'Language / اللغة',
              style: const TextStyle(color: AmanColors.navyText),
            ),
            subtitle: Text(isArabic ? 'العربية (RTL)' : 'English (LTR)'),
            trailing: OutlinedButton(
              onPressed: onToggleLanguage,
              child: Text(s.langToggleLabel),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            activeTrackColor: AmanColors.primaryGreen,
            title: Text(s.seniorModeTitle, style: const TextStyle(color: AmanColors.navyText)),
            subtitle: Text(s.seniorModeSubtitle, style: const TextStyle(color: AmanColors.mutedSlate)),
            value: seniorMode,
            onChanged: onToggleSeniorMode,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.family_restroom, color: AmanColors.primaryGreen),
            title: Text(
              isArabic ? 'درع العائلة وجهات الاتصال' : 'Family Shield & Contacts',
              style: const TextStyle(color: AmanColors.navyText),
            ),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenFamilyShield,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline, color: AmanColors.primaryGreen),
            title: Text(s.aboutTitle, style: const TextStyle(color: AmanColors.navyText)),
            subtitle: Text(s.aboutSubtitle),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenAbout,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.share_outlined, color: AmanColors.primaryGreen),
            title: Text(
              isArabic ? 'مشاركة رسالة للفحص' : 'Share Message to Scan',
              style: const TextStyle(color: AmanColors.navyText),
            ),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenShareForScan,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.shield_moon_outlined, color: AmanColors.primaryGreen),
            title: Text(
              isArabic ? 'الشاشة الختامية وعن التطبيق' : 'Closing & About Screen',
              style: const TextStyle(color: AmanColors.navyText),
            ),
            subtitle: Text(s.tagline),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenClosing,
          ),
        ),
      ],
    );
  }
}
class AboutProjectScreen extends StatelessWidget {
  final bool isArabic;

  const AboutProjectScreen({super.key, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final String teamLeader = isArabic
        ? 'صالحة مطلق معيوف الراشدي'
        : 'Salha Mutlaq Maayuf Al-Rashidi';

    final List<String> teamMembers = [
      'مشاعل عمرالزبيدي',
      'جود ياسين الصحبي',
      'فاطمه ابراهيم الشرقي',
      'لميس بلقاسم الفقيه',
      'امنه عبدالله الفقيه',
      'رغد حسن الفقيه',
      'غيثه محمد العبدلي',
    ];

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isArabic ? 'عن التطبيق والمشروع' : 'About the Project'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // شعار واسم التطبيق وصفة المشروع
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 96,
                        height: 96,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.shield_rounded,
                          size: 84,
                          color: Colors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isArabic ? 'تطبيق أمان' : 'Aman App',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isArabic
                            ? 'مشروع تخرج — دبلوم الأمن السيبراني'
                            : 'Graduation Project — Cybersecurity Diploma',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.teal.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // بطاقة شرح فكرة البرنامج وكونه مشروع تخرج
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.security_rounded, color: Colors.teal.shade700),
                          const SizedBox(width: 8),
                          Text(
                            isArabic
                                ? 'فكرة البرنامج ومشروع التخرج'
                                : 'Program Idea & Graduation Project',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isArabic
                            ? 'يُعد برنامج «أمان» مشروع تخرج متكامل لطالبات دبلوم الأمن السيبراني، صُمّم لحماية المستخدمين — ولا سيما كبار السن — من مخاطر الاحتيال الإلكتروني والرسائل والروابط المشبوهة. يجمع البرنامج بين الفحص الذكي والتنبيه الفوري والمسموع، ودعم الدرع العائلي، وواجهة مبسطة وسهلة التصفح لتعزيز الوعي والوقاية الرقمية اليومية.'
                            : 'Aman is a comprehensive graduation project by Cybersecurity Diploma students designed to protect users—especially senior citizens—from phishing, scams, and suspicious links or messages. It combines smart analysis, instant and spoken alerts, family shield support, and a simplified interface for everyday digital safety.',
                        style: const TextStyle(fontSize: 15, height: 1.65),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // بطاقة قائدة الفريق وأعضاء الفريق
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'فريق امان ' : 'Project Team',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // قائدة الفريق
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.teal.withOpacity(0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: Colors.teal.shade800,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isArabic ? 'قائدة الفريق' : 'Team Leader',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    teamLeader,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // أعضاء الفريق / الطالبات
                      Text(
                        isArabic ? 'أعضاء الفريق' : 'Team Members',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...teamMembers.map(
                        (member) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 18,
                                color: Colors.teal,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  member,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}