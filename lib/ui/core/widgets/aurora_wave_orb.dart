import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Renders the multi-layered flowing pastel aurora soundwave ribbons
/// (#38BDF8 sky-cyan, #34D399 mint, #818CF8 periwinkle) behind a translucent
/// iridescent frosted glass orb, matching the Active Voice Listening sample UI.
class AuroraWaveOrb extends StatefulWidget {
  const AuroraWaveOrb({
    super.key,
    required this.soundLevel,
    this.isPaused = false,
    this.height = 168,
  });

  /// Normalized audio amplitude 0.0..1.0.
  final double soundLevel;
  final bool isPaused;
  final double height;

  @override
  State<AuroraWaveOrb> createState() => _AuroraWaveOrbState();
}

class _AuroraWaveOrbState extends State<AuroraWaveOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orbSize = (widget.height * 0.64).clamp(74.0, 112.0);
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = _controller.value * math.pi * 2;
          final effectiveAmp = widget.isPaused
              ? 0.10
              : (0.32 + widget.soundLevel.clamp(0.0, 1.0) * 0.68);
          final orbScale = widget.isPaused
              ? 0.96
              : 1.0 + math.sin(phase) * 0.025 + widget.soundLevel * 0.10;

          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _AuroraWavePainter(
                    phase: phase,
                    amplitude: effectiveAmp,
                  ),
                ),
              ),
              Transform.scale(
                scale: orbScale,
                child: Container(
                  width: orbSize,
                  height: orbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.95),
                      width: 1.6,
                    ),
                    gradient: const RadialGradient(
                      center: Alignment(-0.35, -0.4),
                      radius: 0.95,
                      colors: [
                        Color(0xF5FFFFFF),
                        Color(0xD8E0F2FE),
                        Color(0xB8A7F3D0),
                        Color(0xD4C7D2FE),
                      ],
                      stops: [0.0, 0.34, 0.68, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.skyBright.withValues(alpha: 0.28),
                        blurRadius: 34,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppColors.periwinkle.withValues(alpha: 0.24),
                        blurRadius: 26,
                        offset: const Offset(0, 6),
                      ),
                    ],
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

class _AuroraWavePainter extends CustomPainter {
  const _AuroraWavePainter({
    required this.phase,
    required this.amplitude,
  });

  final double phase;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final ribbons = [
      (
        freq: 0.017,
        ampScale: 1.0,
        offset: 0.0,
        colors: const [
          Color(0x8C38BDF8),
          Color(0x7334D399),
          Color(0x8C818CF8),
        ],
      ),
      (
        freq: 0.022,
        ampScale: 0.82,
        offset: 1.8,
        colors: const [
          Color(0x7A818CF8),
          Color(0x8038BDF8),
          Color(0x7334D399),
        ],
      ),
      (
        freq: 0.013,
        ampScale: 0.65,
        offset: 3.3,
        colors: const [
          Color(0x6B34D399),
          Color(0x7A67E8F9),
          Color(0x6BA5B4FC),
        ],
      ),
    ];

    for (var idx = 0; idx < ribbons.length; idx++) {
      final ribbon = ribbons[idx];
      final path = Path();
      final speedPhase = phase * (1 + idx * 0.2);

      for (double x = 0; x <= size.width; x += 3) {
        final normX = (x / size.width) * 2 - 1;
        final envelope = math.exp(-normX * normX * 2.1);
        final wave = math.sin(x * ribbon.freq + speedPhase + ribbon.offset) *
            math.cos(x * 0.008 - phase * 0.6);
        final y = midY -
            (10 + wave.abs() * 34 * amplitude * ribbon.ampScale) * envelope;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      for (double x = size.width; x >= 0; x -= 3) {
        final normX = (x / size.width) * 2 - 1;
        final envelope = math.exp(-normX * normX * 2.1);
        final wave =
            math.sin(x * ribbon.freq + speedPhase + ribbon.offset + 0.6) *
                math.cos(x * 0.008 - phase * 0.6);
        final y = midY +
            (10 + wave.abs() * 34 * amplitude * ribbon.ampScale) * envelope;
        path.lineTo(x, y);
      }
      path.close();

      final paint = Paint()
        ..shader = LinearGradient(
          colors: ribbon.colors,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(path, paint);

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.55);
      canvas.drawPath(path, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraWavePainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.amplitude != amplitude;
  }
}
