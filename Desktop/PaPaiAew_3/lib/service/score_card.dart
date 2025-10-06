import 'package:flutter/material.dart';

class ScoreCard extends StatelessWidget {
  final double score;

  const ScoreCard({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final displayScore = score.clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "คะแนนของสถานที่",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              (displayScore * 100).toStringAsFixed(1) + " / 100",
              style: const TextStyle(
                  fontSize: 24, color: Colors.orange, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: displayScore,
              color: Colors.orange,
              backgroundColor: Colors.grey[300],
            ),
          ],
        ),
      ),
    );
  }
}
