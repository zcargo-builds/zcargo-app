import 'package:flutter/material.dart';

import '../../../core/assets/photo_credits.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/icon_tile.dart';

/// إسناد الصور: مطلوب لعرض الصور برخصة CC BY / CC BY-SA داخل التطبيق.
class PhotoCreditsPage extends StatelessWidget {
  const PhotoCreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.canvas,
      appBar: AppBar(
        title: const Text('حقوق الصور'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s6),
        itemCount: photoCredits.length,
        separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
        itemBuilder: (context, i) {
          final credit = photoCredits[i];
          return Container(
            padding: const EdgeInsets.all(Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.rMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ZcIconTile(icon: Icons.photo_outlined, size: 34, iconSize: 16),
                const SizedBox(width: Tokens.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(credit.author, style: Tokens.h3),
                      const SizedBox(height: 2),
                      SelectableText(
                        '${credit.license} · ${credit.sourceUrl}',
                        style: Tokens.caption.copyWith(color: Tokens.inkSoft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
