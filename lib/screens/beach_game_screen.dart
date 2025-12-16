import 'package:flutter/material.dart';
import 'game_level_screen.dart';           // Stage 1
import 'quiz_level_screen.dart';           // Stage 2
import 'wheel_level_screen.dart';          // Stage 3
import 'memory_game_screen.dart';          // Stage 4
import 'victory_final_screen.dart';        // صفحة الفوز النهائية

class BeachGameScreen extends StatefulWidget {
  const BeachGameScreen({super.key});

  @override
  State<BeachGameScreen> createState() => _BeachGameScreenState();
}

class _BeachGameScreenState extends State<BeachGameScreen>
    with TickerProviderStateMixin {
  int currentLevel = 1;
  final int totalLevels = 4;
  Set<int> unlockedLevels = {1};

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  void goToLevel(int level) {
    if (!unlockedLevels.contains(level)) return;

    if (level == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const GameLevelScreen(level: 1)),
      ).then((_) => _unlockNextLevel(1));
    } else if (level == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuizLevelScreen(level: 2)),
      ).then((_) => _unlockNextLevel(2));
    } else if (level == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WheelLevelScreen(level: 3)),
      ).then((points) {
        _unlockNextLevel(3);
        if (points is int && points > 0) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MemoryGameScreen(level: 4, wheelPoints: points),
            ),
          ).then((_) => _unlockNextLevel(4));
        }
      });
    } else if (level == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MemoryGameScreen(level: 4, wheelPoints: 50),
        ),
      ).then((_) => _unlockNextLevel(4));
    }
  }

  void _unlockNextLevel(int completedLevel) {
    setState(() {
      if (completedLevel < totalLevels && !unlockedLevels.contains(completedLevel + 1)) {
        unlockedLevels.add(completedLevel + 1);
        if (currentLevel == completedLevel) {
          currentLevel = completedLevel + 1;
        }
      }
    });

    // إذا أكمل الـ 4 مراحل → صفحة الفوز النهائية
    if (completedLevel == 4) {
      Future.delayed(const Duration(milliseconds: 500), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const VictoryFinalScreen(), // تم حذف totalPoints
          ),
        );
      });
      return;
    }

    // رسالة عادية للمراحل 1-3
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ممتاز! المرحلة ${completedLevel + 1} مفتوحة!',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  void backToStage1() {
    setState(() {
      currentLevel = 1;
      _controller.reset();
      _controller.forward();
    });
  }

  void backToHome() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: backToStage1,
          tooltip: 'رجوع إلى المرحلة 1',
        ),
        title: const Text(
          'النفايات على الشاطئ',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'المرحلة $currentLevel',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4FC3F7), Color(0xFF81D4FA), Color(0xFFE1F5FE)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Expanded(
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _animation.value,
                      child: Stack(
                        children: List.generate(totalLevels, (i) {
                          final level = i + 1;
                          final isUnlocked = unlockedLevels.contains(level);
                          final isCurrent = level == currentLevel;

                          return AnimatedPositioned(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutBack,
                            top: 100.0 * i + 80,
                            left: MediaQuery.of(context).size.width / 2 - 70 +
                                (i % 2 == 0 ? -60 : 60),
                            child: GestureDetector(
                              onTap: isUnlocked ? () => goToLevel(level) : null,
                              child: Opacity(
                                opacity: isUnlocked ? 1.0 : 0.5,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 140,
                                      height: 140,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                        border: Border.all(
                                          color: isCurrent ? Colors.yellow : Colors.teal,
                                          width: isCurrent ? 10 : 5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 20,
                                            offset: Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Image.asset(
                                            'assets/images/frog.png',
                                            width: 90,
                                            errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.image, size: 60),
                                          ),
                                          if (isCurrent)
                                            const Icon(Icons.star, color: Colors.amber, size: 50),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Stage $level',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isCurrent ? Colors.yellow[800] : Colors.white,
                                        shadows: const [
                                          Shadow(color: Colors.black54, blurRadius: 6),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: backToHome,
                      icon: const Icon(Icons.home, color: Colors.white),
                      label: const Text(
                        'العودة',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 15,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: currentLevel <= totalLevels
                          ? () => goToLevel(currentLevel)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 22),
                        shape: const StadiumBorder(),
                        elevation: 20,
                        shadowColor: Colors.orange.withOpacity(0.7),
                      ),
                      child: const Text(
                        'أكمل المرحلة',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}