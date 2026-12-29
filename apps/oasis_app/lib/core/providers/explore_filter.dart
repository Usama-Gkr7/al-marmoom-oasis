import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ExploreTab { menu, bites, henna, rides }

class ExploreFilter {
  const ExploreFilter({this.tab = ExploreTab.menu, this.category = 'All'});
  final ExploreTab tab;
  final String category;
}

/// Which Explore tab and category are showing. Offers can switch it; search has its own screen.
class ExploreFilterController extends Notifier<ExploreFilter> {
  @override
  ExploreFilter build() => const ExploreFilter();

  void tab(ExploreTab t) => state = ExploreFilter(tab: t, category: state.category);
  void category(String c) => state = ExploreFilter(tab: state.tab, category: c);
}

final exploreFilterProvider = NotifierProvider<ExploreFilterController, ExploreFilter>(ExploreFilterController.new);
