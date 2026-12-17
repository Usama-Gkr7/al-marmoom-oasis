import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/cart.dart';
import 'catalog_image.dart';
import 'fly_to_cart.dart';

/// Bottom sheet with the prototype's look: the screen behind dims and blurs, and the glass
/// sheet springs up from the bottom (`sheetUp`, 0.6 s).
class _BlurSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _BlurSheetRoute({required super.builder})
    : super(
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        modalBarrierColor: const Color(0x52281E0F),
        barrierLabel: 'Close',
        sheetAnimationStyle: const AnimationStyle(
          duration: OasisMotion.sheet,
          curve: OasisMotion.spring,
          reverseDuration: Duration(milliseconds: 280),
        ),
      );

  @override
  ImageFilter? get filter => ImageFilter.blur(sigmaX: 3, sigmaY: 3);
}

/// On tablets and desktop the same sheet opens as a centred card that fades in (prototype web mode).
class _BlurDialogRoute<T> extends RawDialogRoute<T> {
  _BlurDialogRoute({required Widget child})
    : super(
        barrierColor: const Color(0x52281E0F),
        barrierLabel: 'Close',
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, _, _) => SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: OasisLayout.dialog),
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
        transitionBuilder: (context, a, _, child) {
          final t = CurvedAnimation(parent: a, curve: OasisMotion.ease);
          return FadeTransition(
            opacity: t,
            child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(t), child: child),
          );
        },
      );

  @override
  ImageFilter? get filter => ImageFilter.blur(sigmaX: 3, sigmaY: 3);
}

Future<void> _showSheet(BuildContext context, Widget child) => Navigator.of(context, rootNavigator: true).push(
  OasisLayout.isWide(context) ? _BlurDialogRoute<void>(child: child) : _BlurSheetRoute<void>(builder: (_) => child),
);

/// Opens the dish detail sheet.
Future<void> showItemSheet(BuildContext context, MenuItem item, {required bool soldOut}) =>
    _showSheet(context, _ItemSheet(item: item, soldOut: soldOut));

/// Opens the ride, tour or henna sheet.
Future<void> showActivitySheet(BuildContext context, Activity activity) =>
    _showSheet(context, _ActivitySheet(activity: activity));

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.art, this.photo, required this.tag, required this.children});

  final String art;
  final String? photo;
  final String tag;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final card = OasisLayout.isWide(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
      child: GlassBox(
        style: GlassStyle.sheet,
        borderRadius: card ? BorderRadius.circular(28) : const BorderRadius.vertical(top: Radius.circular(32)),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: card ? 20 : MediaQuery.paddingOf(context).bottom + 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 11, bottom: 10),
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: const Color(0x24000000), borderRadius: BorderRadius.circular(5)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 260,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        KenBurns(
                          period: const Duration(seconds: 10),
                          child: CatalogImage(art: art, photo: photo),
                        ),
                        Positioned(
                          left: 12,
                          top: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xE0FFFFFF),
                              borderRadius: BorderRadius.circular(OasisRadius.pill),
                            ),
                            child: Text(tag, style: OasisText.micro.copyWith(letterSpacing: 0)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < children.length; i++) EntryRise(index: i, distance: 16, child: children[i]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PointsRow extends StatelessWidget {
  const _PointsRow({required this.points});
  final int points;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text('Points you’ll earn', style: OasisText.caption),
      const Spacer(),
      PointsBadge(points: points),
    ],
  );
}

