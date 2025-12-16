import 'package:flutter/material.dart';

class DesertificationStage1Screen extends StatefulWidget {
  final Function(int) onComplete;
  const DesertificationStage1Screen({super.key, required this.onComplete});

  @override
  State<DesertificationStage1Screen> createState() => _DesertificationStage1ScreenState();
}

class _DesertificationStage1ScreenState extends State<DesertificationStage1Screen>
    with TickerProviderStateMixin {
  List<bool> firesActive = List.generate(10, (index) => true); // 10 feux
  List<AnimationController> controllers = [];
  List<Animation<double>> animations = [];
  bool gameWon = false;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 10; i++) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );
      final animation = Tween<double>(begin: 1.0, end: 0.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
      controllers.add(controller);
      animations.add(animation);
    }
  }

  void extinguishFire(int index) {
    if (firesActive[index] && !gameWon) {
      setState(() {
        firesActive[index] = false;
      });
      controllers[index].forward();

      if (firesActive.every((fire) => !fire)) {
        setState(() {
          gameWon = true;
        });
      }
    }
  }

  void continueToNextStage() {
    widget.onComplete(1); // Déverrouiller Stage 2
    Navigator.pop(context); // Retourner à DesertificationStagesScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'المرحلة 1: إطفاء الحرائق',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Fond et feux
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF8B4513), Color(0xFF654321)],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  ...List.generate(10, (index) {
                    List<List<double>> positions = [
                      [0.15, 0.20], [0.20, 0.75], [0.30, 0.40],
                      [0.35, 0.85], [0.45, 0.15], [0.50, 0.60],
                      [0.60, 0.30], [0.65, 0.80], [0.75, 0.50],
                      [0.85, 0.25],
                    ];

                    return Positioned(
                      top: positions[index][0] * MediaQuery.of(context).size.height,
                      left: positions[index][1] * MediaQuery.of(context).size.width,
                      child: GestureDetector(
                        onTap: () => extinguishFire(index),
                        child: AnimatedBuilder(
                          animation: animations[index],
                          builder: (context, child) {
                            return Transform.scale(
                              scale: animations[index].value,
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: firesActive[index]
                                      ? const RadialGradient(
                                    colors: [Color(0xFFFF4500), Color(0xFFFF8C00)],
                                  )
                                      : const RadialGradient(
                                    colors: [Color(0xFF696969), Color(0xFF2F4F4F)],
                                  ),
                                  boxShadow: firesActive[index]
                                      ? [
                                    BoxShadow(
                                      color: Colors.red.withOpacity(0.6),
                                      blurRadius: 20,
                                      spreadRadius: 6,
                                    ),
                                    BoxShadow(
                                      color: Colors.orange.withOpacity(0.4),
                                      blurRadius: 12,
                                    ),
                                  ]
                                      : [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  firesActive[index] ? Icons.local_fire_department : Icons.grain,
                                  color: Colors.white,
                                  size: 35,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                  Positioned(
                    top: 120,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          'الحرائق المتبقية: ${firesActive.where((f) => f).length}/10',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 180,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        margin: const EdgeInsets.symmetric(horizontal: 30),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Text(
                          'اضغط على الحرائق لإطفائها!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Interface de victoire
          if (gameWon)
            Container(
              color: Colors.black54.withOpacity(0.8), // Fond semi-transparent
              child: Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85, // Taille ajustée
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 15,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events, // Logo trophée
                        size: 80,
                        color: Color(0xFFFFCA28), // Remplace yellow[700]
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'مبروك! لقد فزت في المرحلة 1',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF388E3C), // Remplace green[700]
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'المرحلة التالية مفتوحة!',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: continueToNextStage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'مواصلة إلى المستوى الثاني',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}