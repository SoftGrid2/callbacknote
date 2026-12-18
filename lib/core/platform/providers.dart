import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'native_api.g.dart';

final nativeApiProvider = Provider<NativeApi>((ref) => NativeApi());

/// One permanent connection to the native change events, shared by all screens.
final dataChangesProvider = Provider<Stream<DataChange>>((ref) {
  final controller = StreamController<DataChange>.broadcast();
  final subscription = dataChanges().listen(controller.add);
  ref.onDispose(() {
    subscription.cancel();
    controller.close();
  });
  return controller.stream;
});

extension RefreshOnChange on Ref {
  /// Reads this provider's data again after the given native data changes.
  void refreshOn(DataChange change) {
    final subscription = watch(
      dataChangesProvider,
    ).where((event) => event == change).listen((_) => invalidateSelf());
    onDispose(subscription.cancel);
  }
}

final appInfoProvider = FutureProvider<AppInfo>(
  (ref) => ref.watch(nativeApiProvider).getAppInfo(),
);

class SettingsNotifier extends AsyncNotifier<Settings> {
  @override
  Future<Settings> build() {
    ref.refreshOn(DataChange.settings);
    return ref.watch(nativeApiProvider).getSettings();
  }

  /// Throws when the change could not be saved.
  Future<void> save(SettingsPatch patch) async {
    final saved = await ref.read(nativeApiProvider).updateSettings(patch);
    if (ref.mounted) state = AsyncData(saved);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);

final todayStatsProvider = FutureProvider<TodayStats>((ref) {
  ref.refreshOn(DataChange.records);
  return ref.watch(nativeApiProvider).getTodayStats();
});

final permissionsProvider = FutureProvider<List<PermissionInfo>>(
  (ref) => ref.watch(nativeApiProvider).getPermissions(),
);

final healthProvider = FutureProvider<AppHealth>((ref) {
  ref
    ..refreshOn(DataChange.records)
    ..refreshOn(DataChange.settings);
  return ref.watch(nativeApiProvider).getHealth();
});

final phoneBrandProvider = FutureProvider<PhoneBrand>(
  (ref) => ref.watch(nativeApiProvider).getPhoneBrand(),
);

final countriesProvider = FutureProvider<List<Country>>(
  (ref) => ref.watch(nativeApiProvider).getCountries(),
);

/// The name of the default country, or its code until the names are loaded.
final defaultCountryNameProvider = Provider<String>((ref) {
  final code = ref.watch(settingsProvider).value?.defaultCountry ?? '';
  final countries = ref.watch(countriesProvider).value ?? const <Country>[];
  for (final country in countries) {
    if (country.code == code) return country.name;
  }
  return code;
});

final simCardsProvider = FutureProvider<List<SimCard>>(
  (ref) => ref.watch(nativeApiProvider).getSimCards(),
);
