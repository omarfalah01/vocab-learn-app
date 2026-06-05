import 'package:flutter/material.dart';
import '../models/level.dart';

class LevelCard extends StatelessWidget {
  final Level level;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const LevelCard({super.key, required this.level, required this.isUnlocked, this.onTap});

  Color _levelColor(String code) {
    return switch (code) {
      'A1' => const Color(0xFF4CAF50),
      'A2' => const Color(0xFF8BC34A),
      'B1' => const Color(0xFF2196F3),
      'B2' => const Color(0xFF9C27B0),
      'C1' => const Color(0xFFFF9800),
      'C2' => const Color(0xFFF44336),
      _ => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _levelColor(level.code);
    final theme = Theme.of(context);
    final wordCount = level.count?.words ?? 0;

    return Card(
      elevation: isUnlocked ? 2 : 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Level badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isUnlocked ? color.withOpacity(0.15) : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  level.code,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isUnlocked ? color : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Title + word count
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      wordCount > 0 ? '$wordCount words' : 'No words yet',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // Lock icon or arrow
              Icon(
                isUnlocked ? Icons.arrow_forward_ios : Icons.lock_outline,
                size: 18,
                color: isUnlocked ? color : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
