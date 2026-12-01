class Word {
  Word({
    required this.word,
    required this.translation,
    required this.example,
    required this.level,
    this.status = 'Learning',
    this.saved = false,
  });

  final String word;
  final String translation;
  final String example;

  /// 'Beginner' or 'Intermediate'.
  final String level;

  /// 'Learning' or 'Mastered'.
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
