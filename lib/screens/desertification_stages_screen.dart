import 'package:flutter/material.dart';
import 'victory_final_screen.dart';
import 'desertification_stage1_screen.dart';
import 'desertification_stage2_screen.dart';

class DesertificationStagesScreen extends StatefulWidget {
  const DesertificationStagesScreen({super.key});

  @override
  State<DesertificationStagesScreen> createState() => _DesertificationStagesScreenState();
}

class _DesertificationStagesScreenState extends State<DesertificationStagesScreen>
    with TickerProviderStateMixin {
  int currentLevel = 1;
  final int totalLevels = 2;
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
        MaterialPageRoute(
          builder: (_) => DesertificationStage1Screen(
            onComplete: _unlockNextLevel,
          ),
        ),
      );
    } else if (level == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DesertificationStage2Screen(
            onComplete: _unlockNextLevel,
          ),
        ),
      );
    }
  }

  void _unlockNextLevel(int completedLevel) {
    setState(() {
      if (completedLevel < totalLevels && !unlockedLevels.contains(completedLevel + 1)) {
        unlockedLevels.add(completedLevel + 1);
        if (currentLevel == completedLevel) currentLevel = completedLevel + 1;
      }
      // Naviguer vers VictoryFinalScreen uniquement si c'est le dernier niveau complété
      if (completedLevel == totalLevels) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VictoryFinalScreen()),
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ممتاز! المرحلة ${completedLevel + 1} مفتوحة!'),
        backgroundColor: Colors.green,
      ),
    );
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
          'إيقاف التصحر والهدف',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4CAF50), Color(0xFFA5D6A7)],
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
                          return AnimatedPositioned(
                            duration: const Duration(milliseconds: 600),
                            top: 100.0 * i + 80,
                            left: MediaQuery.of(context).size.width / 2 - 70 + (i % 2 == 0 ? -60 : 60),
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
                                          color: level == currentLevel ? Colors.yellow : Colors.teal,
                                          width: level == currentLevel ? 10 : 5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 20,
                                            offset: Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 50,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Stage $level',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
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
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: currentLevel <= totalLevels ? () => goToLevel(currentLevel) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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