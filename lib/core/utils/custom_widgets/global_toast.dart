import 'dart:async';

import 'package:flutter/material.dart';

import '../themes/color_resource.dart';
import 'custom_text.dart';
import 'navigation_helper.dart';

enum ToastType { error, warning, success, info }

/// Toast shown at the top of the screen. Works without a BuildContext by
/// going through [navigatorKey]'s overlay.
class GlobalToast {
  GlobalToast._();

  static OverlayEntry? _currentEntry;

  static void show({
    required String message,
    String? subtitle,
    ToastType type = ToastType.error,
    Duration duration = const Duration(seconds: 4),
    IconData? icon,
  }) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    dismiss();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastWidget(
        message: message,
        subtitle: subtitle,
        type: type,
        duration: duration,
        iconOverride: icon,
        onDismiss: () {
          if (entry.mounted) entry.remove();
          if (_currentEntry == entry) _currentEntry = null;
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    if (_currentEntry?.mounted == true) {
      _currentEntry!.remove();
    }
    _currentEntry = null;
  }

  static void somethingWentWrong([String? detail]) {
    show(
      message: 'Something went wrong',
      subtitle: detail ?? 'Please try again.',
      type: ToastType.error,
    );
  }

  static void success(String message) {
    show(
      message: message,
      type: ToastType.success,
      duration: const Duration(seconds: 3),
    );
  }

  static void info(String message) {
    show(
      message: message,
      type: ToastType.info,
      duration: const Duration(seconds: 3),
    );
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final String? subtitle;
  final ToastType type;
  final Duration duration;
  final IconData? iconOverride;
  final VoidCallback onDismiss;

  const _ToastWidget({
    required this.message,
    this.subtitle,
    required this.type,
    required this.duration,
    this.iconOverride,
    required this.onDismiss,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
    _autoDismiss = Timer(widget.duration, _dismissWithAnimation);
  }

  void _dismissWithAnimation() {
    if (!mounted) return;
    _controller.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _typeConfig(widget.type);
    final topPadding = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topPadding + 8,
      left: 16,
      right: 16,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          // Keeps the toast a sensible size on tablets and landscape.
          constraints: const BoxConstraints(maxWidth: 480),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: GestureDetector(
                onTap: _dismissWithAnimation,
                onVerticalDragUpdate: (details) {
                  if ((details.primaryDelta ?? 0) < -5) {
                    _dismissWithAnimation();
                  }
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: config.bgColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: config.borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: config.accentColor.withValues(alpha: 0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: config.accentColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            widget.iconOverride ?? config.icon,
                            color: ColorResource.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                text: widget.message,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: config.textColor,
                                height: 1.3,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (widget.subtitle != null) ...[
                                const SizedBox(height: 2),
                                CustomText(
                                  text: widget.subtitle!,
                                  fontSize: 12,
                                  color: config.textColor,
                                  height: 1.3,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: config.textColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ToastConfig _typeConfig(ToastType type) {
    switch (type) {
      case ToastType.error:
        return const _ToastConfig(
          icon: Icons.error_outline_rounded,
          accentColor: ColorResource.error,
          bgColor: Color(0xFFFEF2F2),
          borderColor: Color(0xFFFECACA),
          textColor: Color(0xFF991B1B),
        );
      case ToastType.warning:
        return const _ToastConfig(
          icon: Icons.warning_amber_rounded,
          accentColor: Color(0xFFF59E0B),
          bgColor: Color(0xFFFFFBEB),
          borderColor: Color(0xFFFDE68A),
          textColor: Color(0xFF92400E),
        );
      case ToastType.success:
        return const _ToastConfig(
          icon: Icons.check_circle_rounded,
          accentColor: ColorResource.success,
          bgColor: Color(0xFFF0FDF4),
          borderColor: Color(0xFFBBF7D0),
          textColor: Color(0xFF166534),
        );
      case ToastType.info:
        return const _ToastConfig(
          icon: Icons.info_outline_rounded,
          accentColor: ColorResource.info,
          bgColor: Color(0xFFEFF6FF),
          borderColor: Color(0xFFBFDBFE),
          textColor: Color(0xFF1E40AF),
        );
    }
  }
}

class _ToastConfig {
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const _ToastConfig({
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });
}
