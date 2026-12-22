import 'dart:convert';
import 'dart:io';

import 'package:bumiliy_education/bumiliy_education.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('word lookup follows the final audio timestamps of ART-B07', () {
    const base = 'assets/education/narration/ART-B07/ART-B07';
    final words = Map<String, dynamic>.from(jsonDecode(File('$base.words.json').readAsStringSync()) as Map);
    final paras = (jsonDecode(File('$base.paragraphs.json').readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final t = NarrationTrack.fromJson('ART-B07', '$base.mp3', words, paras, 'Suara narasi dibuat dengan AI.');
    expect(t.words, isNotEmpty);
    expect(File(t.audioFile).existsSync(), isTrue);
    expect(t.wordAt(t.words.first.startMs - 1), -1);
    for (var i = 0; i < t.words.length; i += 7) {
      expect(t.wordAt(t.words[i].startMs), i);
    }
    expect(t.wordAt(t.words.last.endMs + 5000), t.words.length - 1);
    for (var i = 1; i < t.words.length; i++) {
      expect(t.words[i].startMs, greaterThanOrEqualTo(t.words[i - 1].startMs));
    }
    expect(t.paragraphOf(0), 0);
  });
}
