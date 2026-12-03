import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// مسار الاستلام → التسليم على شكل خط رأسي بنقطتين (نمط ZSpeed للعناوين).
class RouteLine extends StatelessWidget {
  const RouteLine({required this.pickup, required this.dropoff, this.compact = false, super.key});

  final String pickup;
  final String dropoff;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _dot(Tokens.success),
            Container(
              width: 2,
              height: compact ? 26 : 34,
              color: Tokens.line,
            ),
            _dot(Tokens.brand),
          ],
        ),
        const SizedBox(width: Tokens.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _place(context, 'الاستلام', pickup, compact),
              SizedBox(height: compact ? Tokens.s2 : Tokens.s3),
              _place(context, 'التسليم', dropoff, compact),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dot(Color color) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _place(BuildContext context, String label, String value, bool compact) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Tokens.overline.copyWith(color: Tokens.inkFaint)),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: Tokens.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      );
}
