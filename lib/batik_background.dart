import 'package:flutter/material.dart';

class BatikBackground extends StatelessWidget {
  const BatikBackground({
    super.key,
    required this.child,
    this.showTopBand = true,
    this.showBottomBand = true,
  });

  final Widget child;
  final bool showTopBand;
  final bool showBottomBand;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF101B22) : const Color(0xFFF9F7F2);

    return ColoredBox(
      color: bgColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Pita Batik Atas (Header & Search Bar)
          if (showTopBand)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 290,
              child: IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Colors.white,
                      Color(0x88FFFFFF),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.50, 0.78, 1.0],
                  ).createShader(rect),
                  child: Opacity(
                    opacity: isDark ? 0.16 : 0.42,
                    child: Image.asset(
                      'assets/batik_pattern.jpeg',
                      fit: BoxFit.cover,
                      repeat: ImageRepeat.repeat,
                      color: isDark ? const Color(0xFF101B22) : null,
                      colorBlendMode: isDark ? BlendMode.difference : null,
                    ),
                  ),
                ),
              ),
            ),

          // Pita Batik Bawah (Area di atas Bottom Navigation Bar)
          if (showBottomBand)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 160,
              child: IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xAAFFFFFF),
                      Colors.white,
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ).createShader(rect),
                  child: Opacity(
                    opacity: isDark ? 0.14 : 0.38,
                    child: Image.asset(
                      'assets/batik_pattern.jpeg',
                      fit: BoxFit.cover,
                      repeat: ImageRepeat.repeat,
                      color: isDark ? const Color(0xFF101B22) : null,
                      colorBlendMode: isDark ? BlendMode.difference : null,
                    ),
                  ),
                ),
              ),
            ),

          child,
        ],
      ),
    );
  }
}