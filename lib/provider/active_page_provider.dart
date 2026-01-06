import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActivePageIndexNotifier extends StateNotifier<int> {
  ActivePageIndexNotifier() : super(0);

  void setActivePageIndex(int activePageIndex) {
    state = activePageIndex;
  }
}

final activePageIndexProvider =
    StateNotifierProvider<ActivePageIndexNotifier, int>(
        (ref) => ActivePageIndexNotifier());
