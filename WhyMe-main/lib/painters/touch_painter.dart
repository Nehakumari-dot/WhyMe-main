import 'package:flutter/material.dart';
import '../models/touch_point.dart';

class TouchPainter extends CustomPainter {
  final Map<int, TouchPoint> points;
  final double pulseValue;
  final bool isSelecting;

  TouchPainter({
    required this.points,
    required this.pulseValue,
    this.isSelecting = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    points.forEach((id, point) {
      // Base radius with scale animation
      double radius = 35.0 * point.scale;
      
      // Winner pulse effect
      if (point.isWinner) {
        // Outer glow
        final glowPaint = Paint()
          ..color = point.color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
        canvas.drawCircle(
          point.position, 
          radius + 15 + (10 * pulseValue), 
          glowPaint
        );

        // Expanding ring
        ringPaint.color = point.color.withOpacity(1.0 - pulseValue);
        ringPaint.strokeWidth = 4.0 * (1.0 - pulseValue);
        canvas.drawCircle(
          point.position, 
          radius + (30 * pulseValue), 
          ringPaint
        );
        
        // Scale up winner
        radius *= (1.0 + 0.3 * pulseValue);
      }

      // Main circle
      paint.color = point.color;
      canvas.drawCircle(point.position, radius, paint);

      // Inner highlight
      paint.color = Colors.white.withOpacity(0.8);
      canvas.drawCircle(point.position, radius * 0.3, paint);

      // Selection indicator during countdown
      if (isSelecting && !point.isWinner) {
        paint.color = Colors.white.withOpacity(0.5 * pulseValue);
        canvas.drawCircle(point.position, radius + (5 * pulseValue), paint);
      }
      
      // Draw funny name below finger
      if (point.scale > 0.5) { // Only show when finger is visible
        final textPainter = TextPainter(
          text: TextSpan(
            text: point.funnyName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.7),
                  offset: const Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        
        textPainter.layout();
        
        // Position text below the finger circle
        final textOffset = Offset(
          point.position.dx - (textPainter.width / 2),
          point.position.dy + radius + 8,
        );
        
        // Draw background for text
        final textBgPaint = Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..style = PaintingStyle.fill;
        
        final textBgRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            textOffset.dx - 4,
            textOffset.dy - 2,
            textPainter.width + 8,
            textPainter.height + 4,
          ),
          const Radius.circular(8),
        );
        
        canvas.drawRRect(textBgRect, textBgPaint);
        textPainter.paint(canvas, textOffset);
      }
    });
  }

  @override
  bool shouldRepaint(covariant TouchPainter oldDelegate) {
    return oldDelegate.points != points || 
           oldDelegate.pulseValue != pulseValue ||
           oldDelegate.isSelecting != isSelecting;
  }
}