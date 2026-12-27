import 'package:flutter/material.dart';

import '../themes/color_resource.dart';

/// Shimmering placeholder block. Each screen builds its own loading skeleton
/// out of these.
class GlobalSkeleton extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  const GlobalSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  const GlobalSkeleton.circle({super.key, required double size, this.margin})
    : width = size,
      height = size,
      borderRadius = BorderRadius.zero,
      shape = BoxShape.circle;

  @override
  State<GlobalSkeleton> createState() => _GlobalSkeletonState();
}

class _GlobalSkeletonState extends State<GlobalSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const baseColor = ColorResource.greyBorder;
    final highlightColor = ColorResource.white.withValues(alpha: 0.9);

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.18, 0.5, 0.82],
                transform: _SlidingGradientTransform(_controller.value),
              ).createShader(bounds);
            },
            child: child,
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: baseColor,
            shape: widget.shape,
            borderRadius: widget.shape == BoxShape.circle
                ? null
                : widget.borderRadius,
          ),
          child: SizedBox(width: widget.width, height: widget.height),
        ),
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double value;

  const _SlidingGradientTransform(this.value);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (value * 2 - 1), 0, 0);
  }
}
