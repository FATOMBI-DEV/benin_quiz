import 'package:flutter/material.dart';

class CustomProgressIndicator extends StatelessWidget {
  final double value;
  final double maxValue;
  final double size;
  final Color color;
  final Color? backgroundColor;

  const CustomProgressIndicator({
    super.key,
    required this.value,
    required this.maxValue,
    required this.size,
    required this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (value / maxValue).clamp(0.0, 1.0);
    
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Cercle de fond
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: backgroundColor ?? Colors.grey.shade300,
                width: 4,
              ),
            ),
          ),
          
          // Progression
          Center(
            child: Text(
              '${(percentage * 100).toInt()}%',
              style: TextStyle(
                fontSize: size * 0.2,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          
          // Arc de progression
          CustomPaint(
            size: Size(size, size),
            painter: _ProgressPainter(
              percentage: percentage,
              color: color,
              backgroundColor: backgroundColor ?? Colors.grey.shade300,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  final double percentage;
  final Color color;
  final Color backgroundColor;

  _ProgressPainter({
    required this.percentage,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Cercle de fond
    paint.color = backgroundColor;
    canvas.drawCircle(center, radius, paint);

    // Arc de progression
    paint.color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -90 * (3.14159 / 180),
      360 * percentage * (3.14159 / 180),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}