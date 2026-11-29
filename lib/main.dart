import 'package:flutter/material.dart';

void main() {
  runApp(const AmanApp());
}

class AmanApp extends StatelessWidget {
  const AmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق أمان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E7D32)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

// --- 1. تسجيل الدخول ---
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 100),
              const SizedBox(height: 20),
              const Text('تسجيل الدخول', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              const TextField(decoration: InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
              const SizedBox(height: 15),
              const TextField(decoration: InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()), obscureText: true),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomePage())),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                child: const Text('دخول', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 2. الصفحة الرئيسية ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('أمان'),
        backgroundColor: const Color(0xFF1E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E7D32)),
              child: Center(child: Text('قائمة أمان', style: TextStyle(color: Colors.white, fontSize: 24))),
            ),
            ListTile(leading: const Icon(Icons.home), title: const Text('الرئيسية'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.history), title: const Text('سجل الفحوصات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryPage())); }),
            ListTile(leading: const Icon(Icons.family_restroom), title: const Text('درع العائلة'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const FamilyShieldPage())); }),
            ListTile(leading: const Icon(Icons.settings), title: const Text('الإعدادات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsPage())); }),
            ListTile(leading: const Icon(Icons.info), title: const Text('نبذة عن التطبيق'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutPage())); }),
            ListTile(leading: const Icon(Icons.shield), title: const Text('التوعية'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const AwarenessPage())); }),
            ListTile(leading: const Icon(Icons.sms), title: const Text('محاكاة SMS'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SmsSimulationPage())); }),
            ListTile(leading: const Icon(Icons.image), title: const Text('فحص الصور'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const ImageCheckPage())); }),
            ListTile(leading: const Icon(Icons.language), title: const Text('اللغة'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const LanguagePage())); }),
            ListTile(leading: const Icon(Icons.logout), title: const Text('تسجيل الخروج'), onTap: () { Navigator.pop(context); Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())); }),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 100),
              const SizedBox(height: 20),
              const Text('تطبيق أمان', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MessageCheckPage())),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                child: const Text('فحص الرسائل', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LinkCheckPage())),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                child: const Text('فحص الروابط', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. فحص الرسائل ---
class MessageCheckPage extends StatefulWidget {
  const MessageCheckPage({super.key});
  @override
  State<MessageCheckPage> createState() => _MessageCheckPageState();
}

class _MessageCheckPageState extends State<MessageCheckPage> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  Color _resultColor = Colors.black;

  void _analyzeMessage() {
    String text = _controller.text;
    int score = 0;
    if (text.contains('جائزة') || text.contains('فزت') || text.contains('ربحت')) score += 3;
    if (text.contains('OTP') || text.contains('رمز') || text.contains('الرمز السري')) score += 4;
    if (text.contains('bit.ly') || text.contains('http')) score += 3;

    setState(() {
      if (score >= 6) { _result = '🚨 احترس! هذه الرسالة احتيال.'; _resultColor = Colors.red; }
      else if (score >= 3) { _result = '⚠️ تحذير: هذه الرسالة مشبوهة.'; _resultColor = Colors.orange; }
      else { _result = '✅ الرسالة تبدو آمنة.'; _resultColor = Colors.green; }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فحص الرسائل'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(controller: _controller, maxLines: 5, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'أدخل الرسالة هنا...')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _analyzeMessage, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)), child: const Text('تحليل الرسالة', style: TextStyle(fontSize: 18))),
            const SizedBox(height: 20),
            Text(_result, style: TextStyle(fontSize: 18, color: _resultColor, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// --- 4. فحص الروابط ---
class LinkCheckPage extends StatefulWidget {
  const LinkCheckPage({super.key});
  @override
  State<LinkCheckPage> createState() => _LinkCheckPageState();
}

class _LinkCheckPageState extends State<LinkCheckPage> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  Color _resultColor = Colors.black;

  void _analyzeLink() {
    String text = _controller.text;
    if (text.contains('bit.ly') || text.contains('http')) {
      setState(() { _result = '🚨 احترس! هذا الرابط مشبوه.'; _resultColor = Colors.red; });
    } else {
      setState(() { _result = '⚠️ يرجى إدخال رابط صحيح.'; _resultColor = Colors.orange; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فحص الروابط'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(controller: _controller, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'الصق الرابط هنا...')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _analyzeLink, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)), child: const Text('فحص الرابط', style: TextStyle(fontSize: 18))),
            const SizedBox(height: 20),
            Text(_result, style: TextStyle(fontSize: 18, color: _resultColor, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// --- 5. سجل الفحوصات ---
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل الفحوصات'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: ListView(
        children: const [
          ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('رسالة نصية'), subtitle: Text('اليوم - 10:24 ص'), trailing: Text('آمنة')),
          ListTile(leading: Icon(Icons.warning, color: Colors.orange), title: Text('رابط مشبوه'), subtitle: Text('أمس - 8:15 م'), trailing: Text('مشبوه')),
        ],
      ),
    );
  }
}

// --- 6. درع العائلة ---
class FamilyShieldPage extends StatelessWidget {
  const FamilyShieldPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('درع العائلة'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Center(child: Text('هنا درع العائلة', style: TextStyle(fontSize: 20))),
    );
  }
}

// --- 7. الإعدادات ---
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Center(child: Text('هنا الإعدادات', style: TextStyle(fontSize: 20))),
    );
  }
}

// --- 8. النبذة ---
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نبذة'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Center(child: Text('تطبيق أمان لحماية كبار السن', style: TextStyle(fontSize: 20))),
    );
  }
}

// --- 9. التوعية ---
class AwarenessPage extends StatelessWidget {
  const AwarenessPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التوعية'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Padding(
        padding: EdgeInsets.all(20.0),
        child: Text('1. لا تشارك رمز التحقق.\n2. تجنب الروابط المجهولة.', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

// --- 10. محاكاة SMS ---
class SmsSimulationPage extends StatelessWidget {
  const SmsSimulationPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('محاكاة SMS'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.message, color: Colors.red),
              title: const Text('مبروك لقد فزت بجائزة!'),
              subtitle: const Text('أرسل الرمز السري هنا: bit.ly/3xyz'),
              onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const MessageCheckPage())); },
            ),
          ),
        ],
      ),
    );
  }
}

// --- 11. فحص الصور ---
class ImageCheckPage extends StatelessWidget {
  const ImageCheckPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فحص الصور'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Center(child: Text('هنا يتم فحص الصور (قريباً)', style: TextStyle(fontSize: 20))),
    );
  }
}

// --- 12. اللغة ---
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اللغة'), backgroundColor: const Color(0xFF1E7D32), foregroundColor: Colors.white),
      body: const Center(child: Text('هنا تغيير اللغة', style: TextStyle(fontSize: 20))),
    );
  }
} 