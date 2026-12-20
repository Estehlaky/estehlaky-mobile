import 'dart:math' as math;

import 'package:flutter/material.dart';

class SwitcherPreviewView extends StatefulWidget {
  const SwitcherPreviewView({super.key});

  @override
  State<SwitcherPreviewView> createState() => _SwitcherPreviewViewState();
}

class _SwitcherPreviewViewState extends State<SwitcherPreviewView> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Center(
        child: NeumorphicThemeSwitch(
          value: isDarkMode,
          width: 240,
          height: 92,
          onChanged: (val) {
            setState(() {
              isDarkMode = val;
            });
          },
        ),
      ),
    );
  }
}

class NeumorphicThemeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  const NeumorphicThemeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 220,
    this.height = 84,
  });

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 350);
    const curve = Curves.easeInOutCubic;
    final double padding = height * 0.05;
    final double thumbSize = height - (padding * 2);
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. Track Background + Outer Rim Bevel + Inner Shadow
            AnimatedContainer(
              duration: duration,
              curve: curve,
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height / 2),
                color: value
                    ? const Color(0xFF333333)
                    : const Color(0xFFECECEC),
                boxShadow: [
                  // Top-left subtle dark rim
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    offset: const Offset(-2, -2),
                    blurRadius: 4,
                  ),
                  // Bottom-right bright highlight rim
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.4),
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(height / 2),
                child: CustomPaint(
                  painter: _TrackInnerShadowPainter(isDarkMode: value),
                  child: Stack(
                    children: [
                      // 2. Sun Icon (Left side - visible when light mode is active)
                      Positioned(
                        left: height * 0.22,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: AnimatedOpacity(
                            duration: duration,
                            opacity: value ? 0.0 : 1.0,
                            child: CustomPaint(
                              size: Size(height * 0.56, height * 0.56),
                              painter: _SunPainter(),
                            ),
                          ),
                        ),
                      ),
                      // 3. Crescent Moon & Star Icon (Right side - visible when dark mode is active)
                      Positioned(
                        right: height * 0.24,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: AnimatedOpacity(
                            duration: duration,
                            opacity: value ? 1.0 : 0.0,
                            child: CustomPaint(
                              size: Size(height * 0.46, height * 0.46),
                              painter: _MoonStarPainter(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Sliding Neumorphic Knob / Thumb
            Padding(
              padding: EdgeInsets.all(padding),
              child: AnimatedAlign(
                duration: duration,
                curve: curve,
                alignment: value ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  width: thumbSize,
                  height: thumbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFF3F3F3), Color(0xFFE2E2E2)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: value ? 0.45 : 0.22,
                        ),
                        offset: const Offset(3, 4),
                        blurRadius: 7,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(
                          alpha: value ? 0.15 : 0.85,
                        ),
                        offset: const Offset(-2, -2),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the inset depth shadow inside the pill track
class _TrackInnerShadowPainter extends CustomPainter {
  final bool isDarkMode;

  _TrackInnerShadowPainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.height / 2),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDarkMode ? 0.55 : 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Draw an inverted path shifted down-right to cast an inner shadow from top-left
    final outerPath = Path()
      ..addRect(rect.inflate(30))
      ..addRRect(rrect.shift(const Offset(3, 4)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(outerPath, shadowPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrackInnerShadowPainter oldDelegate) =>
      oldDelegate.isDarkMode != isDarkMode;
}

/// Paints the custom 8-ray rounded sun
class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFC145)
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final coreRadius = size.width * 0.25;

    // Center circle
    canvas.drawCircle(center, coreRadius, paint);

    // 8 rounded rays
    paint.strokeWidth = size.width * 0.095;
    paint.style = PaintingStyle.stroke;

    final innerRay = coreRadius + size.width * 0.11;
    final outerRay = size.width * 0.45;

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final start = Offset(
        center.dx + innerRay * math.cos(angle),
        center.dy + innerRay * math.sin(angle),
      );
      final end = Offset(
        center.dx + outerRay * math.cos(angle),
        center.dy + outerRay * math.sin(angle),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints the crescent moon and 5-point star
class _MoonStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFC145)
      ..style = PaintingStyle.fill;

    // 1. Crescent Moon via Path Subtraction
    final moonCenter = Offset(size.width * 0.45, size.height * 0.55);
    final moonRadius = size.width * 0.42;

    final outerCircle = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    final cutoutCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            moonCenter.dx + moonRadius * 0.42,
            moonCenter.dy - moonRadius * 0.32,
          ),
          radius: moonRadius * 0.82,
        ),
      );

    final crescentPath = Path.combine(
      PathOperation.difference,
      outerCircle,
      cutoutCircle,
    );
    canvas.drawPath(crescentPath, paint);

    // 2. 5-Point Star
    final starCenter = Offset(size.width * 0.72, size.height * 0.28);
    final outerStarR = size.width * 0.17;
    final innerStarR = outerStarR * 0.45;
    final starPath = Path();

    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerStarR : innerStarR;
      final angle = (i * math.pi / 5) - (math.pi / 2);
      final x = starCenter.dx + r * math.cos(angle);
      final y = starCenter.dy + r * math.sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
