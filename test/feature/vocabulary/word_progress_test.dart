import 'package:ai_lingo/feature/vocabulary/model/word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Word> sample() => [
    Word(word: 'Milk', translation: 'حليب', example: 'e1', level: 'Beginner'),
    Word(word: 'Help', translation: 'مساعدة', example: 'e2', level: 'Beginner'),
    Word(
      word: 'Patience',
      translation: 'الصبر',
      example: 'e3',
      level: 'Intermediate',
    ),
  ];

  group('status conversion', () {
    test('stored values map to UI labels', () {
      expect(statusFromStored('learning'), 'Learning');
      expect(statusFromStored('mastered'), 'Mastered');
    });

    test('missing or unknown stored values mean New', () {
      expect(statusFromStored(null), 'New');
      expect(statusFromStored(''), 'New');
      expect(statusFromStored('banana'), 'New');
    });

    test('UI labels convert back to stored values', () {
      expect(statusToStored('Learning'), 'learning');
      expect(statusToStored('Mastered'), 'mastered');
      expect(statusFromStored(statusToStored('Mastered')), 'Mastered');
    });
  });

  group('nextStatus', () {
    test('I know it -> Mastered, Still learning -> Learning', () {
      expect(nextStatus(known: true), 'Mastered');
      expect(nextStatus(known: false), 'Learning');
    });
  });

  group('applyProgress', () {
    test('user with no saved data: everything New and not saved', () {
      final words = sample();
      applyProgress(words, savedWords: [], progress: {});
      expect(words.every((w) => w.status == 'New' && !w.saved), isTrue);
    });

    test('applies bookmarks and statuses', () {
      final words = sample();
      applyProgress(
        words,
        savedWords: ['Milk'],
        progress: {'Help': 'mastered', 'Milk': 'learning'},
      );
      expect(words[0].saved, isTrue);
      expect(words[0].status, 'Learning');
      expect(words[1].saved, isFalse);
      expect(words[1].status, 'Mastered');
      expect(words[2].status, 'New');
    });

    test('ignores stored words that are no longer in the list', () {
      final words = sample();
      applyProgress(
        words,
        savedWords: ['Removed'],
        progress: {'Removed': 'mastered'},
      );
      expect(words.length, 3);
      expect(words.any((w) => w.saved), isFalse);
      expect(countByStatus(words, 'Mastered'), 0);
    });

    test('resets old state when applied again', () {
      final words = sample();
      words[0].saved = true;
      words[0].status = 'Mastered';
      applyProgress(words, savedWords: [], progress: {});
      expect(words[0].saved, isFalse);
      expect(words[0].status, 'New');
    });
  });

  group('counts and filters with progress', () {
    test('counts add up and Mastered is no longer always zero', () {
      final words = sample();
      applyProgress(
        words,
        savedWords: [],
        progress: {'Milk': 'mastered', 'Help': 'learning'},
      );
      expect(countByStatus(words, 'All'), 3);
      expect(countByStatus(words, 'New'), 1);
      expect(countByStatus(words, 'Learning'), 1);
      expect(countByStatus(words, 'Mastered'), 1);
      expect(filterWords(words, status: 'Mastered').single.word, 'Milk');
    });

    test('tapping I know it moves the word between filters', () {
      final words = sample();
      words[0].status = nextStatus(known: true);
      expect(filterWords(words, status: 'New').length, 2);
      expect(filterWords(words, status: 'Mastered').length, 1);
    });
  });
}
