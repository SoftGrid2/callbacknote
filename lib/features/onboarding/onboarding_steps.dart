import '../../core/platform/native_api.g.dart';

/// Brands that get the battery step.
bool needsBatteryStep(PhoneBrand? brand) =>
    brand != null && brand != PhoneBrand.other;

String brandName(PhoneBrand brand) => switch (brand) {
  PhoneBrand.xiaomi => 'Xiaomi, Redmi and POCO',
  PhoneBrand.vivo => 'Vivo',
  PhoneBrand.oppo => 'Oppo',
  PhoneBrand.realme => 'Realme',
  PhoneBrand.oneplus => 'OnePlus',
  PhoneBrand.other => '',
};

/// Welcome, permissions, battery (some brands only), message.
int onboardingStepCount(PhoneBrand? brand) => needsBatteryStep(brand) ? 4 : 3;
