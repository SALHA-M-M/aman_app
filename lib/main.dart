 import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF061426),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF061426),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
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
  Uint8List? _selectedImageBytes;
  bool _isListening = false;
  bool _isLoading = false;
  Map<String, dynamic>? _scanResult;

  // ضعي مفتاح Gemini الخاص بك هنا
  final String apiKey = "YOUR_API_KEY_HERE";

  @override
  void dispose() {
    _messageController.dispose();
    _speech.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  // --- 1. الفحص المحلي (Regex و الكلمات المفتاحية) ---
  int _localSecurityScan(String message) {
    int score = 0;
    String text = message.toLowerCase();

    final List<String> suspiciousWords = [
      "جائزة",
      "فزت",
      "ربحت",
      "مبروك",
      "حسابك موقوف",
      "عاجل",
      "رمز التحقق",
      "الرمز السري",
      "بيانات البطاقة",
      "شحنة",
    ];

    if (suspiciousWords.any((word) => text.contains(word))) {
      score += 25;
    }

    if (RegExp(r"(رمز|كود|otp).*(تحقق|تأكيد|سري)", caseSensitive: false)
        .hasMatch(text)) {
      score += 40;
    }

    if (RegExp(r'https?://[^\s]+|www\.[^\s]+', caseSensitive: false)
        .hasMatch(text)) {
      score += 15;
    }

    return score > 100 ? 100 : score;
  }

  // --- 2. تحليل Gemini ---
  Future<void> _analyzeWithGemini() async {
    final String textInput = _messageController.text.trim();
    if (textInput.isEmpty && _selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال نص أو اختيار صورة أولاً.")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _scanResult = null;
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );

      final List<Part> parts = [];
      const String prompt = """
أنت محرك أمني لكشف الاحتيال. حلل النص أو الصورة التالية.
أعد النتيجة بصيغة JSON فقط بهذا الشكل:
{"risk_score": 0, "risk_level": "منخفض", "reasons": ["سبب1", "سبب2"], "recommendation": "نصيحة"}
""";
      parts.add(TextPart(prompt));

      if (textInput.isNotEmpty) {
        parts.add(TextPart(textInput));
      }

      if (_selectedImageBytes != null) {
        final String mimeType =
            (_selectedImage?.path.toLowerCase().endsWith('.png') ?? false)
                ? 'image/png'
                : 'image/jpeg';
        parts.add(DataPart(mimeType, _selectedImageBytes!));
      }

      final response = await model.generateContent([Content.multi(parts)]);
      String rawResponse = response.text ?? "{}";
      rawResponse = rawResponse
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      int geminiScore = 0;
      List<String> reasons = [];
      String level = "منخفض";
      String rec = "لا يوجد خطر واضح.";

      final scoreMatch = RegExp(r'"risk_score"\s*:\s*(\d+)').firstMatch(rawResponse);
      if (scoreMatch != null) {
        geminiScore = int.tryParse(scoreMatch.group(1)!) ?? 0;
      }

      final levelMatch =
          RegExp(r'"risk_level"\s*:\s*"([^"]+)"').firstMatch(rawResponse);
      if (levelMatch != null) {
        level = levelMatch.group(1)!;
      }

      final recMatch =
          RegExp(r'"recommendation"\s*:\s*"([^"]+)"').firstMatch(rawResponse);
      if (recMatch != null) {
        rec = recMatch.group(1)!;
      }

      final reasonsBlockMatch =
          RegExp(r'"reasons"\s*:\s*\[([^\]]*)\]').firstMatch(rawResponse);
      if (reasonsBlockMatch != null) {
        final reasonMatches =
            RegExp(r'"([^"]+)"').allMatches(reasonsBlockMatch.group(1)!);
        for (final m in reasonMatches) {
          final value = m.group(1)!.trim();
          if (value.isNotEmpty) {
            reasons.add(value);
          }
        }
      }

      if (reasons.isEmpty) {
        reasons.add("تم الفحص ولم تُرصد تفاصيل إضافية.");
      }

      final int localScore = _localSecurityScan(textInput);
      final int finalScore = geminiScore > localScore ? geminiScore : localScore;

      if (!mounted) return;
      setState(() {
        _scanResult = {
          "score": finalScore,
          "level": level,
          "reasons": reasons.take(5).toList(),
          "recommendation": rec,
        };
        _isLoading = false;
      });

      if (finalScore >= 65) {
        try {
          await _audioPlayer.play(AssetSource('warning.mp3'));
        } catch (_) {
          // تجاهل في حال عدم وجود ملف warning.mp3 داخل مجلد assets
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _scanResult = {"error": "حدث خطأ في الاتصال بالذكاء الاصطناعي: $e"};
      });
    }
  }

  // --- 3. الإدخال الصوتي ---
  Future<void> _listen() async {
    if (!_isListening) {
      final bool available = await _speech.initialize();
      if (available) {
        if (!mounted) return;
        setState(() => _isListening = true);
        await _speech.listen(
          onResult: (val) {
            if (!mounted) return;
            setState(() {
              _messageController.text = val.recognizedWords;
            });
          },
          localeId: 'ar_SA',
        );
      }
    } else {
      if (!mounted) return;
      setState(() => _isListening = false);
      await _speech.stop();
    }
  }

  // --- 4. اختيار صورة ---
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    }
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'أمان – نظام الفحص الشامل',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0B2545),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset(
              'assets/logo.png',
              width: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.shield,
                size: 80,
                color: Color(0xFF00E0C6),
              ),
            ),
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 15),

            // أزرار الصوت والصورة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _listen,
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.redAccent : Colors.white,
                  ),
                  label: Text(
                    _isListening ? "جاري الاستماع..." : "تسجيل صوتي",
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B8D9),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text(
                    "رفع صورة",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B8D9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // عرض الصورة المختارة
            if (_selectedImageBytes != null)
              Stack(
                alignment: Alignment.topLeft,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      _selectedImageBytes!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  IconButton(
                    onPressed: _clearImage,
                    icon: const Icon(Icons.close, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                  ),
                ],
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        "ابدأ الفحص الشامل",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
      return Text(
        _scanResult!["error"].toString(),
        style: const TextStyle(color: Colors.redAccent),
        textAlign: TextAlign.center,
      );
    }

    final int score = _scanResult!["score"] as int;
    final Color color = score >= 65
        ? Colors.redAccent
        : (score >= 35 ? Colors.orangeAccent : Colors.greenAccent);
    final String status = score >= 65
        ? "مرتفع 🔴"
        : (score >= 35 ? "متوسط 🟡" : "منخفض 🟢");
    final List<String> reasons =
        (_scanResult!["reasons"] as List<dynamic>).cast<String>();
    final String recommendation =
        (_scanResult!["recommendation"] ?? "").toString();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              "درجة الخطورة: $score/100",
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              "المستوى: $status",
              style: TextStyle(color: color, fontSize: 18),
            ),
          ),
          const Divider(color: Colors.grey, height: 24),
          const Text(
            "الأسباب:",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...reasons.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                "• $r",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
          if (recommendation.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              "التوصية:",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              recommendation,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }
}
