import 'package:flutter/material.dart';
import 'address_form_page.dart';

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
    final saved = await Navigator.of(context).push<SavedAddress>(
      MaterialPageRoute(builder: (_) => const AddressFormPage()),
    );
    if (saved != null) _reload();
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
