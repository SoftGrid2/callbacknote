import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_page.dart';

typedef Choice<T> = ({T value, String title, String? subtitle, bool enabled});

Choice<T> choice<T>(
  T value,
  String title, {
  String? subtitle,
  bool enabled = true,
}) => (value: value, title: title, subtitle: subtitle, enabled: enabled);

/// A bottom sheet with one choice per row. Closes with the chosen value, or
/// null when dismissed.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  required T selected,
  String? note,
}) => showModalBottomSheet<T>(
  context: context,
  sheetAnimationStyle: AppMotion.sheet(context),
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: RadioGroup<T>(
        groupValue: selected,
        onChanged: (value) => Navigator.pop(context, value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SectionHeading(title),
            ),
            for (final option in choices)
              RadioListTile<T>(
                value: option.value,
                enabled: option.enabled,
                title: Text(option.title),
                subtitle: option.subtitle == null
                    ? null
                    : Text(option.subtitle!),
              ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Text(note, style: context.text.secondary),
              ),
          ],
        ),
      ),
    ),
  ),
);
