import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';

/// The stock switch: a dish turned off is sold out and vanishes from guest and staff menus at once.
class KitchenStockScreen extends ConsumerStatefulWidget {
  const KitchenStockScreen({super.key});

  @override
  ConsumerState<KitchenStockScreen> createState() => _KitchenStockScreenState();
}

class _KitchenStockScreenState extends ConsumerState<KitchenStockScreen> {
  final _busy = <String>{};

  Future<void> _set(MenuItem item, {required bool available}) async {
    setState(() => _busy.add(item.id));
    try {
      await ref.read(kitchenRepositoryProvider).setSoldOut(item.id, soldOut: !available);
      if (mounted) {
        showOasisToast(context, title: available ? '${item.name} is back on' : '${item.name} is sold out');
      }
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final soldOut = ref.watch(soldOutProvider).value ?? const <String>{};
    final items = menu.value ?? const <MenuItem>[];
    return OasisPage(
      children: [
        Text('Turn a dish off when it runs out', style: OasisText.caption),
        Semantics(header: true, child: Text('Stock', style: OasisText.heading)),
        const SizedBox(height: OasisSpace.lg),
        if (menu.isLoading) const LoadingView(),
        if (menu.hasError) ErrorView(message: failureMessage(menu.error!), onRetry: () => ref.invalidate(menuProvider)),
        for (final c in MenuCategory.values)
          if (items.any((m) => m.category == c)) ...[
            Padding(
              padding: const EdgeInsets.only(top: OasisSpace.md, bottom: OasisSpace.sm),
              child: Text(c.label, style: OasisText.label),
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: OasisSpace.md, vertical: OasisSpace.xs),
              child: Column(
                children: [
                  for (final m in items.where((m) => m.category == c))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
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
                                  soldOut.contains(m.id) ? 'Sold out' : 'Available',
                                  style: OasisText.caption.copyWith(
                                    color: soldOut.contains(m.id) ? OasisColors.danger : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Semantics(
                            label: '${m.name} available',
                            child: Switch(
                              value: !soldOut.contains(m.id),
                              onChanged: _busy.contains(m.id) ? null : (v) => _set(m, available: v),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}
