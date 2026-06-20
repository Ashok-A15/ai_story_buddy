import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../providers/story_provider.dart';
import '../utils/constants.dart';
import '../widgets/buddy_character.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';
import '../widgets/primary_button.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> with SingleTickerProviderStateMixin {
  late final ConfettiController _confettiController;
  late final AnimationController _starController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Confetti runs for 3 seconds when correct answer is clicked
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    // Initialize twinkling stars controller
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      _starController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _starController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutBack,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final storyState = ref.watch(storyNotifierProvider);
    final storyNotifier = ref.read(storyNotifierProvider.notifier);

    // Listen for transitions to success state to trigger confetti and auto-scroll
    ref.listen<StoryStateData>(storyNotifierProvider, (previous, next) {
      if (next.status == StoryState.success && previous?.status != StoryState.success) {
        _confettiController.play();
        _scrollToBottom();
      }
      if (next.status == StoryState.quiz && previous?.status != StoryState.quiz) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 1. Premium soft sky gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE8F3FF),
                  AppColors.background,
                  Color(0xFFFFF9E6),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // 1b. Twinkling Stars Background (Painted directly for 60fps performance)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _starController,
              builder: (context, child) {
                return CustomPaint(
                  painter: TwinklingStarsPainter(_starController.value, _stars),
                );
              },
            ),
          ),
          
          // 2. Main scrollable content
          SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Top Title Header
                  Text(
                    AppStrings.appTitle,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: AppColors.primaryBlue,
                          shadows: [
                            const Shadow(
                              color: Colors.white,
                              offset: Offset(0, 3),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                  ).animate().fade(duration: 500.ms).slideY(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 6),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      AppStrings.appSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textLight,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ).animate().fade(duration: 500.ms, delay: 200.ms),
                  
                  const SizedBox(height: 28),
                  
                  // Buddy Character "Pip"
                  BuddyCharacter(
                    state: storyState.status,
                    isWrongAnswer: storyState.isWrongAnswer,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Story Card containing text
                  StoryCard(state: storyState.status),
                  
                  // Controls Section under Story Card
                  _buildControls(context, storyState, storyNotifier),
                  
                  const SizedBox(height: 16),
                  
                  // Bottom Section: Quiz Card appearing dynamically
                  if (storyState.status == StoryState.quiz || 
                      storyState.status == StoryState.success) ...[
                    if (storyState.quiz != null)
                      QuizCard(
                        quiz: storyState.quiz!,
                        selectedAnswer: storyState.selectedAnswer,
                        isWrongAnswer: storyState.isWrongAnswer,
                        isSuccess: storyState.status == StoryState.success,
                        shakeTrigger: storyState.shakeTrigger,
                        onOptionSelected: (answer) => storyNotifier.submitAnswer(answer),
                        onResetWrongState: () => storyNotifier.resetWrongAnswerState(),
                      )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .scale(begin: const Offset(0.96, 0.96), end: const Offset(1.0, 1.0), duration: 500.ms, curve: Curves.easeOutBack)
                      .slideY(begin: 0.15, end: 0, duration: 500.ms, curve: Curves.easeOutBack),
                  ],
                  
                  // Success congratulations banner
                  if (storyState.status == StoryState.success) ...[
                    _buildSuccessBanner(context, storyNotifier)
                        .animate()
                        .fadeIn(delay: 1500.ms, duration: 500.ms)
                        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), delay: 1500.ms, duration: 500.ms, curve: Curves.easeOutBack),
                  ],
                ],
              ),
            ),
          ),
          
          // 3. Confetti widget layered on top
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primaryBlue,
                AppColors.yellow,
                AppColors.green,
                AppColors.red,
                Colors.purpleAccent,
                Colors.orangeAccent,
              ],
              minimumSize: const Size(12, 12),
              maximumSize: const Size(20, 20),
              numberOfParticles: 35,
              gravity: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, StoryStateData state, StoryNotifier notifier) {
    if (state.status == StoryState.idle) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: PrimaryButton(
          label: AppStrings.readStoryButton,
          icon: Icons.volume_up_rounded,
          onPressed: () => notifier.readStory(),
        ),
      );
    }
    
    if (state.status == StoryState.loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            PrimaryButton(
              label: AppStrings.readStoryButton,
              onPressed: null,
              isLoading: true,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.loadingSpeechMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
            )
            .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
            .fade(begin: 0.5, end: 1.0, duration: 600.ms),
          ],
        ),
      );
    }
    
    if (state.status == StoryState.playing) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            PrimaryButton(
              label: "Speaking...",
              onPressed: null,
              icon: Icons.graphic_eq_rounded,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.playingSpeechMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      );
    }
    
    if (state.status == StoryState.error) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Card(
          color: AppColors.red.withOpacity(0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.red, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.sentiment_very_dissatisfied_rounded, color: AppColors.red, size: 48),
                const SizedBox(height: 8),
                Text(
                  AppStrings.errorSpeechMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.red,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: AppStrings.tryAgainButton,
                  backgroundColor: AppColors.red,
                  icon: Icons.refresh_rounded,
                  onPressed: () => notifier.readStory(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Default return (e.g. state is quiz or success)
    return const SizedBox.shrink();
  }

  Widget _buildSuccessBanner(BuildContext context, StoryNotifier notifier) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.green.withOpacity(0.12),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.green, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Spinning shiny blue gear image custom badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.settings,
              color: AppColors.primaryBlue,
              size: 48,
            )
            .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat())
            .rotate(duration: 3.seconds),
          ),
          const SizedBox(height: 16),
          Text(
            "Success!",
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: AppColors.green,
                  fontSize: 24,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.successMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          // Bouncy Explorer & Stars Badges
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.yellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.yellow, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "⭐",
                      style: TextStyle(fontSize: 18),
                    )
                    .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
                    .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.2, 1.2), duration: 500.ms),
                    const SizedBox(width: 6),
                    Text(
                      "+10 Stars",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.green, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "🏆",
                      style: TextStyle(fontSize: 18),
                    )
                    .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
                    .shake(hz: 3, duration: 1200.ms),
                    const SizedBox(width: 6),
                    Text(
                      "Great Job Explorer!",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: "Listen Again",
            icon: Icons.replay_rounded,
            backgroundColor: AppColors.green,
            onPressed: () => notifier.resetStory(),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Twinkling Background Stars structures
// -------------------------------------------------------------

class StarData {
  final double x; // Percent of screen width (0.0 to 1.0)
  final double y; // Percent of screen height (0.0 to 1.0)
  final double size;
  final double delay; // Phase delay for twinkling frequency offset

  const StarData(this.x, this.y, this.size, this.delay);
}

const List<StarData> _stars = [
  StarData(0.08, 0.12, 6.0, 0.1),
  StarData(0.88, 0.08, 7.5, 0.4),
  StarData(0.18, 0.38, 5.0, 0.8),
  StarData(0.92, 0.42, 6.5, 0.2),
  StarData(0.12, 0.68, 5.5, 0.6),
  StarData(0.85, 0.72, 7.0, 0.0),
  StarData(0.48, 0.05, 9.0, 0.5),
  StarData(0.38, 0.58, 5.0, 0.3),
  StarData(0.68, 0.28, 6.0, 0.7),
  StarData(0.55, 0.82, 6.5, 0.9),
];

class TwinklingStarsPainter extends CustomPainter {
  final double animationValue;
  final List<StarData> stars;

  TwinklingStarsPainter(this.animationValue, this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final star in stars) {
      // Calculate twinkling alpha using a sine wave offset by star delay phase
      final double phase = (animationValue + star.delay) % 1.0;
      final double opacity = 0.15 + 0.65 * math.sin(phase * math.pi * 2.0);
      
      paint.color = Colors.white.withOpacity(opacity.clamp(0.0, 1.0));

      final double px = star.x * size.width;
      final double py = star.y * size.height;

      // Draw a 4-point star vector shape
      final path = Path();
      final double r = star.size;
      final double innerR = r / 3.0;

      path.moveTo(px, py - r);
      path.quadraticBezierTo(px, py, px + innerR, py);
      path.quadraticBezierTo(px, py, px, py + r);
      path.quadraticBezierTo(px, py, px - innerR, py);
      path.quadraticBezierTo(px, py, px, py - r);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant TwinklingStarsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
