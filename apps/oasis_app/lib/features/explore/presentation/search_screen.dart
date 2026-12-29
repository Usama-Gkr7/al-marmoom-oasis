import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/theme_mode.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_sheets.dart';

/// The search bar on Explore and on this screen fly into each other under this tag.
const searchHeroTag = 'explore-search';

/// The last few searches, newest first, kept on the device (no account data).
class RecentSearches extends Notifier<List<String>> {
  static const _key = 'recent_searches';
  static const _max = 6;

  @override
  List<String> build() => ref.watch(sharedPreferencesProvider)?.getStringList(_key) ?? const [];

  void add(String query) {
    final q = query.trim();
    if (q.length < 2) return;
    state = [q, ...state.where((s) => s.toLowerCase() != q.toLowerCase())].take(_max).toList();
    ref.read(sharedPreferencesProvider)?.setStringList(_key, state);
  }

  void clear() {
    state = const [];
    ref.read(sharedPreferencesProvider)?.remove(_key);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

/// Search, opened from the bar on Explore: recent searches and popular dishes, then live results
/// across dishes, rides and henna as the guest types.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _remember() => ref.read(recentSearchesProvider.notifier).add(_query.text);

  void _openItem(MenuItem item, Set<String> sold) {
    _remember();
    showItemSheet(context, item, soldOut: sold.contains(item.id));
  }

  void _openActivity(Activity a) {
    _remember();
    showActivitySheet(context, a);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    final menu = ref.watch(menuProvider);
    final acts = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    final recent = ref.watch(recentSearchesProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Hero(
                      tag: searchHeroTag,
                      child: Material(
                        type: MaterialType.transparency,
                        child: OasisTextField(
                          label: 'Search dishes and rides',
                          showLabel: false,
                          hint: 'Search dishes and rides',
                          icon: Icons.search_rounded,
                          controller: _query,
                          autofocus: true,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _remember(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  OasisLink(label: 'Cancel', onPressed: () => context.pop()),
                ],
              ),
            ),
            Expanded(
              child: menu.when(
                loading: () => const Padding(padding: EdgeInsets.all(16), child: SkeletonRows(count: 4)),
                error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(menuProvider)),
                data: (items) {
                  final padding = EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 24);
                  if (q.isEmpty) {
                    return ListView(
                      padding: padding,
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      children: [
                        if (recent.isNotEmpty) ...[
                          Row(
                            children: [
                              const Expanded(child: SectionHeader(title: 'Recent')),
                              OasisLink(
                                label: 'Clear',
                                onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final r in recent)
                                OasisChip(
                                  label: r,
                                  selected: false,
                                  onTap: () => _query.value = TextEditingValue(
                                    text: r,
                                    selection: TextSelection.collapsed(offset: r.length),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SectionHeader(title: 'Popular'),
                        for (final item in items.take(5))
                          _ResultRow(
                            art: item.art,
                            photo: item.photo,
                            title: item.name,
                            meta: Money.format(item.priceFils),
                            onTap: () => _openItem(item, sold),
                          ),
                      ],
                    );
                  }
                  bool hit(String s) => s.toLowerCase().contains(q);
                  final dishes = items.where((m) => hit(m.name) || hit(m.description)).toList();
                  final rides = acts.where((a) => hit(a.name) || hit(a.description)).toList();
                  if (dishes.isEmpty && rides.isEmpty) {
                    return ListView(
                      padding: padding,
                      children: const [
                        SizedBox(height: 24),
                        EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matches',
                          message: 'Try another word, like machboos, karak or camel.',
                        ),
                      ],
                    );
                  }
                  return ListView(
                    padding: padding,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      if (dishes.isNotEmpty) const SectionHeader(title: 'Dishes'),
                      for (final item in dishes)
                        _ResultRow(
                          art: item.art,
                          photo: item.photo,
                          title: item.name,
                          meta: sold.contains(item.id) ? 'Sold out' : Money.format(item.priceFils),
                          onTap: () => _openItem(item, sold),
                        ),
                      if (rides.isNotEmpty) const SectionHeader(title: 'Rides & henna'),
                      for (final a in rides)
                        _ResultRow(
                          art: a.art,
                          photo: a.photo,
                          title: a.name,
                          meta: 'from ${Money.format(a.fromPriceFils)}',
                          onTap: () => _openActivity(a),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One result: photo, name, price, chevron. Opens the dish or ride.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.art,
    required this.photo,
    required this.title,
    required this.meta,
    required this.onTap,
  });
  final String art;
  final String? photo;
  final String title;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: RevealOnScroll(
      child: GlassCard(
        onTap: onTap,
        semanticLabel: '$title, $meta',
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: CatalogImage(art: art, photo: photo),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OasisText.title.copyWith(fontSize: 14),
                  ),
                  Text(meta, style: OasisText.caption),
                ],
              ),
            ),
            BrandIcon(Icons.chevron_right_rounded, size: OasisSize.icon, color: OasisColors.muted),
            const SizedBox(width: 4),
          ],
        ),
      ),
    ),
  );
}
