import 'package:ai_lingo/feature/vocabulary/data/words_data.dart';
import 'package:ai_lingo/feature/vocabulary/model/word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Word> sample() => [
    Word(
      word: 'Milk',
      translation: 'حليب',
      example: 'e1',
      level: 'Beginner',
      status: 'Learning',
    ),
    Word(
      word: 'Patience',
      translation: 'الصبر',
      example: 'e2',
      level: 'Intermediate',
      status: 'Mastered',
    ),
    Word(
      word: 'Help',
      translation: 'مساعدة',
      example: 'e3',
      level: 'Beginner',
      status: 'Learning',
    ),
  ];

  group('filterWords', () {
    test('returns everything for empty query and All', () {
      expect(filterWords(sample()).length, 3);
    });

    test('searches English words, ignoring case and spaces', () {
      final result = filterWords(sample(), query: '  MIL ');
      expect(result.map((w) => w.word), ['Milk']);
    });

    test('searches Arabic translations', () {
      final result = filterWords(sample(), query: 'الصبر');
      expect(result.map((w) => w.word), ['Patience']);
    });

    test('filters by status', () {
      expect(
        filterWords(sample(), status: 'Mastered').map((w) => w.word),
        ['Patience'],
      );
      expect(filterWords(sample(), status: 'Learning').length, 2);
    });

    test('combines query and status', () {
      expect(filterWords(sample(), query: 'help', status: 'Mastered'), isEmpty);
      expect(filterWords(sample(), query: 'help', status: 'Learning').length, 1);
    });

    test('returns empty list when nothing matches', () {
      expect(filterWords(sample(), query: 'zzz'), isEmpty);
    });
  });

  group('countByStatus', () {
    test('counts All, Learning and Mastered', () {
      final words = sample();
      expect(countByStatus(words, 'All'), 3);
      expect(countByStatus(words, 'Learning'), 2);
      expect(countByStatus(words, 'Mastered'), 1);
    });

    test('counts change when a word status changes', () {
      final words = sample();
      words.first.status = 'Mastered';
      expect(countByStatus(words, 'Mastered'), 2);
      expect(countByStatus(words, 'Learning'), 1);
    });

    test('counts are consistent with the filter result', () {
      final words = sample();
      for (final s in ['All', 'Learning', 'Mastered']) {
        expect(countByStatus(words, s), filterWords(words, status: s).length);
      }
    });
  });

  group('initialWords', () {
    test('has 40 unique words with all fields filled', () {
      final words = initialWords();
      expect(words.length, 40);
      expect(words.map((w) => w.word.toLowerCase()).toSet().length, 40);
      for (final w in words) {
        expect(w.word, isNotEmpty);
        expect(w.translation, isNotEmpty);
        expect(w.example, isNotEmpty);
        expect(['Beginner', 'Intermediate'], contains(w.level));
      }
    });

    test('returns independent copies', () {
      final a = initialWords();
      a.first.saved = true;
      expect(initialWords().first.saved, isFalse);
    });

    test('every example sentence contains its word', () {
      for (final w in initialWords()) {
        // Verbs appear conjugated in a few examples, so compare the stem.
        final stem = w.word.toLowerCase().substring(0, w.word.length - 1);
        expect(w.example.toLowerCase(), contains(stem), reason: w.word);
      }
    });
  });
}
