import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'admin_widgets.dart';

/// Dishes, rides and henna, and the offers carousel. A change shows in guest, staff and kitchen menus at once.
class AdminMenuScreen extends ConsumerStatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  ConsumerState<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends ConsumerState<AdminMenuScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => OasisPage(
    maxWidth: OasisLayout.maxContent,
    children: [
      const StaffHeader(eyebrow: 'What guests can order', title: 'Menu'),
      SegmentedTabs(
        labels: const ['Dishes', 'Rides & henna', 'Offers'],
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
      const SizedBox(height: OasisSpace.md),
      switch (_tab) {
        0 => const _Dishes(),
        1 => const _Activities(),
        _ => const _Offers(),
      },
    ],
  );
}

class _Dishes extends ConsumerStatefulWidget {
  const _Dishes();

  @override
  ConsumerState<_Dishes> createState() => _DishesState();
}

class _DishesState extends ConsumerState<_Dishes> {
  final _busy = <String>{};

  Future<void> _save(AdminDish d, {bool? active, bool? soldOut}) async {
    setState(() => _busy.add(d.item.id));
    final next = AdminDish(
      item: d.item,
      active: active ?? d.active,
      soldOut: soldOut ?? d.soldOut,
      sortOrder: d.sortOrder,
    );
    await runAdminAction(
      context,
      () => ref.read(adminRepositoryProvider).saveDish(next),
      done: active != null
          ? '${d.item.name} ${active ? 'is on the menu' : 'is hidden'}'
          : '${d.item.name} ${soldOut! ? 'is sold out' : 'is back on'}',
    );
    if (!mounted) return;
    setState(() => _busy.remove(d.item.id));
    ref.invalidate(adminDishesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final dishes = ref.watch(adminDishesProvider);
    final list = dishes.value ?? const <AdminDish>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OasisButton(
          label: 'Add a dish',
          icon: Icons.add_rounded,
          onPressed: () => context.push('/admin/menu/dish/new'),
        ),
        if (dishes.isLoading && dishes.value == null && !dishes.hasError) const LoadingView(),
        if (dishes.hasError)
          ErrorView(message: failureMessage(dishes.error!), onRetry: () => ref.invalidate(adminDishesProvider)),
        if (dishes.hasValue && list.isEmpty)
          const EmptyState(icon: Icons.restaurant_menu_rounded, title: 'No dishes yet', message: 'Add the first dish.'),
        for (final c in MenuCategory.values)
          if (list.any((d) => d.item.category == c)) ...[
            Padding(
              padding: const EdgeInsets.only(top: OasisSpace.lg, bottom: OasisSpace.sm),
              child: Text(c.label, style: OasisText.label),
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: OasisSpace.md, vertical: OasisSpace.xs),
              child: Column(
                children: [
                  for (final d in list.where((d) => d.item.category == c))
                    _DishRow(
                      dish: d,
                      busy: _busy.contains(d.item.id),
                      onEdit: () => context.push('/admin/menu/dish/${d.item.id}'),
                      onActive: (v) => _save(d, active: v),
                      onSoldOut: (v) => _save(d, soldOut: v),
                    ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.busy,
    required this.onEdit,
    required this.onActive,
    required this.onSoldOut,
  });
  final AdminDish dish;
  final bool busy;
  final VoidCallback onEdit;
  final ValueChanged<bool> onActive;
  final ValueChanged<bool> onSoldOut;

  @override
  Widget build(BuildContext context) {
    final m = dish.item;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onTap: onEdit,
              semanticLabel: 'Edit ${m.name}',
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(OasisRadius.small),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: CatalogImage(art: m.art, photo: m.photo),
                    ),
                  ),
                  const SizedBox(width: OasisSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: OasisText.title.copyWith(fontSize: 15)),
                        Text(
                          [
                            Money.format(m.priceFils),
                            if (!dish.active) 'Hidden',
                            if (dish.soldOut) 'Sold out',
                          ].join(' · '),
                          style: OasisText.caption.copyWith(color: dish.active ? null : OasisColors.danger),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _LabelledSwitch(label: 'On menu', name: m.name, value: dish.active, onChanged: busy ? null : onActive),
          _LabelledSwitch(
            label: 'In stock',
            name: m.name,
            value: !dish.soldOut,
            onChanged: busy ? null : (v) => onSoldOut(!v),
          ),
        ],
      ),
    );
  }
}

