// lib/ui/widgets/accessible_widgets.dart
//
// Reusable accessible widget library.
//
// - LargeActionButton: the 96 dp primary action used on Home and Reader.
// - AccessibleIconButton: 56 dp minimum, always has a Semantics label, always
//   visible focus ring.
// - AppShell: scaffold wrapper that enforces RTL + a consistent app bar
//   and keyboard-focusable settings shortcut.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/router/app_router.dart';

class LargeActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback onPressed;
  final Color? color;
  final bool isPrimary;

  const LargeActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.hint,
    this.color,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      hint: hint,
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.primaryActionHeight,
        child: ElevatedButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            onPressed();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isPrimary ? (color ?? scheme.primary) : scheme.surface,
            foregroundColor: isPrimary ? scheme.onPrimary : scheme.onSurface,
            side: isPrimary
                ? null
                : BorderSide(color: scheme.onSurface, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: AppSizes.s4),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: AppSizes.textLg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccessibleIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.size = AppSizes.minTapTarget,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  }
                : null,
            focusColor: AppColors.focusOutline.withOpacity(0.3),
            child: Center(
              child: Icon(
                icon,
                size: size * 0.5,
                color: enabled
                    ? (color ?? Theme.of(context).colorScheme.onSurface)
                    : Theme.of(context).disabledColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showSettings;

  const AppShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.showSettings = true,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Semantics(header: true, child: Text(title)),
          actions: [
            ...(actions ?? const <Widget>[]),
            if (showSettings)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSizes.s2),
                child: AccessibleIconButton(
                  icon: Icons.settings,
                  label: 'الإعدادات',
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ),
          ],
        ),
        body: SafeArea(child: child),
      ),
    );
  }
}
