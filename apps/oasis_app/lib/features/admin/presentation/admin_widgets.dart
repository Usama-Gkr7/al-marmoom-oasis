import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../data/photo_shrink.dart';
import '../../staff/presentation/staff_widgets.dart';

final _pendingKeys = <String, String>{};

/// The idempotency key for one money action ([what] names it: kind, user and amount). The same
/// action keeps its key until it succeeds, so a retry after a lost answer never adds or refunds twice.
String adminKey(String what) => _pendingKeys[what] ??= 'admin-$what-${DateTime.now().microsecondsSinceEpoch}';

/// Forgets the key once the action went through; the next one of the same amount is new money.
void adminKeyDone(String what) => _pendingKeys.remove(what);

/// What the role is called on screen.
String roleLabel(UserType t) => switch (t) {
  UserType.guest => 'Guest',
  UserType.staff => 'Staff',
  UserType.kitchen => 'Kitchen',
  UserType.admin => 'Admin',
};

/// A label and a value on one line, for totals and details.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.strong = false, this.color});
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(label, style: strong ? OasisText.title : OasisText.caption.copyWith(fontSize: 14))),
        const SizedBox(width: OasisSpace.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: OasisText.title.copyWith(fontSize: strong ? 16 : 14, color: color),
          ),
        ),
      ],
    ),
  );
}

/// Runs an admin action with a busy flag, then a toast; failures show their message.
Future<bool> runAdminAction(BuildContext context, Future<void> Function() action, {required String done}) async {
  try {
    await action();
    if (context.mounted) showOasisToast(context, title: done);
    return true;
  } on AppFailure catch (e) {
    if (context.mounted) showFailure(context, e);
    return false;
  }
}

/// Lets the admin pick a photo (JPEG, PNG or WebP, phone photos included), shrinks it for the menu
/// and uploads it; null when cancelled.
Future<String?> pickAndUploadPhoto(BuildContext context, WidgetRef ref) async {
  // Read before the picker opens: the screen may be gone by the time it closes.
  final admin = ref.read(adminRepositoryProvider);
  try {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (file == null) return null;
    // Checked before reading, so a huge file is never loaded.
    checkAdminPhoto(file.name, 0);
    if ((await file.length() ?? 0) > photoPickMaxBytes) {
      throw const ValidationFailure('This photo is over 25 MB. Pick a smaller one.');
    }
    final small = shrinkPhoto(await file.readAsBytes());
    return await admin.uploadPhoto(bytes: small.bytes, fileName: small.fileName);
  } on AppFailure catch (e) {
    if (context.mounted) showFailure(context, e);
    return null;
  } on Exception {
    // The picker itself failed (a platform error): say so instead of spinning.
    if (context.mounted) showFailure(context, const UnknownFailure('The photo could not be opened. Try another one.'));
    return null;
  }
}

/// Asks an admin for an amount in AED (and a reason when [askReason]); null when they back out.
/// [wholeDirhams] refuses fils, as cash is counted in notes.
Future<({int fils, String reason})?> showAmountSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool askReason = false,
  bool wholeDirhams = false,
  int? maxFils,
  bool plainNumber = false,
  String? valueLabel,
  String? reasonHint,
  bool hold = false,
}) => showModalBottomSheet<({int fils, String reason})>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: OasisColors.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(OasisRadius.hero))),
  builder: (_) => _AmountSheet(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    askReason: askReason,
    wholeDirhams: wholeDirhams || plainNumber,
    maxFils: maxFils,
    plainNumber: plainNumber,
    valueLabel: valueLabel,
    reasonHint: reasonHint,
    hold: hold,
  ),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.askReason,
    required this.wholeDirhams,
    this.maxFils,
    this.plainNumber = false,
    this.valueLabel,
    this.reasonHint,
    this.hold = false,
  });
  final String title;
  final String message;
  final String confirmLabel;
  final bool askReason;
  final bool wholeDirhams;
  final int? maxFils;

  /// Minutes, days or a count instead of AED: the answer's `fils` is then the number × 100.
  final bool plainNumber;
  final String? valueLabel;
  final String? reasonHint;

  /// Held, not tapped: for money going out, such as a refund.
  final bool hold;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  String? _amountError;
  String? _reasonError;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final fils = Money.parse(_amount.text);
    final reason = _reason.text.trim();
    setState(() {
      _amountError = switch (fils) {
        null when widget.plainNumber => 'Enter a whole number',
        null || 0 when !widget.plainNumber => 'Enter an amount in AED',
        final f? when widget.plainNumber && f % 100 != 0 => 'Enter a whole number',
        final f? when widget.wholeDirhams && f % 100 != 0 => 'Cash is in whole dirhams',
        final f? when widget.maxFils != null && f > widget.maxFils! =>
          'At most ${widget.plainNumber ? Money.group(widget.maxFils! ~/ 100) : Money.format(widget.maxFils!)}',
        _ => null,
      };
      _reasonError = widget.askReason && reason.isEmpty ? 'Say why, for the records' : null;
    });
    if (_amountError == null && _reasonError == null && fils != null) {
      Navigator.of(context).pop((fils: fils, reason: reason));
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      OasisSpace.xl,
      OasisSpace.xl,
      OasisSpace.xl,
      OasisSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: OasisText.heading.copyWith(fontSize: 22)),
        const SizedBox(height: OasisSpace.xs),
        Text(widget.message, style: OasisText.caption),
        const SizedBox(height: OasisSpace.lg),
        OasisTextField(
          label: widget.valueLabel ?? (widget.plainNumber ? 'Value' : 'Amount'),
          controller: _amount,
          prefixText: widget.plainNumber ? null : 'AED ',
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _amountError,
          onSubmitted: (_) => _submit(),
        ),
        if (widget.askReason) ...[
          const SizedBox(height: OasisSpace.md),
          OasisTextField(
            label: 'Reason',
            controller: _reason,
            hint: widget.reasonHint ?? 'For example: leaving, unused balance',
            errorText: _reasonError,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
          ),
        ],
        const SizedBox(height: OasisSpace.lg),
        if (widget.hold)
          HoldToConfirm(label: widget.confirmLabel, onConfirmed: _submit)
        else
          OasisButton(label: widget.confirmLabel, onPressed: _submit),
        const SizedBox(height: OasisSpace.sm),
        OasisButton(label: 'Back', style: OasisButtonStyle.ghost, onPressed: () => Navigator.of(context).pop()),
      ],
    ),
  );
}
