import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'quiz_details.dart';
import '../utils/api_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class QuizzesPage extends StatefulWidget {
  final int chapterId;
  final String chapterName;

  final int subjectId;
  final String subjectName;

  final int standardId;
  final String standardName;

  const QuizzesPage({
    super.key,
    required this.chapterId,
    required this.chapterName,
    required this.subjectId,
    required this.subjectName,
    required this.standardId,
    required this.standardName,
  });

  @override
  State<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends State<QuizzesPage> {
  // ============================================================
  // API
  // ============================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ============================================================
  // VARIABLES
  // ============================================================

  List<Map<String, dynamic>> quizzes = [];

  bool isLoading = true;
  String? errorMessage;

  final TextEditingController _searchController = TextEditingController();
  static const secureStorage = FlutterSecureStorage();

  String searchText = '';

  int selectedFilter = 0;

  final List<String> filters = const ['All', 'New', 'Popular', 'Attempted'];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        searchText = _searchController.text.trim().toLowerCase();
      });
    });

    _fetchQuizzes();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // FETCH QUIZZES
  // ============================================================

  Future<void> _fetchQuizzes() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = Uri.parse(
        '$baseUrl/quizzes.php?chapter_id=${widget.chapterId}',
      );

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid API response format.');
      }

      final bool success = decoded['success'] == true;

      if (!success) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to fetch quizzes.',
        );
      }

      final dynamic data = decoded['data'];

      if (data is! List) {
        throw Exception('Invalid quiz data received from API.');
      }

      final List<Map<String, dynamic>> fetchedQuizzes = [];

      for (final item in data) {
        if (item is Map) {
          fetchedQuizzes.add(Map<String, dynamic>.from(item));
        }
      }

      if (!mounted) return;

      setState(() {
        quizzes = fetchedQuizzes;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        quizzes = [];
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ============================================================
  // FILTERED QUIZZES
  // ============================================================

  List<Map<String, dynamic>> get filteredQuizzes {
    List<Map<String, dynamic>> result = List<Map<String, dynamic>>.from(
      quizzes,
    );

    // ------------------------------------------------------------
    // SEARCH
    // ------------------------------------------------------------

    if (searchText.isNotEmpty) {
      result = result.where((quiz) {
        final title = quiz['title']?.toString().toLowerCase() ?? '';

        final description = quiz['description']?.toString().toLowerCase() ?? '';

        final difficulty = quiz['difficulty']?.toString().toLowerCase() ?? '';

        return title.contains(searchText) ||
            description.contains(searchText) ||
            difficulty.contains(searchText);
      }).toList();
    }

    // ------------------------------------------------------------
    // NEW
    // ------------------------------------------------------------

    if (selectedFilter == 1) {
      result = result.where((quiz) {
        return _isTrue(quiz['is_new']);
      }).toList();
    }

    // ------------------------------------------------------------
    // POPULAR
    // ------------------------------------------------------------

    if (selectedFilter == 2) {
      result = result.where((quiz) {
        return _isTrue(quiz['is_popular']);
      }).toList();
    }

    // ------------------------------------------------------------
    // ATTEMPTED
    // ------------------------------------------------------------

    if (selectedFilter == 3) {
      result = result.where((quiz) {
        return _isTrue(quiz['attempted']);
      }).toList();
    }

    return result;
  }

  // ============================================================
  // BOOLEAN CONVERSION
  // ============================================================

  bool _isTrue(dynamic value) {
    if (value == true) {
      return true;
    }

    if (value is int) {
      return value == 1;
    }

    final text = value?.toString().toLowerCase() ?? '';

    return text == 'true' || text == '1' || text == 'yes';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            const SizedBox(height: 4),

            _buildSearchField(),

            const SizedBox(height: 6),

            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: Color(0xFF101A35),
                ),
              ),
            ),

            Expanded(
              child: Center(
                child: Text(
                  widget.chapterName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),
            ),

            // Keeps the title visually centered.
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE1E6EF), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF101A35),
            fontWeight: FontWeight.w500,
          ),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search quizzes...',
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF8A94A8)),

            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 25,
              color: Color(0xFF1769E0),
            ),

            suffixIcon: searchText.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 19,
                      color: Color(0xFF65728A),
                    ),
                  )
                : null,

            border: InputBorder.none,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1769E0),
          strokeWidth: 2.2,
        ),
      );
    }

    if (errorMessage != null) {
      return _buildErrorState();
    }

    final List<Map<String, dynamic>> result = filteredQuizzes;

    if (result.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: const Color(0xFF1769E0),
      onRefresh: _fetchQuizzes,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
        itemCount: result.length,
        separatorBuilder: (_, __) {
          return const SizedBox(height: 9);
        },
        itemBuilder: (context, index) {
          final quiz = result[index];

          return _QuizCard(
            quiz: quiz,
            onTap: () {
              _openQuizDetails(quiz);
            },
          );
        },
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFC62828),
                size: 29,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Unable to load quizzes',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF222222),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),

            const SizedBox(height: 14),

            SizedBox(
              height: 37,
              child: ElevatedButton.icon(
                onPressed: _fetchQuizzes,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text(
                  'Retry',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1769E0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    final bool isFiltered = selectedFilter != 0 || searchText.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.quiz_outlined,
                color: Color(0xFF1769E0),
                size: 29,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              isFiltered ? 'No quizzes found' : 'No quizzes available',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF222222),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              isFiltered
                  ? 'Try another search or filter.'
                  : 'There are no active quizzes for this chapter yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // OPEN QUIZ DETAILS
  // ============================================================

  void _openQuizDetails(Map<String, dynamic> quiz) {
    final int quizId = _toInt(quiz['id']);

    final String title = quiz['title']?.toString() ?? 'Quiz';

    final String description = quiz['description']?.toString() ?? '';

    final int questions = _toInt(quiz['questions']);

    final int duration = _toInt(quiz['duration']);

    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizDetailsPage(
          quizId: quizId,
          quizTitle: title,
          description: description,
          questions: questions,
          duration: duration,
          difficulty: difficulty,
          chapterId: widget.chapterId,
          chapterName: widget.chapterName,
          subjectId: widget.subjectId,
          subjectName: widget.subjectName,
          standardId: widget.standardId,
          standardName: widget.standardName,
        ),
      ),
    );
  }

  // ============================================================
  // INTEGER CONVERSION
  // ============================================================

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

