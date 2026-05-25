/// Reusable network image widget with fallback icon
library;

import 'package:flutter/material.dart';

class NetworkImageBox extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;
  final double borderRadius;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final BoxFit fit;

  const NetworkImageBox({
    super.key,
    required this.imageUrl,
    this.width = 56,
    this.height = 56,
    this.borderRadius = 12,
    this.fallbackIcon = Icons.image_rounded,
    this.fallbackColor = Colors.grey,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _fallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        headers: const {'User-Agent': 'AgriSmartAI/1.0 Flutter App'},
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: fallbackColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fallbackColor.withValues(alpha: 0.4),
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, e, s) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fallbackColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(fallbackIcon, color: fallbackColor, size: width * 0.5),
    );
  }
}

/// Full-width background image for SliverAppBar with gradient overlay
class AppBarBackgroundImage extends StatelessWidget {
  final String imageUrl;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final List<Color>? gradientColors;

  const AppBarBackgroundImage({
    super.key,
    required this.imageUrl,
    this.fallbackIcon = Icons.image_rounded,
    this.fallbackColor = Colors.green,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ??
        [
          fallbackColor.withValues(alpha: 0.8),
          fallbackColor.withValues(alpha: 0.95),
        ];

    if (imageUrl.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
        ),
        child: Center(
          child: Icon(fallbackIcon, size: 60, color: Colors.white24),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          headers: const {'User-Agent': 'AgriSmartAI/1.0 Flutter App'},
          errorBuilder: (_, e, s) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
              ),
            ),
            child: Center(
              child: Icon(fallbackIcon, size: 60, color: Colors.white24),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.2),
                Colors.black.withValues(alpha: 0.6),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
