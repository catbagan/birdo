import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/bird.dart';
import '../theme/theme.dart';
import 'energy_bar.dart';

class BirdWidget extends StatelessWidget {
  final Bird bird;
  final VoidCallback? onAdventureTap;
  final Widget? birdImage;
  final bool adventureCompleted;
  final bool streakBonusActive;
  final String? speechBubble;

  const BirdWidget({
    super.key,
    required this.bird,
    this.onAdventureTap,
    this.birdImage,
    this.adventureCompleted = false,
    this.streakBonusActive = false,
    this.speechBubble,
  });

  @override
  Widget build(BuildContext context) {
    const birdOverlap = 72.0;

    return IntrinsicHeight(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: birdOverlap),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                BirdoSpacing.xl,
                birdOverlap / 2,
                BirdoSpacing.xl,
                BirdoSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: BirdoColors.pastelBlue,
                borderRadius: BirdoRadius.xlargeBorder,
                border: Border.all(
                  color: BirdoColors.borderGreenLight.withValues(alpha: 0.6),
                  width: BirdoBorders.thin,
                ),
                boxShadow: BirdoShadows.cardShadow(),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EnergyBar(bird: bird, streakBonusActive: streakBonusActive),
                  if (adventureCompleted) ...[
                    const SizedBox(height: BirdoSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BirdoSpacing.lg,
                        vertical: BirdoSpacing.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: BirdoColors.accentLight,
                        borderRadius: BirdoRadius.pillBorder,
                        border: Border.all(
                          color: BirdoColors.accent.withValues(alpha: 0.25),
                          width: BirdoBorders.thin,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.celebration_rounded,
                            size: 14,
                            color: BirdoColors.accent,
                          ),
                          const SizedBox(width: BirdoSpacing.xs),
                          Text(
                            'Adventure completed!',
                            style: GoogleFonts.rubik(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: BirdoColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (bird.canGoOnAdventure || bird.isOnAdventure) ...[
                    const SizedBox(height: BirdoSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: BirdoButton(
                        label:
                            bird.isOnAdventure
                                ? 'On Adventure...'
                                : 'Go on Adventure!',
                        icon:
                            bird.isOnAdventure
                                ? Icons.explore
                                : Icons.flight_takeoff_rounded,
                        onPressed:
                            bird.canGoOnAdventure && !bird.isOnAdventure
                                ? onAdventureTap
                                : null,
                        style: BirdoButtonStyle.energy,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          SizedBox(
            height: birdOverlap * 2,
            child:
                bird.isOnAdventure
                    ? const _FlyingBirdAnimation()
                    : (birdImage ?? _IdleBird(speechBubble: speechBubble)),
          ),
        ],
      ),
    );
  }
}

class _IdleBird extends StatefulWidget {
  final String? speechBubble;
  const _IdleBird({this.speechBubble});

  @override
  State<_IdleBird> createState() => _IdleBirdState();
}

class _IdleBirdState extends State<_IdleBird>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -4 * value),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Center(
            child: SvgPicture.asset(
              'assets/sit-paper-pencil.svg',
              width: 128,
              height: 128,
            ),
          ),
          if (widget.speechBubble != null)
            Positioned(
              top: 25,
              left: 30,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 120),
                padding: const EdgeInsets.symmetric(
                  horizontal: BirdoSpacing.sm,
                  vertical: BirdoSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: BirdoColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: BirdoShadows.softShadow(),
                  border: Border.all(
                    color: BirdoColors.borderLight,
                    width: BirdoBorders.thin,
                  ),
                ),
                child: Text(
                  widget.speechBubble!,
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    color: BirdoColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FlyingBirdAnimation extends StatefulWidget {
  const _FlyingBirdAnimation();

  @override
  State<_FlyingBirdAnimation> createState() => _FlyingBirdAnimationState();
}

class _FlyingBirdAnimationState extends State<_FlyingBirdAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // Walk left-to-right
        final dx = -45.0 + 90.0 * t;
        // Flip based on animation direction
        final scaleX =
            _controller.status == AnimationStatus.forward ? -1.0 : 1.0;

        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(scaleX: scaleX, child: child),
        );
      },
      child: Center(
        child: SvgPicture.asset(
          'assets/run-wings-back.svg',
          width: 76,
          height: 76,
        ),
      ),
    );
  }
}

