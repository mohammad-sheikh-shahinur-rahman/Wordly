import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class GlassScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;

  const GlassScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  const GlassAppBar({
    super.key,
    this.title,
    this.actions,
    this.bottom,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title,
      actions: actions,
      bottom: bottom,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool enableBlur;
  final double? borderRadius;
  final Color? borderColor;
  final Color? tintColor;
  final Gradient? gradient;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.enableBlur = true,
    this.borderRadius,
    this.borderColor,
    this.tintColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      margin: margin,
      color: tintColor != null ? tintColor!.withValues(alpha: 0.12) : null,
      shape: borderRadius != null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius!),
              side: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
            )
          : (borderColor != null ? RoundedRectangleBorder(side: BorderSide(color: borderColor!)) : null),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16.0),
        child: child,
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
        child: card,
      );
    }
    return card;
  }
}

class GlassButton extends StatelessWidget {
  final Widget? child;
  final String? label;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color? color;
  final bool isOutlined;
  final bool fullWidth;

  const GlassButton({
    super.key,
    this.child,
    this.label,
    this.icon,
    required this.onPressed,
    this.color,
    this.isOutlined = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonChild = child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 6),
            ],
            if (label != null)
              Flexible(
                child: Text(
                  label!,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        );

    Widget button;
    if (isOutlined) {
      button = OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: color ?? AppColors.electricBlue,
        ),
        onPressed: onPressed,
        child: buttonChild,
      );
    } else {
      button = ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.electricBlue,
        ),
        onPressed: onPressed,
        child: buttonChild,
      );
    }

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class GlassInputField extends StatelessWidget {
  final String? hintText;
  final String? labelText;
  final String? label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const GlassInputField({
    super.key,
    this.hintText,
    this.labelText,
    this.label,
    this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText ?? label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

class GlassProgressBar extends StatelessWidget {
  final double progress;
  final String? label;
  final String? trailingText;
  final Color? color;

  const GlassProgressBar({
    super.key,
    required this.progress,
    this.label,
    this.trailingText,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null || trailingText != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Expanded(
                  child: Text(
                    label!,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: TextStyle(fontSize: 12, color: color ?? AppColors.electricBlue),
                ),
            ],
          ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: (color ?? AppColors.electricBlue).withValues(alpha: 0.12),
          valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.electricBlue),
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

class GlassStatPanel extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const GlassStatPanel({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget panel = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: panel,
      );
    }
    return panel;
  }
}

class GlassAchievementCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;

  const GlassAchievementCard({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    required this.icon,
    required this.color,
    this.isUnlocked = true,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isUnlocked ? color : Colors.grey;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: activeColor.withValues(alpha: 0.2),
          child: Icon(icon, color: activeColor),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isUnlocked ? null : Colors.grey)),
        subtitle: Text(subtitle ?? description ?? ''),
        trailing: isUnlocked ? const Icon(Icons.check_circle_rounded, color: AppColors.successGreen) : const Icon(Icons.lock_rounded, color: Colors.grey),
      ),
    );
  }
}

class GlassAudioPlayer extends StatelessWidget {
  final String? textToSpeak;
  final String? title;
  final String? subtitle;
  final VoidCallback? onPlay;
  final VoidCallback? onStop;

  const GlassAudioPlayer({
    super.key,
    this.textToSpeak,
    this.title,
    this.subtitle,
    this.onPlay,
    this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.electricBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue),
            onPressed: () {
              if (onPlay != null) {
                onPlay!();
              }
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 11, color: AppColors.electricBlue.withValues(alpha: 0.8)),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<T?> showGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
  );
}
