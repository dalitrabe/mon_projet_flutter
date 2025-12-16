import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class OceanCleanerGame extends StatefulWidget {
  const OceanCleanerGame({super.key});

  @override
  State<OceanCleanerGame> createState() => _OceanCleanerGameState();
}

class _OceanCleanerGameState extends State<OceanCleanerGame> {
  double diverX = 0.5;
  double diverY = 0.8;

  int score = 0;
  int timeLeft = 40;

  List<Trash> trashes = [];
  List<Fish> fishes = [];

  Timer? gameTimer;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    score = 0;
    timeLeft = 40;
    diverX = 0.5;
    diverY = 0.8;
    trashes.clear();
    fishes.clear();

    Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        return;
      }
      setState(() {
        trashes.add(Trash(
          x: random.nextDouble(),
          y: -0.1,
          type: random.nextBool() ? TrashType.plastic : TrashType.bottle,
        ));
      });
    });

    Timer.periodic(const Duration(milliseconds: 2000), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        return;
      }
      setState(() {
        fishes.add(Fish(
          x: random.nextDouble(),
          y: -0.1,
          direction: random.nextBool() ? 1 : -1,
        ));
      });
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        showResult();
        return;
      }

      setState(() {
        for (var t in trashes) t.y += 0.006;
        for (var f in fishes) {
          f.y += 0.007;
          f.x += f.direction * 0.002;
          if (f.x < 0 || f.x > 1) f.direction *= -1;
        }

        trashes.removeWhere((t) => t.y > 1.1);
        fishes.removeWhere((f) => f.y > 1.1);

        for (var t in List.from(trashes)) {
          if ((t.x - diverX).abs() < 0.08 && (t.y - diverY).abs() < 0.08) {
            trashes.remove(t);
            score++;
          }
        }

        for (var f in List.from(fishes)) {
          if ((f.x - diverX).abs() < 0.08 && (f.y - diverY).abs() < 0.08) {
            fishes.remove(f);
            score--;
          }
        }

        if (timer.tick % 33 == 0) timeLeft--;
      });
    });
  }

  void showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.blue[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('انتهت اللعبة!', textAlign: TextAlign.center),
        content: Text(
          'النتيجة: $score نقاط\n'
              '${score >= 10 ? 'ممتاز!' : 'حاول مرة أخرى!'}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('العودة'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () {
              Navigator.pop(context);
              startGame();
            },
            child: const Text('إعادة اللعب'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظيف المحيط'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF81D4FA), Color(0xFF0288D1)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                ),
                child: Column(
                  children: [
                    Text('الوقت: $timeLeft ث', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('النقاط: $score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ),
            ),

            // 🤿 الغواص
            Positioned(
              top: size.height * diverY - 40,
              left: size.width * diverX - 40,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    diverX += details.delta.dx / size.width;
                    diverY += details.delta.dy / size.height;
                    diverX = diverX.clamp(0.1, 0.9);
                    diverY = diverY.clamp(0.2, 0.9);
                  });
                },
                child: const Text('🤿', style: TextStyle(fontSize: 60)),
              ),
            ),

            // 🗑️ و 🧴 النفايات
            ...trashes.map((t) {
              return Positioned(
                top: size.height * t.y,
                left: size.width * t.x - 25,
                child: Text(
                  t.type == TrashType.plastic ? '🗑️' : '🧴',
                  style: const TextStyle(fontSize: 40),
                ),
              );
            }),

            // 🐟 الأسماك
            ...fishes.map((f) {
              return Positioned(
                top: size.height * f.y,
                left: size.width * f.x - 30,
                child: const Text('🐟', style: TextStyle(fontSize: 45)),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class Trash {
  double x, y;
  TrashType type;
  Trash({required this.x, required this.y, required this.type});
}

enum TrashType { plastic, bottle }

class Fish {
  double x, y;
  int direction;
  Fish({required this.x, required this.y, required this.direction});
}
