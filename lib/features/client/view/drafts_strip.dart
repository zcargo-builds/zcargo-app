import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../data/draft_store.dart';
import '../flow/service_flow.dart';
import 'service_order_page.dart';

/// بيتزوّد كل ما مسودة تتحفظ أو تتحذف، عشان الرئيسية تحدّث نفسها.
final ValueNotifier<int> draftsRevision = ValueNotifier<int>(0);

ServiceKind? _kindOf(String name) {
  for (final k in ServiceKind.values) {
    if (k.name == name) return k;
  }
  return null;
}

Future<void> openDraft(BuildContext context, ShipmentDraft d) async {
  final kind = _kindOf(d.kind);
  if (kind == null) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ServiceOrderPage(kind: kind, draft: d)));
  draftsRevision.value++;
}

/// شريط «مسوداتي» في الرئيسية: بيظهر بس لو فيه مسودات محفوظة.
class DraftsStrip extends StatefulWidget {
  const DraftsStrip({super.key});

  @override
  State<DraftsStrip> createState() => _DraftsStripState();
}

class _DraftsStripState extends State<DraftsStrip> {
  List<ShipmentDraft> _drafts = const [];

  @override
  void initState() {
    super.initState();
    draftsRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    draftsRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final d = await locator<DraftStore>().all();
    if (mounted) setState(() => _drafts = d);
  }

  @override
  Widget build(BuildContext context) {
    if (_drafts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, 0),
      child: Material(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.rLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DraftsPage()));
            draftsRevision.value++;
          },
          child: Container(
            padding: Tokens.cardPadding,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(Tokens.rLg), border: Border.all(color: Tokens.line)),
            child: Row(children: [
              const Icon(Icons.bookmark_rounded, color: Tokens.brand),
              const SizedBox(width: Tokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('مسوداتي', style: Tokens.h3),
                  Text('${_drafts.length} شحنة محفوظة تكمّلها في أي وقت', style: Tokens.caption),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Tokens.inkFaint),
            ]),
          ),
        ),
      ),
    );
  }
}

class DraftsPage extends StatefulWidget {
  const DraftsPage({super.key});

  @override
  State<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsPageState extends State<DraftsPage> {
  late Future<List<ShipmentDraft>> _f = locator<DraftStore>().all();

  void _reload() => setState(() => _f = locator<DraftStore>().all());

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Tokens.surfaceMuted,
        body: Column(children: [
          const BrandHeader(title: 'مسوداتي', showBack: true, height: 96),
          Expanded(
            child: FutureBuilder<List<ShipmentDraft>>(
              future: _f,
              builder: (context, snap) {
                final list = snap.data;
                if (list == null) return const Center(child: CircularProgressIndicator());
                if (list.isEmpty) return const Center(child: Text('مفيش مسودات محفوظة.'));
                return ListView.separated(
                  padding: Tokens.pagePadding,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
                  itemBuilder: (context, i) {
                    final d = list[i];
                    final k = _kindOf(d.kind);
                    return Dismissible(
                      key: ValueKey(d.id),
                      background: Container(color: Tokens.dangerSoft),
                      onDismissed: (_) async {
                        await locator<DraftStore>().delete(d.id);
                        draftsRevision.value++;
                        _reload();
                      },
                      child: ListTile(
                        tileColor: Tokens.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.rMd), side: const BorderSide(color: Tokens.line)),
                        leading: const Icon(Icons.bookmark_outline, color: Tokens.brand),
                        title: Text(k?.title ?? 'شحنة'),
                        subtitle: Text('اتحفظت ${_ago(d.updatedAt)}'),
                        trailing: IconButton(
                          tooltip: 'حذف المسودة',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await locator<DraftStore>().delete(d.id);
                            draftsRevision.value++;
                            _reload();
                          },
                        ),
                        onTap: () async {
                          await openDraft(context, d);
                          _reload();
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      );
}

String _ago(DateTime t) {
  final m = DateTime.now().difference(t).inMinutes;
  if (m < 1) return 'دلوقتي';
  if (m < 60) return 'من $m دقيقة';
  if (m < 1440) return 'من ${m ~/ 60} ساعة';
  return 'من ${m ~/ 1440} يوم';
}
