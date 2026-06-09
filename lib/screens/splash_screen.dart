import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _masterController;
  late AnimationController _ringController;
  late AnimationController _pulseController;
  late AnimationController _starsController;
  late AnimationController _glowController;

  late Animation<double> _masterFade;
  late Animation<Offset> _masterSlide;
  late Animation<double> _pulseAnim;
  late Animation<double> _glowAnim;

  final List<_StarParticle> _stars = [];
  final List<_ShootingStar> _shootingStars = [];
  final math.Random _rng = math.Random();

  // Typewriter
  final String _subtitle = "ADVANCED UNIFIED REASONING AGENT";
  String _typedText = "";
  int _charIdx = 0;
  bool _cursor = true;
  Timer? _typeTimer;
  Timer? _cursorTimer;
  Timer? _shootTimer;

  // Loading
  final List<String> _bootLines = [
    "NEURAL CORE DETECTED...",
    "LOADING CONSCIOUSNESS MATRIX...",
    "SYNCING COSMIC ALGORITHMS...",
    "CALIBRATING AI PROTOCOLS...",
    "ESTABLISHING LIFE LINK...",
    "AURA AI ONLINE ✓",
  ];
  int _bootIdx = 0;
  Timer? _bootTimer;

  // Name reveal
  bool _showAura = false;
  bool _showAi = false;

  @override
  void initState() {
    super.initState();
    _buildStars();
    _buildShootingStars();
    _initAnims();
    _startSequence();
  }

  void _buildStars() {
    for (int i = 0; i < 160; i++) {
      _stars.add(_StarParticle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        size: _rng.nextDouble() * 2.2 + 0.4,
        baseOpacity: _rng.nextDouble() * 0.7 + 0.2,
        speed: _rng.nextDouble() * 3 + 0.8,
        color: i % 6 == 0
            ? const Color(0xFF00D4FF)
            : i % 9 == 0
                ? const Color(0xFF6C63FF)
                : i % 12 == 0
                    ? Colors.amberAccent
                    : Colors.white,
      ));
    }
  }

  void _buildShootingStars() {
    for (int i = 0; i < 4; i++) {
      _shootingStars.add(_ShootingStar(
        startX: _rng.nextDouble() * 0.5,
        startY: _rng.nextDouble() * 0.4,
        length: _rng.nextDouble() * 80 + 60,
        delay: _rng.nextDouble() * 3,
        speed: _rng.nextDouble() * 1.5 + 1,
      ));
    }
  }

  void _initAnims() {
    _masterController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));
    _masterFade = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _masterController, curve: Curves.easeOut));
    _masterSlide = Tween<Offset>(
      begin: const Offset(0, 0.35), end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _masterController, curve: Curves.easeOutCubic));

    _ringController = AnimationController(
      vsync: this, duration: const Duration(seconds: 7))..repeat();

    _pulseController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _starsController = AnimationController(
      vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));
  }

  void _startSequence() async {
    HapticFeedback.mediumImpact();

    await Future.delayed(const Duration(milliseconds: 300));
    _masterController.forward();

    // AURA appears
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _showAura = true);
    HapticFeedback.lightImpact();

    // AI appears
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _showAi = true);
    HapticFeedback.mediumImpact();

    // Typewriter
    await Future.delayed(const Duration(milliseconds: 500));
    _typeTimer = Timer.periodic(const Duration(milliseconds: 38), (t) {
      if (_charIdx < _subtitle.length) {
        setState(() {
          _typedText = _subtitle.substring(0, ++_charIdx);
        });
      } else {
        t.cancel();
      }
    });

    _cursorTimer = Timer.periodic(
        const Duration(milliseconds: 450),
        (_) { if (mounted) setState(() => _cursor = !_cursor); });

    // Boot log
    await Future.delayed(const Duration(milliseconds: 300));
    _bootTimer = Timer.periodic(const Duration(milliseconds: 580), (t) {
      if (_bootIdx < _bootLines.length - 1) {
        setState(() => _bootIdx++);
        HapticFeedback.selectionClick();
      } else {
        t.cancel();
        HapticFeedback.heavyImpact();
      }
    });

    // Shooting stars
    _shootTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (mounted) setState(() => _buildShootingStars());
    });

    // Navigate
    Timer(const Duration(milliseconds: 4500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          pageBuilder: (_, a, __) => const AuthGate(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(
            opacity: a,
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 800),
        ));
      }
    });
  }

  @override
  void dispose() {
    _masterController.dispose();
    _ringController.dispose();
    _pulseController.dispose();
    _starsController.dispose();
    _glowController.dispose();
    _typeTimer?.cancel();
    _cursorTimer?.cancel();
    _bootTimer?.cancel();
    _shootTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF010108),
      body: Stack(
        children: [

          // ── Deep space background ──────────────────────────────────────
          AnimatedBuilder(
            animation: _starsController,
            builder: (_, __) => CustomPaint(
              size: size,
              painter: _SpaceBackgroundPainter(
                stars: _stars,
                shootingStars: _shootingStars,
                animVal: _starsController.value,
                ringVal: _ringController.value,
              ),
            ),
          ),

          // ── Nebula top-left ────────────────────────────────────────────
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Positioned(
              top: -40, left: -60,
              child: Container(
                width: 320, height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    const Color(0xFF6C63FF).withValues(alpha: 0.18 * _pulseAnim.value),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),

          // ── Nebula bottom-right ────────────────────────────────────────
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Positioned(
              bottom: -60, right: -80,
              child: Container(
                width: 380, height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    const Color(0xFF00D4FF).withValues(alpha: 0.14 * _pulseAnim.value),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),

          // ── Main UI ────────────────────────────────────────────────────
          FadeTransition(
            opacity: _masterFade,
            child: SlideTransition(
              position: _masterSlide,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    // ── 3D Cosmic Orb ─────────────────────────────────────
                    AnimatedBuilder(
                      animation: Listenable.merge(
                          [_ringController, _pulseAnim, _glowAnim]),
                      builder: (_, __) {
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateX(math.sin(_ringController.value * math.pi * 2 * 0.25) * 0.18)
                            ..rotateY(math.cos(_ringController.value * math.pi * 2 * 0.18) * 0.22),
                          child: SizedBox(
                            width: 210, height: 210,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [

                                // Outer cosmic glow
                                Container(
                                  width: 210, height: 210,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF00D4FF)
                                            .withValues(alpha: 0.22 * _glowAnim.value),
                                        blurRadius: 60, spreadRadius: 18,
                                      ),
                                      BoxShadow(
                                        color: const Color(0xFF6C63FF)
                                            .withValues(alpha: 0.14 * _glowAnim.value),
                                        blurRadius: 90, spreadRadius: 30,
                                      ),
                                    ],
                                  ),
                                ),

                                // Ring 1 — cyan fast
                                Transform.rotate(
                                  angle: _ringController.value * 2 * math.pi,
                                  child: CustomPaint(
                                    size: const Size(200, 200),
                                    painter: _OrbitRing(
                                      color: const Color(0xFF00D4FF),
                                      sweep: math.pi * 1.65,
                                      width: 2,
                                      glow: _pulseAnim.value,
                                      dotSize: 5,
                                    ),
                                  ),
                                ),

                                // Ring 2 — purple medium counter
                                Transform.rotate(
                                  angle: -_ringController.value * 2 * math.pi * 0.65,
                                  child: CustomPaint(
                                    size: const Size(162, 162),
                                    painter: _OrbitRing(
                                      color: const Color(0xFF6C63FF),
                                      sweep: math.pi * 1.1,
                                      width: 1.8,
                                      glow: _pulseAnim.value,
                                      dotSize: 4,
                                    ),
                                  ),
                                ),

                                // Ring 3 — amber inner fast
                                Transform.rotate(
                                  angle: _ringController.value * 2 * math.pi * 1.5,
                                  child: CustomPaint(
                                    size: const Size(122, 122),
                                    painter: _OrbitRing(
                                      color: Colors.amberAccent,
                                      sweep: math.pi * 0.7,
                                      width: 1.2,
                                      glow: _pulseAnim.value,
                                      dotSize: 3,
                                    ),
                                  ),
                                ),

                                // Ring 4 — white tiny
                                Transform.rotate(
                                  angle: -_ringController.value * 2 * math.pi * 2.1,
                                  child: CustomPaint(
                                    size: const Size(88, 88),
                                    painter: _OrbitRing(
                                      color: Colors.white,
                                      sweep: math.pi * 0.5,
                                      width: 0.8,
                                      glow: _pulseAnim.value * 0.5,
                                      dotSize: 2,
                                    ),
                                  ),
                                ),

                                // Center planet sphere
                                Container(
                                  width: 72, height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: const [
                                        Color(0xFF1E1060),
                                        Color(0xFF0A0520),
                                      ],
                                      center: const Alignment(-0.4, -0.4),
                                      radius: 1.0,
                                    ),
                                    border: Border.all(
                                      color: const Color(0xFF00D4FF)
                                          .withValues(alpha: 0.7 * _pulseAnim.value),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF00D4FF)
                                            .withValues(alpha: 0.5 * _pulseAnim.value),
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: ShaderMask(
                                      shaderCallback: (b) => const LinearGradient(
                                        colors: [Color(0xFF00D4FF), Color(0xFF6C63FF)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ).createShader(b),
                                      child: const Text("A",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 36),

                    // ── AURA AI name reveal ───────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // AURA
                        AnimatedOpacity(
                          opacity: _showAura ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          child: AnimatedSlide(
                            offset: _showAura ? Offset.zero : const Offset(-0.3, 0),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            child: AnimatedBuilder(
                              animation: _glowAnim,
                              builder: (_, __) => ShaderMask(
                                shaderCallback: (b) => const LinearGradient(
                                  colors: [Colors.white, Color(0xFFE8E8FF)],
                                ).createShader(b),
                                child: Text("AURA",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 58,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 8,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFF00D4FF)
                                            .withValues(alpha: 0.7 * _glowAnim.value),
                                        blurRadius: 25,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // AI — gradient colored
                        AnimatedOpacity(
                          opacity: _showAi ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                          child: AnimatedSlide(
                            offset: _showAi ? Offset.zero : const Offset(0.3, 0),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            child: AnimatedBuilder(
                              animation: _glowAnim,
                              builder: (_, __) => ShaderMask(
                                shaderCallback: (b) => const LinearGradient(
                                  colors: [Color(0xFF00D4FF), Color(0xFF6C63FF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(b),
                                child: Text("AI",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 58,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFF6C63FF)
                                            .withValues(alpha: 0.8 * _glowAnim.value),
                                        blurRadius: 30,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ── Typewriter ────────────────────────────────────────
                    SizedBox(
                      height: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_typedText,
                            style: const TextStyle(
                              color: Color(0xFF00D4FF),
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.5,
                            ),
                          ),
                          if (_cursor)
                            Container(
                              width: 1.5, height: 11,
                              color: const Color(0xFF00D4FF),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),

                    // ── Boot log terminal ─────────────────────────────────
                    Container(
                      width: 280,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.02),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFF00D4FF).withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Terminal top dots
                          Row(
                            children: [
                              _termDot(Colors.redAccent),
                              const SizedBox(width: 6),
                              _termDot(Colors.amberAccent),
                              const SizedBox(width: 6),
                              _termDot(Colors.greenAccent),
                              const SizedBox(width: 10),
                              const Text("AURA_BOOT_SEQUENCE",
                                style: TextStyle(
                                  color: Colors.white12,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Boot lines
                          ...List.generate(
                            math.min(_bootIdx + 1, _bootLines.length),
                            (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Text(
                                    i < _bootIdx ? "✓ " : "> ",
                                    style: TextStyle(
                                      color: i < _bootIdx
                                          ? Colors.greenAccent
                                          : const Color(0xFF00D4FF),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _bootLines[i],
                                    style: TextStyle(
                                      color: i < _bootIdx
                                          ? Colors.white24
                                          : Colors.white60,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ── Progress bar ──────────────────────────────────────
                    SizedBox(
                      width: 280,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 4200),
                        curve: Curves.easeInOut,
                        builder: (_, val, __) => Column(
                          children: [
                            Stack(
                              children: [
                                // Track
                                Container(
                                  height: 3, width: 280,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                // Fill
                                Container(
                                  height: 3,
                                  width: 280 * val,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF00D4FF).withValues(alpha: 0.9),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                // Glow dot
                                if (val > 0.02)
                                  Positioned(
                                    left: 280 * val - 6,
                                    top: -4,
                                    child: Container(
                                      width: 11, height: 11,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF00D4FF),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF00D4FF).withValues(alpha: 0.9),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("INITIALIZING SYSTEM",
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                Text("${(val * 100).toInt()}%",
                                  style: const TextStyle(
                                    color: Color(0xFF00D4FF),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom version ─────────────────────────────────────────────
          Positioned(
            bottom: 28, left: 0, right: 0,
            child: FadeTransition(
              opacity: _masterFade,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 3, height: 3,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xFF00D4FF))),
                  const SizedBox(width: 8),
                  const Text("FOUNDER EDITION  //  v1.0.0",
                    style: TextStyle(
                      color: Colors.white12, fontSize: 8,
                      fontWeight: FontWeight.bold, letterSpacing: 3)),
                  const SizedBox(width: 8),
                  Container(width: 3, height: 3,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xFF6C63FF))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _termDot(Color color) => Container(
    width: 8, height: 8,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.7)));
}

// ── Models ─────────────────────────────────────────────────────────────────
class _StarParticle {
  final double x, y, size, baseOpacity, speed;
  final Color color;
  _StarParticle({required this.x, required this.y, required this.size,
    required this.baseOpacity, required this.speed, required this.color});
}

class _ShootingStar {
  final double startX, startY, length, delay, speed;
  _ShootingStar({required this.startX, required this.startY,
    required this.length, required this.delay, required this.speed});
}

// ── Space background painter ───────────────────────────────────────────────
class _SpaceBackgroundPainter extends CustomPainter {
  final List<_StarParticle> stars;
  final List<_ShootingStar> shootingStars;
  final double animVal, ringVal;

  _SpaceBackgroundPainter({
    required this.stars, required this.shootingStars,
    required this.animVal, required this.ringVal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Stars
    for (final s in stars) {
      final twinkle = (math.sin(animVal * math.pi * s.speed) + 1) / 2;
      final opacity = s.baseOpacity * (0.35 + 0.65 * twinkle);
      final paint = Paint()
        ..color = s.color.withValues(alpha: opacity.clamp(0.0, 1.0));
      if (s.size > 1.6) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
      }
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.size, paint);
    }

    // Shooting stars
    for (final ss in shootingStars) {
      final progress = ((ringVal - ss.delay * 0.1) % 1.0).clamp(0.0, 1.0);
      if (progress < 0.3) {
        final x = (ss.startX + progress * 0.6) * size.width;
        final y = (ss.startY + progress * 0.3) * size.height;
        final paint = Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.9 * (1 - progress / 0.3)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(x - ss.length, y, ss.length, 1))
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(x - ss.length, y), Offset(x, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SpaceBackgroundPainter old) =>
      old.animVal != animVal || old.ringVal != ringVal;
}

// ── Orbit ring painter ─────────────────────────────────────────────────────
class _OrbitRing extends CustomPainter {
  final Color color;
  final double sweep, width, glow, dotSize;

  _OrbitRing({required this.color, required this.sweep,
    required this.width, required this.glow, required this.dotSize});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    // Glow
    canvas.drawArc(rect, 0, sweep, false,
      Paint()
        ..color = color.withValues(alpha: 0.35 * glow)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width + 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    // Arc
    canvas.drawArc(rect, 0, sweep, false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round);

    // Bright dot at start
    canvas.drawCircle(Offset(c.dx + r, c.dy), dotSize,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * glow));
    canvas.drawCircle(Offset(c.dx + r, c.dy), dotSize * 0.5,
      Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => true;
}