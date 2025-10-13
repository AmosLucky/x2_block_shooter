import 'package:flutter/material.dart';

class InstructionPage extends StatelessWidget {
  const InstructionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          'How to Play',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎯 Game Objective',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Shoot and merge numbered blocks to reach the highest value! '
              'When two blocks with the same number collide, they merge into a new block with double the value (×2). '
              'Avoid letting the screen fill up!',
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 20),

            const Text(
              '🕹️ How to Play',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 8),
            buildStep('Move', 'Swipe left or right to aim your shooter.'),
            buildStep('Shoot', 'Tap the Shoot button to fire a block.'),
            buildStep('Merge', 'Two blocks with the same number combine into a higher block (2 + 2 = 4, 4 + 4 = 8).'),
            buildStep('Chain Reaction', 'One merge can trigger others—plan your shots carefully!'),
            buildStep('Game Over', 'The game ends when blocks stack to the top of the screen.'),

            const SizedBox(height: 20),
            const Text(
              '⚡ Power Tips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Aim for clusters of the same number for chain merges.\n'
              '• Keep the lower area clear—don’t let blocks pile up.\n'
              '• Bigger numbers earn more points.\n'
              '• New block types appear as you level up!',
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),

            const SizedBox(height: 20),
            const Text(
              '🏆 Goal',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Keep merging, keep shooting, and chase your highest score! '
              'Can you reach the 2048 block or beyond?',
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),

            const SizedBox(height: 20),
            // const Text(
            //   '🎮 Controls',
            //   style: TextStyle(
            //     fontSize: 20,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.amber,
            //   ),
            // ),
            // const SizedBox(height: 8),
            // controlRow('Move Left', '⬅️ Swipe Left / Left Arrow'),
            // controlRow('Move Right', '➡️ Swipe Right / Right Arrow'),
            // controlRow('Shoot Block', '🎯 Tap / Spacebar'),
            // controlRow('Pause Game', '⏸️ Pause Button'),

            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                label: const Text(
                  'Start Game',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable step widget
  static Widget buildStep(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Colors.white)),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: desc,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable control row widget
  static Widget controlRow(String action, String key) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              action,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              key,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
