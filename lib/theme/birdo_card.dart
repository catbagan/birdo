import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'birdo_colors.dart';

class BirdoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final VoidCallback? onTap;

  const BirdoCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? BirdoColors.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius ?? BirdoRadius.large),
        border: Border.all(
          color: borderColor ?? BirdoColors.borderLight,
          width: BirdoBorders.thin,
        ),
        boxShadow: BirdoShadows.softShadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? BirdoRadius.large),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(BirdoSpacing.lg),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }
}

class BirdoTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  const BirdoTextField({
    super.key,
    this.controller,
    this.hintText,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      style: GoogleFonts.dmSans(
        color: BirdoColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.dmSans(
          color: BirdoColors.textPlaceholder,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: BirdoColors.surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BirdoSpacing.xl,
          vertical: BirdoSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BirdoRadius.largeBorder,
          borderSide: BorderSide(
            color: BirdoColors.borderRegular,
            width: BirdoBorders.thin,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BirdoRadius.largeBorder,
          borderSide: BorderSide(
            color: BirdoColors.borderLight,
            width: BirdoBorders.thin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BirdoRadius.largeBorder,
          borderSide: BorderSide(
            color: BirdoColors.accent,
            width: BirdoBorders.thick,
          ),
        ),
      ),
    );
  }
}

class BirdoCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final bool enabled;

  const BirdoCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? () => onChanged?.call(!value) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: value ? BirdoColors.surfaceGreen : BirdoColors.surfaceWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: value ? BirdoColors.surfaceGreen : BirdoColors.borderRegular,
            width: value ? 0 : BirdoBorders.regular,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: BirdoColors.surfaceGreen.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: value
            ? const Icon(
                Icons.check_rounded,
                size: 18,
                color: BirdoColors.textWhite,
              )
            : null,
      ),
    );
  }
}
