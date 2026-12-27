import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/color_resource.dart';
import 'custom_text.dart';

/// The one app bar used across the app.
///
/// Takes a plain [title] or a [titleWidget], an optional custom [onBack]
/// (for "discard changes?" style flows) and a [leadingIcon] for screens that
/// close rather than go back.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final bool isBack;
  final List<Widget>? actions;
  final bool transparent;
  final PreferredSizeWidget? bottom;
  final IconData? leadingIcon;
  final VoidCallback? onBack;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBorder;

  /// Shown in the leading slot when [isBack] is false.
  final Widget? leading;

  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.isBack = true,
    this.actions,
    this.transparent = false,
    this.bottom,
    this.leadingIcon,
    this.onBack,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.showBorder = true,
    this.leading,
  }) : assert(
         title != null || titleWidget != null,
         'Provide either title or titleWidget',
       );

  @override
  Widget build(BuildContext context) {
    final bg =
        backgroundColor ??
        (transparent ? Colors.transparent : ColorResource.white);
    final fg = foregroundColor ?? ColorResource.primaryText;
    final icon = leadingIcon ?? Icons.chevron_left_rounded;
    final iconSize = icon == Icons.chevron_left_rounded ? 28.0 : 22.0;
    final lightBg = bg.computeLuminance() > 0.5;

    return AppBar(
      backgroundColor: bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: lightBg ? Brightness.dark : Brightness.light,
        statusBarBrightness: lightBg ? Brightness.light : Brightness.dark,
      ),
      centerTitle: centerTitle,
      leading: isBack
          ? IconButton(
              highlightColor: Colors.transparent,
              icon: Icon(icon, size: iconSize, color: fg),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            )
          : leading,
      title:
          titleWidget ??
          CustomText(
            text: title!,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: fg,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      actions: actions ?? const [],
      bottom:
          bottom ??
          (showBorder && !transparent
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Container(color: ColorResource.greyBorder, height: 1),
                )
              : null),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}
