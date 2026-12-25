import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/cart.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/catalog_sheets.dart';
import '../../../core/widgets/photo_stack.dart';

/// Home's "For you": a pick for this time of day (karak in the morning, a camel ride at sunset)
/// and the guest's usual order, placed again in one tap. Hidden while the catalog loads.
class ForYou extends ConsumerWidget {
  const ForYou({super.key, required this.moment});

  final DayMoment moment;

  void _reorder(BuildContext context, WidgetRef ref, UsualOrder usual, List<MenuItem> menu, Set<String> soldOut) {
    final byId = {for (final m in menu) m.id: m};
    final missing = <String>[];
    var added = 0;
    for (final l in usual.lines) {
      final item = byId[l.itemId];
      if (item == null || soldOut.contains(item.id)) {
        missing.add(l.name);
        continue;
      }
      // Today's price from the menu, not the old order's; the server prices the order anyway.
      ref.read(cartProvider.notifier).addItem(item, quantity: l.quantity, note: l.note);
      added += l.quantity;
    }
    if (added > 0) HapticFeedback.lightImpact();
    showOasisToast(
      context,
      title: added == 0 ? 'Not available right now' : 'Added $added ${added == 1 ? 'item' : 'items'} to your order',
      message: missing.isEmpty ? null : '${missing.join(', ')} ${missing.length == 1 ? 'is' : 'are'} sold out today',
      icon: added == 0 ? Icons.info_outline_rounded : Icons.check_rounded,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider).value ?? const <MenuItem>[];
    final activities = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final soldOut = ref.watch(soldOutProvider).value ?? const <String>{};
    final usual = usualOrder(ref.watch(ordersProvider).value ?? const []);

    final item = suggestedItem(moment, menu, soldOut);
    final activity = suggestedActivity(moment, activities);
    final pick = switch ((item, activity)) {
      (final MenuItem i, _) => _PickCard(
        line: moment.line,
        name: i.name,
        price: Money.format(i.priceFils),
        image: CatalogImage(art: i.art, photo: i.photo),
        onTap: () => showItemSheet(context, i, soldOut: false),
      ),
      (_, final Activity a) => _PickCard(
        line: moment.line,
        name: a.name,
        price: a.options.isEmpty ? '' : 'From ${Money.format(a.options.first.priceFils)}',
        image: CatalogImage(art: a.art, photo: a.photo),
        onTap: () => showActivitySheet(context, a),
      ),
      _ => null,
    };
    if (pick == null && usual == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'For you'),
        ?pick,
        if (pick != null && usual != null) const SizedBox(height: 10),
        if (usual != null) _UsualCard(usual: usual, onAdd: () => _reorder(context, ref, usual, menu, soldOut)),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.line,
    required this.name,
    required this.price,
    required this.image,
    required this.onTap,
  });

  final String line;
  final String name;
  final String price;
  final Widget image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    radius: OasisRadius.row,
    padding: const EdgeInsets.all(10),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(width: 72, height: 72, child: ExcludeSemantics(child: image)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line, style: OasisText.title.copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(
                price.isEmpty ? name : '$name · $price',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OasisText.caption.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: OasisColors.muted),
      ],
    ),
  );
}

class _UsualCard extends StatelessWidget {
  const _UsualCard({required this.usual, required this.onAdd});

  final UsualOrder usual;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final names = usual.lines.map((l) => l.quantity > 1 ? '${l.quantity}× ${l.name}' : l.name).join(', ');
    return GlassCard(
      radius: OasisRadius.row,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(
        children: [
          PhotoStack(lines: usual.lines, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(usual.isUsual ? 'Your usual' : 'Order again', style: OasisText.title.copyWith(fontSize: 15)),
                Text(
                  names,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OasisText.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OasisTextAction(label: 'Add', onPressed: onAdd),
        ],
      ),
    );
  }
}
