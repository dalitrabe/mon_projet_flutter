// answer_input_screen.dart
import 'package:flutter/material.dart';

class AnswerInputScreen extends StatefulWidget {
  final int level;
  final int wheelPoints;
  const AnswerInputScreen({super.key, required this.level, required this.wheelPoints});

  @override
  State<AnswerInputScreen> createState() => _AnswerInputScreenState();
}

class _AnswerInputScreenState extends State<AnswerInputScreen> {
  String? selectedAnswer;
  bool showResult = false;

  final String correctAnswer = 'الدراجة';
  final List<String> options = ['الدراجة', 'السيارة', 'الطائرة', 'القطار'];

  void _checkAnswer(String answer) {
    if (showResult) return;

    setState(() {
      selectedAnswer = answer;
      showResult = true;
    });

    if (answer == correctAnswer) {
      Future.delayed(const Duration(milliseconds: 600), showVictoryDialog);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('إجابة خاطئة، حاول مرة أخرى!'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void showVictoryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        backgroundColor: Colors.white,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 50),
            SizedBox(width: 15),
            Text('مبروك!', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/trophy.png', height: 130,
                errorBuilder: (_, __, ___) => const Icon(Icons.star, size: 120, color: Colors.amber)),
            const SizedBox(height: 20),
            const Text('لقد فزت!!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.orange)),
            const SizedBox(height: 15),
            Text('حصلت على ${widget.wheelPoints} دينار!', style: const TextStyle(fontSize: 20), textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text('لقد أكملت المرحلة ${widget.level} بنجاح!', style: const TextStyle(fontSize: 18, color: Colors.black54), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_forward, size: 30),
              label: const Text('العودة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF87CEEB), Color(0xFFE0F7FA)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 34),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text('المرحلة ${widget.level}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    const Icon(Icons.volume_up, color: Colors.white, size: 34),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              const Text('أسئلة حول حماية المحيط', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text('أي نوع من وسائل النقل يقلل من أصوات التلوث؟', style: TextStyle(fontSize: 20, color: Colors.white), textAlign: TextAlign.center),
              ),
              const SizedBox(height: 50),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                alignment: WrapAlignment.center,
                children: options.map((option) {
                  final isSelected = selectedAnswer == option;
                  final isCorrect = option == correctAnswer;
                  return GestureDetector(
                    onTap: showResult ? null : () => _checkAnswer(option),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected && isCorrect
                            ? Colors.green
                            : isSelected && !isCorrect
                            ? Colors.red.withOpacity(0.3)
                            : const Color(0xFFE9ECEF),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: isSelected && isCorrect ? Colors.green : Colors.transparent, width: 2),
                      ),
                      child: Text(
                        option,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected && isCorrect ? Colors.white : Colors.black87),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              Container(
                margin: const EdgeInsets.only(bottom: 40),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(30)),
                child: Text('المجموع: ${widget.wheelPoints} دينار', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}