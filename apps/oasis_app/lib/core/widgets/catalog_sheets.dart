import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../providers/cart.dart';
import '../providers/providers.dart';
import 'catalog_image.dart';
import 'fly_to_cart.dart';
import 'photo_hero.dart';

/// Detail view for a dish, ride or henna. The screen behind dims and blurs; on phones the glass
/// sheet springs up from the bottom (`sheetUp`, 0.6 s) and can be swiped down to close, on
/// tablets and desktop it is a centred card that fades in. It is a page route so the tapped
/// photo can fly into the sheet ([PhotoHero]).
class _DetailRoute<T> extends PageRoute<T> {
  _DetailRoute({required this.child, required this.card});

  final Widget child;
  final bool card;

  @override
  bool get opaque => false;
  @override
  bool get barrierDismissible => true;
  @override
  Color get barrierColor => const Color(0x52281E0F);
  @override
  String get barrierLabel => 'Close';
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration => card ? const Duration(milliseconds: 380) : OasisMotion.sheet;
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);
  @override
  ImageFilter? get filter => ImageFilter.blur(sigmaX: 3, sigmaY: 3);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final content = Material(type: MaterialType.transparency, child: child);
    if (card) {
      return SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: OasisLayout.dialog),
            child: content,
          ),
        ),
      );
    }
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: _SwipeToClose(child: content),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (card) {
      final t = CurvedAnimation(parent: animation, curve: OasisMotion.ease);
      return FadeTransition(
        opacity: t,
        child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(t), child: child),
      );
    }
    return SlideTransition(
      position: Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: OasisMotion.spring, reverseCurve: Curves.easeInCubic)),
      child: child,
    );
  }
}

/// Drag the sheet down to close it; let go early and it springs back.
class _SwipeToClose extends StatefulWidget {
  const _SwipeToClose({required this.child});
  final Widget child;

  @override
  State<_SwipeToClose> createState() => _SwipeToCloseState();
}

class _SwipeToCloseState extends State<_SwipeToClose> with SingleTickerProviderStateMixin {
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 350))
    ..addListener(() => setState(() => _dy = _from * (1 - Curves.easeOutBack.transform(_back.value))));
  double _dy = 0;
  double _from = 0;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _release(double velocity) {
    if (_dy > 120 || velocity > 700) {
      Navigator.of(context).maybePop();
    } else if (_dy > 0) {
      _from = _dy;
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The sheet scrolls; pulling down once it is at the top drags the whole sheet instead.
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is OverscrollNotification && n.dragDetails != null && n.overscroll < 0) {
          setState(() => _dy -= n.overscroll);
        } else if (n is ScrollUpdateNotification && n.dragDetails != null && _dy > 0 && (n.scrollDelta ?? 0) > 0) {
          setState(() => _dy = math.max(0, _dy - n.scrollDelta!));
        } else if (n is ScrollEndNotification) {
          _release(n.dragDetails?.primaryVelocity ?? 0);
        }
        return false;
      },
      child: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _dy = math.max(0, _dy + d.delta.dy)),
        onVerticalDragEnd: (d) => _release(d.primaryVelocity ?? 0),
        child: Transform.translate(offset: Offset(0, _dy), child: widget.child),
      ),
    );
  }
}

Future<void> _showSheet(BuildContext context, Widget child) => Navigator.of(
  context,
  rootNavigator: true,
).push(_DetailRoute<void>(child: child, card: OasisLayout.isWide(context)));

/// Opens the dish detail sheet. [heroTag] lets the tapped photo fly into it.
Future<void> showItemSheet(BuildContext context, MenuItem item, {required bool soldOut, Object? heroTag}) =>
    _showSheet(context, _ItemSheet(item: item, soldOut: soldOut, heroTag: heroTag));

/// Opens the ride, tour or henna sheet. [heroTag] lets the tapped photo fly into it.
Future<void> showActivitySheet(BuildContext context, Activity activity, {Object? heroTag}) =>
    _showSheet(context, _ActivitySheet(activity: activity, heroTag: heroTag));

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.art, this.photo, required this.tag, required this.children, this.heroTag});

  final Object? heroTag;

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
          // Clamping, so a pull at the top reaches the swipe-to-close handler on iOS too.
          physics: const ClampingScrollPhysics(),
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
                child: SizedBox(
                  height: 260,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PhotoHero(
                        tag: heroTag,
                        radius: 24,
                        child: KenBurns(
                          period: const Duration(seconds: 10),
                          child: CatalogImage(art: art, photo: photo),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: OasisColors.surface.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(OasisRadius.pill),
                          ),
                          child: Text(tag, style: OasisText.micro.copyWith(letterSpacing: 0)),
                        ),
                      ),
                    ],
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
      Expanded(child: Text('Points you’ll earn', style: OasisText.caption)),
      const SizedBox(width: 8),
      PointsBadge(points: points),
    ],
  );
}

