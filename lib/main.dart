import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'dart:typed_data';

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF061426)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF061426),
      ),
      home: const MainScanPage(),
    );
  }
}

class MainScanPage extends StatefulWidget {
  const MainScanPage({super.key});

  @override
  State<MainScanPage> createState() => _MainScanPageState();
}

class _MainScanPageState extends State<MainScanPage> {
  final TextEditingController _messageController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final ImagePicker _picker = ImagePicker();
  final AudioPlayer _audioPlayer = AudioPlayer();

  XFile? _selectedImage;
  bool _isListening = false;
  bool _isLoading = false;
  Map<String, dynamic>? _scanResult;

  // ضعي مفتاح Gemini الخاص بك هنا
  final String apiKey = "YOUR_API_KEY_HERE"; 

  // --- 1. الفحص المحلي (Regex و الكلمات المفتاحية) ---
  int _localSecurityScan(String message) {
    int score = 0;
    String text = message.toLowerCase();

    List<String> suspiciousWords = [
      "جائزة", "فزت", "ربحت", "مبروك", "حسابك موقوف", "عاجل",
      "رمز التحقق", "الرمز السري", "بيانات البطاقة", "شحنة"
    ];

    if (suspiciousWords.any((word) => text.contains(word))) score += 25;
    
    if (RegExp(r"(رمز|كود|otp).*(تحقق|تأكيد|سري)", caseSensitive: false).hasMatch(text)) score += 40;
    if (RegExp(r'https?://[^\s]+|www\.[^\s]+', caseSensitive: false).hasMatch(text)) score += 15;

    return score > 100 ? 100 : score;
  }

  // --- 2. تحليل Gemini ---
  Future<void> _analyzeWithGemini() async {
    if (_messageController.text.isEmpty && _selectedImage == null) return;

    setState(() {
      _isLoading = true;
      _scanResult = null;
    });

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      
      List<Part> parts = [];
      String prompt = """
        أنت محرك أمني لكشف الاحتيال. حلل النص أو الصورة التالية.
        أعد النتيجة بصيغة JSON فقط:
        {"risk_score": 0-100, "risk_level": "منخفض/متوسط/مرتفع", "reasons": ["سبب1", "سبب2"], "recommendation": "نصيحة"}
      """;
      parts.add(TextPart(prompt));

      if (_messageController.text.isNotEmpty) {
        parts.add(TextPart(_messageController.text));
      }

      if (_selectedImage != null) {
        Uint8List imageBytes = await _selectedImage!.readAsBytes();
        parts.add(DataPart('image/jpeg', imageBytes));
      }

      final response = await model.generateContent([Content.multi(parts)]);
      String rawResponse = response.text ?? "{}";
      
      // تنظيف النص من Markdown
      rawResponse = rawResponse.replaceAll('```json', '').replaceAll('```', '').trim();

      // محاكاة قراءة JSON (بدون مكتبة خارجية لتبسيط الكود)
      int geminiScore = 0;
      List<String> reasons = [];
      String level = "منخفض";
      String rec = "لا يوجد خطر واضح.";

      RegExp scoreRegex = RegExp(r'"risk_score":\s*(\d+)');
      var match = scoreRegex.firstMatch(rawResponse);
      if (match != null) geminiScore = int.parse(match.group(1)!);

      RegExp levelRegex = RegExp(r'"risk_level":\s*"([^"]+)"');
      match = levelRegex.firstMatch(rawResponse);
      if (match != null) level = match.group(1)!;

      RegExp reasonRegex = RegExp(r'"([^"]+)"');
      var matches = reasonRegex.allMatches(rawResponse);
      for (var m in matches) {
        if (m.group(1)!.length > 5 && !m.group(1)!.contains("risk")) {
          reasons.add(m.group(1)!);
        }
      }

      int localScore = _localSecurityScan(_messageController.text);
      int finalScore = geminiScore > localScore ? geminiScore : localScore;

      setState(() {
        _scanResult = {
          "score": finalScore,
          "level": level,
          "reasons": reasons.take(5).toList(),
          "recommendation": rec
        };
        _isLoading = false;
      });

      // تشغيل الصوت إذا كانت الخطورة عالية
      if (finalScore >= 65) {
        try {
          await _audioPlayer.play(AssetSource('warning.mp3'));
        } catch (e) {
          print("لم يتم العثور على ملف الصوت");
        }
      }

    } catch (e) {
      setState(() {
        _isLoading = false;
        _scanResult = {"error": "حدث خطأ في الاتصال بالذكاء الاصطناعي: $e"};
      });
    }
  }

  // --- 3. الإدخال الصوتي ---
  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            _messageController.text = val.recognizedWords;
          }),
          localeId: 'ar_SA',
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  // --- 4. اختيار صورة ---
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('أمان – نظام الفحص الشامل', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF0B2545),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset('assets/logo.png', width: 120),
            const SizedBox(height: 20),

            // مربع النص
            TextField(
              controller: _messageController,
              maxLines: 5,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'الصق الرسالة أو الرابط هنا...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF102B49),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 15),

            // أزرار الصوت والصورة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _listen,
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? Colors.red : Colors.white),
                  label: Text(_isListening ? "جاري الاستماع..." : "تسجيل صوتي", style: const TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B8D9)),
                ),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text("رفع صورة", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B8D9)),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // عرض الصورة المختارة
            if (_selectedImage != null)
              Container(
                height: 150,
                decoration: BoxDecoration(
                  image: DecorationImage(image: FileImage(File(_selectedImage!.path)), fit: BoxFit.cover),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            const SizedBox(height: 20),

            // زر الفحص
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _analyzeWithGemini,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E0C6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text("ابدأ الفحص الشامل", style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),

            // عرض النتيجة
            if (_scanResult != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    if (_scanResult!.containsKey("error")) {
      return Text(_scanResult!["error"], style: const TextStyle(color: Colors.red));
    }

    int score = _scanResult!["score"];
    Color color = score >= 65 ? Colors.red : (score >= 35 ? Colors.orange : Colors.green);
    String status = score >= 65 ? "مرتفع 🔴" : (score >= 35 ? "متوسط 🟡" : "منخفض 🟢");

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text("درجة الخطورة: $score/100", style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
          Text("المستوى: $status", style: TextStyle(color: color, fontSize: 18)),
          const Divider(color: Colors.grey),
          const Text("الأسباب:", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ...(_scanResult!["reasons"] as List<String>).map((r) => Text("• $r", style: const TextStyle(color: Colors.white70))).toList(),
        ],
      ),
    );
  }
}