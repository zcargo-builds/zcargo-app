import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/state_strip.dart';
import '../cubit/admin_partners_cubit.dart';
import '../data/admin_repository.dart';
import '../model/partner_application.dart';
import 'admin_partner_details_page.dart';
import 'admin_reason_dialog.dart';

/// طابور موافقة طلبات الشراكة (السواق): موافقة تفعّل الحساب، ورفض بحفظ السبب.
class AdminPartnersPage extends StatelessWidget {
  const AdminPartnersPage({super.key, required this.repository});

  final AdminRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminPartnersCubit>(
      create: (_) => AdminPartnersCubit(repository)..load(),
      child: const _AdminPartnersView(),
    );
  }
}

class _AdminPartnersView extends StatelessWidget {
  const _AdminPartnersView();

  static const List<(String, String)> _filters = <(String, String)>[
    ('pending', 'قيد المراجعة'),
    ('approved', 'مقبول'),
    ('rejected', 'مرفوض'),
  ];

  Future<void> _openDetails(BuildContext context, PartnerApplication app) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminPartnerDetailsPage(
          repository: context.read<AdminPartnersCubit>().repository,
          applicationId: app.id,
        ),
      ),
    );
    if (changed == true && context.mounted) {
      await context.read<AdminPartnersCubit>().load();
    }
  }

  Future<void> _reject(BuildContext context, PartnerApplication app) async {
    final reason = await askAdminReason(
      context,
      title: 'رفض طلب ${app.fullName ?? 'شريك'}',
      actionLabel: 'رفض الطلب',
    );
    if (reason == null || !context.mounted) return;
    await context.read<AdminPartnersCubit>().reject(app, reason);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(
        backgroundColor: Tokens.canvas,
        elevation: 0,
        title: Text('طلبات الشراكة', style: Tokens.h2),
      ),
      body: BlocBuilder<AdminPartnersCubit, AdminPartnersState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<AdminPartnersCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(Tokens.s4),
              children: [
                Wrap(
                  spacing: Tokens.s2,
                  children: _filters
                      .map((f) => ChoiceChip(
                            label: Text(f.$2),
                            selected: state.status == f.$1,
                            onSelected: (_) => context.read<AdminPartnersCubit>().load(status: f.$1),
                          ))
                      .toList(),
                ),
                if (state.done != null) ...[
                  const SizedBox(height: Tokens.s3),
                  ZcStateStrip(
                    title: 'آخر قرار',
                    message: state.done!,
                    icon: Icons.check_circle_outline,
                    tone: IconTone.success,
                  ),
                ],
                if (state.error != null) ...[
                  const SizedBox(height: Tokens.s3),
                  ZcStateStrip(
                    title: 'تعذر التحميل',
                    message: state.error!.message,
                    icon: Icons.error_outline,
                    tone: IconTone.danger,
                  ),
                ],
                const SizedBox(height: Tokens.s3),
                if (state.loading && state.applications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(Tokens.s6),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.applications.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Tokens.s8),
                    child: Column(
                      children: [
                        const ZcIconTile(icon: Icons.inbox_outlined, tone: IconTone.neutral),
                        const SizedBox(height: Tokens.s3),
                        Text('مفيش طلبات في الحالة دي', style: Tokens.body.copyWith(color: Tokens.inkSoft)),
                      ],
                    ),
                  )
                else
                  ...state.applications.map((app) => Padding(
                        padding: const EdgeInsets.only(bottom: Tokens.s3),
                        child: _ApplicationCard(
                          app: app,
                          busy: state.busyId == app.id,
                          onDetails: () => _openDetails(context, app),
                          onApprove: app.isPending
                              ? () => context.read<AdminPartnersCubit>().approve(app)
                              : null,
                          onReject: app.isPending ? () => _reject(context, app) : null,
                        ),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.app, required this.busy, this.onDetails, this.onApprove, this.onReject});

  final PartnerApplication app;
  final bool busy;
  final VoidCallback? onDetails;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (app.phone != null) app.phone!,
      if (app.vehicleType != null) app.vehicleType!,
      if (app.plateNo != null) 'لوحة ${app.plateNo}',
      if (app.licenseNo != null) 'رخصة ${app.licenseNo}',
    ];
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ZcIconTile(icon: Icons.person_outline, tone: IconTone.brand),
              const SizedBox(width: Tokens.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.fullName ?? 'بدون اسم', style: Tokens.h3),
                    if (app.email != null)
                      Text(app.email!, style: Tokens.caption.copyWith(color: Tokens.inkSoft), textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: Tokens.s2),
            Text(details.join(' · '), style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
          ],
          if (app.rejectReason != null && app.rejectReason!.isNotEmpty) ...[
            const SizedBox(height: Tokens.s2),
            Text('سبب الرفض: ${app.rejectReason}', style: Tokens.caption.copyWith(color: Tokens.danger)),
          ],
          const SizedBox(height: Tokens.s3),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onDetails,
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('كل التفاصيل والوثائق'),
            ),
          ),
          if (app.isPending) ...[
            const SizedBox(height: Tokens.s2),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onApprove,
                    child: busy
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('موافقة وتفعيل'),
                  ),
                ),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onReject,
                    child: const Text('رفض'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
