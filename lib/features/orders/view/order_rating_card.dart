import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../data/orders_repository.dart';
import '../model/order_rating.dart';

/// تقييم الشحنة بعد التسليم: يظهر بعد التسليم فقط، وبعد التقييم يعرض النجوم.
class OrderRatingCard extends StatefulWidget {
  const OrderRatingCard({required this.orderId, required this.status, super.key});

  final String orderId;
  final String status;

  @override
  State<OrderRatingCard> createState() => _OrderRatingCardState();
}

class _OrderRatingCardState extends State<OrderRatingCard> {
  OrderRating? _rating;
  bool _loading = true;
  String? _error;

  bool get _delivered => widget.status == 'delivered' || widget.status == 'completed';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_delivered) {
      setState(() => _loading = false);
      return;
    }
    try {
      final r = await locator<OrdersRepository>().rating(widget.orderId);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _rating = r.valueOrNull;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _openSheet() async {
    final result = await showModalBottomSheet<OrderRating>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RatingSheet(orderId: widget.orderId),
    );
    if (!mounted || result == null) return;
    setState(() => _rating = result);
  }

  @override
  Widget build(BuildContext context) {
    if (!_delivered) return const SizedBox.shrink();
    if (_loading) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: Tokens.cardPadding,
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        border: Border.all(color: Tokens.line),
      ),
      child: _rating == null ? _prompt() : _given(_rating!),
    );
  }

  Widget _prompt() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('قيّم الشحنة', style: Tokens.h3),
          const SizedBox(height: 4),
          Text('رأيك يساعدنا نحسّن الخدمة.', style: Tokens.caption.copyWith(color: Tokens.inkSoft)),
          if (_error != null) ...[
            const SizedBox(height: 4),
            Text(_error!, style: Tokens.caption.copyWith(color: Tokens.danger)),
          ],
          const SizedBox(height: Tokens.s3),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: _openSheet,
              icon: const Icon(Icons.star_outline, size: 18),
              label: const Text('أضف تقييمك'),
            ),
          ),
        ],
      );

  Widget _given(OrderRating r) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('تقييمك', style: Tokens.h3),
              const Spacer(),
              Text('${r.stars}/5', style: Tokens.body.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: Tokens.s2),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= r.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 22,
                  color: i <= r.stars ? Tokens.warning : Tokens.inkFaint,
                ),
            ],
          ),
          if (r.comment != null && r.comment!.isNotEmpty) ...[
            const SizedBox(height: Tokens.s2),
            Text(r.comment!, style: Tokens.body.copyWith(color: Tokens.inkSoft)),
          ],
        ],
      );
}

class _RatingSheet extends StatefulWidget {
  const _RatingSheet({required this.orderId});

  final String orderId;

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars < 1) {
      setState(() => _error = 'اختر عدد النجوم أولاً');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await locator<OrdersRepository>().rate(
      widget.orderId,
      stars: _stars,
      comment: _comment.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    final rating = r.valueOrNull;
    if (rating == null) {
      setState(() => _error = r.errorOrNull?.code == 'order_already_rated'
          ? 'الطلب اتقيّم قبل كده'
          : 'تعذر إرسال التقييم (${r.errorOrNull?.code ?? 'unknown_error'})');
      return;
    }
    Navigator.of(context).pop(rating);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s4, Tokens.s4, Tokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('قيّم الشحنة', style: Tokens.h2),
            const SizedBox(height: Tokens.s3),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i من 5',
                    onPressed: () => setState(() => _stars = i),
                    icon: Icon(
                      i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 32,
                      color: i <= _stars ? Tokens.warning : Tokens.inkFaint,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Tokens.s2),
            TextField(
              controller: _comment,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'تعليق (اختياري)'),
            ),
            if (_error != null) ...[
              Text(_error!, style: Tokens.body.copyWith(color: Tokens.danger)),
              const SizedBox(height: Tokens.s2),
            ],
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('إرسال التقييم'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
