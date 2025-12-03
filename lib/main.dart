import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

void main() {
  runApp(const BreatheApp());
}

class BreatheApp extends StatelessWidget {
  const BreatheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breathe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const BreathingScreen(),
    );
  }
}

// Breathing method configuration
class BreathingMethod {
  final String name;
  final int inhale;
  final int holdAfterInhale;
  final int exhale;
  final int holdAfterExhale;

  const BreathingMethod({
    required this.name,
    required this.inhale,
    required this.holdAfterInhale,
    required this.exhale,
    required this.holdAfterExhale,
  });

  int get totalCycleDuration =>
      inhale + holdAfterInhale + exhale + holdAfterExhale;
}

// Breathing phase enum
enum BreathingPhase { inhale, holdAfterInhale, exhale, holdAfterExhale, idle }

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with TickerProviderStateMixin {
  // Available breathing methods
  final List<BreathingMethod> breathingMethods = const [
    BreathingMethod(
      name: '4-4-4-4 Box Breathing',
      inhale: 4,
      holdAfterInhale: 4,
      exhale: 4,
      holdAfterExhale: 4,
    ),
    BreathingMethod(
      name: '4-7-8 Relaxing Breath',
      inhale: 4,
      holdAfterInhale: 7,
      exhale: 8,
      holdAfterExhale: 0,
    ),
  ];

  late BreathingMethod selectedMethod;
  BreathingPhase currentPhase = BreathingPhase.idle;
  bool isRunning = false;
  int currentBreath = 0;
  final int totalBreaths = 5;

  // Animation controllers
  late AnimationController _circleController;
  late AnimationController _glowController;
  late AnimationController _textController;
  late AnimationController _gradientController;

  // Animations
  late Animation<double> _circleAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _textOpacity;

  Timer? _timer;

  // Colors
  static const Color offWhiteBackground = Color(0xFFFFF5EE);
  static const Color blueGlow = Color(0xFF4FC3F7);
  static const Color greenGlow = Color(0xFF81C784);
  static const Color cyanGlow = Color(0xFF00BCD4);
  static const Color purpleGlow = Color(0xFFB388FF);

  @override
  void initState() {
    super.initState();
    selectedMethod = breathingMethods[0];

    // Circle size animation
    _circleController = AnimationController(
      vsync: this,
      duration: Duration(seconds: selectedMethod.inhale),
    );

    _circleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeInOut),
    );

    // Glow pulse animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Gradient rotation animation
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Text fade animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _circleController.dispose();
    _glowController.dispose();
    _textController.dispose();
    _gradientController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _updateCircleAnimationDuration(int seconds, {bool isExpanding = true}) {
    _circleController.duration = Duration(seconds: seconds);
  }

  void _startBreathing() {
    setState(() {
      isRunning = true;
      currentBreath = 1;
    });
    _runPhase(BreathingPhase.inhale);
  }

  void _stopBreathing() {
    _timer?.cancel();
    _circleController.stop();
    setState(() {
      isRunning = false;
      currentPhase = BreathingPhase.idle;
      currentBreath = 0;
    });
    _circleController.animateTo(0.4,
        duration: const Duration(milliseconds: 500));
    _textController.reverse();
  }

  void _runPhase(BreathingPhase phase) {
    if (!isRunning) return;

    setState(() {
      currentPhase = phase;
    });

    _textController.forward(from: 0);

    int phaseDuration;

    switch (phase) {
      case BreathingPhase.inhale:
        phaseDuration = selectedMethod.inhale;
        _updateCircleAnimationDuration(phaseDuration);
        _circleController.forward(from: _circleController.value);
        break;
      case BreathingPhase.holdAfterInhale:
        phaseDuration = selectedMethod.holdAfterInhale;
        break;
      case BreathingPhase.exhale:
        phaseDuration = selectedMethod.exhale;
        _updateCircleAnimationDuration(phaseDuration, isExpanding: false);
        _circleController.reverse(from: _circleController.value);
        break;
      case BreathingPhase.holdAfterExhale:
        phaseDuration = selectedMethod.holdAfterExhale;
        break;
      case BreathingPhase.idle:
        return;
    }

    // Timer for phase duration
    _timer?.cancel();
    _timer = Timer(Duration(seconds: phaseDuration), () {
      _nextPhase();
    });
  }

  void _nextPhase() {
    if (!isRunning) return;

    BreathingPhase nextPhase;

    switch (currentPhase) {
      case BreathingPhase.inhale:
        if (selectedMethod.holdAfterInhale > 0) {
          nextPhase = BreathingPhase.holdAfterInhale;
        } else {
          nextPhase = BreathingPhase.exhale;
        }
        break;
      case BreathingPhase.holdAfterInhale:
        nextPhase = BreathingPhase.exhale;
        break;
      case BreathingPhase.exhale:
        if (selectedMethod.holdAfterExhale > 0) {
          nextPhase = BreathingPhase.holdAfterExhale;
        } else {
          if (currentBreath < totalBreaths) {
            setState(() {
              currentBreath++;
            });
            nextPhase = BreathingPhase.inhale;
          } else {
            _completeSession();
            return;
          }
        }
        break;
      case BreathingPhase.holdAfterExhale:
        if (currentBreath < totalBreaths) {
          setState(() {
            currentBreath++;
          });
          nextPhase = BreathingPhase.inhale;
        } else {
          _completeSession();
          return;
        }
        break;
      case BreathingPhase.idle:
        return;
    }

    _runPhase(nextPhase);
  }

  void _completeSession() {
    _timer?.cancel();
    setState(() {
      isRunning = false;
      currentPhase = BreathingPhase.idle;
    });
    _textController.reverse();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: offWhiteBackground,
        title: const Text('Session Complete'),
        content: Text(
            'Great job! You completed $totalBreaths breaths using ${selectedMethod.name}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _getPhaseText() {
    switch (currentPhase) {
      case BreathingPhase.inhale:
        return 'Inhale';
      case BreathingPhase.holdAfterInhale:
        return 'Hold';
      case BreathingPhase.exhale:
        return 'Exhale';
      case BreathingPhase.holdAfterExhale:
        return 'Pause';
      case BreathingPhase.idle:
        return 'Breathe with the circle';
    }
  }

  List<Color> _getGradientColors() {
    if (currentPhase == BreathingPhase.inhale) {
      return [greenGlow, cyanGlow, greenGlow];
    }
    return [blueGlow, purpleGlow, blueGlow];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: offWhiteBackground,
      appBar: AppBar(
        backgroundColor: offWhiteBackground,
        elevation: 0,
        title: const Text(
          'Breathe',
          style: TextStyle(
            color: Color(0xFF5D4037),
            fontWeight: FontWeight.w300,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Dropdown for breathing method - centered text
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: blueGlow.withOpacity(0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<BreathingMethod>(
                    value: selectedMethod,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: blueGlow),
                    dropdownColor: offWhiteBackground,
                    alignment: AlignmentDirectional.center,
                    items: breathingMethods.map((method) {
                      return DropdownMenuItem<BreathingMethod>(
                        value: method,
                        alignment: AlignmentDirectional.center,
                        child: Text(
                          method.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF5D4037),
                            fontSize: 16,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: isRunning
                        ? null
                        : (method) {
                            if (method != null) {
                              setState(() {
                                selectedMethod = method;
                              });
                            }
                          },
                  ),
                ),
              ),

              const Spacer(),

              // Breathing circle - glowy outline with gradient
              AnimatedBuilder(
                animation: Listenable.merge(
                    [_circleAnimation, _glowAnimation, _gradientController]),
                builder: (context, child) {
                  final gradientColors = _getGradientColors();
                  final baseSize = MediaQuery.of(context).size.width * 0.6;
                  final size = baseSize * _circleAnimation.value;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow layers
                      Container(
                        width: size + 60,
                        height: size + 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: gradientColors[0]
                                  .withOpacity(0.2 * _glowAnimation.value),
                              blurRadius: 60,
                              spreadRadius: 20,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: size + 40,
                        height: size + 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: gradientColors[1]
                                  .withOpacity(0.3 * _glowAnimation.value),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),

                      // Main circle - gradient outline only
                      CustomPaint(
                        size: Size(size, size),
                        painter: GradientCirclePainter(
                          colors: gradientColors,
                          strokeWidth: 3,
                          glowIntensity: _glowAnimation.value,
                          rotation: _gradientController.value * 2 * math.pi,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const Spacer(),

              // Phase text below circle with fade animation
              AnimatedBuilder(
                animation: _textOpacity,
                builder: (context, child) {
                  final gradientColors = _getGradientColors();
                  return Opacity(
                    opacity: isRunning ? _textOpacity.value : 1.0,
                    child: Text(
                      _getPhaseText(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isRunning ? gradientColors[0] : const Color(0xFF5D4037).withOpacity(0.7),
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 3,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Breath counter
              if (isRunning)
                Text(
                  'Breath $currentBreath of $totalBreaths',
                  style: TextStyle(
                    color: const Color(0xFF5D4037).withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),

              const SizedBox(height: 40),

              // Start/Stop button
              GestureDetector(
                onTap: isRunning ? _stopBreathing : _startBreathing,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 160,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isRunning
                        ? const Color(0xFFEF9A9A).withOpacity(0.8)
                        : blueGlow.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: (isRunning
                                ? const Color(0xFFEF9A9A)
                                : blueGlow)
                            .withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      isRunning ? 'Stop' : 'Start',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for gradient circle outline
class GradientCirclePainter extends CustomPainter {
  final List<Color> colors;
  final double strokeWidth;
  final double glowIntensity;
  final double rotation;

  GradientCirclePainter({
    required this.colors,
    required this.strokeWidth,
    required this.glowIntensity,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth;

    // Create rotating gradient
    final gradient = SweepGradient(
      colors: colors,
      startAngle: rotation,
      endAngle: rotation + 2 * math.pi,
      tileMode: TileMode.clamp,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Glow layer
    final glowPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 * glowIntensity);

    canvas.drawCircle(center, radius, glowPaint);

    // Inner glow
    final innerGlowPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * glowIntensity);

    canvas.drawCircle(center, radius, innerGlowPaint);

    // Main circle outline
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant GradientCirclePainter oldDelegate) {
    return oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.rotation != rotation ||
        oldDelegate.colors != colors;
  }
}
