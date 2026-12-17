import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ExploreTab { menu, bites, henna, rides }

class ExploreFilter {
  const ExploreFilter({this.tab = ExploreTab.menu, this.category = 'All', this.query = ''});
  final ExploreTab tab;
  final String category;
  final String query;
}

/// Which Explore tab, category and search are showing. Home and offers can switch it.
class ExploreFilterController extends Notifier<ExploreFilter> {
  @override
  ExploreFilter build() => const ExploreFilter();

  void tab(ExploreTab t) => state = ExploreFilter(tab: t, category: state.category, query: state.query);
  void category(String c) => state = ExploreFilter(tab: state.tab, category: c, query: state.query);
  void search(String q) => state = ExploreFilter(tab: state.tab, category: state.category, query: q);
}

final exploreFilterProvider = NotifierProvider<ExploreFilterController, ExploreFilter>(ExploreFilterController.new);
