import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'beach_game_screen.dart';

class GameLevelScreen extends StatefulWidget {
  final int level;
  const GameLevelScreen({super.key, required this.level});

  @override
  State<GameLevelScreen> createState() => _GameLevelScreenState();
}

class _GameLevelScreenState extends State<GameLevelScreen>
    with TickerProviderStateMixin {
  int score = 0;
  final int targetScore = 5;
  final List<FallingObject> fallingObjects = [];
  late Timer spawnTimer;
  late AnimationController waveController;
  bool hasWon = false;

  @override
  void initState() {
    super.initState();
    // موجات الشاطئ
    waveController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    // بدء ظهور النفايات كل 3 ثواني
    spawnTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (score < targetScore && !hasWon && fallingObjects.length < 6) {
        spawnNewObject();
      }
    });
  }

  void spawnNewObject() {
    final types = ObjectType.values;
    final type = types[Random().nextInt(types.length)];
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      fallingObjects.add(FallingObject(
        id: id,
        positionX: Random().nextDouble() * 0.8 + 0.1,
        type: type,
      ));
    });
  }

  void handleTap(String id, ObjectType type) {
    if (hasWon) return;

    // فقط الأنواع القابلة لإعادة التدوير تزيد النقاط
    if (type == ObjectType.verre ||
        type == ObjectType.papier ||
        type == ObjectType.organique) {
      setState(() {
        fallingObjects.removeWhere((obj) => obj.id == id);
        score++;
      });

      if (score >= targetScore) {
        hasWon = true;
        spawnTimer.cancel();
        Future.delayed(const Duration(milliseconds: 1500), showVictoryDialog);
      }
    } else {
      // سلة المهملات = خطأ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 10),
              Text('خطأ! لا تلمس سلة المهملات!', style: TextStyle(fontSize: 18)),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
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
            Text('لقد أكملت المرحلة ${widget.level} بنجاح!', style: const TextStyle(fontSize: 20), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context); // إغلاق الـ dialog
                Navigator.pop(context); // العودة للقائمة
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
    return Scaffold(
      body: Stack(
        children: [
          // خلفية الشاطئ المتحركة
          AnimatedBuilder(
            animation: waveController,
            builder: (context, child) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF87CEEB), Color(0xFFE0F7FA)],
                  ),
                ),
                child: CustomPaint(painter: BeachPainter(waveController.value), size: Size.infinite),
              );
            },
          ),

          // الشمس
          Positioned(
            top: 50,
            right: 30,
            child: Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.yellow,
                boxShadow: [BoxShadow(color: Colors.orange, blurRadius: 50, spreadRadius: 25)],
              ),
              child: const Icon(Icons.wb_sunny, size: 80, color: Colors.white),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // العنوان والنتيجة
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 34),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text('$score/$targetScore', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text('المرحلة ${widget.level}', style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // منطقة اللعب
                Expanded(
                  child: Stack(
                    children: fallingObjects.map((obj) {
                      return FallingObjectWidget(
                        key: ValueKey(obj.id),
                        object: obj,
                        onTap: () => handleTap(obj.id, obj.type),
                      );
                    }).toList(),
                  ),
                ),

                // التعليمات
                Container(
                  margin: const EdgeInsets.only(bottom: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                  ),
                  child: const Text(
                    'اضغط فقط على القابل لإعادة التدوير!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    spawnTimer.cancel();
    waveController.dispose();
    super.dispose();
  }
}

// أنواع النفايات
enum ObjectType { plastique, verre, papier, organique }

class FallingObject {
  final String id;
  final double positionX;
  final ObjectType type;
  FallingObject({required this.id, required this.positionX, required this.type});
}

// ويدجت النفاية المتساقطة
class FallingObjectWidget extends StatefulWidget {
  final FallingObject object;
  final VoidCallback onTap;

  const FallingObjectWidget({required Key key, required this.object, required this.onTap})
      : super(key: key);

  @override
  State<FallingObjectWidget> createState() => _FallingObjectWidgetState();
}

class _FallingObjectWidgetState extends State<FallingObjectWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fallAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(duration: const Duration(seconds: 25), vsync: this);
    fallAnimation = Tween(begin: -200.0, end: 1000.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.linear),
    );
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final icons = {
      ObjectType.plastique: Icons.delete_outline,
      ObjectType.verre: Icons.local_drink,
      ObjectType.papier: Icons.description,
      ObjectType.organique: Icons.eco,
    };
    final colors = {
      ObjectType.plastique: Colors.red.shade600,
      ObjectType.verre: Colors.blue.shade600,
      ObjectType.papier: Colors.brown.shade600,
      ObjectType.organique: Colors.green.shade600,
    };

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        if (fallAnimation.value > MediaQuery.of(context).size.height + 100) {
          return const SizedBox();
        }
        return Positioned(
          left: widget.object.positionX * MediaQuery.of(context).size.width,
          top: fallAnimation.value,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Transform.rotate(
              angle: controller.value * 6 * pi,
              child: Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors[widget.object.type],
                  boxShadow: [
                    BoxShadow(
                      color: colors[widget.object.type]!.withOpacity(0.7),
                      blurRadius: 25,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Icon(icons[widget.object.type], size: 50, color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

// رسم الشاطئ والموج
class BeachPainter extends CustomPainter {
  final double waveProgress;
  BeachPainter(this.waveProgress);

  @override
  void paint(Canvas canvas, Size size) {
    // الرمال
    final sand = Paint()..color = const Color(0xFFF4A460);
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), sand);

    // الموج
    final wave = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height * 0.72 + sin((x / size.width * 5 * pi) + (waveProgress * 5)) * 20;
      x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, wave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}