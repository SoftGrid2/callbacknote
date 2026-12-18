import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The common frame of a main screen: the title scrolls with the content, so it
/// can wrap at large text sizes instead of being cut.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.subtitle,
  });

  final String title;

  /// A short line under the title.
  final String? subtitle;
  final List<Widget> slivers;

  /// Shown at the end of the title row.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final padding = context.pagePadding;
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  padding,
                  AppSpacing.xl,
                  padding - AppSpacing.sm,
                  AppSpacing.lg,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: context.text.screenTitle,
                              ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty)
                              Text(subtitle!, style: context.text.secondary),
                          ],
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
              ),
              for (final sliver in slivers)
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  sliver: sliver,
                ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: context.text.sectionHeading),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
