import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/staff.dart';

class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final fs = appState.firestoreService!;

    return StreamBuilder<List<StaffMember>>(
      stream: fs.watchStaff(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final staff = snap.data!;
        if (staff.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No staff yet. Generate an invite link from the web dashboard '
                'to onboard new staff (single-use, expiring token).',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: staff.length,
          itemBuilder: (context, i) {
            final s = staff[i];
            return ListTile(
              leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : '?')),
              title: Text(s.name),
              subtitle: Text('${s.email} · ${s.role}'),
              trailing: Switch(
                value: s.active,
                onChanged: (val) => fs.setStaffActive(s.id, val),
              ),
            );
          },
        );
      },
    );
  }
}
