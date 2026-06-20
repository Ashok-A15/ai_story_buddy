import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quiz_model.dart';
import '../utils/constants.dart';
import 'answer_option.dart';

class QuizCard extends StatefulWidget {
  final QuizModel quiz;
  final String? selectedAnswer;
  final bool isWrongAnswer;
  final bool isSuccess;
  final int shakeTrigger;
  final ValueChanged<String> onOptionSelected;
  final VoidCallback onResetWrongState;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.selectedAnswer,
    required this.isWrongAnswer,
    required this.isSuccess,
    required this.shakeTrigger,
    required this.onOptionSelected,
    required this.onResetWrongState,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didUpdateWidget(covariant QuizCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger && widget.shakeTrigger > 0) {
      // 1. Trigger Haptic Feedback
      HapticFeedback.mediumImpact();
      
      // 2. Run Shake Animation
      _shakeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  // Decay sine wave shake mapping
  double _getTranslation(double value) {
    const double cycles = 3.0;
    const double amplitude = 12.0;
    return math.sin(value * cycles * 2.0 * math.pi) * amplitude * (1.0 - value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final double translation = _getTranslation(_shakeController.value);
        return Transform.translate(
          offset: Offset(translation, 0),
          child: child,
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(
            color: widget.isSuccess ? AppColors.green : const Color(0xFFE5F1FF),
            width: 3.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Question Badge Label
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      "QUIZ TIME",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 1.0,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Question text
              Text(
                widget.quiz.question,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textDark,
                      height: 1.3,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              // Options List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.quiz.options.length,
                itemBuilder: (context, index) {
                  final option = widget.quiz.options[index];
                  final letter = String.fromCharCode(65 + index); // A, B, C, D...
                  final isSelected = widget.selectedAnswer == option;

                  return AnswerOption(
                    optionText: option,
                    letterLabel: letter,
                    isSelected: isSelected,
                    isCorrect: option == widget.quiz.answer,
                    isWrong: isSelected && widget.isWrongAnswer,
                    isDisabled: widget.isSuccess,
                    onTap: () => widget.onOptionSelected(option),
                  );
                },
              ),
              // Dynamic Toast message for wrong answer feedback
              if (widget.isWrongAnswer) ...[
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.red.withOpacity(0.3), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.oopsTryAgain,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.red,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
