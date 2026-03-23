import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'birdo_colors.dart';

enum BirdoButtonStyle { primary, secondary, energy }

class _ButtonColors {
  final Color background;
  final Color foreground;
  final Color shadow;

  _ButtonColors({
    required this.background,
    required this.foreground,
    required this.shadow,
  });
}

_ButtonColors _getButtonColors(BirdoButtonStyle style) {
  switch (style) {
    case BirdoButtonStyle.primary:
      return _ButtonColors(
        background: BirdoColors.surfaceGreen,
        foreground: BirdoColors.textWhite,
        shadow: BirdoColors.shadowPrimary,
      );
    case BirdoButtonStyle.secondary:
      return _ButtonColors(
        background: BirdoColors.surfaceGreenLight,
        foreground: BirdoColors.textGreen,
        shadow: BirdoColors.borderGreenLight,
      );
    case BirdoButtonStyle.energy:
      return _ButtonColors(
        background: BirdoColors.accent,
        foreground: BirdoColors.textWhite,
        shadow: BirdoColors.shadowAccent,
      );
  }
}

class BirdoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final BirdoButtonStyle style;

  const BirdoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.style = BirdoButtonStyle.primary,
  });

  @override
  State<BirdoButton> createState() => _BirdoButtonState();
}

class _BirdoButtonState extends State<BirdoButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = _getButtonColors(widget.style);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: isEnabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(
          _isPressed ? 2 : 0,
          _isPressed ? 2 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: isEnabled ? colors.background : BirdoColors.surfaceGray,
          borderRadius: BirdoRadius.mediumBorder,
          boxShadow:
              isEnabled && !_isPressed
                  ? BirdoShadows.buttonShadow(colors.shadow)
                  : null,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: BirdoSpacing.xxl,
          vertical: BirdoSpacing.md,
        ),
        child:
            widget.isLoading
                ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.foreground,
                    ),
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        size: 20,
                        color:
                            isEnabled
                                ? colors.foreground
                                : BirdoColors.textTertiary,
                      ),
                      const SizedBox(width: BirdoSpacing.sm),
                    ],
                    Text(
                      widget.label,
                      style: GoogleFonts.rubik(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color:
                            isEnabled
                                ? colors.foreground
                                : BirdoColors.textTertiary,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}

class BirdoIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final BirdoButtonStyle style;
  final double size;
  final Color? color;

  const BirdoIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.style = BirdoButtonStyle.primary,
    this.size = 52,
    this.color,
  });

  @override
  State<BirdoIconButton> createState() => _BirdoIconButtonState();
}

class _BirdoIconButtonState extends State<BirdoIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = _getButtonColors(widget.style);
    final bg = widget.color ?? colors.background;
    final shadow = widget.color ?? colors.shadow;
    final isEnabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: isEnabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        width: widget.size,
        height: widget.size,
        transform: Matrix4.translationValues(
          _isPressed ? 2 : 0,
          _isPressed ? 2 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: isEnabled ? bg : BirdoColors.surfaceGray,
          borderRadius: BorderRadius.circular(widget.size * 0.27),
          boxShadow:
              isEnabled && !_isPressed
                  ? [
                      BoxShadow(
                        color: shadow.withValues(alpha: 0.3),
                        blurRadius: 0,
                        offset: const Offset(2, 2),
                      ),
                    ]
                  : null,
        ),
        child: Center(
          child: Icon(
            widget.icon,
            size: 24,
            color: isEnabled ? colors.foreground : BirdoColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
