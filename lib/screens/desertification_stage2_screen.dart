import 'package:flutter/material.dart';
import 'victory_final_screen.dart';

class DesertificationStage2Screen extends StatefulWidget {
  final Function(int) onComplete;
  const DesertificationStage2Screen({super.key, required this.onComplete});

  @override
  State<DesertificationStage2Screen> createState() => _DesertificationStage2ScreenState();
}

class _DesertificationStage2ScreenState extends State<DesertificationStage2Screen>
    with TickerProviderStateMixin {
  int treesPlanted = 0;
  final int targetTrees = 10; // Objectif de 10 arbres
  List<AnimationController> treeControllers = [];
  List<Animation<double>> growAnimations = [];
  bool gameWon = false;

  @override
  void initState() {
    super.initState();
    gameWon = false;
    treesPlanted = 0;
    for (int i = 0; i < targetTrees; i++) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 800),
        vsync: this,
      );
      final animation = Tween<double>(begin: 0.1, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.elasticOut),
      );
      treeControllers.add(controller);
      growAnimations.add(animation);
    }
  }

  void plantTree() {
    if (treesPlanted < targetTrees && !gameWon) {
      setState(() {
        treesPlanted++;
        if (treesPlanted == targetTrees) {
          gameWon = true;
        }
      });
      treeControllers[treesPlanted - 1].forward(); // Animation croissance
    }
  }

  void continueToVictory() {
    widget.onComplete(2); // Notifier la complétion
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const VictoryFinalScreen()),
    ); // Remplacer par VictoryFinalScreen
  }

  @override
  Widget build(BuildContext context) {
    // Vérification initiale uniquement (une seule fois au démarrage)
    if (treesPlanted == 0 && gameWon) {
      setState(() {
        gameWon = false;
      });
      print("État corrigé au démarrage: gameWon = $gameWon, treesPlanted = $treesPlanted");
    } else {
      print("État actuel: gameWon = $gameWon, treesPlanted = $treesPlanted");
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'المرحلة 2: زراعة الأشجار',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4A460), Color(0xFFE4B363)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Terrain désertique avec image
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/desert_ground.jpg'),
                      fit: BoxFit.cover,
                      opacity: 0.3,
                    ),
                  ),
                ),
              ),
              // 10 ARBRES plantés
              ...List.generate(targetTrees, (index) {
                List<List<double>> positions = [
                  [0.75, 0.15], [0.75, 0.35], [0.75, 0.55],
                  [0.75, 0.75], [0.75, 0.95],
                  [0.65, 0.15], [0.65, 0.35], [0.65, 0.55],
                  [0.65, 0.75], [0.65, 0.95],
                ];

                return Positioned(
                  top: positions[index][0] * MediaQuery.of(context).size.height,
                  left: positions[index][1] * MediaQuery.of(context).size.width,
                  child: AnimatedBuilder(
                    animation: growAnimations[index],
                    builder: (context, child) {
                      if (growAnimations[index].value == 0.0 || index >= treesPlanted) {
                        return SizedBox.shrink();
                      }
                      return Transform.scale(
                        scale: growAnimations[index].value,
                        child: Container(
                          width: 60,
                          height: 80,
                          child: Stack(
                            children: [
                              // Tronc
                              Positioned(
                                bottom: 0,
                                left: 20,
                                child: Container(
                                  width: 20,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF8B4513),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              // Feuilles
                              Positioned(
                                top: 10,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF228B22),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Icon(
                                    Icons.eco,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
              // COMPTEUR
              Positioned(
                top: 120,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                    decoration: BoxDecoration(
                      color: Color(0xFF8B4513),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      'الأشجار المزروعة: $treesPlanted/$targetTrees',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              // BOUTON "ازرع"
              Positioned(
                bottom: 200,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: treesPlanted < targetTrees && !gameWon ? plantTree : null,
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      decoration: BoxDecoration(
                        color: treesPlanted < targetTrees && !gameWon
                            ? Color(0xFF228B22)
                            : Colors.grey[400],
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Text(
                        'ازرع ${targetTrees - treesPlanted} شجرة',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // INSTRUCTIONS
              Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(15),
                    margin: EdgeInsets.symmetric(horizontal: 30),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'اضغط على زر "ازرع" لزراعة الأشجار!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              // INTERFACE DE VICTOIRE
              if (gameWon)
                Container(
                  color: Colors.black54.withOpacity(0.8),
                  child: Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 15,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 80,
                            color: Color(0xFFFFCA28),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'مبروك! أنت البطل الحقيقي للغابة', // Corrigé et standardisé en arabe
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF388E3C),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: continueToVictory, // Mise à jour pour aller directement à Victory
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              'الحصول على شهادتي', // Changé selon ta demande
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
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in treeControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}