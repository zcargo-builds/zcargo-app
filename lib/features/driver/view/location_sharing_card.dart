import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../cubit/location_sharing_cubit.dart';

/// بطاقة مشاركة موقع السائق داخل تفاصيل الرحلة.
/// تظهر طالما الرحلة غير منتهية، وتوقف الإرسال تلقائياً عند وصولها لحالة نهائية.
class LocationSharingCard extends StatefulWidget {
  const LocationSharingCard({required this.tripId, required this.active, super.key});

  final String tripId;
  final bool active;

  @override
  State<LocationSharingCard> createState() => _LocationSharingCardState();
}

class _LocationSharingCardState extends State<LocationSharingCard> {
  late final LocationSharingCubit _cubit = locator<LocationSharingCubit>();

  @override
  void didUpdateWidget(LocationSharingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active && _cubit.state.isRunning) _cubit.stop();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationSharingCubit, LocationSharingState>(
      bloc: _cubit,
      builder: (context, state) {
        return switch (state.status) {
          LocationSharingStatus.off => _Prompt(
              text: 'فعّل مشاركة موقعك ليتابع العميل الشحنة لحظة بلحظة.',
              button: 'تفعيل مشاركة الموقع',
              onPressed: widget.active ? () => _cubit.startInBackground(widget.tripId) : null,
            ),
          LocationSharingStatus.asking => const Row(
              children: [
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: Tokens.s3),
                Expanded(child: Text('جاري طلب إذن الموقع…')),
              ],
            ),
          LocationSharingStatus.running => Row(
              children: [
                const Icon(Icons.my_location, color: Tokens.success, size: 20),
                const SizedBox(width: Tokens.s3),
                Expanded(
                  child: Text(
                    state.lastSentAt == null
                        ? 'مشاركة الموقع تعمل…'
                        : 'يتم مشاركة موقعك • آخر إرسال ${_fmt(state.lastSentAt!)} (${state.sentCount})',
                    style: Tokens.body,
                  ),
                ),
                TextButton(onPressed: _cubit.stop, child: const Text('إيقاف')),
              ],
            ),
          LocationSharingStatus.denied => _Prompt(
              text: 'إذن الموقع مرفوض. بدونه لن يظهر تتبع الشحنة للعميل.',
              button: 'إعادة المحاولة',
              onPressed: () => _cubit.startInBackground(widget.tripId),
            ),
          LocationSharingStatus.deniedForever => _Prompt(
              text: 'الإذن مرفوض نهائياً. فعّله من إعدادات التطبيق.',
              button: 'فتح الإعدادات',
              onPressed: _cubit.openSettings,
            ),
          LocationSharingStatus.serviceDisabled => Text(
              'خدمة الموقع مغلقة على الجهاز. فعّلها من إعدادات الجهاز ثم أعد المحاولة.',
              style: Tokens.body.copyWith(color: Tokens.danger),
            ),
        };
      },
    );
  }

  static String _fmt(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.text, required this.button, required this.onPressed});

  final String text;
  final String button;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: Tokens.body),
        const SizedBox(height: Tokens.s3),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: onPressed, child: Text(button)),
        ),
      ],
    );
  }
}
