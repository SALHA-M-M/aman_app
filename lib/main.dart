import 'package:flutter/material.dart';

void main() {
  runApp(const AmanApp());
}

class AmanApp extends StatelessWidget {
  const AmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أمان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1B5E20), // اللون الأخضر الغامق
        scaffoldBackgroundColor: const Color(0xFFF4F9F4), // خلفية فاتحة
        useMaterial3: true,
      ),
      home: const HomePage(),
      builder: (context, child) {
        // دعم اللغة العربية
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
    );
  }
}

// --- 1. الشاشة الرئيسية ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.security, size: 80, color: Color(0xFF1B5E20)),
              const SizedBox(height: 10),
              const Text(
                'أمان',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
              ),
              const Text(
                'حمايتك تبدأ من إشعار',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
             
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [
                    // زر فحص الرسائل
                    _buildMenuCard(
                      context,
                      Icons.chat_bubble_outline,
                      'فحص الرسائل',
                      Colors.blue,
                      const MessageCheckScreen()
                    ),
                    // زر فحص الروابط
                    _buildMenuCard(
                      context,
                      Icons.link,
                      'فحص الروابط',
                      Colors.teal,
                      const LinkCheckScreen()
                    ),
                    // بقية الأزرار (مؤقتاً تفتح شاشة فارغة)
                    _buildMenuCard(context, Icons.photo_outlined, 'فحص الصور', Colors.purple, const PlaceholderScreen(title: 'فحص الصور')),
                    _buildMenuCard(context, Icons.shield_outlined, 'الدرع الذكي', Colors.green, const PlaceholderScreen(title: 'الدرع الذكي')),
                    _buildMenuCard(context, Icons.family_restroom, 'درع العائلة', Colors.orange, const PlaceholderScreen(title: 'درع العائلة')),
                    _buildMenuCard(context, Icons.school_outlined, 'التوعية الأمنية', Colors.brown, const PlaceholderScreen(title: 'التوعية الأمنية')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة الأزرار التي تنقلنا للشاشات
  Widget _buildMenuCard(BuildContext context, IconData icon, String title, Color color, Widget screen) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 2. شاشة فحص الرسائل (تصميم مبدئي) ---
class MessageCheckScreen extends StatelessWidget {
  const MessageCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فحص الرسائل'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              'الصق نص الرسالة المشبوهة هنا للتحقق منها:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'اكتب الرسالة هنا...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  // هنا سنضع كود الفحص لاحقاً
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جاري تحليل الرسالة...')),
                  );
                },
                child: const Text('تحليل الرسالة', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. شاشة فحص الروابط (تصميم مبدئي) ---
class LinkCheckScreen extends StatelessWidget {
  const LinkCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فحص الروابط'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              'أدخل الرابط المشبوه للتحقق منه:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                hintText: 'https://example.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  // هنا سنضع كود الفحص لاحقاً
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جاري فحص الرابط...')),
                  );
                },
                child: const Text('فحص الرابط', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 4. شاشة مؤقتة للبقية ---
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text('شاشة $title قيد التطوير...', style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}