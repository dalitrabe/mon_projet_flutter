// lib/screens/renewable_energy_game.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class RenewableEnergyGame extends StatefulWidget {
  const RenewableEnergyGame({super.key});

  @override
  State<RenewableEnergyGame> createState() => _RenewableEnergyGameState();
}

class _RenewableEnergyGameState extends State<RenewableEnergyGame> {
  double basketX = 0.5;
  int score = 0;
  int timeLeft = 30;
  int lightningClicks = 0; // عدد النقرات على Lightning
  Timer? gameTimer;
  List<FallingObject> fallingObjects = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    score = 0;
    timeLeft = 30;
    lightningClicks = 0;
    fallingObjects.clear();

    // إسقاط كائن كل 1.2 ثانية
    Timer.periodic(const Duration(milliseconds: 1200), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        return;
      }
      setState(() {
        fallingObjects.add(FallingObject(
          x: random.nextDouble(),
          y: -0.1,
          type: random.nextBool() ? ObjectType.good : ObjectType.bad,
        ));
      });
    });

    //...
    gameTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        showResult();
        return;
      }

      setState(() {
        for (var obj in fallingObjects) {
          obj.y += 0.008;
        }

        for (var obj in List.from(fallingObjects)) {
          if (obj.y > 1.1) {
            fallingObjects.remove(obj);
          }
        }

        if (timer.tick % 33 == 0) {
          timeLeft--;
        }

        // فوز عند 5 نقرات على Lightning
        if (lightningClicks >= 5) {
          timer.cancel();
          showWinDialog();
        }
      });
    });
  }

  void showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.orange[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('انتهى الوقت!', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'لقد جمعت $lightningClicks من أصل 5 Lightning\n'
              'حاول مرة أخرى لتحقيق الفوز!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('العودة'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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

  void showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.green[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('فوز!', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 60, color: Colors.amber),
            SizedBox(height: 10),
            Text(
              'مبروك! لقد جمعت 5 Lightning\n'
                  'أنت بطل الطاقة المتجددة!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('العودة للرئيسية'),
          ),
          TextButton(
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
        title: const Text('الطاقة المتجددة'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF3E0), Color(0xFFFFB300)],
          ),
        ),
        child: Stack(
          children: [
            // لوحة النتيجة
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الوقت: $timeLeft ث', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Lightning: $lightningClicks / 5', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                  ],
                ),
              ),
            ),

            // السلة (للزينة فقط)
            Positioned(
              bottom: 30,
              left: size.width * basketX - 60,
              child: Container(
                width: 120,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.orange[700],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6))],
                ),
                child: const Icon(Icons.solar_power, size: 70, color: Colors.white),
              ),
            ),

            // الكائنات الساقطة (إيموجي + لمس)
            ...fallingObjects.map((obj) {
              return Positioned(
                top: size.height * obj.y,
                left: size.width * obj.x - 30,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      fallingObjects.remove(obj);

                      if (obj.type == ObjectType.good && obj.x < 0.3) {
                        lightningClicks++; // فقط Lightning
                      } else if (obj.type == ObjectType.bad) {
                        score--; // عقوبة للنفط أو النار
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: obj.type == ObjectType.good && obj.x < 0.3
                          ? Colors.yellow.withOpacity(0.4)
                          : Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 6, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Text(
                      obj.type == ObjectType.good
                          ? (obj.x < 0.3 ? '⚡' : obj.x < 0.6 ? '💨' : '💧')
                          : (obj.x < 0.5 ? '🛢️' : '🔥'),
                      style: const TextStyle(fontSize: 45),
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

class FallingObject {
  double x;
  double y;
  ObjectType type;
  FallingObject({required this.x, required this.y, required this.type});
}

enum ObjectType { good, bad }