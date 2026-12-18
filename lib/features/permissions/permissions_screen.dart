import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'permissions_view.dart';

/// The permissions list opened from Home or Settings.
class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionsView(showBack: true, onContinue: () => context.pop());
  }
}
