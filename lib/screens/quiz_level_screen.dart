import 'package:flutter/material.dart';
import 'beach_game_screen.dart';

class QuizLevelScreen extends StatefulWidget {
  final int level;
  const QuizLevelScreen({super.key, required this.level});

  @override
  State<QuizLevelScreen> createState() => _QuizLevelScreenState();
}

class _QuizLevelScreenState extends State<QuizLevelScreen> {
  int score = 0;
  int currentQuestionIndex = 0;
  int? selectedChoice;
  bool hasAnswered = false;
  bool isCorrect = false;

  final List<Map<String, dynamic>> quizData = [
    {
      'question': 'ما هو أفضل طريقة لإعادة تدوير الزجاج؟',
      'choices': ['رميه في سلة المهملات', 'غسله ووضعه في حاوية الزجاج', 'حرقه'],
      'correct': 1,
    },
    {
      'question': 'أي نوع نفايات يُعاد تدويره في الحاوية الزرقاء؟',
      'choices': ['البلاستيك', 'الورق والكرتون', 'الزجاج'],
      'correct': 1,
    },
    {
      'question': 'كم من الوقت يستغرق تحلل البلاستيك في الطبيعة؟',
      'choices': ['سنة واحدة', 'أكثر من 400 سنة', 'أسبوع واحد'],
      'correct': 1,
    },
    {
      'question': 'ما الذي يساعد على تقليل التلوث؟',
      'choices': ['استخدام الأكياس البلاستيكية', 'إعادة التدوير', 'رمي النفايات في البحر'],
      'correct': 1,
    },
    {
      'question': 'أي حاوية مخصصة للنفايات العضوية؟',
      'choices': ['الحمراء', 'الخضراء', 'الصفراء'],
      'correct': 1,
    },
  ];

  void chooseAnswer(int index) {
    if (hasAnswered && isCorrect) return;

    setState(() {
      selectedChoice = index;
      hasAnswered = true;

      if (index == quizData[currentQuestionIndex]['correct']) {
        isCorrect = true;
        score += 10;
      } else {
        isCorrect = false;
      }
    });

    if (isCorrect) {
      Future.delayed(const Duration(seconds: 2), () {
        if (currentQuestionIndex < quizData.length - 1) {
          setState(() {
            currentQuestionIndex++;
            selectedChoice = null;
            hasAnswered = false;
            isCorrect = false;
          });
        } else {
          showVictoryDialog();
        }
      });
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
            const Text('جوائز أناتيج!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.orange)),
            const SizedBox(height: 15),
            Text('حصلت على $score نقاط!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('لقد أكملت المرحلة ${widget.level} بنجاح!', style: TextStyle(fontSize: 20), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back, size: 30),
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
    final currentQ = quizData[currentQuestionIndex];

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
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 34),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text('$score', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('المرحلة ${widget.level}', style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // السؤال
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                child: Text(
                  currentQ['question'],
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),

              // الخيارات
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    final isThisCorrect = index == currentQ['correct'];
                    final isSelected = selectedChoice == index;

                    // لون الزر
                    Color buttonColor = Colors.white;
                    if (hasAnswered) {
                      if (isThisCorrect && isCorrect) {
                        buttonColor = Colors.grey; // صحيح = رمادي (فقط بعد اختيارك الصح)
                      } else if (isSelected && !isCorrect) {
                        buttonColor = Colors.red.shade100; // خطأ = أحمر فاتح
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ElevatedButton(
                        onPressed: () => chooseAnswer(index),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 8,
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 20),
                            // العلامة: فقط تظهر الصح عندما تختار الصحيح
                            Icon(
                              hasAnswered && isThisCorrect && isCorrect
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: hasAnswered && isThisCorrect && isCorrect
                                  ? Colors.green
                                  : Colors.blue,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                currentQ['choices'][index],
                                style: const TextStyle(fontSize: 20, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // رسالة خطأ فقط
              if (hasAnswered && !isCorrect)
                Container(
                  margin: const EdgeInsets.only(bottom: 30, left: 30, right: 30),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'الإجابة خاطئة!',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'حاول مرة أخرى!',
                        style: TextStyle(fontSize: 20, color: Colors.yellow),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}