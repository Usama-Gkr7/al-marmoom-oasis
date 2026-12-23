import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/admin.dart';
import '../../../core/widgets/page.dart';
import '../../staff/presentation/staff_widgets.dart';
import 'admin_widgets.dart';

/// Everyone who signed up: search by name, email or mobile, then open one to change their role or
/// see their wallet.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  String _query = '';
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _changed(String v) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () => setState(() => _query = v.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersProvider(_query));
    final list = users.value ?? const <AdminUser>[];
    return OasisPage(
      maxWidth: OasisLayout.maxContent,
      children: [
        const StaffHeader(eyebrow: 'Guests, staff and kitchen', title: 'Users'),
        OasisTextField(
          label: 'Find a user',
          showLabel: false,
          controller: _search,
          hint: 'Name, email or mobile',
          icon: Icons.search_rounded,
          onChanged: _changed,
          onSubmitted: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: OasisSpace.md),
        if (users.isLoading && users.value == null && !users.hasError) const LoadingView(),
        if (users.hasError)
          ErrorView(message: failureMessage(users.error!), onRetry: () => ref.invalidate(adminUsersProvider(_query))),
        if (users.hasValue && list.isEmpty)
          EmptyState(
            icon: Icons.person_search_outlined,
            title: 'No one found',
            message: _query.isEmpty ? 'No one has signed up yet.' : 'Nobody matches "$_query".',
          ),
        for (final u in list)
          Padding(
            padding: const EdgeInsets.only(bottom: OasisSpace.sm),
            child: GlassCard(
              onTap: () => context.push('/admin/users/${u.id}'),
              semanticLabel: u.displayName,
              padding: const EdgeInsets.all(OasisSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.displayName, style: OasisText.title.copyWith(fontSize: 16)),
                        Text(u.email, style: OasisText.caption),
                        if (u.mobile case final m? when m.isNotEmpty) Text(m, style: OasisText.caption),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusPill(
                        label: roleLabel(u.userType),
                        tone: u.userType == UserType.guest ? StatusTone.neutral : StatusTone.dark,
                      ),
                      if (u.userType == UserType.guest) ...[
                        const SizedBox(height: 4),
                        Text(Money.format(u.balanceFils), style: OasisText.title.copyWith(fontSize: 14)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
