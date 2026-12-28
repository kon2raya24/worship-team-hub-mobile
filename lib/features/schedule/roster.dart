import '../../data/db/app_db.dart';

/// The same rules as the website's lib/roster.ts: keep the two in step.
const roles = [
  'Worship Leader',
  'Lead Vocals',
  'Backing Vocals',
  'Acoustic Guitar',
  'Electric Guitar',
  'Bass Guitar',
  'Keys',
  'Drums',
  'Sound / Tech',
  'Media / Slides',
];

int _byRole(String role) => roles.contains(role) ? roles.indexOf(role) : roles.length;

/// Band order, then by name. Roles we don't know go last.
List<UpcomingAssignment> sortRoster(Iterable<UpcomingAssignment> list) =>
    [...list]..sort((a, b) {
        final r = _byRole(a.assignment.role) - _byRole(b.assignment.role);
        return r != 0 ? r : a.memberName.compareTo(b.memberName);
      });

/// Roles nobody is down for. Someone who said no doesn't fill theirs.
List<String> openRoles(Iterable<UpcomingAssignment> list) {
  final filled = {
    for (final a in list)
      if (a.assignment.status != 'declined') a.assignment.role,
  };
  return [for (final r in roles) if (!filled.contains(r)) r];
}

/// One answer for a day, even with two roles: anything unanswered keeps it open.
String dayStatus(Iterable<UpcomingAssignment> mine) {
  if (mine.any((a) => a.assignment.status == 'pending')) return 'pending';
  return mine.any((a) => a.assignment.status == 'declined') ? 'declined' : 'accepted';
}

/// How many of [userId]'s days still need an answer.
int unansweredDays(Iterable<UpcomingAssignment> list, String? userId) => {
      for (final a in list)
        if (a.assignment.userId == userId && a.assignment.status == 'pending')
          a.assignment.serviceDate,
    }.length;

// People type their own instruments, so meet them halfway.
const _same = {
  'piano': 'keys', 'keyboard': 'keys', 'keyboards': 'keys', 'synth': 'keys', 'key': 'keys',
  'vocal': 'vocals', 'voice': 'vocals', 'singer': 'vocals', 'singing': 'vocals', 'vox': 'vocals',
  'drum': 'drums', 'percussion': 'drums', 'bassist': 'bass', 'audio': 'sound', 'mixer': 'sound',
  'slide': 'slides', 'projection': 'slides', 'lyrics': 'slides', 'guitars': 'guitar',
};
List<String> _words(String s) => [
      for (final w in s.toLowerCase().split(RegExp('[^a-z]+')))
        if (w.isNotEmpty) _same[w] ?? w,
    ];

/// How well someone's instruments fit a role: 0 is not at all.
int fit(String role, Iterable<String> instruments) {
  final want = _words(role);
  return instruments.fold(0, (best, i) {
    final n = _words(i).where(want.contains).length;
    return n > best ? n : best;
  });
}

/// What stands between the next four Sundays (and any other planned day) and
/// being ready. [plan] marks a day whose setlist is missing.
List<({DateTime day, String text, bool plan})> needsAttention(
  List<DateTime> sundays,
  Iterable<SetlistRow> setlists,
  Iterable<UpcomingAssignment> upcoming,
  Iterable<AwayRow> away,
) {
  final today = startOfToday();
  final horizon = DateTime(today.year, today.month, today.day + 28);
  final days = {...sundays, for (final a in upcoming) a.assignment.serviceDate}
      .where((d) => d.isBefore(horizon))
      .toList()
    ..sort();
  return [
    for (final day in days) ...[
      for (final a in upcoming)
        if (a.assignment.serviceDate == day && a.assignment.status == 'declined')
          (day: day, text: '${a.memberName} can’t do ${a.assignment.role}', plan: false),
      for (final a in upcoming)
        if (a.assignment.serviceDate == day &&
            a.assignment.status != 'declined' &&
            isAway(away, a.assignment.userId, day))
          (day: day, text: '${a.memberName} is away but down for ${a.assignment.role}', plan: false),
      if (!upcoming.any((a) => a.assignment.serviceDate == day))
        (day: day, text: 'No team yet', plan: false),
      if (!setlists.any((s) => s.serviceDate == day)) (day: day, text: 'No setlist yet', plan: true),
    ],
  ].take(6).toList();
}

bool isAway(Iterable<AwayRow> away, String userId, DateTime day) =>
    away.any((x) => x.userId == userId && x.day == ymd(day));

typedef Candidate = ({ProfileRow member, int fit, bool away, List<String> also});

/// Who to ask for a role: free before away, then best fit, then least busy that
/// day. The website also counts who rested longest; past services aren't kept
/// on the phone.
List<Candidate> candidates(
  String role,
  DateTime day,
  Iterable<ProfileRow> members,
  Iterable<UpcomingAssignment> assignments,
  Iterable<AwayRow> away,
) {
  final that = assignments.where((a) => a.assignment.serviceDate == day);
  return [
    for (final m in members)
      if (!that.any((a) => a.assignment.userId == m.id && a.assignment.role == role))
        (
          member: m,
          fit: fit(role, m.instrumentsCsv.split(',')),
          away: isAway(away, m.id, day),
          also: [
            for (final a in that)
              if (a.assignment.userId == m.id && a.assignment.status != 'declined')
                a.assignment.role,
          ],
        ),
  ]..sort((a, b) {
      if (a.away != b.away) return a.away ? 1 : -1;
      if (a.fit != b.fit) return b.fit - a.fit;
      if (a.also.length != b.also.length) return a.also.length - b.also.length;
      return a.member.displayName.compareTo(b.member.displayName);
    });
}
