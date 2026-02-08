import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/touch_point.dart';
import '../painters/touch_painter.dart';
import '../utils/vibration_utils.dart';
import 'game_play_screen.dart';

class FingerPlacementScreen extends StatefulWidget {
  final String selectedMode;
  
  const FingerPlacementScreen({super.key, required this.selectedMode});

  @override
  State<FingerPlacementScreen> createState() => _FingerPlacementScreenState();
}

class _FingerPlacementScreenState extends State<FingerPlacementScreen> with TickerProviderStateMixin {
  final Map<int, TouchPoint> _activeTouches = {};
  bool _isSelecting = false;
  bool _hasWinner = false;
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  final Random _random = Random();
  Timer? _autoSelectTimer;
  int _countdown = 3;
  
  // Timer configuration
  static const int _timerDuration = 3; // seconds
  
  // Funny names pool
  final List<String> _funnyNames = [
    'Captain Drama',
    'Silent Killer',
    'Snack Thief',
    'Overthinker Pro',
    'Late Night Legend',
    'WiFi Hunter',
    'Mood Swinger',
    'CEO of Chill',
    'Drama Queen',
    'Couch Potato',
    'Midnight Snacker',
    'Social Butterfly',
    'Procrastination King',
    'Netflix Addict',
    'Coffee Dependent',
    'Meme Lord',
  ];
  final List<String> _usedNames = [];

  // Vibrant colors for fingers
  final List<Color> _colors = [
    const Color(0xFFFF2E63), // Pink
    const Color(0xFF08D9D6), // Cyan
    const Color(0xFFEAEAEA), // Light
    const Color(0xFFFF9A3C), // Orange
    const Color(0xFF7F00FF), // Violet
    const Color(0xFF00ADB5), // Teal
    const Color(0xFFFFC300), // Yellow
    const Color(0xFFDA0037), // Red
    const Color(0xFF06FF00), // Green
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    _autoSelectTimer?.cancel(); // Cancel timer on dispose
    super.dispose();
  }
  
  String _getRandomFunnyName() {
    // Get available names (not used yet)
    final availableNames = _funnyNames.where((name) => !_usedNames.contains(name)).toList();
    if (availableNames.isEmpty) {
      // If all names used, reset and use any name
      _usedNames.clear();
      return _funnyNames[_random.nextInt(_funnyNames.length)];
    }
    final selectedName = availableNames[_random.nextInt(availableNames.length)];
    _usedNames.add(selectedName);
    return selectedName;
  }
  
