import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';

typedef NumbersQuery = ({NumberList list, String search});

final numbersProvider = FutureProvider.autoDispose
    .family<List<ListedNumber>, NumbersQuery>((ref, query) {
      ref.refreshOn(DataChange.numbers);
      return ref.watch(nativeApiProvider).getNumbers(query.list, query.search);
    });
