import 'package:flutter/material.dart';

class DuolingoAnswerButton extends StatefulWidget {
  final String letter;
  final bool isSelected;
  final bool isCorrect;
  final bool showFeedback;
  final String correctAnswer;
  final VoidCallback onTap;
  final double elevation;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final double? borderWidth;

  const DuolingoAnswerButton({
    super.key,
    required this.letter,
    required this.isSelected,
    required this.isCorrect,
    required this.showFeedback,
    required this.correctAnswer,
    required this.onTap,
    this.elevation = 0.0,
    this.padding,
    this.borderRadius,
    this.borderWidth,
  });

  @override
  State<DuolingoAnswerButton> createState() => _DuolingoAnswerButtonState();
}

class _DuolingoAnswerButtonState extends State<DuolingoAnswerButton> {
  bool _isPressed = false;

  Color getButtonColor() {
    if (!widget.showFeedback) {
      return const Color(0xFFFF4B91);
    }

    if (widget.isSelected) {
      return widget.isCorrect
          ? const Color(0xFF58CC02)
          : const Color(0xFFFF4B91);
    }

    return const Color(0xFFFF4B91);
  }

  Color getShadowColor() {
    if (!widget.showFeedback) {
      return const Color(0xFFD93670);
    }

    if (widget.isSelected) {
      return widget.isCorrect
          ? const Color(0xFF46A302)
          : const Color(0xFFD93670);
    }

    return const Color(0xFFD93670);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
        child: Material(
          elevation: widget.elevation,
          color: Colors.transparent,
          borderRadius:
              widget.borderRadius ?? BorderRadius.circular(size.width * 0.03),
          child: Container(
            decoration: BoxDecoration(
              borderRadius:
                  widget.borderRadius ??
                  BorderRadius.circular(size.width * 0.03),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  spreadRadius: 0,
                  blurRadius: 15,
                  blurStyle: BlurStyle.inner,
                  offset: Offset(size.width * 0.01, size.width * 0.02),
                ),
              ],
            ),
            child: Container(
              padding:
                  widget.padding ??
                  EdgeInsets.symmetric(
                    vertical: size.width * 0.015,
                    horizontal: size.width * 0.04,
                  ),
              decoration: BoxDecoration(
                color: getButtonColor(),
                borderRadius:
                    widget.borderRadius ??
                    BorderRadius.circular(size.width * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: getShadowColor(),
                    spreadRadius: 0,
                    blurRadius: 0,
                    offset: Offset(0, widget.borderWidth ?? size.width * 0.01),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                textStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.04,
                ),
                child: Center(
                  child: Text(
                    widget.letter,
                    style: const TextStyle(
                      fontSize: 55,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}