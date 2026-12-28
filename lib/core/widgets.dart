import 'package:flutter/material.dart';

import 'theme.dart';

/// Someone's initials, colored by part of the band when [role] is given, so a
/// team reads at a glance. The role is always written beside it.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.role = ''});

  final String name;
  final String role;

  static Color? _tone(BuildContext context, String role) {
    final r = role.toLowerCase();
    final color = r.contains('vocal')
        ? Sanctuary.rose
        : r.contains('guitar')
            ? Sanctuary.teal
            : r.contains('keys') || r.contains('drums')
                ? Sanctuary.success
                : null;
    return color == null ? null : Sanctuary.tone(context, color);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = _tone(context, role);
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final initials = [
      if (words.isNotEmpty) words.first.characters.first,
      if (words.length > 1) words.last.characters.first,
    ].join().toUpperCase();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 18,
        backgroundColor: tone?.withValues(alpha: 0.15) ?? cs.secondaryContainer,
        child: Text(initials,
            textScaler: TextScaler.noScaling,
            style: TextStyle(color: tone ?? cs.primary, fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// The key a song is in. Brass means music, everywhere in the app.
class KeyBadge extends StatelessWidget {
  const KeyBadge(this.value, {super.key, this.fontSize = 13});

  final String value;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final brass = Theme.of(context).colorScheme.secondary;
    return Container(
      constraints: const BoxConstraints(minWidth: 34),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: brass.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(value,
          semanticsLabel: 'Key $value',
          textAlign: TextAlign.center,
          style: Sanctuary.mono(fontSize: fontSize, fontWeight: FontWeight.w600, color: brass)),
    );
  }
}

/// A card with a title, and maybe a link beside it.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children, this.action});

  final String title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GlassCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: Text(title, style: Sanctuary.display(fontSize: 18))),
              ?action,
            ]),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      );
}
