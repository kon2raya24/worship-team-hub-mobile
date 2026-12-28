import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/push_service.dart';
import '../../../core/reminder_service.dart';
import '../../../core/supabase_client.dart';
import '../../../data/sync/sync_service.dart';
import '../auth_provider.dart';

/// Confirms sign-out and runs supabase.auth.signOut() with a visible spinner
/// so the user doesn't tap again thinking nothing happened.
class SignOutDialog extends ConsumerStatefulWidget {
  const SignOutDialog({super.key});

  @override
  ConsumerState<SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends ConsumerState<SignOutDialog> {
  bool _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final offline = ref.read(offlineModeProvider.notifier);
    try {
      await ref.read(syncServiceProvider).flushAndClearQueue();
      await PushService.unregister();
      await ReminderService.clear();
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
      }
      return;
    }
    // Close this dialog first. Signing out swaps in the login page and takes
    // the dialog with it; closing it after that closed the login page instead
    // and left a blank screen.
    if (mounted) Navigator.of(context).pop();
    offline.state = false;
    try {
      await supabase.auth.signOut();
    } catch (_) {
      // This phone is signed out before the server is told; no need to retry.
    }
    router.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unsent = ref.read(syncServiceProvider).pendingCount.value;
    return AlertDialog(
      backgroundColor: cs.surfaceContainer,
      title: const Text('Sign out?'),
      content: Text(
        '${unsent > 0 ? '$unsent unsent change${unsent == 1 ? '' : 's'} will '
            'be lost unless you reconnect first. ' : ''}'
        'You\'ll be returned to the login screen. Your offline cache and '
        'fingerprint enrolment stay on this device.',
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Stay signed in'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: _busy ? null : _confirm,
          child: _busy
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.onError,
                  ),
                )
              : const Text('Sign out'),
        ),
      ],
    );
  }
}
