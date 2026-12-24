import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';

/// Press-feedback wrapper (gentle scale, like `active:scale-95`).
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = 0.96,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double scale;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value && mounted) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// White card decoration (rounded, bordered, soft shadow).
BoxDecoration cardDeco({
  Color color = Colors.white,
  double radius = 16,
  Color? border = AppColors.slate200,
  double borderWidth = 1,
  List<BoxShadow>? shadow = AppShadows.sm,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: border == null
        ? null
        : Border.all(color: border, width: borderWidth),
    boxShadow: shadow,
  );
}

/// Small rounded square holding an icon.
class IconBox extends StatelessWidget {
  const IconBox({
    super.key,
    required this.icon,
    this.size = 40,
    this.radius = 12,
    this.bg = AppColors.softMint,
    this.fg = AppColors.emerald700,
    this.iconSize = 14,
    this.shadow,
    this.border,
  });

  final FaIconData icon;
  final double size;
  final double radius;
  final Color bg;
  final Color fg;
  final double iconSize;
  final List<BoxShadow>? shadow;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow,
        border: border,
      ),
      child: FaIcon(icon, size: iconSize, color: fg),
    );
  }
}

/// Round avatar with initials (GR, AK ...).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.bg = AppColors.emerald600,
    this.fg = Colors.white,
    this.fontSize = 14,
    this.borderColor,
    this.borderWidth = 0,
    this.shadow,
  });

  final String initials;
  final double size;
  final Color bg;
  final Color fg;
  final double fontSize;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        boxShadow: shadow,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: borderWidth),
      ),
      child: Text(
        initials,
        style: appText(fontSize, weight: FontWeight.w700, color: fg),
      ),
    );
  }
}

/// 36x36 rounded back button.
class BackBtn extends StatelessWidget {
  const BackBtn({
    super.key,
    required this.onTap,
    this.dark = false,
    this.size = 36,
    this.radius = 12,
  });

  final VoidCallback onTap;
  final bool dark;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark ? AppColors.slate800 : Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: dark ? AppColors.slate700 : AppColors.slate200,
          ),
          boxShadow: dark ? null : AppShadows.sm,
        ),
        child: FaIcon(
          FontAwesomeIcons.arrowLeft,
          size: 12,
          color: dark ? Colors.white : AppColors.primaryText,
        ),
      ),
    );
  }
}

/// Emerald pill used as a screen badge ("Step 1 of 4", "Verified" ...).
class PillBadge extends StatelessWidget {
  const PillBadge(
    this.text, {
    super.key,
    this.hPad = 12,
    this.bg = AppColors.emerald100,
    this.fg = AppColors.emerald800,
  });

  final String text;
  final double hPad;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: appText(12, weight: FontWeight.w600, color: fg),
      ),
    );
  }
}

/// Top row of most inner screens: back button + badge.
class ScreenTopBar extends StatelessWidget {
  const ScreenTopBar({
    super.key,
    required this.onBack,
    required this.badge,
    this.bottom = 16,
    this.balanceRight = false,
  });

  final VoidCallback onBack;
  final String badge;
  final double bottom;
  final bool balanceRight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BackBtn(onTap: onBack),
          PillBadge(badge),
          if (balanceRight) const SizedBox(width: 36),
        ],
      ),
    );
  }
}

/// Full-width emerald call-to-action button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.padV = 16,
    this.weight = FontWeight.w700,
  });

  final String label;
  final VoidCallback onTap;
  final FaIconData? icon;
  final double padV;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      scale: 0.95,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: padV),
        decoration: BoxDecoration(
          color: AppColors.emeraldPrimary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.button,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: appText(14, weight: weight, color: Colors.white),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              FaIcon(icon, size: 14, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bold 12px field label.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.bottom = 4});

  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Text(text, style: appText(12, weight: FontWeight.w700)),
    );
  }
}

/// White rounded text field with an optional leading icon / trailing widget.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.controller,
    this.hint,
    this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.weight = FontWeight.w600,
    this.mono = false,
    this.letterSpacing,
    this.padV = 12,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? hint;
  final FaIconData? icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final FontWeight weight;
  final bool mono;
  final double? letterSpacing;
  final double padV;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: appText(
            12,
            weight: weight,
            mono: mono,
            letterSpacing: letterSpacing,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: appText(12, color: AppColors.slate400),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.fromLTRB(
              icon != null ? 36 : 16,
              padV,
              suffix != null ? 40 : 16,
              padV,
            ),
            border: _border(AppColors.slate200, 1),
            enabledBorder: _border(AppColors.slate200, 1),
            focusedBorder: _border(AppColors.emerald600, 2),
          ),
        ),
        if (icon != null)
          Positioned(
            left: 14,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Center(
                child: FaIcon(icon, size: 12, color: AppColors.slate400),
              ),
            ),
          ),
        if (suffix != null)
          Positioned(right: 0, top: 0, bottom: 0, child: Center(child: suffix)),
      ],
    );
  }
}

/// Scrollable column that pins [bottom] to the bottom edge when the content
/// is short (CSS: flex-col justify-between + overflow-y-auto).
class BetweenScroll extends StatelessWidget {
  const BetweenScroll({
    super.key,
    required this.top,
    required this.bottom,
    this.padding = EdgeInsets.zero,
  });

  final Widget top;
  final Widget bottom;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = math.max(
          0.0,
          constraints.maxHeight - padding.vertical,
        );
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [top, bottom],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `animate-fade-in-up`: fade in while sliding up 12px.
class FadeInUp extends StatelessWidget {
  const FadeInUp({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 500),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// White rounded box with a dashed outline (CNIC upload / voice job cards).
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
    this.color = AppColors.slate300,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedRRectPainter(color: color, radius: radius),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: cardDeco(radius: radius, border: null),
        child: child,
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Small dark toast (the prototype's `alertAudio`).
void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.slate900,
      elevation: 8,
      margin: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(milliseconds: 2500),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const FaIcon(
            FontAwesomeIcons.circleInfo,
            size: 12,
            color: AppColors.emerald400,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: appText(12, weight: FontWeight.w500, color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}