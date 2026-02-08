import 'dart:ui';

class TouchPoint {
  final int id;
  Offset position;
  final Color color;
  bool isWinner;
  double scale;
  final int createdAt;
  bool isLocked;
  final String funnyName; // Added funny name

  TouchPoint({
    required this.id,
    required this.position,
    required this.color,
    this.isWinner = false,
    this.scale = 1.0,
    required this.createdAt,
    this.isLocked = false,
    required this.funnyName, // Added funny name parameter
  });

  TouchPoint copyWith({
    Offset? position,
    bool? isWinner,
    double? scale,
    bool? isLocked,
  }) {
    return TouchPoint(
      id: id,
      position: position ?? this.position,
      color: color,
      isWinner: isWinner ?? this.isWinner,
      scale: scale ?? this.scale,
      createdAt: createdAt,
      isLocked: isLocked ?? this.isLocked,
      funnyName: funnyName, // Preserve funny name
    );
  }
}