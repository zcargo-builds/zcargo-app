import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/client_repository.dart';
import '../model/client_models.dart';

/// العناوين المحفوظة: عرض، إضافة، حذف.
class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  late Future<List<SavedAddress>> _future = _load();

  Future<List<SavedAddress>> _load() async {
    final r = await locator<ClientRepository>().addresses();
    final v = r.valueOrNull;
    if (v == null) throw StateError('load failed');
    return v;
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _add() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddressSheet(),
    );
    if (result == true) _reload();
  }

  Future<void> _delete(SavedAddress a) async {
    final r = await locator<ClientRepository>().deleteAddress(a.id);
    if (!mounted) return;
    if (r.isSuccess) {
      _reload();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حذف العنوان')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(96 + MediaQuery.paddingOf(context).top),
        child: BrandHeader(title: 'العناوين', showBack: true, height: 96),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('عنوان جديد'),
      ),
      body: FutureBuilder<List<SavedAddress>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'تعذّر التحميل',
              subtitle: 'تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى.',
              actionLabel: 'إعادة المحاولة',
              onAction: _reload,
            );
          }
          final list = snap.data ?? const <SavedAddress>[];
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.place_outlined,
              title: 'لا توجد عناوين بعد',
              subtitle: 'أضف عنوان استلام أو تسليم ليظهر عند إنشاء الطلب.',
              actionLabel: 'إضافة عنوان',
              onAction: _add,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(Tokens.s4),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: Tokens.s2),
            itemBuilder: (context, i) {
              final a = list[i];
              return Container(
                decoration: BoxDecoration(
                  color: Tokens.surface,
                  borderRadius: BorderRadius.circular(Tokens.rLg),
                ),
                child: ListTile(
                  leading: Icon(a.isDefault ? Icons.star : Icons.place_outlined, color: Tokens.brand),
                  title: Text(a.label, style: Tokens.h3),
                  subtitle: Text(a.address, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: 'حذف العنوان',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(a),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet();

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _label = TextEditingController();
  final _address = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _label.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_label.text.trim().isEmpty || _address.text.trim().length < 3) return;
    setState(() => _busy = true);
    final r = await locator<ClientRepository>().addAddress(
      label: _label.text.trim(),
      address: _address.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.isSuccess) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ العنوان')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: Tokens.s4,
        right: Tokens.s4,
        top: Tokens.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + Tokens.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('عنوان جديد', style: Tokens.h2),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _label,
            decoration: const InputDecoration(labelText: 'الاسم (المستودع، العميل…)'),
          ),
          const SizedBox(height: Tokens.s3),
          TextField(
            controller: _address,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'العنوان بالتفصيل'),
          ),
          const SizedBox(height: Tokens.s4),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('حفظ'),
            ),
          ),
        ],
      ),
    );
  }
}
