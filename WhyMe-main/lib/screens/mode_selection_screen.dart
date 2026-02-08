import 'package:flutter/material.dart';
import '../utils/vibration_utils.dart';
import '../utils/app_preferences.dart';
import 'finger_placement_screen.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> with TickerProviderStateMixin {
  late AnimationController _knobAnimationController;
  late AnimationController _emojiAnimationController;
  double _sliderValue = 0.0; // 0-4 for 5 modes
  int _currentModeIndex = 0;
  
  final List<Map<String, String>> _modes = [
    {
      'icon': '👥',
      'title': 'Friends',
      'subtitle': 'Fun questions for hanging out',
      'mode': 'Friends',
    },
    {
      'icon': '👶',
      'title': '18-',
      'subtitle': 'Family-friendly for younger players',
      'mode': '18-',
    },
    {
      'icon': '🎉',
      'title': 'Adult (18+)',
      'subtitle': 'Mature content for adults only',
      'mode': 'Adult',
    },
    {
      'icon': '❤️',
      'title': 'Couples',
      'subtitle': 'Romantic questions for partners',
      'mode': 'Couples',
    },
    {
      'icon': '🏠',
      'title': 'Family',
      'subtitle': 'Wholesome questions for family time',
      'mode': 'Family',
    },
  ];

  @override
  void initState() {
    super.initState();
    _knobAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _emojiAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _knobAnimationController.dispose();
    _emojiAnimationController.dispose();
    super.dispose();
  }

  void _onSliderChanged(double value) {
    setState(() {
      _sliderValue = value;
      int newModeIndex = value.round().clamp(0, _modes.length - 1);
      if (newModeIndex != _currentModeIndex) {
        _currentModeIndex = newModeIndex;
        _animateEmojiChange();
        VibrationUtils.light();
      }
    });
  }

  void _onSliderEnd(double value) {
    // Snap to nearest mode position
    double snappedValue = value.round().toDouble();
    setState(() {
      _sliderValue = snappedValue;
      _currentModeIndex = snappedValue.round().clamp(0, _modes.length - 1);
    });
    _animateKnobSnap();
  }

  void _animateKnobSnap() {
    _knobAnimationController.forward().then((_) {
      _knobAnimationController.reverse();
    });
  }

  void _animateEmojiChange() {
    _emojiAnimationController.forward().then((_) {
      _emojiAnimationController.reverse();
    });
  }

  void _onModeSelected() {
    final selectedMode = _modes[_currentModeIndex]['mode']!;
    VibrationUtils.light();
    AppPreferences.incrementModeUsage(selectedMode);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FingerPlacementScreen(selectedMode: selectedMode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            VibrationUtils.light();
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Select Mode',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),
              
              // Current mode display
              Column(
                children: [
                  AnimatedBuilder(
                    animation: _emojiAnimationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (0.2 * _emojiAnimationController.value),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _modes[_currentModeIndex]['icon']!,
                            style: const TextStyle(fontSize: 48),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _modes[_currentModeIndex]['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _modes[_currentModeIndex]['subtitle']!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              
              const SizedBox(height: 60),
              
              // Vertical slider
              Expanded(
                child: Center(
                  child: SizedBox(
                    height: 300,
                    width: 80,
                    child: _buildVerticalSlider(),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Continue button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _onModeSelected,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFaa00ff),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Continue',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Instruction text
              Text(
                'Drag the slider to select mode',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalSlider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackHeight = constraints.maxHeight - 60; // Leave space for knob
        final knobSize = 60.0;
        final verticalPadding = knobSize / 2;
        
        return Stack(
          alignment: Alignment.center,
          children: [
            // Slider track background
            Positioned(
              top: verticalPadding,
              height: trackHeight,

              child: Container(
                width: 6,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            
            // Progress fill
            Positioned(
              bottom: verticalPadding,

              height:  ((_sliderValue / (_modes.length - 1)) * trackHeight),
              child: Container(
                width: 6,

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xFFff3b5c),
                      Color(0xFFd533f9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            
            // Mode position indicators
            ...List.generate(_modes.length, (index) {
              final position = (index / (_modes.length - 1)) * trackHeight;
              return Positioned(
                top: verticalPadding+trackHeight - position - 4,

                child: Container(
                  width: 16,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentModeIndex == index 
                      ? Colors.white 
                      : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
            
            // Draggable knob
            Positioned(
              top: (trackHeight - ((_sliderValue / (_modes.length - 1)) * trackHeight)) ,
              child: GestureDetector(
                onPanUpdate: (details) {
                  final RenderBox renderBox = context.findRenderObject() as RenderBox;
                  final localPosition = renderBox.globalToLocal(details.globalPosition);
                  final relativeY = (trackHeight - (localPosition.dy -verticalPadding)) / trackHeight;
                  final clampedValue = (relativeY * (_modes.length - 1)).clamp(0.0, (_modes.length - 1).toDouble());
                  _onSliderChanged(clampedValue);
                },
                onPanEnd: (details) {
                  _onSliderEnd(_sliderValue);
                },
                child: AnimatedBuilder(
                  animation: _knobAnimationController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (0.1 * _knobAnimationController.value),
                      child: Container(
                        width: knobSize,
                        height: knobSize,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _emojiAnimationController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (0.3 * _emojiAnimationController.value),
                                child: Text(
                                  _modes[_currentModeIndex]['icon']!,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}