import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Business Overview mini-chart — exactly 3 glossy bars.
class ThreeBarGrowthChart extends StatefulWidget {
  const ThreeBarGrowthChart({super.key, this.heights = const [0.38, 0.62, 0.90]});

  /// Three relative bar heights (0..1) for the last three months of sales.
  final List<double> heights;

  @override
  State<ThreeBarGrowthChart> createState() => _ThreeBarGrowthChartState();
}

class _ThreeBarGrowthChartState extends State<ThreeBarGrowthChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _barGrowth;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _barGrowth = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final h = widget.heights.length >= 3
              ? widget.heights.sublist(0, 3)
              : const [0.38, 0.62, 0.90];
          return CustomPaint(
            painter: _ThreeBarGrowthPainter(barProgress: _barGrowth.value, heights: h),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ThreeBarGrowthPainter extends CustomPainter {
  const _ThreeBarGrowthPainter({required this.barProgress, required this.heights});

  final double barProgress;
  final List<double> heights;

  static const _barGradients = <List<Color>>[
    [Color(0xFFE8F4FC), Color(0xFFB8DEFA), Color(0xFF8BC8F5)],
    [Color(0xFF9AD4F8), Color(0xFF5EB0F0), Color(0xFF3997F5)],
    [Color(0xFF3BA3F5), Color(0xFF0878E8), Color(0xFF054E9A)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const barWidth = 17.0;
    const gap = 12.0;
    const count = 3;
    final capRadius = Radius.circular(barWidth / 2);
    final totalBarWidth = count * barWidth + (count - 1) * gap;
    final barsLeft = size.width - totalBarWidth;

    var x = barsLeft;
    for (var i = 0; i < count; i++) {
      final fullH = size.height * heights[i].clamp(0.12, 1.0);
      if (fullH * barProgress < 1) {
        x += barWidth + gap;
        continue;
      }
      final h = fullH * barProgress;
      final top = size.height - h;
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, top, barWidth, h), capRadius);
      final outer = rect.outerRect;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 1.5, top + 1, barWidth, h),
          capRadius,
        ),
        Paint()..color = AppColors.deepNavy.withValues(alpha: 0.32),
      );

      final colors = _barGradients[i];
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(outer.left, outer.bottom),
            Offset(outer.left, outer.top),
            [colors[0], colors[1], colors[2]],
            [0.0, 0.5, 1.0],
          ),
      );

      canvas.drawRRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(outer.left, outer.top),
            Offset(outer.left + barWidth * 0.5, outer.top),
            [Colors.white.withValues(alpha: 0.36), Colors.transparent],
          ),
      );

      canvas.drawRRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(outer.right - barWidth * 0.4, outer.top),
            Offset(outer.right, outer.top),
            [Colors.transparent, AppColors.deepNavy.withValues(alpha: 0.18)],
          ),
      );

      x += barWidth + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _ThreeBarGrowthPainter oldDelegate) {
    return oldDelegate.barProgress != barProgress || oldDelegate.heights != heights;
  }
}