class _LabelledSwitch extends StatelessWidget {
  const _LabelledSwitch({required this.label, required this.name, required this.value, required this.onChanged});
  final String label;
  final String name;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$name $label',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(value: value, onChanged: onChanged),
        ExcludeSemantics(child: Text(label, style: OasisText.caption.copyWith(fontSize: 11))),
      ],
    ),
  );
}

class _Activities extends ConsumerWidget {
  const _Activities();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acts = ref.watch(adminActivitiesProvider);
    final list = acts.value ?? const <AdminActivity>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OasisButton(
          label: 'Add a ride or henna',
          icon: Icons.add_rounded,
          onPressed: () => context.push('/admin/menu/activity/new'),
        ),
        const SizedBox(height: OasisSpace.md),
        if (acts.isLoading && acts.value == null && !acts.hasError) const LoadingView(),
        if (acts.hasError)
          ErrorView(message: failureMessage(acts.error!), onRetry: () => ref.invalidate(adminActivitiesProvider)),
        if (acts.hasValue && list.isEmpty)
          const EmptyState(icon: Icons.pets_outlined, title: 'No rides yet', message: 'Add the first ride or henna.'),
        for (final a in list)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.md),
            child: _ActivityCard(key: ValueKey(a.id), activity: a),
          ),
      ],
    );
  }
}

class _ActivityCard extends ConsumerStatefulWidget {
  const _ActivityCard({super.key, required this.activity});
  final AdminActivity activity;

  @override
  ConsumerState<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<_ActivityCard> {
  late final _prices = [for (final o in widget.activity.options) TextEditingController(text: Money.plain(o.priceFils))];
  late bool _active = widget.activity.active;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _prices) {
      c.dispose();
    }
    super.dispose();
  }

  // Turning booking on or off saves at once, like a dish's switches: no Save to forget.
  Future<void> _setActive(bool v) async {
    setState(() {
      _active = v;
      _busy = true;
    });
    final ok = await runAdminAction(
      context,
      () => ref.read(adminRepositoryProvider).saveActivity(widget.activity.copyWith(active: v)),
      done: v ? '${widget.activity.name} can be booked' : '${widget.activity.name} is stopped',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _active = !v;
    });
    ref.invalidate(adminActivitiesProvider);
  }

  Future<void> _save() async {
    final a = widget.activity;
    final fils = [for (final c in _prices) Money.parse(c.text)];
    if (fils.contains(null)) return setState(() => _error = 'Enter each price in AED, like 100 or 92.50');
    setState(() {
      _error = null;
      _busy = true;
    });
    await runAdminAction(
      context,
      () => ref
          .read(adminRepositoryProvider)
          .saveActivity(
            a.copyWith(
              active: _active,
              options: [for (final (i, o) in a.options.indexed) (id: o.id, minutes: o.minutes, priceFils: fils[i]!)],
            ),
          ),
      done: '${a.name} saved',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(adminActivitiesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.activity;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => context.push('/admin/menu/activity/${a.id}'),
                  semanticLabel: 'Edit ${a.name}',
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(OasisRadius.small),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: CatalogImage(art: a.art, photo: a.photo),
                        ),
                      ),
                      const SizedBox(width: OasisSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.name, style: OasisText.title.copyWith(fontSize: 16)),
                            Text(
                              _active ? 'Edit details' : 'Stopped: guests cannot book it · Edit details',
                              style: OasisText.caption.copyWith(color: _active ? null : OasisColors.danger),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _LabelledSwitch(label: 'Bookable', name: a.name, value: _active, onChanged: _busy ? null : _setActive),
            ],
          ),
          for (final (i, o) in a.options.indexed)
            Padding(
              padding: const EdgeInsets.only(top: OasisSpace.sm),
              child: OasisTextField(
                label: o.minutes == null ? 'Price' : '${o.minutes} minutes',
                controller: _prices[i],
                prefixText: 'AED ',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: OasisSpace.sm),
            Text(_error!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ],
          const SizedBox(height: OasisSpace.md),
          OasisButton(label: 'Save', loading: _busy, onPressed: _save),
        ],
      ),
    );
  }
}

