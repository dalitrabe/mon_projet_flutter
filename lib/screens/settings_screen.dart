import 'package:flutter/material.dart';
import 'home_screen.dart'; // IMPORTANT : import du menu principal

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int selectedDifficulty = 1; // 0 = سهل, 1 = متوسط, 2 = صعب

  // Texte du bouton selon le niveau choisi
  String getDifficultyText() {
    switch (selectedDifficulty) {
      case 0:
        return 'سهل (Easy)';
      case 1:
        return 'متوسط (Medium)';
      case 2:
        return 'صعب (Hard)';
      default:
        return 'متوسط (Medium)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'حدد درجة الصعوبة',
              style: TextStyle(fontSize: 24, color: Colors.black87),
            ),
            const SizedBox(height: 30),

            // 3 étoiles cliquables
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedDifficulty = index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(
                      index <= selectedDifficulty ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 60,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 50),

            // BOUTON MIS À JOUR : va vers HomeScreen
            ElevatedButton(
              onPressed: () {
                // Passe au menu principal
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                getDifficultyText(),
                style: const TextStyle(fontSize: 20, color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}