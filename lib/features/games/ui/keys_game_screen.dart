import 'package:flutter/material.dart';

import '../music_data.dart';
import 'quiz_game_scaffold.dart';

const _keys = ['C', 'G', 'D', 'A', 'E', 'B', 'F#', 'F', 'Bb', 'Eb', 'Ab', 'Db'];

class KeysGameScreen extends StatelessWidget {
  const KeysGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const QuizGameScaffold(
      title: 'Key Signature Quiz',
      newQuestion: _newQuestion,
    );
  }
}

QuizQuestion _newQuestion() {
  final wantName = pickOne([true, false]);
  final candidates =
      wantName ? _keys.where((k) => keySignatures[k]!.accidentalCount > 0).toList() : _keys;
  final key = pickOne(candidates);
  return wantName ? _nameQuestion(key) : _countQuestion(key);
}

QuizQuestion _countQuestion(String key) {
  final count = keySignatures[key]!.accidentalCount;
  final distractors = pickN([0, 1, 2, 3, 4, 5, 6]..remove(count), 3);
  return QuizQuestion(
    prompt: Text('How many accidentals does $key major have?'),
    options: pickN([count, ...distractors], 4).map((n) => '$n').toList(),
    correctLabel: '$count',
  );
}

QuizQuestion _nameQuestion(String key) {
  final sig = keySignatures[key]!;
  final accidentals = sig.usesFlats ? sig.flats : sig.sharps;
  final sameKind = _keys.where((k) {
    final s = keySignatures[k]!;
    return s.usesFlats == sig.usesFlats && s.accidentalCount > 0 && k != key;
  }).toList();
  return QuizQuestion(
    prompt: Text('Which major key has these ${sig.usesFlats ? "flats" : "sharps"}?\n'
        '${accidentals.join(", ")}'),
    options: pickN([key, ...pickN(sameKind, 3)], 4),
    correctLabel: key,
  );
}
