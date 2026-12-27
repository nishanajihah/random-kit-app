// lib/widgets/coin_3d_widget.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logics/coin_flipper_logic.dart';
import '../models/coin_flip_state.dart';

/// A realistic 3D-perspective metallic coin rendered purely with Flutter's
/// [Transform], [Matrix4], and layered gradients (no external 3D packages).
class Coin3DWidget extends StatelessWidget {
  /// Current X-axis rotation in radians.
  /// `0 (mod 2π)` displays Heads; `π (mod 2π)` displays Tails.
  final double angleRadians;

  /// Normalized flip animation progress `[0.0 .. 1.0]`, used for the toss arc,
  /// subtle tilt wobble, dynamic shadow, and specular sheen.
  final double flipProgress;

  /// Diameter of the coin face in logical pixels.
  final double size;

  /// Whether a flip animation is currently running.
  final bool isFlipping;

  /// Callback when the user taps directly on the coin.
  final VoidCallback? onTap;

  const Coin3DWidget({
    super.key,
    required this.angleRadians,
    required this.flipProgress,
    this.size = 180,
    this.isFlipping = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visibleSide = CoinFlipperLogic.visibleSideForAngle(angleRadians);
    final isHeads = visibleSide == CoinSide.heads;

    // Parabolic toss height arc with a gentle landing settle.
    final arc = isFlipping ? sin(flipProgress * pi) : 0.0;
    final bounce = isFlipping && flipProgress > 0.88
        ? sin(((flipProgress - 0.88) / 0.12) * pi) * 10
        : 0.0;
    final verticalOffset = -(arc * 68) - bounce;

    // Subtle Y-axis wobble during mid-air flight so it feels organic.
    final wobbleY = isFlipping ? sin(flipProgress * pi * 2) * 0.12 : 0.0;
    final wobbleZ = isFlipping ? sin(flipProgress * pi * 3) * 0.06 : 0.0;

    // Coin grows slightly as it rises toward the camera.
    final liftScale = 1.0 + (arc * 0.16);

    // Ground shadow shrinks and fades as the coin flies higher.
    final shadowScaleX = 1.0 - (arc * 0.42);
    final shadowOpacity = (0.30 - (arc * 0.16)).clamp(0.08, 0.30);

    // Edge thickness becomes visible as the coin passes through 90° / 270°.
    final edgeVisibility = sin(angleRadians).abs();
    final edgeThickness = 14.0 * edgeVisibility;

    // Keep the back face upright instead of mirrored upside-down.
    final faceMatrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0016)
      ..rotateX(angleRadians)
      ..rotateY(wobbleY)
      ..rotateZ(wobbleZ);

    final unmirrorMatrix = Matrix4.identity()
      ..rotateX(isHeads ? 0.0 : pi);

    return GestureDetector(
      onTap: isFlipping ? null : onTap,
      child: SizedBox(
        width: size + 60,
        height: size + 120,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Dynamic ground shadow
            Positioned(
              bottom: 18,
              child: Transform.scale(
                scaleX: shadowScaleX,
                scaleY: 1.0 - (arc * 0.2),
                child: Container(
                  width: size * 0.78,
                  height: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.elliptical(size * 0.39, 11),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: shadowOpacity),
                        blurRadius: 16 + (arc * 18),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Lifting 3D coin body
            Positioned(
              bottom: 48 - verticalOffset,
              child: Transform.scale(
                scale: liftScale,
                child: Transform(
                  alignment: Alignment.center,
                  transform: faceMatrix,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Metallic rim / thickness behind the face
                      if (edgeThickness > 0.5)
                        Transform.translate(
                          offset: Offset(
                            0,
                            cos(angleRadians) >= 0
                                ? edgeThickness * 0.45
                                : -edgeThickness * 0.45,
                          ),
                          child: _CoinRimLayer(size: size, isHeads: isHeads),
                        ),
                      // Active face (un-mirrored for Tails)
                      Transform(
                        alignment: Alignment.center,
                        transform: unmirrorMatrix,
                        child: _CoinFace(
                          side: visibleSide,
                          size: size,
                          angleRadians: angleRadians,
                        ),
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

class _CoinRimLayer extends StatelessWidget {
  final double size;
  final bool isHeads;

  const _CoinRimLayer({required this.size, required this.isHeads});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: isHeads
              ? const [
                  Color(0xFF9E6200),
                  Color(0xFFD99515),
                  Color(0xFF7D4B00),
                ]
              : const [
                  Color(0xFF9E4400),
                  Color(0xFFE67A1E),
                  Color(0xFF753100),
                ],
        ),
      ),
    );
  }
}

class _CoinFace extends StatelessWidget {
  final CoinSide side;
  final double size;
  final double angleRadians;

  const _CoinFace({
    required this.side,
    required this.size,
    required this.angleRadians,
  });

  @override
  Widget build(BuildContext context) {
    final isHeads = side == CoinSide.heads;
    final sheenShift = sin(angleRadians * 2) * 0.5;

    final outerColors = isHeads
        ? const [Color(0xFFFFE57F), Color(0xFFFFB300), Color(0xFFB26A00)]
        : const [Color(0xFFFFD180), Color(0xFFF4750A), Color(0xFFBF4900)];

    final innerColors = isHeads
        ? const [Color(0xFFFFF3B0), Color(0xFFFFC107), Color(0xFFE08E00)]
        : const [Color(0xFFFFE0B2), Color(0xFFFF9800), Color(0xFFD85B00)];

    final accentColor = isHeads
        ? const Color(0xFF8C5300)
        : const Color(0xFF7A3100);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: outerColors,
        ),
        boxShadow: [
          BoxShadow(
            color: (isHeads ? Colors.amber : Colors.deepOrange)
                .withValues(alpha: 0.40),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.065),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.35 + (sheenShift * 0.3), -0.35),
            radius: 0.95,
            colors: innerColors,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.65),
            width: 2.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Inner decorative ring
            Container(
              width: size * 0.74,
              height: size * 0.74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.28),
                  width: 2,
                ),
              ),
            ),

            // Specular metallic sheen overlay
            Positioned.fill(
              child: ClipOval(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1.0 + sheenShift, -1.0),
                      end: Alignment(1.0 + sheenShift, 1.0),
                      colors: [
                        Colors.white.withValues(alpha: 0.34),
                        Colors.white.withValues(alpha: 0.0),
                        Colors.black.withValues(alpha: 0.08),
                      ],
                      stops: const [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // Face icon + embossed text
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isHeads ? Icons.workspace_premium_rounded : Icons.stars_rounded,
                  size: size * 0.31,
                  color: accentColor,
                  shadows: [
                    Shadow(
                      color: Colors.white.withValues(alpha: 0.65),
                      offset: const Offset(0, 1.5),
                      blurRadius: 1,
                    ),
                  ],
                ),
                SizedBox(height: size * 0.02),
                Text(
                  isHeads ? 'HEADS' : 'TAILS',
                  style: TextStyle(
                    fontSize: size * 0.135,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                    color: accentColor,
                    shadows: [
                      Shadow(
                        color: Colors.white.withValues(alpha: 0.65),
                        offset: const Offset(0, 1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
