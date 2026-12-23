import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/page.dart';
import 'staff_widgets.dart';

/// Cash tab: find the guest who is handing over cash by name, email or mobile, or scan their My QR.
class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({super.key});

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  final _query = TextEditingController();
  List<GuestMatch>? _results;
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _busy = true);
    try {
      final found = await ref.read(staffRepositoryProvider).findGuests(_query.text);
      if (mounted) setState(() => _results = found);
    } on AppFailure catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return OasisPage(
      children: [
        const StaffHeader(eyebrow: 'Guest hands over cash', title: 'Cash top-up'),
        Align(
          alignment: Alignment.centerRight,
          child: OasisTextAction(label: "Today's top-ups", onPressed: () => context.push('/staff/history')),
        ),
        ActionTile(
          icon: Icons.qr_code_scanner_rounded,
          label: 'Scan My QR',
          dark: true,
          onTap: () => context.push('/staff/scan'),
        ),
        const SizedBox(height: OasisSpace.lg),
        OasisTextField(
          label: 'Search',
          showLabel: false,
          controller: _query,
          hint: 'First name, email or mobile',
          icon: Icons.search_rounded,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
        ),
        const SizedBox(height: OasisSpace.sm),
        OasisButton(label: 'Search', style: OasisButtonStyle.ghost, loading: _busy, onPressed: _search),
        const SizedBox(height: OasisSpace.lg),
        if (results != null && results.isEmpty)
          const EmptyState(
            icon: Icons.person_search_outlined,
            title: 'No guest found',
            message: 'Try the start of their first or last name, their full email, or their mobile number.',
          ),
        for (final g in results ?? const <GuestMatch>[])
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: GuestCard(
              guest: g,
              onTap: () => context.push('/staff/top-up', extra: g),
            ),
          ),
      ],
    );
  }
}
