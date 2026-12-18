import 'package:flutter/material.dart';

import '../../core/widgets/app_icon.dart';
import 'setting_row.dart';

/// A setting that is on or off. The whole row toggles it.
class SettingSwitch extends StatelessWidget {
  const SettingSwitch({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final AppIcons? icon;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SettingRow(
      title: title,
      value: subtitle,
      icon: icon,
      footer: footer,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
