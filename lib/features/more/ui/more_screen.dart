import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../auth/ui/sign_out_dialog.dart';

/// Everything that isn't in the bottom bar.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const _groups = [
    [
      (Icons.groups_outlined, 'Team', 'Who’s who, and who plays what', '/team'),
      (Icons.campaign_outlined, 'News', 'What the whole team should know', '/announcements'),
      (Icons.favorite_outline, 'Prayer', 'Ask, and pray for each other', '/prayer'),
      (Icons.menu_book_outlined, 'Devotions', 'Weekly reflections', '/devotions'),
    ],
    [
      (Icons.tune, 'Practice', 'Tuner, metronome, backing tracks and drills', '/games'),
      (Icons.settings_outlined, 'Settings', 'Profile, look and sign-in', '/settings'),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          for (final group in _groups) ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: [
                for (final (icon, title, about, path) in group)
                  ListTile(
                    leading: Icon(icon, color: cs.primary),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(about, style: TextStyle(color: cs.onSurfaceVariant)),
                    trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                    onTap: () => context.push(path),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
          ],
          GlassCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.logout, color: cs.onSurfaceVariant),
              title: const Text('Sign out', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const SignOutDialog(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
