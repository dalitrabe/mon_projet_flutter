// lib/screens/waste_sorting_drag_game.dart

import 'package:flutter/material.dart';

class WasteSortingDragGame extends StatefulWidget {
  const WasteSortingDragGame({super.key});

  @override
  State<WasteSortingDragGame> createState() => _WasteSortingDragGameState();
}

class _WasteSortingDragGameState extends State<WasteSortingDragGame> {
  List<WasteItem> wasteItems = [
    WasteItem(emoji: '🧴', type: WasteType.plastic, isPlaced: false),
    WasteItem(emoji: '🍌', type: WasteType.organic, isPlaced: false),
    WasteItem(emoji: '🗞️', type: WasteType.paper, isPlaced: false),
    WasteItem(emoji: '🥤', type: WasteType.plastic, isPlaced: false),
    WasteItem(emoji: '🍏', type: WasteType.organic, isPlaced: false),
    WasteItem(emoji: '🥫', type: WasteType.paper, isPlaced: false),
  ];

  int score = 0;

  void onDrop(WasteItem item, WasteType targetType) {
    if (item.type == targetType && !item.isPlaced) {
      setState(() {
        item.isPlaced = true;
        score++;
      });

      if (score == 6) {
        Future.delayed(const Duration(milliseconds: 700), showVictory);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ خطأ! جرّب الحاوية الصحيحة'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void showVictory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VictoryScreen(
          title: 'ممتاز!',
          message: 'لقد رتبت جميع النفايات بشكل صحيح! 🏆♻️',
          onReturn: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تصنيف النفايات'),
        backgroundColor: Colors.green,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E9), Color(0xFF66BB6A)],
          ),
        ),
        child: Column(
          children: [
            // 🔵 لوحة النقاط
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('النقاط: $score / 6',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                  const Text('⏱️ الوقت: غير محدود',
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            ),

            // 🟨 منطقة النفايات
            Expanded(
              flex: 2,
              child: GridView.count(
                crossAxisCount: 3,
                padding: const EdgeInsets.all(20),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: wasteItems.map((item) {
                  return item.isPlaced
                      ? Opacity(
                    opacity: 0.2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                          child: Text(item.emoji,
                              style: const TextStyle(fontSize: 45))),
                    ),
                  )
                      : Draggable<WasteItem>(
                    data: item,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Text(item.emoji,
                          style: const TextStyle(
                              fontSize: 60, shadows: [
                            Shadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(2, 2))
                          ])),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                            child: Text(item.emoji,
                                style: const TextStyle(fontSize: 45))),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12, blurRadius: 6)
                        ],
                      ),
                      child: Center(
                          child: Text(item.emoji,
                              style: const TextStyle(fontSize: 50))),
                    ),
                  );
                }).toList(),
              ),
            ),

            // 🟩 الحاويات
            Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBin(WasteType.plastic, '♻️', 'بلاستيك'),
                  _buildBin(WasteType.organic, '🌱', 'عضوي'),
                  _buildBin(WasteType.paper, '📄', 'ورق'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBin(WasteType type, String icon, String label) {
    return DragTarget<WasteItem>(
      onAccept: (item) => onDrop(item, type),
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 110,
          height: 130,
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty ? Colors.green[200] : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border:
            Border.all(color: Colors.green, width: candidateData.isNotEmpty ? 3 : 1),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 6),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }
}

// ====================
// 📌 نموذج النفاية
// ====================

class WasteItem {
  final String emoji;
  final WasteType type;
  bool isPlaced;

  WasteItem({required this.emoji, required this.type, required this.isPlaced});
}

enum WasteType { plastic, organic, paper }

// ====================
// 🏆 شاشة الفوز
// ====================

class VictoryScreen extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onReturn;

  const VictoryScreen({
    super.key,
    required this.title,
    required this.message,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE8F5E9), Color(0xFF66BB6A)]),
        ),
        child: Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    offset: Offset(0, 10))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events,
                    size: 80, color: Colors.amber),
                const SizedBox(height: 16),
                Text(title,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(message,
                    style: const TextStyle(
                        fontSize: 18, color: Colors.black87),
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: onReturn,
                  child: const Text('الصفحة الرئيسية',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
