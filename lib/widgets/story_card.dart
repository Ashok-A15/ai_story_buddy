import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/story_provider.dart';
import '../utils/constants.dart';

class StoryCard extends StatelessWidget {
  final StoryState state;

  const StoryCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    // Dynamic border color and shadow based on story status
    Color borderColor;
    List<BoxShadow> shadows;

    if (state == StoryState.playing) {
      borderColor = AppColors.primaryBlue;
      shadows = [
        BoxShadow(
          color: AppColors.primaryBlue.withOpacity(0.15),
          blurRadius: 20,
          spreadRadius: 2,
          offset: const Offset(0, 8),
        ),
      ];
    } else {
      borderColor = const Color(0xFFE5F1FF);
      shadows = [
        const BoxShadow(
          color: AppColors.shadow,
          blurRadius: 12,
          offset: Offset(0, 6),
        ),
      ];
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: borderColor,
          width: 3.5,
        ),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header bar of the story card
            Container(
              color: borderColor.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "Pip's Adventure",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  _buildStatusBadge(context),
                ],
              ),
            ),
            // Body containing the story text
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                AppStrings.storyText,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textDark,
                      height: 1.6,
                    ),
              ),
            ),
          ],
        ),
      ),
    )
    .animate()
    .fade(duration: 400.ms)
    .scale(
      begin: const Offset(0.95, 0.95),
      end: const Offset(1.0, 1.0),
      duration: 400.ms,
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    String text = "Idle";
    Color color = Colors.grey;

    switch (state) {
      case StoryState.loading:
        text = "Loading";
        color = AppColors.yellow;
        break;
      case StoryState.playing:
        text = "Reading";
        color = AppColors.primaryBlue;
        break;
      case StoryState.quiz:
        text = "Quiz Time!";
        color = AppColors.yellow;
        break;
      case StoryState.success:
        text = "Solved!";
        color = AppColors.green;
        break;
      case StoryState.error:
        text = "Oh No!";
        color = AppColors.red;
        break;
      default:
        text = "Ready";
        color = AppColors.green;
    }

    Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
      ),
    );

    // Glowing heartbeat animation for active states
    if (state == StoryState.playing || state == StoryState.loading) {
      return badge
          .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 800.ms);
    }

    return badge;
  }
}
