 import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const AmanApp());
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

class AmanApp extends StatefulWidget {
  const AmanApp({super.key});

  @override
  State<AmanApp> createState() => _AmanAppState();
}

class _AmanAppState extends State<AmanApp> {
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
      title: 'أمان - AMAN',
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
          color: Colors.white,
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
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
      home: SplashScreen(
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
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
              const Text(
                'أمان - AMAN',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AmanColors.navyText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'نكتشف الخطر قبل أن تقع فيه',
                style: TextStyle(fontSize: 16, color: AmanColors.mutedSlate),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => goHome(context),
                  child: const Text('تسجيل الدخول'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => goHome(context),
                  child: const Text('الدخول كزائر'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShellScreen extends StatefulWidget {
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
        builder: (_) => FamilyShieldScreen(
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
      MaterialPageRoute(builder: (_) => const SmartAssistantScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboardTab(
        onOpenScanType: (initialType) => openScanWithText(initialType),
        onOpenAwareness: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AwarenessScreen()),
          );
        },
        onOpenQuiz: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AwarenessQuizScreen()),
          );
        },
        onOpenFamilyShield: openFamilyShield,
        onOpenSmartAssistant: openSmartAssistant,
        onOpenShareForScan: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShareForScanScreen(
                onSendToScan: (text) => openScanWithText('رسالة', presetText: text),
              ),
            ),
          );
        },
        onOpenClosing: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClosingScreen(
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
        smartShieldEnabled: widget.smartShieldEnabled,
        onToggleSmartShield: widget.onToggleSmartShield,
        familyAlertsEnabled: widget.familyAlertsEnabled,
        onToggleFamilyAlerts: widget.onToggleFamilyAlerts,
        onOpenFamilyShield: openFamilyShield,
      ),
      ScanCenterScreen(
        initialType: 'رسالة',
        onAddRecord: widget.onAddRecord,
      ),
      HistoryScreen(
        history: widget.history,
        onClearHistory: widget.onClearHistory,
      ),
      SettingsTab(
        seniorMode: widget.seniorMode,
        onToggleSeniorMode: widget.onToggleSeniorMode,
        onOpenFamilyShield: openFamilyShield,
        onOpenShareForScan: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShareForScanScreen(
                onSendToScan: (text) => openScanWithText('رسالة', presetText: text),
              ),
            ),
          );
        },
        onOpenClosing: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClosingScreen(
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
        title: const Text('أمان - AMAN'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'المساعد الذكي',
            icon: const Icon(Icons.smart_toy_outlined, color: AmanColors.darkGreen),
            onPressed: openSmartAssistant,
          ),
        ],
      ),
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AmanColors.mintCard,
        selectedIndex: currentIndex,
        onDestinationSelected: (idx) => setState(() => currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AmanColors.darkGreen), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.security_outlined), selectedIcon: Icon(Icons.security, color: AmanColors.darkGreen), label: 'الدرع'),
          NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search, color: AmanColors.darkGreen), label: 'الفحص'),
          NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history, color: AmanColors.darkGreen), label: 'السجل'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings, color: AmanColors.darkGreen), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

class HomeDashboardTab extends StatelessWidget {
  final ValueChanged<String> onOpenScanType;
  final VoidCallback onOpenAwareness;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenFamilyShield;
  final VoidCallback onOpenSmartAssistant;
  final VoidCallback onOpenShareForScan;
  final VoidCallback onOpenClosing;

