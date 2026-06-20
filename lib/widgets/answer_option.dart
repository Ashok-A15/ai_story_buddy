import 'package:flutter/material.dart';
import '../utils/constants.dart';

class AnswerOption extends StatefulWidget {
  final String optionText;
  final String letterLabel;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final bool isDisabled;
  final VoidCallback onTap;

  const AnswerOption({
    super.key,
    required this.optionText,
    required this.letterLabel,
    required this.isSelected,
    required this.isCorrect,
    required this.isWrong,
    required this.isDisabled,
    required this.onTap,
  });

  @override
  State<AnswerOption> createState() => _AnswerOptionState();
}

class _AnswerOptionState extends State<AnswerOption> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    // Determine colors based on selection outcome
    Color itemBgColor = Colors.white;
    Color borderColor = const Color(0xFFE5F1FF);
    Color textColor = AppColors.textDark;
    Color labelBgColor = AppColors.primaryBlue;
    Color labelTextColor = Colors.white;
    Widget? trailingIcon;

    if (widget.isSelected) {
      if (widget.isCorrect) {
        itemBgColor = AppColors.green.withOpacity(0.1);
        borderColor = AppColors.green;
        labelBgColor = AppColors.green;
        trailingIcon = const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 28);
      } else if (widget.isWrong) {
        itemBgColor = AppColors.red.withOpacity(0.1);
        borderColor = AppColors.red;
        labelBgColor = AppColors.red;
        trailingIcon = const Icon(Icons.cancel_rounded, color: AppColors.red, size: 28);
      } else {
        borderColor = AppColors.primaryBlue;
        labelBgColor = AppColors.primaryBlue;
      }
    } else {
      if (widget.isDisabled && widget.isCorrect) {
        // Highlight correct answer at the very end
        itemBgColor = AppColors.green.withOpacity(0.05);
        borderColor = AppColors.green.withOpacity(0.4);
        labelBgColor = AppColors.green.withOpacity(0.5);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutQuad,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: Material(
            color: itemBgColor,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: widget.isDisabled ? null : () {
                setState(() => _scale = 1.0);
                widget.onTap();
              },
              onTapDown: (_) {
                if (!widget.isDisabled) {
                  setState(() => _scale = 0.96);
                }
              },
              onTapCancel: () {
                if (!widget.isDisabled) {
                  setState(() => _scale = 1.0);
                }
              },
              borderRadius: BorderRadius.circular(20),
              splashColor: AppColors.primaryBlue.withOpacity(0.15),
              highlightColor: AppColors.primaryBlue.withOpacity(0.05),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: borderColor,
                    width: widget.isSelected ? 3 : 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isSelected 
                          ? borderColor.withOpacity(0.1) 
                          : Colors.transparent,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Option letter indicator, e.g. "A"
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: labelBgColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.letterLabel,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: labelTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Option text
                    Expanded(
                      child: Text(
                        widget.optionText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: textColor,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      trailingIcon,
                    ] else ...[
                      // Empty spacer matching trailing icons size
                      const SizedBox(width: 28),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
