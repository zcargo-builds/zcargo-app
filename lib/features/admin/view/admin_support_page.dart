import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_support_cubit.dart';
import '../data/admin_repository.dart';
import '../model/support_ticket.dart';
import 'admin_scope.dart';

/// الدعم: صندوق تذاكر واحد للعميل والسواق، والمشغّل يرد ويقفل.
class AdminSupportPage extends StatelessWidget {
  const AdminSupportPage({this.repository, super.key});

  /// يُمرَّر من اللوحة لأن الشاشة تُفتح كمسار جديد فوق الـNavigator.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminSupportCubit>(
      create: (_) => AdminSupportCubit(repository ?? AdminScope.of(context))..load(),
      child: const _SupportView(),
    );
  }
}

class _SupportView extends StatelessWidget {
  const _SupportView();

  static const _filters = <({String code, String label})>[
    (code: 'all', label: 'الكل'),
    (code: 'open', label: 'مفتوحة'),
    (code: 'answered', label: 'تم الرد'),
    (code: 'closed', label: 'مقفولة'),
  ];

  Future<void> _open(BuildContext context, AdminTicket ticket) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.rXl)),
      ),
      builder: (_) => BlocProvider<AdminSupportCubit>.value(
        value: context.read<AdminSupportCubit>(),
        child: _TicketSheet(ticket: ticket),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(
        backgroundColor: Tokens.canvas,
        title: const Text('الدعم'),
        centerTitle: false,
      ),
      body: BlocBuilder<AdminSupportCubit, AdminSupportState>(
        builder: (context, state) {
          if (state.loading && state.tickets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.tickets.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(Tokens.s4),
              child: ZcStateStrip(
                title: 'تعذر تحميل التذاكر',
                message: 'الخادم رفض الطلب (${state.error!.code}).',
                icon: Icons.lock_outline,
                tone: IconTone.danger,
              ),
            );
          }
          final rows = state.visible;
          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                  children: [
                    for (final f in _filters)
                      Padding(
                        padding: const EdgeInsets.only(left: Tokens.s2),
                        child: ChoiceChip(
                          label: Text(
                            f.code == 'open' && state.openCount > 0 ? '${f.label} (${state.openCount})' : f.label,
                            style: Tokens.caption,
                          ),
                          selected: state.filter == f.code,
                          onSelected: (_) => context.read<AdminSupportCubit>().setFilter(f.code),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: rows.isEmpty
                    ? const EmptyState(
                        icon: Icons.support_agent_outlined,
                        title: 'مفيش تذاكر هنا',
                        subtitle: 'تذاكر العملاء ومشاكل السواقين بتظهر هنا أول ما تيجي.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s6),
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
                        itemBuilder: (context, i) {
                          final t = rows[i];
                          return GestureDetector(
                            onTap: () => _open(context, t),
                            child: Container(
                              padding: Tokens.cardPadding,
                              decoration: BoxDecoration(
                                color: Tokens.surface,
                                borderRadius: BorderRadius.circular(Tokens.rLg),
                                border: Border.all(color: Tokens.line),
                              ),
                              child: Row(
                                children: [
                                  ZcIconTile(
                                    icon: t.isOpen ? Icons.mark_email_unread_outlined : Icons.mark_email_read_outlined,
                                    tone: t.isOpen ? IconTone.warning : IconTone.neutral,
                                  ),
                                  const SizedBox(width: Tokens.s3),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(t.subject, style: Tokens.h3, overflow: TextOverflow.ellipsis),
                                        Text(
                                          [
                                            if (t.requesterName != null) t.requesterName!,
                                            if (t.companyName != null) t.companyName!,
                                            ticketStatusLabelOf(context, t.status),
                                          ].join(' · '),
                                          style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_left, color: Tokens.inkFaint),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TicketSheet extends StatelessWidget {
  const _TicketSheet({required this.ticket});

  final AdminTicket ticket;

  Future<void> _move(BuildContext context, String status, String okLabel) async {
    final error = await context.read<AdminSupportCubit>().setStatus(ticket, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error == null ? okLabel : 'تعذر تنفيذ الطلب (${error.code})'),
    ));
    if (error == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ticket.subject, style: Tokens.h2),
            Text(
              [
                if (ticket.requesterName != null) ticket.requesterName!,
                if (ticket.companyName != null) ticket.companyName!,
                ticketStatusLabelOf(context, ticket.status),
              ].join(' · '),
              style: Tokens.caption.copyWith(color: Tokens.inkSoft),
            ),
            const SizedBox(height: Tokens.s3),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Tokens.s3),
              decoration: BoxDecoration(
                color: Tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(Tokens.rMd),
              ),
              child: Text(ticket.body, style: Tokens.body),
            ),
            const SizedBox(height: Tokens.s4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: ticket.status == 'open' ? null : () => _move(context, 'open', 'رجعت مفتوحة'),
                    child: const Text('إعادة فتح'),
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: FilledButton(
                    onPressed: ticket.status == 'answered' ? null : () => _move(context, 'answered', 'اتسجل الرد'),
                    child: const Text('تم الرد'),
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: TextButton(
                    onPressed: ticket.status == 'closed' ? null : () => _move(context, 'closed', 'اتقفلت'),
                    child: const Text('قفل'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
