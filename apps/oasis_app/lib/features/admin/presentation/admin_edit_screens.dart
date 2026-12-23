import 'package:flutter/services.dart';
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

/// A short id for a new dish from its name: "Lamb Ouzi" → "lamb-ouzi" (what the server accepts).
String dishIdFor(String name, Set<String> taken) {
  final base = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final b = base.isEmpty ? 'dish' : base;
  final stem = b.length > 34 ? b.substring(0, 34) : b;
  var id = stem;
  for (var n = 2; taken.contains(id); n++) {
    id = '$stem-$n';
  }
  return id;
}

/// The photo with a button to change it.
class _PhotoField extends ConsumerStatefulWidget {
  const _PhotoField({required this.art, required this.photo, required this.onChanged});
  final String art;
  final String? photo;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<_PhotoField> createState() => _PhotoFieldState();
}

class _PhotoFieldState extends ConsumerState<_PhotoField> {
  bool _busy = false;

  Future<void> _pick() async {
    setState(() => _busy = true);
    final url = await pickAndUploadPhoto(context, ref);
    if (!mounted) return;
    setState(() => _busy = false);
    if (url != null) widget.onChanged(url);
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(OasisRadius.card),
        child: SizedBox(
          width: 96,
          height: 96,
          child: CatalogImage(art: widget.art, photo: widget.photo),
        ),
      ),
      const SizedBox(width: OasisSpace.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OasisButton(label: 'Change photo', style: OasisButtonStyle.ghost, loading: _busy, onPressed: _pick),
            const SizedBox(height: 4),
            Text('JPEG, PNG or WebP, up to 2 MB', style: OasisText.caption),
          ],
        ),
      ),
    ],
  );
}

/// Edit a dish, or add one when [dishId] is "new".
class AdminDishScreen extends ConsumerWidget {
  const AdminDishScreen({super.key, required this.dishId});
  final String dishId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dishes = ref.watch(adminDishesProvider);
    final list = dishes.value;
    if (list == null) {
      return OasisPage(
        title: 'Dish',
        showBack: true,
        children: [
          if (dishes.hasError)
            ErrorView(message: failureMessage(dishes.error!), onRetry: () => ref.invalidate(adminDishesProvider))
          else
            const LoadingView(),
        ],
      );
    }
    final dish = list.where((d) => d.item.id == dishId).firstOrNull;
    if (dish == null && dishId != 'new') {
      return const OasisPage(
        title: 'Dish',
        showBack: true,
        children: [
          EmptyState(icon: Icons.search_off_rounded, title: 'Dish not found', message: 'It may have been removed.'),
        ],
      );
    }
    return _DishForm(dish: dish, all: list);
  }
}

class _DishForm extends ConsumerStatefulWidget {
  const _DishForm({required this.dish, required this.all});
  final AdminDish? dish;
  final List<AdminDish> all;

  @override
  ConsumerState<_DishForm> createState() => _DishFormState();
}

class _DishFormState extends ConsumerState<_DishForm> {
  late final MenuItem? _old = widget.dish?.item;
  late final _name = TextEditingController(text: _old?.name ?? '');
  late final _description = TextEditingController(text: _old?.description ?? '');
  late final _price = TextEditingController(text: _old == null ? '' : Money.plain(_old.priceFils));
  late MenuCategory _category = _old?.category ?? MenuCategory.mains;
  late String? _photo = _old?.photo;
  late bool _active = widget.dish?.active ?? true;
  late bool _soldOut = widget.dish?.soldOut ?? false;
  String? _nameError;
  String? _priceError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  // A new dish shows its category's picture until a photo is added.
  String get _art => _old?.art ?? widget.all.where((d) => d.item.category == _category).firstOrNull?.item.art ?? 'meal';

  Future<void> _save() async {
    final name = _name.text.trim();
    final fils = Money.parse(_price.text);
    setState(() {
      _nameError = name.isEmpty ? 'Give the dish a name' : null;
      _priceError = fils == null ? 'Enter the price in AED, like 25 or 12.50' : null;
    });
    if (_nameError != null || _priceError != null) return;
    final old = _old;
    final item = MenuItem(
      id: old?.id ?? dishIdFor(name, {for (final d in widget.all) d.item.id}),
      name: name,
      priceFils: fils!,
      category: _category,
      description: _description.text.trim(),
      art: _art,
      photo: _photo,
      unitLabel: old?.unitLabel,
      tags: old?.tags ?? const [],
      choices: old?.choices ?? const [],
    );
    setState(() => _busy = true);
    final ok = await runAdminAction(
      context,
      () => ref
          .read(adminRepositoryProvider)
          .saveDish(
            AdminDish(
              item: item,
              active: _active,
              soldOut: _soldOut,
              sortOrder: widget.dish?.sortOrder ?? widget.all.length,
            ),
          ),
      done: '${item.name} saved',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(adminDishesProvider);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) => OasisPage(
    title: _old == null ? 'New dish' : 'Edit dish',
    showBack: true,
    children: [
      _PhotoField(art: _art, photo: _photo, onChanged: (url) => setState(() => _photo = url)),
      const SizedBox(height: OasisSpace.lg),
      OasisTextField(
        label: 'Name',
        controller: _name,
        errorText: _nameError,
        textCapitalization: TextCapitalization.words,
        inputFormatters: [LengthLimitingTextInputFormatter(80)],
      ),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Price',
        controller: _price,
        prefixText: 'AED ',
        errorText: _priceError,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      const SizedBox(height: 4),
      Text('Including 5% VAT', style: OasisText.caption),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Description',
        controller: _description,
        inputFormatters: [LengthLimitingTextInputFormatter(400)],
      ),
      const SizedBox(height: OasisSpace.md),
      Text('Category', style: OasisText.label),
      const SizedBox(height: OasisSpace.sm),
      Wrap(
        spacing: OasisSpace.sm,
        runSpacing: OasisSpace.sm,
        children: [
          for (final c in MenuCategory.values)
            OasisChip(label: c.label, selected: c == _category, onTap: () => setState(() => _category = c)),
        ],
      ),
      const SizedBox(height: OasisSpace.md),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('On the menu', style: OasisText.body),
        subtitle: Text('Off hides it from guests and staff', style: OasisText.caption),
        value: _active,
        onChanged: (v) => setState(() => _active = v),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Sold out', style: OasisText.body),
        subtitle: Text('Shown greyed; cannot be ordered', style: OasisText.caption),
        value: _soldOut,
        onChanged: (v) => setState(() => _soldOut = v),
      ),
      const SizedBox(height: OasisSpace.lg),
      OasisButton(label: _old == null ? 'Add the dish' : 'Save', loading: _busy, onPressed: _save),
    ],
  );
}

