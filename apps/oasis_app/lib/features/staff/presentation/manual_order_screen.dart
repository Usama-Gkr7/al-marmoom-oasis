import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/staff.dart';
import '../../../core/widgets/catalog_image.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// An order taken at the counter: charged to the wallet of the guest whose My QR was just scanned,
/// or paid in cash by a walk-in guest with no app. The server prices it and sends it to the kitchen.
class ManualOrderScreen extends ConsumerStatefulWidget {
  const ManualOrderScreen({super.key, this.scanned});
  final ScannedGuest? scanned;

  @override
  ConsumerState<ManualOrderScreen> createState() => _ManualOrderScreenState();
}

class _ManualOrderScreenState extends ConsumerState<ManualOrderScreen> {
  late bool _wallet = widget.scanned != null;
  final _name = TextEditingController();
  final Map<String, int> _qty = {};
  MenuCategory _category = MenuCategory.mains;
  bool _busy = false;
  bool _done = false;
  String _key = newIdempotencyKey();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set(MenuItem item, int q) => setState(() {
    q == 0 ? _qty.remove(item.id) : _qty[item.id] = q;
    _key = newIdempotencyKey();
  });

  Future<void> _place(List<OrderLine> lines, int total) async {
    final repo = ref.read(staffRepositoryProvider);
    setState(() => _busy = true);
    try {
      final made = _wallet
          ? await repo.orderForGuest(qrCode: widget.scanned!.code, lines: lines, idempotencyKey: _key)
          : await repo.cashOrder(guestName: _name.text, lines: lines, idempotencyKey: _key);
      ref.invalidate(currentShiftProvider);
      if (!mounted) return;
      setState(() => _done = true);
      await Future<void>.delayed(OasisMotion.doneBeat);
      if (!mounted) return;
      showOasisToast(
        context,
        title: 'Order ${made.map((o) => '#${o.number}').join(', ')} sent to the kitchen',
        message: _wallet ? '${Money.format(total)} paid from the wallet' : 'Take ${Money.format(total)} cash',
      );
      context.go('/staff/orders');
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final soldOut = ref.watch(soldOutProvider).value ?? const <String>{};
    final items = menu.value ?? const <MenuItem>[];
    final lines = [
      for (final m in items)
        if ((_qty[m.id] ?? 0) > 0)
          OrderLine(
            itemId: m.id,
            name: m.name,
            unitPriceFils: m.priceFils,
            quantity: _qty[m.id]!,
            art: m.art,
            photo: m.photo,
          ),
    ];
    final total = lines.fold<int>(0, (s, l) => s + l.totalFils);
    final count = lines.fold<int>(0, (s, l) => s + l.quantity);
    final scanned = widget.scanned;
    final ready = lines.isNotEmpty && (_wallet ? scanned != null : _name.text.trim().isNotEmpty);
    return Scaffold(
      body: OasisPage(
        title: 'Manual order',
        showBack: true,
        bottomPadding: 160,
        children: [
          SegmentedTabs(
            labels: const ['Guest wallet', 'No phone · cash'],
            index: _wallet ? 0 : 1,
            onChanged: (i) => setState(() {
              _wallet = i == 0;
              _key = newIdempotencyKey();
            }),
          ),
          const SizedBox(height: OasisSpace.md),
          if (_wallet && scanned != null) GuestCard(guest: scanned.guest),
          if (_wallet && scanned == null)
            OasisButton(
              label: "Scan the guest's My QR",
              icon: Icons.qr_code_scanner_rounded,
              onPressed: () => context.pushReplacement('/staff/scan'),
            ),
          if (!_wallet)
            OasisTextField(
              label: "Guest's name",
              controller: _name,
              hint: 'Mohammed (table 12)',
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _key = newIdempotencyKey()),
            ),
          const SizedBox(height: OasisSpace.lg),
          Wrap(
            spacing: OasisSpace.sm,
            children: [
              for (final c in MenuCategory.values)
                OasisChip(label: c.label, selected: c == _category, onTap: () => setState(() => _category = c)),
            ],
          ),
          const SizedBox(height: OasisSpace.md),
          if (menu.isLoading) const LoadingView(),
          if (menu.hasError)
            ErrorView(message: failureMessage(menu.error!), onRetry: () => ref.invalidate(menuProvider)),
          for (final m in items.where((m) => m.category == _category && !soldOut.contains(m.id)))
            Padding(
              padding: const EdgeInsets.only(bottom: OasisSpace.sm),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(OasisRadius.small),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: CatalogImage(art: m.art, photo: m.photo),
                    ),
                  ),
                  const SizedBox(width: OasisSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: OasisText.title.copyWith(fontSize: 15)),
                        Text(Money.format(m.priceFils), style: OasisText.caption),
                      ],
                    ),
                  ),
                  QuantityStepper(value: _qty[m.id] ?? 0, min: 0, compact: true, onChanged: (q) => _set(m, q)),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(OasisSpace.screen, OasisSpace.sm, OasisSpace.screen, OasisSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text('$count ${count == 1 ? 'item' : 'items'}', style: OasisText.title)),
                Text(Money.format(total), style: OasisText.title),
              ],
            ),
            const SizedBox(height: OasisSpace.sm),
            OasisButton(
              label: _wallet ? 'Charge ${Money.format(total)} to wallet' : 'Take ${Money.format(total)} cash',
              loading: _busy,
              done: _done,
              onPressed: ready ? () => _place(lines, total) : null,
            ),
          ],
        ),
      ),
    );
  }
}
