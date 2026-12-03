import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/session_cubit.dart';
import '../../../l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SessionCubit>().state;
    final session = state is SessionActive ? state : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (session != null) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(session.email ?? session.profileId),
              subtitle: Text(session.effectiveRole.labelAr),
            ),
            if (session.companyId != null)
              ListTile(
                leading: const Icon(Icons.business_outlined),
                title: Text('${l10n.company}: ${session.companyId}'),
              ),
            if (session.permissions.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.verified_user_outlined),
                title: Text('${l10n.permissions}: ${session.permissions.join(', ')}'),
              ),
          ],
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.logout),
            onTap: () => context.read<SessionCubit>().signOut(),
          ),
        ],
      ),
    );
  }
}
