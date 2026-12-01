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
        // تطبيق ألوان التصميم (أخضر وأزرق داكن)
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5C3C)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA), // خلفية فاتحة
        fontFamily: 'Cairo', // سنضيف هذا الخط في الخطوة التالية
      ),
      home: const MainScreen(),
    );
  }
}

// --- الشاشة الرئيسية (مع شريط التنقل السفلي) ---
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // قائمة الصفحات اللي راح تتنقل بينها من الشريط السفلي
  final List<Widget> _pages = [
    const HomePage(),
    const Center(child: Text('درع العائلة', style: TextStyle(fontSize: 24))),
    const Center(child: Text('الفحص', style: TextStyle(fontSize: 24))),
    const Center(child: Text('الحساب', style: TextStyle(fontSize: 24))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0B5C3C),
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.family_restroom), label: 'العائلة'),
          BottomNavigationBarItem(icon: Icon(Icons.security), label: 'الفحص'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}

// --- صفحة الرئيسية (الشبكة والمربعات) ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الترحيب
            const Text(
              'مرحباً بك في أمان',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0B192C)),
            ),
            const Text(
              'نحن هنا لحمايتك من الاحتيال الرقمي',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            
            // شبكة الأزرار (مثل الصورة)
            GridView.count(
              crossAxisCount: 2, // مربعين في كل صف
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
              children: [
                _buildMenuCard(
                  context,
                  title: 'فحص الرسائل',
                  icon: Icons.message,
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MessageCheckPage())),
                ),
                _buildMenuCard(
                  context,
                  title: 'فحص الروابط',
                  icon: Icons.link,
                  color: Colors.green,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LinkCheckPage())),
                ),
                _buildMenuCard(
                  context,
                  title: 'الدرع الذكي',
                  icon: Icons.shield,
                  color: Colors.deepPurple,
                  onTap: () {},
                ),
                _buildMenuCard(
                  context,
                  title: 'فحص الصور',
                  icon: Icons.image,
                  color: Colors.pink,
                  onTap: () {},
                ),
                _buildMenuCard(
                  context,
                  title: 'التوعية الأمنية',
                  icon: Icons.school,
                  color: Colors.orange,
                  onTap: () {},
                ),
                _buildMenuCard(
                  context,
                  title: 'درع العائلة',
                  icon: Icons.group,
                  color: Colors.amber,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // تصميم المربع الخاص بكل زر
  Widget _buildMenuCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- صفحة فحص الرسائل (بنفس تصميم الصورة) ---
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
    if (text.contains('OTP') || text.contains('رمز')) score += 4;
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
      appBar: AppBar(
        title: const Text('فحص الرسائل', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF0B5C3C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // مربع النص
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: TextField(
                controller: _controller,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(15),
                  hintText: 'أدخل الرسالة هنا للتحقق منها...',
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // زر التحليل
            ElevatedButton(
              onPressed: _analyzeMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B5C3C),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('تحليل الرسالة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
            
            // النتيجة
            if (_result.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _resultColor.withOpacity(0.1),
                  border: Border.all(color: _resultColor, width: 2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  _result,
                  style: TextStyle(fontSize: 20, color: _resultColor, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- صفحة فحص الروابط (مبسطة) ---
class LinkCheckPage extends StatelessWidget {
  const LinkCheckPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فحص الروابط'), backgroundColor: const Color(0xFF0B5C3C), foregroundColor: Colors.white),
      body: const Center(child: Text('هنا سيتم فحص الروابط قريباً', style: TextStyle(fontSize: 20))),
    );
  }
}