import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();

  late List<_Bubble> _bubbles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();

    _bubbles = List.generate(18, (_) => _Bubble(_random));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _BubblePainter(bubbles: _bubbles, animationValue: _controller.value),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.family / 2,
                      children: [
                        Image.asset(
                          "assets/images/mamastoria-large.png",
                          width: 166 * 1.2,
                          fit: BoxFit.cover,
                        ),

                        Text(
                          "Marketplace Komik Digital\nBerbasis AI",
                          textAlign: TextAlign.center,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Infinite progress bar
                    const _InfiniteLoadingBar(),

                    const SizedBox(height: 24),

                    const Text("Memuat data, mohon tunggu..."),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Infinite linear progress bar
class _InfiniteLoadingBar extends StatelessWidget {
  const _InfiniteLoadingBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: const LinearProgressIndicator(
          minHeight: 6,
          backgroundColor: AppColors.primary5,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      ),
    );
  }
}

/// Internal model for floating bubbles
class _Bubble {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final Color color;

  static const _alpha = 0.75;

  _Bubble(Random random)
    : x = random.nextDouble(),
      y = random.nextDouble(),
      radius = random.nextDouble() * 40 + 10,
      speed = random.nextDouble() * 0.4 + 0.2,
      color = [
        AppColors.primary10.withValues(alpha: _alpha),
        AppColors.primary20.withValues(alpha: _alpha),
        AppColors.secondary10.withValues(alpha: _alpha),
        AppColors.quarternary10.withValues(alpha: _alpha),
      ][random.nextInt(4)];
}

/// Custom painter to draw bubbles
class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  final double animationValue;

  _BubblePainter({required this.bubbles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final bubble in bubbles) {
      final offsetY =
          (bubble.y * size.height - (animationValue * bubble.speed * size.height)) % size.height;

      final offsetX = bubble.x * size.width + sin(animationValue * 2 * pi * bubble.speed) * 30;

      paint.color = bubble.color;
      canvas.drawCircle(Offset(offsetX, offsetY), bubble.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) => true;
}
