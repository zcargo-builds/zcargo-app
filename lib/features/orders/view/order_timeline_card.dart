import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/l10n/status_labels.dart';
import '../../../core/theme/tokens.dart';
import '../data/orders_repository.dart';
import '../model/trip_event.dart';

/// خط تتبّع حالة الشحنة: كل محطة (تعيين سواق، تحميل، وصول، تسليم) بوقتها.
/// بيتحدّث لوحده كل ١٠ ثواني لحد ما الرحلة تنتهي، فالعميل يشوف التغيير لحظيًا.
class OrderTimelineCard extends StatefulWidget {
  const OrderTimelineCard({required this.tripId, this.refresh = const Duration(seconds: 10), super.key});

  final String tripId;
  final Duration refresh;

  @override
  State<OrderTimelineCard> createState() => _OrderTimelineCardState();
}

class _OrderTimelineCardState extends State<OrderTimelineCard> {
  List<TripEvent> _events = const <TripEvent>[];
  bool _loading = true;
  bool _failed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(widget.refresh, (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await locator<OrdersRepository>().tripEvents(widget.tripId);
      if (!mounted) return;
      final list = r.valueOrNull;
      setState(() {
        _loading = false;
        _failed = list == null && _events.isEmpty;
        if (list != null) _events = list;
      });
      if (list != null && list.isNotEmpty && isFinalTripStatus(list.last.toStatus)) _timer?.cancel();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _events.isEmpty;
      });
    }
  }

  String _time(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.day}/${t.month}  ${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();
    final shown = _events.where((e) => e.toStatus != 'draft').toList(growable: false);
    return Container(
      margin: const EdgeInsets.only(bottom: Tokens.s4),
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تتبّع الحالة', style: Tokens.h3),
          const SizedBox(height: Tokens.s3),
          if (shown.isEmpty)
            Text(_failed ? 'تعذّر تحميل حالة الشحنة، هنحاول تاني.' : 'لسه مفيش تحديثات على الشحنة.',
                style: Tokens.caption.copyWith(color: Tokens.inkSoft))
          else
            for (var i = 0; i < shown.length; i++)
              _Step(
                label: statusLabelOf(context, shown[i].toStatus),
                time: shown[i].createdAt == null ? null : _time(shown[i].createdAt!),
                note: shown[i].note,
                current: i == shown.length - 1,
                last: i == shown.length - 1,
              ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.current, required this.last, this.time, this.note});

  final String label;
  final String? time;
  final String? note;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: current ? Tokens.brand : Tokens.success,
                  ),
                ),
                if (!last) Expanded(child: Container(width: 2, color: Tokens.line)),
              ],
            ),
          ),
          const SizedBox(width: Tokens.s2),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : Tokens.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Tokens.body.copyWith(fontWeight: current ? FontWeight.w700 : FontWeight.w500)),
                  if (time != null)
                    Text(time!, style: Tokens.caption.copyWith(color: Tokens.inkSoft), textDirection: TextDirection.ltr),
                  if (note != null && note!.isNotEmpty)
                    Text(note!, style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