class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.item, required this.soldOut, this.heroTag});
  final Object? heroTag;
  final MenuItem item;
  final bool soldOut;

  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  int _qty = 1;

  /// The guest's pick from the dish's choices, sent to the kitchen with the line.
  String? _note;

  /// Ids of suggested drinks and bites to add alongside, each once.
  final _extras = <String>{};

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final sold = ref.watch(soldOutProvider).value ?? const <String>{};
    // A main or side suggests a few drinks, then bites, to complete the meal, at their normal prices.
    final menu = ref.watch(menuProvider).value ?? const <MenuItem>[];
    bool offered(MenuItem m, MenuCategory c) => m.category == c && m.id != item.id && !sold.contains(m.id);
    final suggestions = item.category == MenuCategory.mains || item.category == MenuCategory.sides
        ? [
            ...menu.where((m) => offered(m, MenuCategory.drinks)),
            ...menu.where((m) => offered(m, MenuCategory.bites)),
          ].take(3).toList()
        : const <MenuItem>[];
    final extras = suggestions.where((m) => _extras.contains(m.id)).toList();
    final total = item.priceFils * _qty + extras.fold<int>(0, (sum, m) => sum + m.priceFils);
    return _SheetFrame(
      heroTag: widget.heroTag,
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
        if (item.choices.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Your choice', style: OasisText.title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in item.choices)
                OasisChip(label: c, selected: _note == c, onTap: () => setState(() => _note = _note == c ? null : c)),
            ],
          ),
        ],
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Complete the meal', style: OasisText.title),
          const SizedBox(height: 4),
          for (final m in suggestions)
            _ExtraRow(
              item: m,
              selected: _extras.contains(m.id),
              onTap: () => setState(() => _extras.contains(m.id) ? _extras.remove(m.id) : _extras.add(m.id)),
            ),
        ],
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
        _AddButton(
          label: widget.soldOut ? 'Sold out right now' : 'Add to order · ${Money.format(total)}',
          thumb: CatalogImage(art: item.art, photo: item.photo),
          onAdd: widget.soldOut
              ? null
              : () {
                  final cart = ref.read(cartProvider.notifier);
                  cart.addItem(item, quantity: _qty, note: _note);
                  for (final m in extras) {
                    cart.addItem(m);
                  }
                },
          onDone: () {
            Navigator.of(context).pop();
            showOasisToast(
              context,
              title: 'Added to your order',
              message:
                  '${[item.name, ...extras.map((m) => m.name)].join(', ')} · +${LoyaltyRules.pointsFor(total)} points when you order',
              icon: Icons.add_rounded,
            );
          },
        ),
      ],
    );
  }
}

/// A suggested drink or bite with a tick box, its photo and price.
class _ExtraRow extends StatelessWidget {
  const _ExtraRow({required this.item, required this.selected, required this.onTap});
  final MenuItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      label: 'Add ${item.name}, ${Money.format(item.priceFils)}',
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.98,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(OasisRadius.small),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: CatalogImage(art: item.art, photo: item.photo),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: OasisText.title.copyWith(fontSize: 14)),
                      Text('+ ${Money.format(item.priceFils)}', style: OasisText.caption.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: OasisMotion.press,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: selected ? OasisColors.black : null,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: selected ? OasisColors.goldMid : OasisColors.muted, width: 1.5),
                  ),
                  child: selected ? const BrandIcon(Icons.check_rounded, size: 16, color: OasisColors.goldLight) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet({required this.activity, this.heroTag});
  final Object? heroTag;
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
      heroTag: widget.heroTag,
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
        _AddButton(
          label: 'Add to order · ${Money.format(total)}',
          thumb: CatalogImage(art: a.art, photo: a.photo),
          onAdd: () => ref.read(cartProvider.notifier).addActivity(a, option, quantity: _qty),
          onDone: () {
            Navigator.of(context).pop();
            showOasisToast(
              context,
              title: 'Added to your order',
              message: '${a.name} · +${LoyaltyRules.pointsFor(total)} points when you order',
              icon: Icons.add_rounded,
            );
          },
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

/// "Add to order" that turns into a gold "Added" check for a beat, then sends the plate flying
/// into the cart and calls [onDone] (close the sheet, show the toast).
class _AddButton extends StatefulWidget {
  const _AddButton({required this.label, required this.thumb, required this.onAdd, required this.onDone});

  final String label;
  final Widget thumb;

  /// Puts the item in the cart; null disables the button (sold out).
  final VoidCallback? onAdd;
  final VoidCallback onDone;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _added = false;

  Future<void> _press() async {
    widget.onAdd?.call();
    setState(() => _added = true);
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!reduce) await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    flyToCart(context, globalCenterOf(context), thumb: widget.thumb);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: OasisMotion.spring,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: child),
      ),
      child: _added
          ? OasisButton(
              key: const ValueKey('added'),
              label: 'Added to order',
              icon: Icons.check_rounded,
              style: OasisButtonStyle.gold,
              onPressed: () {},
            )
          : OasisButton(
              key: const ValueKey('add'),
              label: widget.label,
              onPressed: widget.onAdd == null ? null : _press,
            ),
    );
  }
}