  void _startAutoSelectTimer() {

    
    _autoSelectTimer?.cancel();
    setState(() {
      _countdown = _timerDuration;
      _isSelecting = true;
    });
    
    _autoSelectTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _countdown--;
      });
      
      if (_countdown <= 0) {
        timer.cancel();
        _selectWinner();
      }
    });
  }

  void _addTouch(int id, Offset position) {
    if ( _hasWinner) return;
    
    setState(() {
      _activeTouches[id] = TouchPoint(
        id: id,
        position: position,
        color: _colors[_activeTouches.length % _colors.length],
        createdAt: DateTime.now().millisecondsSinceEpoch,
        scale: 0.0,
        funnyName: _getRandomFunnyName(), // Assign random funny name
      );
    });

    // Animate finger appearance
    _scaleController.forward().then((_) {
      if (mounted && _activeTouches.containsKey(id)) {
        setState(() {
          _activeTouches[id] = _activeTouches[id]!.copyWith(scale: 1.0);
        });
      }
    });

    VibrationUtils.light();
    
    // Start auto-select timer when 2+ fingers detected
    if (_activeTouches.length >= 2) {
      _startAutoSelectTimer();
    }
  }

  void _updateTouch(int id, Offset position) {
    if ( _hasWinner) return;
    
    setState(() {
      if (_activeTouches.containsKey(id)) {
        _activeTouches[id] = _activeTouches[id]!.copyWith(position: position);
      }
    });
  }

  void _removeTouch(int id) {
    if ( _hasWinner) return;
    
    // Remove name from used list when finger is removed
    if (_activeTouches.containsKey(id)) {
      _usedNames.remove(_activeTouches[id]!.funnyName);
    }
    
    setState(() {
      _activeTouches.remove(id);
    });
    
    // Cancel timer if less than 2 fingers
    if (_activeTouches.length < 2) {
      _autoSelectTimer?.cancel();
      setState(() {
        _isSelecting = false;
        _countdown = _timerDuration;
      });
    }else{
      _startAutoSelectTimer();
    }
  }

  Future<void> _selectWinner() async {
    if (_activeTouches.length < 2) return;

    VibrationUtils.medium();

    // Select random winner
    final touchIds = _activeTouches.keys.toList();
    final winnerId = touchIds[_random.nextInt(touchIds.length)];

    setState(() {
      _activeTouches[winnerId] = _activeTouches[winnerId]!.copyWith(isWinner: true);
      _hasWinner = true;
      _isSelecting = false;
    });

    VibrationUtils.heavy();

    // Auto-navigate to gameplay after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => GamePlayScreen(mode: widget.selectedMode))
        );
      }
    });
  }

  void _resetGame() {
    _autoSelectTimer?.cancel(); // Cancel any running timer
    _usedNames.clear(); // Clear used names
    setState(() {
      _activeTouches.clear();
      _isSelecting = false;
      _hasWinner = false;
      _countdown = _timerDuration;
    });
    _scaleController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFd533f9), // Purple
                  Color(0xFFff3b5c), // Pink/Red
                ],
              ),
            ),
          ),

          // Touch Detection Layer
          Positioned.fill(
            child: Listener(
              onPointerDown: (event) => _addTouch(event.pointer, event.position),
              onPointerMove: (event) => _updateTouch(event.pointer, event.position),
              onPointerUp: (event) => _removeTouch(event.pointer),
              onPointerCancel: (event) => _removeTouch(event.pointer),
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulseController, _scaleController]),
                builder: (context, child) {
                  return CustomPaint(
                    painter: TouchPainter(
                      points: _activeTouches,
                      pulseValue: _pulseController.value,
                      isSelecting: _isSelecting,
                    ),
                    size: Size.infinite,
                  );
                },
              ),
            ),
          ),

          // UI Overlay
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                
                // Back Button
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                
                // Header
                Column(
                  children: [
                    const Icon(Icons.touch_app, color: Colors.yellowAccent, size: 40),
                    const SizedBox(height: 10),
                    const Text(
                      'Place Your Fingers',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Touch the screen to add players',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                
                // Finger count display with names - repositioned here
                if (_activeTouches.isNotEmpty && !_hasWinner)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_activeTouches.length} finger${_activeTouches.length == 1 ? '' : 's'} detected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_activeTouches.isNotEmpty) const SizedBox(height: 8),
                        if (_activeTouches.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: _activeTouches.values.map((touch) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: touch.color.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: touch.color, width: 1),
                                ),
                                child: Text(
                                  touch.funnyName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),

                const Spacer(),

                // Auto-countdown display (removed manual button)
                if (_isSelecting && !_hasWinner)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_countdown',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                // Winner display
                if (_hasWinner)
                  Column(
                    children: [
                      const Text(
                        'Winner Selected! 🎉',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Starting game...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                const Spacer(),

                // Reset button
                if (_activeTouches.isNotEmpty && !_isSelecting && !_hasWinner)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(25),
                            onTap: _resetGame,
                            child: const Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.refresh, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'Reset',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 40),
                
                // Footer Text
                Text(
                  _activeTouches.isEmpty 
                    ? 'Place your fingers on the screen'
                    : _hasWinner 
                      ? 'Get ready to play!'
                      : _activeTouches.length < 2
                        ? 'Add more fingers to start'
                        : 'Auto-selecting winner...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}