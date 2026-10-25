import 'package:flutter/material.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';

class LevelCard extends StatelessWidget {
  final Level level;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const LevelCard({super.key, required this.level, required this.isUnlocked, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = levelColorForSortOrder(level.sortOrder);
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
                  color: isUnlocked
                      ? color.withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.1),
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
