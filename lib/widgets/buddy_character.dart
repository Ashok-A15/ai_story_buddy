import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/story_provider.dart';
import '../utils/constants.dart';

class BuddyCharacter extends StatelessWidget {
  final StoryState state;
  final bool isWrongAnswer;

  const BuddyCharacter({
    super.key,
    required this.state,
    required this.isWrongAnswer,
  });

  @override
  Widget build(BuildContext context) {
    // Determine the expression of the buddy character
    BuddyExpression expression = BuddyExpression.idle;
    if (state == StoryState.playing) {
      expression = BuddyExpression.talking;
    } else if (isWrongAnswer) {
      expression = BuddyExpression.thinking;
    } else if (state == StoryState.success) {
      expression = BuddyExpression.happy;
    } else if (state == StoryState.error) {
      expression = BuddyExpression.sad;
    } else if (state == StoryState.loading) {
      expression = BuddyExpression.loading;
    }

    // Floating breathing animation wrapper
    Widget robotWidget = _buildRobot(context, expression);

    // Apply specific animations depending on the state
    if (expression == BuddyExpression.happy) {
      // Bouncy celebration jump + spin for success
      return robotWidget
          .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat())
          .slideY(begin: 0, end: -0.15, duration: 400.ms, curve: Curves.easeOutQuad)
          .then(delay: 400.ms)
          .slideY(begin: 0, end: 0.15, duration: 400.ms, curve: Curves.easeInQuad)
          .animate()
          .shake(hz: 2, duration: 1.seconds);
    } else if (expression == BuddyExpression.loading) {
      // Excited vertical squash/stretch jump animation for loading state
      return robotWidget
          .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
          .slideY(begin: 0, end: -0.12, duration: 250.ms, curve: Curves.easeInOut)
          .scaleY(begin: 1.0, end: 0.93, duration: 250.ms, curve: Curves.easeInOut);
    } else if (expression == BuddyExpression.thinking) {
      // Tilt head animation for thinking/wrong answer
      return robotWidget
          .animate()
          .rotate(begin: 0, end: -0.08, duration: 300.ms, curve: Curves.easeInOut)
          .shakeX(amount: 4, duration: 400.ms);
    } else {
      // Standard gentle float animation (up 5px, down 5px, 2-sec loop)
      return robotWidget
          .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
          .move(begin: const Offset(0, -5), end: const Offset(0, 5), duration: 1000.ms, curve: Curves.easeInOut);
    }
  }

  Widget _buildRobot(BuildContext context, BuddyExpression expression) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Antenna
        _buildAntenna(expression),
        const SizedBox(height: 2),
        // Head Structure
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Sparkles around head card when happy
            if (expression == BuddyExpression.happy) ...[
              Positioned(
                top: -30,
                left: -20,
                child: const Text("✨", style: TextStyle(fontSize: 24))
                    .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
                    .scale(begin: const Offset(0.7, 0.7), end: const Offset(1.2, 1.2), duration: 600.ms)
                    .rotate(begin: 0, end: 0.25, duration: 1.seconds),
              ),
              Positioned(
                top: -25,
                right: -20,
                child: const Text("✨", style: TextStyle(fontSize: 18))
                    .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
                    .scale(begin: const Offset(1.2, 1.2), end: const Offset(0.7, 0.7), duration: 800.ms)
                    .rotate(begin: 0, end: -0.25, duration: 1.seconds),
              ),
            ],
            // Ears
            Positioned(left: -8, child: _buildEar(left: true)),
            Positioned(right: -8, child: _buildEar(left: false)),
            // Main Head Card
            Container(
              width: 140,
              height: 110,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    Color(0xFF82B4FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: expression == BuddyExpression.talking
                        ? const Color(0xFF5FF2FF).withOpacity(0.55)
                        : AppColors.primaryBlue.withOpacity(0.3),
                    blurRadius: expression == BuddyExpression.talking ? 22 : 15,
                    spreadRadius: expression == BuddyExpression.talking ? 3 : 0,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: Colors.white,
                  width: 4,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                // Screen (Faceplate)
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E272C),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF0F1418),
                      width: 2,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Eyes
                      _buildEyes(expression),
                      // Mouth
                      _buildMouth(expression),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        // Body neck mount representation
        Container(
          width: 40,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAntenna(BuddyExpression expression) {
    Color bulbColor;
    double glowOpacity;

    switch (expression) {
      case BuddyExpression.happy:
        bulbColor = AppColors.green;
        glowOpacity = 0.8;
        break;
      case BuddyExpression.thinking:
        bulbColor = AppColors.yellow;
        glowOpacity = 0.7;
        break;
      case BuddyExpression.sad:
        bulbColor = AppColors.red;
        glowOpacity = 0.5;
        break;
      case BuddyExpression.talking:
        bulbColor = AppColors.primaryBlue;
        glowOpacity = 0.9;
        break;
      default:
        bulbColor = AppColors.yellow;
        glowOpacity = 0.4;
    }

    Widget bulb = Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: bulbColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: bulbColor.withOpacity(glowOpacity),
            blurRadius: 12,
            spreadRadius: 4,
          ),
        ],
      ),
    );

    // Glowing animation for active expressions
    if (expression == BuddyExpression.talking || expression == BuddyExpression.loading) {
      bulb = bulb
          .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.2, 1.2), duration: 600.ms);
    }

    return Column(
      children: [
        bulb,
        Container(
          width: 6,
          height: 18,
          color: Colors.grey[400],
        ),
      ],
    );
  }

  Widget _buildEar({required bool left}) {
    return Container(
      width: 14,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.grey[400],
        borderRadius: BorderRadius.only(
          topLeft: left ? const Radius.circular(8) : Radius.circular(2),
          bottomLeft: left ? const Radius.circular(8) : Radius.circular(2),
          topRight: !left ? const Radius.circular(8) : Radius.circular(2),
          bottomRight: !left ? const Radius.circular(8) : Radius.circular(2),
        ),
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }

  Widget _buildEyes(BuddyExpression expression) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildEye(expression, isLeft: true),
        _buildEye(expression, isLeft: false),
      ],
    );
  }

  Widget _buildEye(BuddyExpression expression, {required bool isLeft}) {
    // Normal, happy, thinking, sad expressions
    Widget eyeShape;

    switch (expression) {
      case BuddyExpression.happy:
        // Celebration happy eye: custom curved upward arcs (^^)
        eyeShape = CustomPaint(
          size: const Size(20, 16),
          painter: ArcEyePainter(color: AppColors.green),
        );
        break;
      case BuddyExpression.thinking:
        // Thinking eyes: looking up and to the right
        eyeShape = Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF1E272C),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
        break;
      case BuddyExpression.sad:
        // Sad / concerned eyes: down-pointing lines/curves
        eyeShape = CustomPaint(
          size: const Size(20, 12),
          painter: SadEyePainter(color: AppColors.red),
        );
        break;
      case BuddyExpression.loading:
        // Excited eyes: happy upward arcs (^^) in bright yellow
        eyeShape = CustomPaint(
          size: const Size(20, 16),
          painter: ArcEyePainter(color: AppColors.yellow),
        );
        break;
      default:
        // Normal blinking eye: simple bright blue glowing circle
        Widget normalEye = Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Color(0xFF5FF2FF),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x7F5FF2FF),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        );

        // Blinking behavior (scale Y down to 0 repeating every few seconds)
        eyeShape = normalEye
            .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat())
            .scaleY(begin: 1.0, end: 0.1, duration: 150.ms, delay: 2.seconds)
            .then()
            .scaleY(begin: 0.1, end: 1.0, duration: 150.ms);
    }

    return eyeShape;
  }

  Widget _buildMouth(BuddyExpression expression) {
    switch (expression) {
      case BuddyExpression.happy:
        // Big open happy mouth
        return Container(
          width: 32,
          height: 16,
          decoration: const BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
        );
      case BuddyExpression.thinking:
        // Small neutral flat straight mouth or thinking line
        return Container(
          width: 24,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      case BuddyExpression.sad:
        // Frown mouth
        return Container(
          width: 28,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.red,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
          ),
        );
      case BuddyExpression.talking:
        // Talking animation with glowing soundwaves
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            // Animate each soundwave bar at varying speeds
            final double baseHeight = 6.0;
            final double targetHeight = index == 2 ? 18.0 : (index % 2 == 0 ? 12.0 : 15.0);
            
            return Container(
              width: 4,
              height: baseHeight,
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              decoration: BoxDecoration(
                color: const Color(0xFF5FF2FF),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3F5FF2FF),
                    blurRadius: 4,
                  ),
                ],
              ),
            )
            .animate(onPlay: (controller) => Platform.environment.containsKey('FLUTTER_TEST') ? null : controller.repeat(reverse: true))
            .scaleY(
              begin: 1.0,
              end: targetHeight / baseHeight,
              duration: (200 + (index * 50)).ms,
              curve: Curves.easeInOut,
              alignment: Alignment.center,
            );
          }),
        );
      case BuddyExpression.loading:
        // Excited wide open mouth (oval circle shape)
        return Container(
          width: 18,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        );
      default:
        // Simple normal smile
        return CustomPaint(
          size: const Size(30, 10),
          painter: SmilePainter(color: const Color(0xFF5FF2FF)),
        );
    }
  }
}

enum BuddyExpression {
  idle,
  loading,
  talking,
  thinking,
  happy,
  sad,
}

/// Custom painter to draw a cute curved smile line.
class SmilePainter extends CustomPainter {
  final Color color;
  SmilePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.2);
    path.quadraticBezierTo(
      size.width / 2,
      size.height * 1.3,
      size.width,
      size.height * 0.2,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter to draw standard upward arch shape eyes.
class ArcEyePainter extends CustomPainter {
  final Color color;
  ArcEyePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
      size.width / 2,
      0,
      size.width,
      size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter to draw sad slant downward arch eyes.
class SadEyePainter extends CustomPainter {
  final Color color;
  SadEyePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, 0);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      0,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
