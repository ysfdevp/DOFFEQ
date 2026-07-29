import 'dart:math';
import 'package:flutter/material.dart';

class OrbLoader extends StatefulWidget {
  const OrbLoader({super.key});

  @override
  State<OrbLoader> createState() => _OrbLoaderState();
}

class _OrbLoaderState extends State<OrbLoader>
    with TickerProviderStateMixin {

  late AnimationController _rotateController;
  late AnimationController _pulseController;
  late AnimationController _rippleController;

  late Animation<double> _pulseAnim;
  late Animation<double> _rippleAnim;

  @override
  void initState() {
    super.initState();

    // Outer ring rotation
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Core pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Ripple outward
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _rippleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _rotateController.dispose();
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _rotateController,
          _pulseController,
          _rippleController,
        ]),
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [

              // ── Ripple ring (expands outward + fades) ──
              Opacity(
                opacity: (1.0 - _rippleAnim.value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.6 + (_rippleAnim.value * 0.8),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF007AFF).withValues(
                          alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Second ripple (offset timing) ──────────
              Opacity(
                opacity: (1.0 - ((_rippleAnim.value + 0.5) % 1.0))
                    .clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.6 +
                      (((_rippleAnim.value + 0.5) % 1.0) * 0.8),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF34C759).withValues(
                          alpha: 0.4),
                        width: 1.0,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Rotating orbit ring ────────────────────
              Transform.rotate(
                angle: _rotateController.value * 2 * pi,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        const Color(0xFF007AFF).withValues(alpha: 0.0),
                        const Color(0xFF007AFF).withValues(alpha: 0.8),
                        Colors.white.withValues(alpha: 0.9),
                        const Color(0xFF007AFF).withValues(alpha: 0.8),
                        const Color(0xFF007AFF).withValues(alpha: 0.0),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // ── Counter-rotating orbit ring ─────────────
              Transform.rotate(
                angle: -_rotateController.value * 2 * pi * 0.7,
                child: Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        const Color(0xFF34C759).withValues(alpha: 0.0),
                        const Color(0xFF34C759).withValues(alpha: 0.6),
                        Colors.white.withValues(alpha: 0.7),
                        const Color(0xFF34C759).withValues(alpha: 0.6),
                        const Color(0xFF34C759).withValues(alpha: 0.0),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // ── Core orb (pulses) ───────────────────────
              Transform.scale(
                scale: _pulseAnim.value,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Deep glass core
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.3),
                      radius: 1.0,
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        const Color(0xFF007AFF).withValues(alpha: 0.8),
                        const Color(0xFF0A0A3A).withValues(alpha: 0.9),
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                    boxShadow: [
                      // Blue glow
                      BoxShadow(
                        color: const Color(0xFF007AFF).withValues(
                          alpha: 0.6),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                      // White center light
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.3),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Specular highlight on orb ───────────────
              Transform.scale(
                scale: _pulseAnim.value,
                child: Align(
                  alignment: const Alignment(-0.25, -0.3),
                  child: Container(
                    width: 14,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.9),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}