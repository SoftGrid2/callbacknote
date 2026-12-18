import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/providers.dart';
import '../../router.dart';
import '../permissions/permissions_view.dart';
import 'onboarding_steps.dart';

class OnboardingPermissionsScreen extends ConsumerWidget {
  const OnboardingPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brand = ref.watch(phoneBrandProvider).value;
    void next() => context.go(
      needsBatteryStep(brand)
          ? Routes.onboardingBattery
          : Routes.onboardingMessages,
    );
    return PermissionsView(
      step: (step: 2, total: onboardingStepCount(brand)),
      onContinue: next,
      onSkip: next,
    );
  }
}
