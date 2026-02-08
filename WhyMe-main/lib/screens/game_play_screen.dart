import 'dart:math';
import 'package:flutter/material.dart';
import '../data/questions.dart';
import '../utils/vibration_utils.dart';
import '../utils/app_preferences.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'finger_placement_screen.dart';

class GamePlayScreen extends StatefulWidget {
  final String mode;

  const GamePlayScreen({super.key, required this.mode});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen>
    with TickerProviderStateMixin {
  String? _currentQuestion;
  String _currentType = 'Choose';
  final Random _random = Random();
  late AnimationController _cardController;
  bool _isProcessing = false;


  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _cardController.dispose();

    super.dispose();
  }
  Future<void> _handleSelection(String type) async {
    if (_isProcessing) return; // Agar pehle se click ho chuka hai, toh roko

    setState(() {
      _isProcessing = true;
    });

    // 1. Haptic Feedback (Phone vibrate karega)
    HapticFeedback.heavyImpact();
    VibrationUtils.medium();

    // 2. Visual Delay (300ms ka wait taaki user button dabta hua dekh sake)
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. Question Pick karna
    final questions = type == 'Truth'
        ? GameData.getTruths(widget.mode)
        : GameData.getDares(widget.mode);

    final selectedQuestion = questions[_random.nextInt(questions.length)];

    // 4. UI Update
    setState(() {
      _currentQuestion = selectedQuestion;
      _currentType = type;
      _isProcessing = false;
    });

    // 5. Question Card Show karna
    _cardController.forward(from: 0.0);
    AppPreferences.incrementRounds();
  }
  void _nextTurn() {
    VibrationUtils.light();
    _showCompletionDialog();
  }


  // --- NEW: Win/Lose Popup Logic ---
  void _showCompletionDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Result",
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Container();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        // Bounce Animation
        final curvedValue = Curves.elasticOut.transform(anim1.value);
        return Transform.scale(
          scale: curvedValue,
          child: _buildDialogContent(),
        );
      },
    );
  }

  // --- NEW: Dialog UI Design ---
  Widget _buildDialogContent() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Blur Background
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.black.withOpacity(0.6)),
              ),
            ),
          ),

          // Main Dialog Card
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF2E0249), // Dark Purple Theme
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30)
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "ROUND RESULT",
                    style: TextStyle(
                      color: Colors.white70,
                      letterSpacing: 2,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Buttons Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Fail Button
                      _buildResultButton(
                        label: "LOSE",
                        icon: Icons.thumb_down_alt_rounded,
                        color: Colors.redAccent,
                        isSuccess: false,
                      ),
                      const SizedBox(width: 15),
                      // Success Button
                      _buildResultButton(
                        label: "WIN",
                        icon: Icons.emoji_events_rounded,
                        color: Colors.greenAccent,
                        isSuccess: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSuccess,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          // 1. Visual Feedback
          Navigator.pop(context); // Close dialog

          // 2. Haptic Feedback
          if (isSuccess) {
            HapticFeedback.heavyImpact();
          } else {
            HapticFeedback.mediumImpact();
          }

          // 3. Navigate back to Finger Selection
          _returnToFingerSelection();
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.6), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _returnToFingerSelection() {
    // Smooth transition back to start
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            FingerPlacementScreen(selectedMode: widget.mode),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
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
        title: Text(
          widget.mode,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_currentType == 'Choose') ...[
                const Spacer(flex: 2),
                const Text(
                  "IT'S YOUR TURN",
                  style: TextStyle(color: Colors.white60, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                const Text(
                  "CHOOSE FATE",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 20, offset: Offset(0, 5))],
                  ),
                ),
                const Spacer(flex: 1),

                // Naye Glass Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PremiumGlassCard(
                          title: "TRUTH",
                          icon: Icons.visibility_outlined,
                          primaryColor: const Color(0xFF00E5FF),
                          secondaryColor: const Color(0xFF2979FF),
                          onTap: () => _handleSelection('Truth'),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: PremiumGlassCard(
                          title: "DARE",
                          icon: Icons.local_fire_department_rounded,
                          primaryColor: const Color(0xFFFF9100),
                          secondaryColor: const Color(0xFFFF1744),
                          onTap: () => _handleSelection('Dare'),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),

              ] else ...[
                // Question Card
                AnimatedBuilder(
                  animation: _cardController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 0.8 + (0.2 * _cardController.value),
                      child: Opacity(
                        opacity: _cardController.value,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _currentType.toUpperCase(),
                                  style: TextStyle(
                                    color: _currentType == 'Truth'
                                        ? Colors.blue
                                        : Colors.red,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Text(
                                  _currentQuestion ?? "",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 40),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _nextTurn,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFaa00ff),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    child: const Text(
                                      'NEXT TURN',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildOriginalQuestionCard() {
    return AnimatedBuilder(
      animation: _cardController,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * _cardController.value),
          child: Opacity(
            opacity: _cardController.value,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _currentType.toUpperCase(),
                      style: TextStyle(
                        color: _currentType == 'Truth' ? Colors.blue : Colors.red,
                        fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      _currentQuestion ?? "",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.w600, height: 1.3),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _nextTurn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFaa00ff),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: const Text('NEXT TURN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


class PremiumGlassCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  const PremiumGlassCard({
    super.key,
    required this.title,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onTap,
  });

  @override
  State<PremiumGlassCard> createState() => _PremiumGlassCardState();
}

class _PremiumGlassCardState extends State<PremiumGlassCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    // Animation jo card ko idle state mein chhota-bada karta hai (Breathing effect)
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) { setState(() => _isPressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double breathingScale = 1.0 + (_controller.value * 0.02);
          double finalScale = _isPressed ? 0.95 : breathingScale;

          return Transform.scale(
            scale: finalScale,
            child: Container(
              height: 260, // Card ki height
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _isPressed ? Colors.white:Colors.white.withOpacity(0.4) , width: _isPressed ? 3 : 1.5),
                boxShadow: [
                  // Card ka Neon Glow
                  BoxShadow(color: widget.primaryColor.withOpacity(0.5), blurRadius: 30, offset: const Offset(0, 10))

                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Glass Effect
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: Stack(
                      children: [
                        // Background Circle Decoration
                        Positioned(top: -40, right: -40, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [widget.primaryColor.withOpacity(0.4), Colors.transparent])))),

                        // Main Content
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.1), border: Border.all(color: Colors.white.withOpacity(0.2)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))]),
                                child: Icon(widget.icon, size: 48, color: Colors.white)
                            ),
                            const Spacer(),
                            Text(widget.title, style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 3, shadows: [Shadow(color: widget.secondaryColor, blurRadius: 20)])),
                            const SizedBox(height: 10),
                            Container(width: 40, height: 4, decoration: BoxDecoration(color: widget.primaryColor, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(height: 40),
                          ],
                        ),
                        // Press karne par White Flash effect
                        AnimatedOpacity(duration: const Duration(milliseconds: 150), opacity: _isPressed ? 0.3 : 0.0, child: Container(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
