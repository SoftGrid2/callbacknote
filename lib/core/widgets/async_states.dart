import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'surfaces.dart';

/// Shows loading, error or the data, with a short cross-fade between them.
/// Old data stays visible during a refresh.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.loading,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  /// The placeholder while loading. A few skeleton rows by default.
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final child = value.when(
      skipLoadingOnReload: true,
      data: (data) =>
          KeyedSubtree(key: const ValueKey('data'), child: builder(data)),
      loading: () => KeyedSubtree(
        key: const ValueKey('loading'),
        child: loading ?? const LoadingState(),
      ),
      error: (_, _) =>
          ErrorState(key: const ValueKey('error'), onRetry: onRetry),
    );
    return FadeSwitch(child: child);
  }
}

/// Grey shapes where the content will be, gently pulsing. Still when
/// animations are off.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.rows = 3});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Pulse(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                for (var i = 0; i < rows; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      const SkeletonBox(
                        width: AppSizes.badge,
                        height: AppSizes.badge,
                        circle: true,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(
                              widthFactor: i.isEven ? 0.55 : 0.4,
                              child: const SkeletonBox(height: 14),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            FractionallySizedBox(
                              widthFactor: i.isEven ? 0.8 : 0.65,
                              child: const SkeletonBox(height: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.circle = false,
  });

  final double? width;
  final double height;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.neutralSoft,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle
            ? null
            : const BorderRadius.all(Radius.circular(6)),
      ),
    );
  }
}

/// Fades its child between 45% and 100%, to show that something is loading.
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});

  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller.drive(
        Tween(begin: 0.45, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
      ),
      child: widget.child,
    );
  }
}

/// A small spinner for buttons that are working.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color ?? DefaultTextStyle.of(context).style.color,
        semanticsLabel: AppLocalizations.of(context).loading,
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IconBadge(AppIcons.error, tone: Tone.error),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(l10n.loadError, style: context.text.body),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const AppIcon(AppIcons.retry, size: 18),
                    label: Text(l10n.tryAgain),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing to show yet: an icon, a short text and maybe what to do.
class EmptyState extends StatelessWidget {
  const EmptyState(
    this.text, {
    super.key,
    this.icon = AppIcons.missedCall,
    this.title,
    this.action,
    this.compact = false,
  });

  final String text;
  final AppIcons icon;
  final String? title;
  final Widget? action;

  /// Smaller, for inside cards and panes.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badge = compact ? 48.0 : 64.0;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: compact ? AppSpacing.lg : AppSpacing.xxl,
        horizontal: AppSpacing.lg,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBadge(icon, size: badge, circle: true),
              const SizedBox(height: AppSpacing.lg),
              if (title != null) ...[
                Text(
                  title!,
                  style: context.text.sectionHeading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(
                text,
                style: title == null
                    ? context.text.body
                    : context.text.secondary,
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A status is always an icon with text, never colour alone.
class StatusLabel extends StatelessWidget {
  const StatusLabel({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
    this.style,
  });

  final AppIcons icon;
  final Color color;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? context.text.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Centres the icon on the first line of text.
          padding: EdgeInsets.only(
            top:
                (MediaQuery.textScalerOf(
                              context,
                            ).scale(textStyle.fontSize! * textStyle.height!) /
                            2 -
                        9)
                    .clamp(0, double.infinity),
          ),
          child: AppIcon(icon, color: color, size: 18),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(text, style: textStyle)),
      ],
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
