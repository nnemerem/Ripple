import 'package:flutter/material.dart';

class AnimatedTypingDots extends StatefulWidget {
  const AnimatedTypingDots({super.key, required this.color, this.pulse = false});

  final Color color;
  final bool pulse;

  @override
  State<AnimatedTypingDots> createState() => _AnimatedTypingDotsState();
}

class _AnimatedTypingDotsState extends State<AnimatedTypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.pulse ? 900 : 650),
  )..repeat();

  @override
  void didUpdateWidget(covariant AnimatedTypingDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulse != widget.pulse) {
      _controller.duration = Duration(milliseconds: widget.pulse ? 900 : 650);
      _controller
        ..reset()
        ..repeat();
    }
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
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          final phase = (_controller.value + index / 3) % 1;
          final wave = (1 - (2 * phase - 1).abs()).clamp(0.0, 1.0);
          final opacity = widget.pulse ? 0.35 + wave * 0.65 : 0.45 + wave * 0.55;
          return Transform.translate(
            offset: Offset(0, -wave * (widget.pulse ? 3 : 2)),
            child: Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: opacity),
                shape: BoxShape.circle,
              ),
            ),
          );
        }),
      ),
    );
  }
}