  const HomeDashboardTab({
    super.key,
    required this.onOpenScanType,
    required this.onOpenAwareness,
    required this.onOpenQuiz,
    required this.onOpenFamilyShield,
    required this.onOpenSmartAssistant,
    required this.onOpenShareForScan,
    required this.onOpenClosing,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('فحص رسالة', Icons.chat_bubble_outline, 'رسالة'),
      ('فحص رابط', Icons.link, 'رابط'),
      ('فحص صورة', Icons.image_outlined, 'صورة'),
      ('درع العائلة', Icons.family_restroom, 'عائلة'),
      ('التوعية الأمنية', Icons.menu_book_outlined, 'توعية'),
      ('اختبر وعيك', Icons.sports_esports_outlined, 'لعبة'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AmanColors.mintCard,
          child: const ListTile(
            leading: Icon(Icons.verified_user, color: AmanColors.primaryGreen, size: 36),
            title: Text('مرحباً بك - أنت محمي الآن مع أمان', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
            subtitle: Text('افحص الرسائل والروابط والصور قبل التفاعل معها', style: TextStyle(color: AmanColors.mutedSlate)),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenSmartAssistant,
          child: Card(
            color: Colors.white,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AmanColors.mintCard,
                child: const Icon(Icons.smart_toy_outlined, color: AmanColors.primaryGreen),
              ),
              title: const Text('المساعد الذكي (Gemini AI)', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
              subtitle: const Text('اسأل مستشارك الأمني عن أي رسالة أو اتصال مشبوه فوراً', style: TextStyle(color: AmanColors.mutedSlate)),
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
                    Text(item.$1, style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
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
          label: const Text('مشاركة رسالة للفحص السريع'),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: onOpenClosing,
          icon: const Icon(Icons.shield_moon_outlined, color: AmanColors.darkGreen),
          label: const Text('عرض الشاشة الختامية لتطبيق أمان', style: TextStyle(color: AmanColors.darkGreen)),
        ),
      ],
    );
  }
}

class SmartAssistantScreen extends StatefulWidget {
  const SmartAssistantScreen({super.key});

  @override
  State<SmartAssistantScreen> createState() => _SmartAssistantScreenState();
}

class _SmartAssistantScreenState extends State<SmartAssistantScreen> {
  final TextEditingController msgController = TextEditingController();
  final List<ChatMessage> messages = [
    const ChatMessage(
      text: 'أهلاً بك! أنا مساعدك الأمني الذكي في أمان. اكتب سؤالك أو الصق أي موقف مشبوه وسأساعدك فوراً.',
      isUser: false,
    ),
  ];
  bool sending = false;

  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  final List<String> quickPrompts = const [
    'وصلتني رسالة من البنك تطلب OTP',
    'كيف أعرف أن الرابط مزيف؟',
    'اتصل بي شخص يدّعي أنه من الدعم الفني',
  ];

  String localSecurityFallback(String question) {
    final q = question.toLowerCase();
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
  }

  Future<void> sendMessage([String? preset]) async {
    final text = (preset ?? msgController.text).trim();
    if (text.isEmpty || sending) return;

    setState(() {
      messages.add(ChatMessage(text: text, isUser: true));
      if (preset == null) msgController.clear();
      sending = true;
    });

    String reply = localSecurityFallback(text);

    try {
      if (apiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
        final prompt =
            'أنت المساعد الأمني الذكي داخل تطبيق "أمان" لحماية المستخدمين وكبار السن من الاحتيال الرقمي. أجب باللغة العربية بأسلوب مبسط وواضح ومباشر في 3 أسطر كحد أقصى على السؤال التالي: $text';
        final response = await model.generateContent([Content.text(prompt)]);
        final aiText = response.text?.trim() ?? '';
        if (aiText.isNotEmpty) {
          reply = aiText;
        }
      }
    } catch (_) {
      // استخدام الرد الأمني المحلي في حال تعذر الاتصال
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
      appBar: AppBar(title: const Text('المساعد الذكي - أمان')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: quickPrompts.map((prompt) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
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
                return Align(
                  alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: m.isUser ? AmanColors.primaryGreen : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: m.isUser ? null : Border.all(color: AmanColors.mintCard, width: 1.5),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: m.isUser ? Colors.white : AmanColors.navyText,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (sending)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('جاري التفكير...', style: TextStyle(color: AmanColors.mutedSlate)),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: msgController,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'اكتب سؤالك للمساعد الذكي...',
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
    );
  }
}

class SmartShieldTab extends StatelessWidget {
  final bool smartShieldEnabled;
  final ValueChanged<bool> onToggleSmartShield;
  final bool familyAlertsEnabled;
  final ValueChanged<bool> onToggleFamilyAlerts;
  final VoidCallback onOpenFamilyShield;

  const SmartShieldTab({
    super.key,
    required this.smartShieldEnabled,
    required this.onToggleSmartShield,
    required this.familyAlertsEnabled,
    required this.onToggleFamilyAlerts,
    required this.onOpenFamilyShield,
  });

  void showSampleAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مثال على إشعار الدرع الذكي', style: TextStyle(color: AmanColors.navyText)),
        content: const Text('تم اكتشاف رسالة مشبوهة تحتوي على رابط غير موثوق. يُنصح بعدم الضغط عليه.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.notifications_active, size: 44, color: AmanColors.primaryGreen),
                const SizedBox(height: 8),
                const Text('الدرع الذكي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                const SizedBox(height: 4),
                const Text('تحليل الإشعارات والروابط المشبوهة تلقائياً', style: TextStyle(color: AmanColors.mutedSlate)),
                const SizedBox(height: 8),
                SwitchListTile(
                  activeTrackColor: AmanColors.primaryGreen,
                  title: const Text('تفعيل الدرع الذكي', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                  value: smartShieldEnabled,
                  onChanged: onToggleSmartShield,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.android, color: AmanColors.primaryGreen),
                title: Text('Android', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                subtitle: Text('قراءة الإشعارات بعد الإذن'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.phone_iphone, color: AmanColors.navyText),
                title: Text('iPhone', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                subtitle: Text('مشاركة الرسائل للفحص السريع'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => showSampleAlert(context),
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('معاينة مثال إشعار الدرع الذكي'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: onOpenFamilyShield,
          icon: const Icon(Icons.family_restroom),
          label: const Text('إدارة درع العائلة'),
        ),
      ],
    );
  }
}

class FamilyShieldScreen extends StatefulWidget {
  final bool alertsEnabled;
  final ValueChanged<bool> onToggleAlerts;
  final List<String> contacts;
  final ValueChanged<String> onAddContact;
  final ValueChanged<int> onRemoveContact;

  const FamilyShieldScreen({
    super.key,
    required this.alertsEnabled,
    required this.onToggleAlerts,
    required this.contacts,
    required this.onAddContact,
    required this.onRemoveContact,
  });

  @override
  State<FamilyShieldScreen> createState() => _FamilyShieldScreenState();
}

class _FamilyShieldScreenState extends State<FamilyShieldScreen> {
  final TextEditingController contactController = TextEditingController();

  void handleAdd() {
    final val = contactController.text.trim();
    if (val.isEmpty) return;
    widget.onAddContact(val);
    contactController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('درع العائلة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AmanColors.mintCard,
            child: const ListTile(
              leading: Icon(Icons.shield, color: AmanColors.primaryGreen, size: 34),
              title: Text('احمِ عائلتك من الاحتيال الرقمي', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
              subtitle: Text('إرسال تنبيه عند اكتشاف خطورة مرتفعة'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              activeTrackColor: AmanColors.primaryGreen,
              title: const Text('تفعيل تنبيهات العائلة', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
              value: widget.alertsEnabled,
              onChanged: widget.onToggleAlerts,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: contactController,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              labelText: 'أضيفي رقم موثوق أو اسم قريب',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: handleAdd,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('+ إضافة رقم موثوق'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FamilyAlertPreviewScreen()),
              );
            },
            icon: const Icon(Icons.mark_email_unread_outlined),
            label: const Text('معاينة مثال تنبيه درع العائلة'),
          ),
          const SizedBox(height: 16),
          const Text('الأرقام الموثوقة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText)),
          const SizedBox(height: 8),
          ...List.generate(widget.contacts.length, (i) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.phone_in_talk, color: AmanColors.primaryGreen),
                title: Text(widget.contacts[i], style: const TextStyle(color: AmanColors.navyText)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AmanColors.dangerRed),
                  onPressed: () => widget.onRemoveContact(i),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class FamilyAlertPreviewScreen extends StatelessWidget {
  const FamilyAlertPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('رسالة إلى جهة اتصال موثوقة')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: AmanColors.mintCard,
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.family_restroom, color: AmanColors.darkGreen),
                        SizedBox(width: 8),
                        Text('تنبيه أمان العائلي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText)),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'تم اكتشاف رسالة مشبوهة على جهاز أحد أفراد عائلتك. للمزيد من التفاصيل، يُرجى فتح التطبيق.',
                      style: TextStyle(fontSize: 15, height: 1.5, color: AmanColors.navyText),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'هذه الرسالة توضيحية لمحاكاة شكل التنبيه المرسل لجهة الاتصال الموثوقة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AmanColors.mutedSlate),
            ),
          ],
        ),
      ),
    );
  }
}

class ShareForScanScreen extends StatefulWidget {
  final ValueChanged<String> onSendToScan;

  const ShareForScanScreen({super.key, required this.onSendToScan});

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
      appBar: AppBar(title: const Text('مشاركة الرسالة للفحص')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: AmanColors.mintCard,
              child: const ListTile(
                leading: Icon(Icons.share, color: AmanColors.primaryGreen, size: 32),
                title: Text('انسخ الرسالة أو لقطة الشاشة وشاركها مع أمان لتحليلها', style: TextStyle(fontWeight: FontWeight.bold, color: AmanColors.navyText)),
                subtitle: Text('مناسبة لفحص الرسائل الواردة في تطبيقات المراسلة أو iPhone'),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: sharedController,
              maxLines: 4,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                labelText: 'الرسالة المنسوخة للفحص',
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
                label: const Text('إرسال إلى الفحص الآن'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClosingScreen extends StatelessWidget {
  final VoidCallback onBackToHome;

  const ClosingScreen({super.key, required this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أمان - AMAN')),
      body: SafeArea(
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
              const Text(
                'أمان - AMAN',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AmanColors.navyText),
              ),
              const SizedBox(height: 8),
              const Text(
                'نكتشف الخطر قبل أن تقع فيه',
                style: TextStyle(fontSize: 17, color: AmanColors.mutedSlate),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: onBackToHome,
                  child: const Text('العودة إلى الصفحة الرئيسية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AwarenessQuizScreen extends StatefulWidget {
  const AwarenessQuizScreen({super.key});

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
      appBar: AppBar(title: const Text('اختبر وعيك')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('السؤال ${index + 1} من ${questions.length} | النقاط: $score',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AmanColors.mutedSlate)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('هل هذه الرسالة آمنة؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AmanColors.navyText)),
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
                      child: const Text('احتيالية'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: () => answer(false),
                      child: const Text('آمنة'),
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
                        answeredCorrectly! ? 'إجابة صحيحة!' : 'إجابة غير موفقة',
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
                child: Text(index + 1 < questions.length ? 'السؤال التالي' : 'إعادة اللعبة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ScanCenterScreen extends StatefulWidget {
  final String initialType;
  final String? initialText;
  final ValueChanged<ScanRecord> onAddRecord;

  const ScanCenterScreen({
    super.key,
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
      setState(() => errorMessage = 'أدخلي نصاً أو رابطاً أو اختاري صورة أولاً.');
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      int score = 20;
      String verdict = 'آمن مبدئياً';
      String advice = 'لا توجد مؤشرات احتيال واضحة، ومع ذلك تجنبي مشاركة البيانات الحساسة.';

      final lower = text.toLowerCase();
      if (lower.contains('ربحت') ||
          lower.contains('جائزة') ||
          lower.contains('otp') ||
          lower.contains('تحديث بيانات') ||
          lower.contains('bit.ly') ||
          lower.contains('[http://]http://')) {
        score = 86;
        verdict = 'خطورة مرتفعة - احتمال احتيال';
        advice = 'لا تضغطي على أي رابط ولا تشاركي أرقام الحسابات أو رموز التحقق.';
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

      final summary = text.isNotEmpty ? text : 'فحص صورة مرفقة';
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
            score: score,
            verdict: verdict,
            advice: advice,
            contentPreview: summary,
          ),
        ),
      );
    } catch (e) {
      setState(() => errorMessage = 'تعذر إتمام الفحص: $e');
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
          segments: const [
            ButtonSegment(value: 'رسالة', label: Text('رسالة')),
            ButtonSegment(value: 'رابط', label: Text('رابط')),
            ButtonSegment(value: 'صورة', label: Text('صورة')),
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
            labelText: selectedType == 'رابط' ? 'الصقي الرابط هنا' : 'اكتبي أو الصقي النص المراد فحصه',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('اختيار صورة من الجهاز'),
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
            child: Text(loading ? 'جاري التحليل...' : 'ابدأ الفحص الشامل'),
          ),
        ),
      ],
    );
  }
}

class ResultScreen extends StatelessWidget {
  final int score;
  final String verdict;
  final String advice;
  final String contentPreview;

  const ResultScreen({
    super.key,
    required this.score,
    required this.verdict,
    required this.advice,
    required this.contentPreview,
  });

  @override
  Widget build(BuildContext context) {
    final bool highRisk = score >= 65;
    final Color accent = highRisk ? AmanColors.dangerRed : AmanColors.primaryGreen;

    return Scaffold(
      appBar: AppBar(title: const Text('نتيجة التحليل')),
      body: Padding(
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
                    Text('مستوى الخطورة: $score / 100', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accent)),
                    const SizedBox(height: 6),
                    Text(verdict, style: const TextStyle(fontSize: 16, color: AmanColors.navyText)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('التوصية:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText)),
            const SizedBox(height: 6),
            Text(advice, style: const TextStyle(color: AmanColors.mutedSlate)),
            const SizedBox(height: 16),
            const Text('المحتوى المفحوص:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AmanColors.navyText)),
            const SizedBox(height: 6),
            Text(contentPreview, style: const TextStyle(color: AmanColors.mutedSlate)),
          ],
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final List<ScanRecord> history;
  final VoidCallback onClearHistory;

  const HistoryScreen({
    super.key,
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
              const Text('سجل الفحوصات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AmanColors.navyText)),
              if (history.isNotEmpty)
                TextButton(
                  onPressed: onClearHistory,
                  child: const Text('حذف السجل', style: TextStyle(color: AmanColors.dangerRed)),
                ),
            ],
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? const Center(child: Text('لا توجد فحوصات مسجلة حالياً'))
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
  const AwarenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      ('علامات الرسائل المزيفة', 'الاستعجال، الجوائز غير المتوقعة، أو طلب أرقام سرية ورموز تحقق.'),
      ('تجنب الروابط المشبوهة', 'تحققي من الرابط دائماً ولا تضغطي على روابط مختصرة مجهولة المصدر.'),
      ('حماية الحسابات', 'لا تشاركي كلمة المرور أو رمز التحقق OTP مع أي شخص يدّعي أنه من جهة رسمية.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('التوعية الأمنية')),
      body: ListView.builder(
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
    );
  }
}

class SettingsTab extends StatelessWidget {
  final bool seniorMode;
  final ValueChanged<bool> onToggleSeniorMode;
  final VoidCallback onOpenFamilyShield;
  final VoidCallback onOpenShareForScan;
  final VoidCallback onOpenClosing;

  const SettingsTab({
    super.key,
    required this.seniorMode,
    required this.onToggleSeniorMode,
    required this.onOpenFamilyShield,
    required this.onOpenShareForScan,
    required this.onOpenClosing,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: SwitchListTile(
            activeTrackColor: AmanColors.primaryGreen,
            title: const Text('الوضع المبسط لكبار السن', style: TextStyle(color: AmanColors.navyText)),
            value: seniorMode,
            onChanged: onToggleSeniorMode,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.family_restroom, color: AmanColors.primaryGreen),
            title: const Text('درع العائلة وجهات الاتصال', style: TextStyle(color: AmanColors.navyText)),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenFamilyShield,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.share_outlined, color: AmanColors.primaryGreen),
            title: const Text('مشاركة رسالة للفحص', style: TextStyle(color: AmanColors.navyText)),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenShareForScan,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline, color: AmanColors.primaryGreen),
            title: const Text('الشاشة الختامية وعن التطبيق', style: TextStyle(color: AmanColors.navyText)),
            subtitle: const Text('أمان - نكتشف الخطر قبل أن تقع فيه'),
            trailing: const Icon(Icons.chevron_left),
            onTap: onOpenClosing,
          ),
        ),
      ],
    );
  }
}