/// Edit a carousel offer, or add one when [offerId] is "new".
class AdminOfferScreen extends ConsumerWidget {
  const AdminOfferScreen({super.key, required this.offerId});
  final String offerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(adminPromosProvider);
    final list = promos.value;
    if (list == null) {
      return OasisPage(
        title: 'Offer',
        showBack: true,
        children: [
          if (promos.hasError)
            ErrorView(message: failureMessage(promos.error!), onRetry: () => ref.invalidate(adminPromosProvider))
          else
            const LoadingView(),
        ],
      );
    }
    final offer = list.where((p) => '${p.id}' == offerId).firstOrNull;
    if (offer == null && offerId != 'new') {
      return const OasisPage(
        title: 'Offer',
        showBack: true,
        children: [
          EmptyState(icon: Icons.search_off_rounded, title: 'Offer not found', message: 'It may have been removed.'),
        ],
      );
    }
    return _OfferForm(offer: offer, count: list.length);
  }
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({required this.offer, required this.count});
  final AdminPromo? offer;
  final int count;

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  late final Promo? _old = widget.offer?.promo;
  late final _tag = TextEditingController(text: _old?.tag ?? '');
  late final _title = TextEditingController(text: _old?.title ?? '');
  late final _subtitle = TextEditingController(text: _old?.subtitle ?? '');
  late final _cta = TextEditingController(text: _old?.cta ?? '');
  late String? _photo = _old?.photo;
  late bool _active = widget.offer?.active ?? true;
  String? _titleError;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_tag, _title, _subtitle, _cta]) {
      c.dispose();
    }
    super.dispose();
  }

  AdminRepository get _admin => ref.read(adminRepositoryProvider);

  Future<void> _save() async {
    final title = _title.text.trim();
    setState(() => _titleError = title.isEmpty ? 'Give the offer a title' : null);
    if (_titleError != null) return;
    final old = _old;
    final promo = Promo(
      tag: _tag.text.trim(),
      title: title,
      subtitle: _subtitle.text.trim(),
      cta: _cta.text.trim(),
      art: old?.art ?? 'meal_gold',
      photo: _photo,
      // A new offer tells guests about it; offers that open a dish keep their link.
      action: old?.action ?? PromoAction.notify,
      targetId: old?.targetId,
    );
    setState(() => _busy = true);
    final ok = await runAdminAction(
      context,
      () => _admin.savePromo(
        AdminPromo(
          id: widget.offer?.id,
          promo: promo,
          active: _active,
          sortOrder: widget.offer?.sortOrder ?? widget.count,
        ),
      ),
      done: 'Offer saved',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(adminPromosProvider);
      context.pop();
    }
  }

  Future<void> _delete() async {
    final id = widget.offer?.id;
    if (id == null) return;
    final yes = await showOasisConfirm(
      context,
      title: 'Remove this offer?',
      message: 'It leaves the Home carousel for everyone. To bring it back later, hide it instead.',
      confirmLabel: 'Remove',
      cancelLabel: 'Keep it',
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (!yes || !mounted) return;
    if (await runAdminAction(context, () => _admin.deletePromo(id), done: 'Offer removed') && mounted) {
      ref.invalidate(adminPromosProvider);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) => OasisPage(
    title: _old == null ? 'New offer' : 'Edit offer',
    showBack: true,
    children: [
      _PhotoField(art: _old?.art ?? 'meal_gold', photo: _photo, onChanged: (url) => setState(() => _photo = url)),
      const SizedBox(height: OasisSpace.lg),
      OasisTextField(
        label: 'Tag',
        controller: _tag,
        hint: 'For example: This weekend',
        inputFormatters: [LengthLimitingTextInputFormatter(40)],
      ),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Title',
        controller: _title,
        errorText: _titleError,
        inputFormatters: [LengthLimitingTextInputFormatter(80)],
      ),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Subtitle',
        controller: _subtitle,
        inputFormatters: [LengthLimitingTextInputFormatter(140)],
      ),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Button text',
        controller: _cta,
        hint: 'For example: Order now',
        inputFormatters: [LengthLimitingTextInputFormatter(30)],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Shown on Home', style: OasisText.body),
        value: _active,
        onChanged: (v) => setState(() => _active = v),
      ),
      const SizedBox(height: OasisSpace.lg),
      OasisButton(label: _old == null ? 'Add the offer' : 'Save', loading: _busy, onPressed: _save),
      if (widget.offer != null) ...[
        const SizedBox(height: OasisSpace.sm),
        OasisButton(label: 'Remove the offer', style: OasisButtonStyle.ghost, onPressed: _delete),
      ],
    ],
  );
}
