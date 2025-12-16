// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'beach_game_screen.dart';
import 'desertification_stages_screen.dart';
import 'renewable_energy_game.dart';
import 'ocean_cleaner_game.dart';
import 'waste_sorting_drag_game.dart';

class HomeScreen extends StatelessWidget {
  // ← جديد: استقبال اسم المستخدم من صفحة اللوجن
  final String? userName;
  const HomeScreen({super.key, this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        // ← جديد: تحية شخصية بالاسم
        title: Text(
          userName != null ? 'مرحباً يا $userName 🌍' : 'البطل البيئي - الصفحة الرئيسية',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // الصف الأول
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGameCard(
                  image: 'assets/images/trash_beach.jpg',
                  title: 'النفايات على الشاطئ',
                  color: Colors.cyan[50],
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BeachGameScreen())),
                ),
                _buildGameCard(
                  image: 'assets/images/deforestation.jpg',
                  title: 'غابة متدهورة',
                  color: Colors.brown[50],
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DesertificationStagesScreen())),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // الصف الثاني
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGameCard(
                  image: 'assets/images/solar_energy.jpg',
                  title: 'الطاقة المتجددة',
                  color: Colors.orange[50],
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RenewableEnergyGame())),
                ),
                _buildGameCard(
                  image: 'assets/images/ocean.jpg',
                  title: 'بحار ومحيطات نظيفة',
                  color: Colors.blue[50],
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OceanCleanerGame())),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // زر تصنيف النفايات
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WasteSortingDragGame())),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 20, spreadRadius: 5),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/recycle_kid.jpg', width: 100, height: 100),
                    const SizedBox(height: 10),
                    const Text('تصنيف النفايات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // زر الـ ChatBot (Ollama)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        elevation: 8,
        child: Image.asset('assets/images/chatbot.png', width: 40, height: 40),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const ChatBotSheet(),
          );
        },
      ),
    );
  }

  Widget _buildGameCard({
    required String image,
    required String title,
    required Color? color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(image, width: 100, height: 80, fit: BoxFit.cover)),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== CHATBOT OLLAMA (ما تغيّر شيء) =====================
class ChatBotSheet extends StatefulWidget {
  const ChatBotSheet({super.key});

  @override
  State<ChatBotSheet> createState() => _ChatBotSheetState();
}

class _ChatBotSheetState extends State<ChatBotSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      "role": "assistant",
      "content": "مرحباً! أنا مساعدك البيئي الذكي (Ollama + Qwen2.5)\nاسألني أي شيء عن البيئة!"
    }
  ];
  bool _isTyping = false;

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "content": text});
      _isTyping = true;
    });
    _controller.clear();

    try {
      final response = await http.post(
        Uri.parse("http://localhost:11434/api/chat"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "model": "qwen2.5:3b",
          "messages": [
            {
              "role": "system",
              "content": "أجب بالعربية الفصحى أو اللهجة التونسية حسب السؤال، وكن مفيداً وممتعاً حول مواضيع البيئة والاستدامة."
            },
            ..._messages.map((m) => {"role": m["role"]!, "content": m["content"]!})
          ],
          "stream": false,
          "options": {"temperature": 0.8}
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _messages.add({"role": "assistant", "content": data["message"]["content"]});
        });
      } else {
        _addError("خطأ في الخادم: ${response.statusCode}\n${response.body}");
      }
    } catch (e) {
      _addError("فشل الاتصال بـ Ollama.\nتأكد من تشغيل الأمر:\nollama serve");
    } finally {
      setState(() => _isTyping = false);
    }
  }

  void _addError(String msg) {
    setState(() {
      _messages.add({"role": "assistant", "content": "تحذير: $msg"});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // العنوان
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.green, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
            child: Row(
              children: [
                Image.asset('assets/images/chatbot.png', width: 40, height: 40),
                const SizedBox(width: 10),
                const Text('مساعد البيئة الذكي (Ollama)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),

          // الرسائل
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (_isTyping && i == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Row(children: [
                        Text("يكتب..."),
                        SizedBox(width: 8),
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      ]),
                    ),
                  );
                }
                final msg = _messages[i];
                final isUser = msg["role"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: isUser ? Colors.green[100] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(18)),
                    child: Text(msg["content"]!, style: const TextStyle(fontSize: 16), textDirection: TextDirection.rtl),
                  ),
                );
              },
            ),
          ),

          // حقل الإدخال
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: "اكتب سؤالك هنا...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.green,
                  onPressed: _isTyping ? null : _sendMessage,
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}