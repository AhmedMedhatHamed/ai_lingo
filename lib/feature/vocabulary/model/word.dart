class Word {
  Word({
    required this.word,
    required this.translation,
    required this.example,
    required this.level,
    this.status = 'New',
    this.saved = false,
  });

  final String word;
  final String translation;
  final String example;

  /// 'Beginner' or 'Intermediate'.
  final String level;

  /// 'New', 'Learning' or 'Mastered'.
  String status;

  /// Whether the user bookmarked this word.
  bool saved;
}

/// Words matching [query] (English or Arabic) and [status].
/// Use status 'All' to skip the status filter.
List<Word> filterWords(
    List<Word> words, {
      String query = '',
      String status = 'All',
    }) {
  final q = query.trim().toLowerCase();
  return words.where((w) {
    final matchesSearch =
        q.isEmpty ||
            w.word.toLowerCase().contains(q) ||
            w.translation.contains(q);
    final matchesStatus = status == 'All' || w.status == status;
    return matchesSearch && matchesStatus;
  }).toList();
}

/// Number of words with [status]. Use 'All' for the total.
int countByStatus(List<Word> words, String status) {
  if (status == 'All') return words.length;
  return words.where((w) => w.status == status).length;
}

/// Converts a status stored in Firestore ('learning' / 'mastered') to the
/// label used in the UI. Missing or unknown values mean the word is 'New'.
String statusFromStored(String? stored) {
  switch (stored) {
    case 'learning':
      return 'Learning';
    case 'mastered':
      return 'Mastered';
    default:
      return 'New';
  }
}

/// Converts a UI status to the value saved in Firestore.
String statusToStored(String status) => status.toLowerCase();

/// The status after the user taps "I know it" ([known] true)
/// or "Still learning" ([known] false).
String nextStatus({required bool known}) => known ? 'Mastered' : 'Learning';

/// Merges what is stored for the user into the built-in [words]:
/// bookmarks from [savedWords] and statuses from [progress].
/// Stored words that are not in [words] are ignored; words with no
/// stored progress stay 'New'.
void applyProgress(
    List<Word> words, {
      required List<String> savedWords,
      required Map<String, String> progress,
    }) {
  final saved = savedWords.toSet();
  for (final w in words) {
    w.saved = saved.contains(w.word);
    w.status = statusFromStored(progress[w.word]);
  }
}
