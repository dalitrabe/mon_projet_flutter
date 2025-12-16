import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'answer_input_screen.dart';
import 'dart:async';

class WheelLevelScreen extends StatefulWidget {
  final int level;
  const WheelLevelScreen({super.key, required this.level});

  @override
  State<WheelLevelScreen> createState() => _WheelLevelScreenState();
}

class _WheelLevelScreenState extends State<WheelLevelScreen> {
  int selectedValue = 0;
  bool hasSpun = false;
  late StreamController<int> _selectedController;

  final List<int> wheelItems = [
    0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100,
    5, 15, 25, 35, 45, 55, 65, 75, 85, 95
  ];

  // ألوان ثابتة للعجلة
  final List<Color> wheelColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.teal,
    Colors.cyan,
    Colors.amber,
    Colors.indigo,
    Colors.lime,
    Colors.brown,
    Colors.grey,
    Colors.deepPurple,
    Colors.lightBlue,
    Colors.deepOrange,
    Colors.lightGreen,
    Colors.blueGrey,
    Colors.indigoAccent,
    Colors.purpleAccent,
  ];

  @override
  void initState() {
    super.initState();
    _selectedController = StreamController<int>.broadcast();
  }

  @override
  void dispose() {
    _selectedController.close();
    super.dispose();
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
                    Text(
                      'المرحلة ${widget.level}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Icon(Icons.volume_up, color: Colors.white, size: 34),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // العجلة
              Expanded(
                child: FortuneWheel(
                  animateFirst: false,
                  selected: _selectedController.stream, // Stream<int>
                  onAnimationEnd: () {
                    setState(() => hasSpun = true);
                  },
                  items: wheelItems.asMap().entries.map((entry) {
                    int idx = entry.key;
                    int value = entry.value;
                    return FortuneItem(
                      child: Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: FortuneItemStyle(
                        color: wheelColors[idx % wheelColors.length],
                        borderColor: Colors.white,
                        borderWidth: 4,
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 30),

              // النقاط المكتسبة
              Text(
                hasSpun ? 'المجموع: ${wheelItems[selectedValue]} نقطة' : 'المجموع: 0 نقطة',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),

              const SizedBox(height: 30),

              // زر تدوير العجلة
              ElevatedButton(
                onPressed: hasSpun
                    ? null
                    : () {
                  setState(() {
                    selectedValue = Random().nextInt(wheelItems.length);
                    _selectedController.add(selectedValue); // إرسال القيمة للـ Stream
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text(
                  'أدر العجلة',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),

              const SizedBox(height: 20),

              // زر إدخال الإجابة
              if (hasSpun)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AnswerInputScreen(
                          level: widget.level,
                          wheelPoints: wheelItems[selectedValue],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text(
                    'ضع إجابتك هنا',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}