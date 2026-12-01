import 'package:ai_lingo/core/services/tts_service.dart';
import 'package:ai_lingo/core/utils/app_strings.dart';
import 'package:ai_lingo/feature/home/cubit/home_cubit.dart';
import 'package:ai_lingo/feature/vocabulary/data/words_data.dart';
import 'package:ai_lingo/feature/vocabulary/model/word.dart';
import 'package:ai_lingo/feature/vocabulary/widgets/empty_vocabulary_widget.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyVocabularyScreen extends StatefulWidget {
  const MyVocabularyScreen({super.key});

  @override
  State<MyVocabularyScreen> createState() => _MyVocabularyScreenState();
}

class _MyVocabularyScreenState extends State<MyVocabularyScreen> {
  static const Color primaryColor = Color(0xFF1D4ED8);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  final TextEditingController _searchController = TextEditingController();
  final TtsService _tts = TtsService();

  int _selectedFilter = 0;

  final List<Word> _words = initialWords();

  final List<String> _filters = ['All', 'New', 'Learning', 'Mastered'];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  /// Loads bookmarks and word statuses saved for this user.
  Future<void> _loadProgress() async {
    try {
      final user = await context.read<HomeCubit>().fetchUser();
      if (user == null || !mounted) return;
      setState(() {
        applyProgress(
          _words,
          savedWords: user.savedWords,
          progress: user.wordProgress,
        );
      });
    } catch (e) {
      debugPrint('Loading vocabulary progress failed: $e');
    }
  }

  /// Updates the status on screen first, then saves it.
  /// If saving fails, the old status comes back and the user is told.
  Future<void> _setStatus(Word item, {required bool known}) async {
    final oldStatus = item.status;
    final newStatus = nextStatus(known: known);
    if (oldStatus == newStatus) return;
    setState(() => item.status = newStatus);
    try {
      await context.read<HomeCubit>().setWordStatus(
        item.word,
        statusToStored(newStatus),
      );
    } catch (e) {
      debugPrint('Saving word status failed: $e');
      if (!mounted) return;
      setState(() => item.status = oldStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tts.dispose();
    super.dispose();
  }

  List<Word> get _filteredWords => filterWords(
    _words,
    query: _searchController.text,
    status: _filters[_selectedFilter],
  );

  int _countFor(String status) => countByStatus(_words, status);

  bool isEmpty = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Text(
          AppStrings.myVocabulary,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF172033),
          ),
        ),
      ),
      body: isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [EmptyVocabularyWidget()],
        ),
      )
          : SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: const Text(
                'Review and practice your saved words',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search vocabulary...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF64748B),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (index) {
                        final selected = _selectedFilter == index;
                        final filter = _filters[index];

                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            onSelected: (_) {
                              setState(() {
                                _selectedFilter = index;
                              });
                            },
                            label: Text(
                              '$filter (${_countFor(filter)})',
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF475569),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            selectedColor: primaryColor,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? primaryColor
                                  : const Color(0xFFE2E8F0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Saved Words',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF172033),
                          ),
                        ),
                      ),
                      Text(
                        '${_filteredWords.length} words',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_filteredWords.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 45),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 44,
                            color: Color(0xFF94A3B8),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No words found',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._filteredWords.map(
                          (item) => _VocabularyCard(
                        word: item.word,
                        translation: item.translation,
                        example: item.example,
                        status: item.status,
                        saved: item.saved,
                        onKnow: () => _setStatus(item, known: true),
                        onStillLearning: () => _setStatus(item, known: false),
                        onSpeak: () async {
                          final ok = await _tts.speak(item.word);
                          if (!ok && mounted) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pronunciation is not available on this device.',
                                ),
                              ),
                            );
                          }
                        },
                        onBookmark: () async {
                          setState(() {
                            item.saved = !item.saved;
                          });
                          if (item.saved) {
                            await context.read<HomeCubit>().addWord(
                              item.word,
                            );
                          } else {
                            await context.read<HomeCubit>().removeWord(
                              item.word,
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabularyCard extends StatelessWidget {
  const _VocabularyCard({
    required this.word,
    required this.translation,
    required this.example,
    required this.status,
    required this.saved,
    required this.onSpeak,
    required this.onKnow,
    required this.onStillLearning,
    required this.onBookmark,
  });

  final String word;
  final String translation;
  final String example;
  final String status;
  final bool saved;
  final VoidCallback onSpeak;
  final VoidCallback onKnow;
  final VoidCallback onStillLearning;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final mastered = status == 'Mastered';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  word,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Pronunciation',
                onPressed: onSpeak,
                icon: const Icon(
                  Icons.volume_up_outlined,
                  size: 21,
                  color: Color(0xFF64748B),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: saved ? 'Remove bookmark' : 'Bookmark',
                onPressed: onBookmark,
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  size: 21,
                  color: saved
                      ? const Color(0xFF1D4ED8)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          Text(
            translation,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1D4ED8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            example,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.menu_book_outlined,
                size: 15,
                color: mastered
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFD97706),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: mastered
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: mastered
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: status == 'Learning' ? null : onStillLearning,
                child: const Text(
                  'Still learning',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: mastered ? null : onKnow,
                child: const Text('I know it', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