// ====================================================================
// QUIZ CARD
// ====================================================================

class _QuizCard extends StatelessWidget {
  final Map<String, dynamic> quiz;
  final VoidCallback onTap;

  const _QuizCard({required this.quiz, required this.onTap});

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF1B8A4B);
      case 'medium':
        return const Color(0xFFEF8C00);
      case 'hard':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFF5B4BDB);
    }
  }

  Color _getDifficultyBackground(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFFE8F7EF);
      case 'medium':
        return const Color(0xFFFFF4E5);
      case 'hard':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFEDEAFF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData icon = quiz['icon'] is IconData
        ? quiz['icon'] as IconData
        : Icons.quiz_outlined;

    final String title = quiz['title']?.toString() ?? 'Quiz';
    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';
    final int questions = _toInt(quiz['questions']);
    final int duration = _toInt(quiz['duration']);
    final String subjectName = quiz['subjectName']?.toString() ?? '';
    final String chapterName = quiz['chapterName']?.toString() ?? '';

    final Color difficultyColor = _getDifficultyColor(difficulty);
    final Color difficultyBackground = _getDifficultyBackground(difficulty);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE6EAF2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Quiz icon tile, matching Newly Launched.
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFEAE7FF), Color(0xFFF3E9FF)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: const Color(0xFF5B4BDB), size: 31),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF10182E),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.help_outline_rounded,
                          size: 14,
                          color: Color(0xFF758198),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '$questions Questions',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF5D6980),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: Color(0xFF758198),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '$duration mins',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF5D6980),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (subjectName.isNotEmpty || chapterName.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_outlined,
                            size: 13,
                            color: Color(0xFF8A94A7),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              _buildPathText(subjectName, chapterName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFF8993A5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 50),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                decoration: BoxDecoration(
                  color: difficultyBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  difficulty.isEmpty ? 'Easy' : difficulty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: difficultyColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildPathText(String subject, String chapter) {
    if (subject.isNotEmpty && chapter.isNotEmpty) {
      return '$subject • $chapter';
    }
    if (subject.isNotEmpty) {
      return subject;
    }
    return chapter;
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
