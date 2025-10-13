import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'About X2 Block Shooter',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            SizedBox(height: 10),
            Text(
              '🧱 What is X2 Block Shooter?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'X2 Block Shooter is an exciting fusion of two popular game ideas — '
              'the classic number merging of 2048 and the fast-paced action of a shooter. '
              'Your mission is to shoot numbered blocks into the field. '
              'When two blocks with the same number collide, they merge into one with double the value (×2). '
              'Keep merging, keep shooting, and aim for the highest score possible!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            SizedBox(height: 25),
            Text(
              '🎮 How It Works',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            SizedBox(height: 10),
            Text(
              '• Aim your shooter left or right.\n'
              '• Fire a numbered block into the stack.\n'
              '• When two blocks of the same number meet, they merge into a higher block.\n'
              '• Keep merging to reach 2048 and beyond!\n'
              '• The game ends if the blocks reach the top of the screen.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            SizedBox(height: 25),
            Text(
              '📜 A Little History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The concept of X2 Block Shooter was inspired by two timeless classics — '
              'the strategic merging gameplay of 2048 and the action mechanics of block shooters. '
              'The idea was to blend the satisfying logic of number merging with the thrill of shooting and reflex challenges. '
              'The result is a game that’s easy to play but hard to master — fun, fast, and endlessly replayable!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            SizedBox(height: 25),
            Text(
              '🏆 The Goal',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Your goal is simple: merge, shoot, and survive! '
              'Reach higher numbers, earn points, and challenge yourself to create the biggest block possible. '
              'Every move counts — how far can you go?',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            SizedBox(height: 40),
            Center(
              child: Text(
                'Developed with ❤️ in Flutter',
                style: TextStyle(
                  color: Colors.deepPurpleAccent,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