class _Offers extends ConsumerWidget {
  const _Offers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(adminPromosProvider);
    final list = promos.value ?? const <AdminPromo>[];
    final admin = ref.read(adminRepositoryProvider);

    Future<void> save(AdminPromo p, String done) async {
      await runAdminAction(context, () => admin.savePromo(p), done: done);
      if (context.mounted) ref.invalidate(adminPromosProvider);
    }

    // Moving swaps the order numbers of two neighbours, so the carousel order is kept exactly.
    Future<void> move(int i, int by) async {
      final a = list[i], b = list[i + by];
      await runAdminAction(context, () async {
        await admin.savePromo(
          AdminPromo(
            id: a.id,
            promo: a.promo,
            active: a.active,
            sortOrder: b.sortOrder == a.sortOrder ? i + by : b.sortOrder,
          ),
        );
        await admin.savePromo(
          AdminPromo(
            id: b.id,
            promo: b.promo,
            active: b.active,
            sortOrder: b.sortOrder == a.sortOrder ? i : a.sortOrder,
          ),
        );
      }, done: 'Order changed');
      if (context.mounted) ref.invalidate(adminPromosProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OasisButton(
          label: 'Add an offer',
          icon: Icons.add_rounded,
          onPressed: () => context.push('/admin/menu/offer/new'),
        ),
        if (promos.isLoading && promos.value == null && !promos.hasError) const LoadingView(),
        if (promos.hasError)
          ErrorView(message: failureMessage(promos.error!), onRetry: () => ref.invalidate(adminPromosProvider)),
        if (promos.hasValue && list.isEmpty)
          const EmptyState(
            icon: Icons.local_offer_outlined,
            title: 'No offers',
            message: 'The Home carousel is empty.',
          ),
        const SizedBox(height: OasisSpace.md),
        for (final (i, p) in list.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: GlassCard(
              padding: const EdgeInsets.all(OasisSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onTap: () => context.push('/admin/menu/offer/${p.id}'),
                      semanticLabel: 'Edit ${p.promo.title}',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.promo.title, style: OasisText.title.copyWith(fontSize: 15)),
                          Text(p.active ? p.promo.subtitle : 'Hidden', style: OasisText.caption),
                        ],
                      ),
                    ),
                  ),
                  if (i == 0)
                    const SizedBox(width: 44)
                  else
                    OasisIconButton(
                      icon: Icons.arrow_upward_rounded,
                      semanticLabel: 'Move up',
                      onPressed: () => move(i, -1),
                    ),
                  if (i == list.length - 1)
                    const SizedBox(width: 44)
                  else
                    OasisIconButton(
                      icon: Icons.arrow_downward_rounded,
                      semanticLabel: 'Move down',
                      onPressed: () => move(i, 1),
                    ),
                  _LabelledSwitch(
                    label: 'Shown',
                    name: p.promo.title,
                    value: p.active,
                    onChanged: (v) => save(
                      AdminPromo(id: p.id, promo: p.promo, active: v, sortOrder: p.sortOrder),
                      v ? '${p.promo.title} is shown' : '${p.promo.title} is hidden',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
