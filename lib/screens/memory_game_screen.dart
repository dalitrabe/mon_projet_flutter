import 'package:flutter/material.dart';
import 'dart:math';

class MemoryGameScreen extends StatefulWidget {
  final int level;
  final int wheelPoints;

  const MemoryGameScreen({
    super.key,
    required this.level,
    required this.wheelPoints,
  });

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen>
    with TickerProviderStateMixin {
  // 8 paires = 16 cartes
  final List<String> cardImages = [
    '🐟', '🐟',  // Poisson
    '🐚', '🐚',  // Coquillage
    '🐬', '🐬',  // Dauphin
    '🦈', '🦈',  // Requin
    '🌊', '🌊',  // Vague
    '⭐', '⭐',   // Étoile de mer
    '🪸', '🪸',  // Corail
    '🐢', '🐢',  // Tortue
  ];

  late List<CardModel> cards;
  List<CardModel> openedCards = [];
  bool gameWon = false;
  late AnimationController confettiController;

  @override
  void initState() {
    super.initState();
    confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _initializeGame();
  }

  void _initializeGame() {
    cards = [];
    final shuffled = List<String>.from(cardImages)..shuffle(Random());
    for (int i = 0; i < shuffled.length; i++) {
      cards.add(CardModel(
        id: i,
        image: shuffled[i],
        isOpen: false,
        isMatched: false,
      ));
    }
    setState(() {});
  }

  void _onCardTap(int index) {
    if (gameWon || cards[index].isOpen || cards[index].isMatched ||
        openedCards.length >= 2) return;

    setState(() {
      cards[index].isOpen = true;
      openedCards.add(cards[index]);
    });

    if (openedCards.length == 2) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (openedCards[0].image == openedCards[1].image) {
          // Match trouvé
          setState(() {
            openedCards.forEach((card) => card.isMatched = true);
          });
          openedCards.clear();
          _checkWin();
        } else {
          // Pas de match
          setState(() {
            openedCards.forEach((card) => card.isOpen = false);
          });
          openedCards.clear();
        }
      });
    }
  }

  void _checkWin() {
    if (cards.every((card) => card.isMatched)) {
      setState(() {
        gameWon = true;
      });
      confettiController.forward();
      Future.delayed(const Duration(milliseconds: 1500), showVictoryDialog);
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
            Text(
              'مبروك!',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/trophy.png',
              height: 130,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.emoji_events, size: 120, color: Colors.amber),
            ),
            const SizedBox(height: 20),
            const Text(
              'لقد فزت!!',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'حصلت على ${widget.wheelPoints} نقطة!',
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'لقد أكملت المرحلة ${widget.level} بنجاح!',
              style: const TextStyle(fontSize: 18, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_forward, size: 30),
              label: const Text(
                'العودة',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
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
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Icon(Icons.volume_up, color: Colors.white, size: 34),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Titre
              const Text(
                'لعبة الذاكرة',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // Grille 4x4 **KARTES PETITES**
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16), // ← Réduit
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,  // ← Réduit
                      mainAxisSpacing: 8,   // ← Réduit
                      childAspectRatio: 1.1, // ← Légèrement carré
                    ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _onCardTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: cards[index].isMatched
                                ? Colors.green.withOpacity(0.3)
                                : cards[index].isOpen
                                ? Colors.white
                                : const Color(0xFF4A90E2),
                            borderRadius: BorderRadius.circular(15), // ← Plus petit
                            border: Border.all(
                              color: cards[index].isMatched
                                  ? Colors.green
                                  : Colors.white,
                              width: 2, // ← Plus fin
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6, // ← Réduit
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: cards[index].isOpen
                                  ? Text(
                                cards[index].image,
                                key: ValueKey('${cards[index].id}-open'),
                                style: const TextStyle(fontSize: 28), // ← Réduit
                              )
                                  : const Text(
                                '?',
                                key: ValueKey('question'),
                                style: TextStyle(
                                  fontSize: 36, // ← Réduit
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Points
              Container(
                margin: const EdgeInsets.only(bottom: 40),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'المجموع: ${widget.wheelPoints} نقطة',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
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
    confettiController.dispose();
    super.dispose();
  }
}

class CardModel {
  final int id;
  final String image;
  bool isOpen;
  bool isMatched;

  CardModel({
    required this.id,
    required this.image,
    this.isOpen = false,
    this.isMatched = false,
  });
}