class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.item, required this.soldOut});
  final MenuItem item;
  final bool soldOut;

  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final total = item.priceFils * _qty;
    return _SheetFrame(
      art: item.art,
      photo: item.photo,
      tag: item.category.label,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(item.name, style: OasisText.h1.copyWith(fontSize: 26, letterSpacing: -0.65))),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.format(item.priceFils),
                  style: OasisText.number.copyWith(fontSize: 20, color: OasisColors.gold),
                ),
                if (item.unitLabel != null) Text(item.unitLabel!, style: OasisText.caption.copyWith(fontSize: 12)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in item.tags) StatusPill(label: t),
            if (item.samplePrice) const StatusPill(label: 'Sample price', tone: StatusTone.warning),
          ],
        ),
        const SizedBox(height: 12),
        Text(item.description, style: OasisText.body.copyWith(color: OasisColors.muted, fontSize: 15)),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              Row(
                children: [
                  Text('Quantity', style: OasisText.title),
                  const Spacer(),
                  QuantityStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
                ],
              ),
              const SizedBox(height: 8),
              _PointsRow(points: LoyaltyRules.pointsFor(total)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (buttonContext) => OasisButton(
            label: widget.soldOut ? 'Sold out right now' : 'Add to order · ${Money.format(total)}',
            onPressed: widget.soldOut
                ? null
                : () {
                    ref.read(cartProvider.notifier).addItem(item, quantity: _qty);
                    flyToCart(context, globalCenterOf(buttonContext));
                    Navigator.of(context).pop();
                    showOasisToast(
                      context,
                      title: 'Added to your order',
                      message: '${item.name} · +${LoyaltyRules.pointsFor(total)} pts when you order',
                      icon: Icons.add_rounded,
                    );
                  },
          ),
        ),
      ],
    );
  }
}

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet({required this.activity});
  final Activity activity;

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  late int _option = widget.activity.options.length > 1 ? 1 : 0;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final a = widget.activity;
    final option = a.options[_option];
    final total = option.priceFils * _qty;
    final isHenna = a.kind == ActivityKind.henna;
    return _SheetFrame(
      art: a.art,
      photo: a.photo,
      tag: a.station,
      children: [
        Text(a.name, style: OasisText.h1.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text(a.description, style: OasisText.body.copyWith(color: OasisColors.muted, fontSize: 15)),
        if (a.options.first.minutes != null) ...[
          const SizedBox(height: 16),
          Text('Duration', style: OasisText.title.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < a.options.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _OptionTile(
                    option: a.options[i],
                    selected: i == _option,
                    onTap: () => setState(() => _option = i),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              Row(
                children: [
                  Text(isHenna ? 'Hands' : 'Riders', style: OasisText.title),
                  const Spacer(),
                  QuantityStepper(value: _qty, onChanged: (v) => setState(() => _qty = v), max: 8, unit: a.unitName),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('Current wait at ${a.station}', style: OasisText.caption)),
                  Text('~${a.waitMinutes} min', style: OasisText.label),
                ],
              ),
              const SizedBox(height: 6),
              _PointsRow(points: LoyaltyRules.pointsFor(total)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isHenna ? 'AED 50 per hand. After paying, your name appears at the henna corner and you’re called in turn.' : 'After paying, your name appears on the station screen. Staff call you when an animal is free. If you’re not there within 10 minutes, staff may skip you.',
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 14),
        Builder(
          builder: (buttonContext) => OasisButton(
            label: 'Add to order · ${Money.format(total)}',
            onPressed: () {
              ref.read(cartProvider.notifier).addActivity(a, option, quantity: _qty);
              flyToCart(context, globalCenterOf(buttonContext));
              Navigator.of(context).pop();
              showOasisToast(
                context,
                title: 'Added to your order',
                message: '${a.name} · +${LoyaltyRules.pointsFor(total)} pts when you order',
                icon: Icons.add_rounded,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.selected, required this.onTap});

  final ActivityOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '${option.minutes} minutes, ${Money.format(option.priceFils)}',
        child: PopOnChange(
          trigger: selected,
          scale: selected ? 1.06 : 1,
          child: GlassBox(
            style: selected ? GlassStyle.ink : GlassStyle.card,
            radius: 16,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(
                  '${option.minutes} min',
                  style: OasisText.title.copyWith(fontSize: 15, color: selected ? OasisColors.onInk : OasisColors.ink),
                ),
                Text(
                  Money.format(option.priceFils),
                  style: OasisText.caption.copyWith(color: selected ? OasisColors.goldLight : OasisColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
