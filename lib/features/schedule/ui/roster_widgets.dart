import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/db/app_db.dart';
import '../../../data/sync/sync_service.dart';
import '../roster.dart';

/// Whether someone said yes, no, or nothing yet.
class StatusMark extends StatelessWidget {
  const StatusMark(this.status, {super.key, this.compact = false});

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (icon, label, color) = switch (status) {
      'accepted' => (Icons.check_circle, 'Confirmed', Sanctuary.tone(context, Sanctuary.success)),
      'declined' => (Icons.cancel_outlined, 'Can’t make it', cs.error),
      _ => (Icons.radio_button_unchecked, 'No answer yet', cs.onSurfaceVariant),
    };
    final mark = Icon(icon, size: 18, color: color, semanticLabel: compact ? label : null);
    if (compact) return mark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      mark,
      const SizedBox(width: 5),
      Flexible(child: Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500))),
    ]);
  }
}

/// One person on the team that day.
class RosterRow extends StatelessWidget {
  const RosterRow({super.key, required this.a, required this.isMe, this.away = false, this.trailing});

  final UpcomingAssignment a;
  final bool isMe;
  final bool away;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final declined = a.assignment.status == 'declined';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Avatar(name: a.memberName, role: a.assignment.role),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: a.memberName,
                    style: declined
                        ? TextStyle(color: cs.onSurfaceVariant, decoration: TextDecoration.lineThrough)
                        : null),
                if (isMe) TextSpan(text: ' (you)', style: TextStyle(color: cs.onSurfaceVariant)),
              ]),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            Text(a.assignment.role, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
            if (away && !declined)
              Text('Marked this day as away',
                  style: TextStyle(color: cs.error, fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
        ),
        const SizedBox(width: 8),
        StatusMark(a.assignment.status, compact: true),
        ?trailing,
      ]),
    );
  }
}

/// "You're on Keys. I can serve / I can't". Works offline: the answer is sent later.
class AnswerCard extends ConsumerStatefulWidget {
  const AnswerCard({super.key, required this.mine});

  /// The signed-in person's roles on one day.
  final List<UpcomingAssignment> mine;

  @override
  ConsumerState<AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends ConsumerState<AnswerCard> {
  bool _changing = false;
  bool _busy = false;

  Future<void> _answer(bool yes) async {
    setState(() => _busy = true);
    final ok = await ref
        .read(syncServiceProvider)
        .respond([for (final a in widget.mine) a.assignment.id], yes: yes);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _changing = false;
    });
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Your answer wasn’t saved. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final status = dayStatus(widget.mine);
    final asking = status == 'pending' || _changing;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('You’re on ${widget.mine.map((a) => a.assignment.role).join(' and ')}',
            style: Sanctuary.display(fontSize: 17)),
        const SizedBox(height: 10),
        if (asking)
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(
              onPressed: _busy ? null : () => _answer(true),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('I can serve'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _answer(false),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('I can’t'),
            ),
          ])
        else
          SizedBox(
            width: double.infinity,
            // Wraps, so large text moves the button down instead of splitting the word.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusMark(status),
                TextButton(onPressed: () => setState(() => _changing = true), child: const Text('Change')),
              ],
            ),
          ),
      ]),
    );
  }
}
