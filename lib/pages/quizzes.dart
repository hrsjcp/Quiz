import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'quiz_details.dart';
import '../utils/api_constants.dart';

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
  // API URL
  // ============================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ============================================================
  // VARIABLES
  // ============================================================

  List<Map<String, dynamic>> quizzes = [];

  bool isLoading = true;
  String? errorMessage;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _fetchQuizzes();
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
      final uri = Uri.parse(
        '$baseUrl/quizzes.php?chapter_id=${widget.chapterId}',
      );

      final response = await http.get(uri);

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
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      // ==========================================================
      // APP BAR
      // ==========================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Text(
          widget.chapterName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      // ==========================================================
      // BODY
      // ==========================================================
      body: SafeArea(child: _buildBody()),
    );
  }

  // ============================================================
  // BUILD BODY
  // ============================================================

  Widget _buildBody() {
    // ------------------------------------------------------------
    // LOADING
    // ------------------------------------------------------------

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5B4BDB)),
      );
    }

    // ------------------------------------------------------------
    // ERROR
    // ------------------------------------------------------------

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFC62828),
                  size: 36,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Unable to load quizzes',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _fetchQuizzes,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ------------------------------------------------------------
    // EMPTY
    // ------------------------------------------------------------

    if (quizzes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E5FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.quiz_outlined,
                  color: Color(0xFF5B4BDB),
                  size: 36,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'No quizzes available.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'There are no active quizzes for this chapter yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // ------------------------------------------------------------
    // QUIZ LIST
    // ------------------------------------------------------------

    return RefreshIndicator(
      color: const Color(0xFF5B4BDB),
      onRefresh: _fetchQuizzes,

      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

        itemCount: quizzes.length,

        separatorBuilder: (context, index) {
          return const SizedBox(height: 14);
        },

        itemBuilder: (context, index) {
          final quiz = quizzes[index];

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
  // OPEN QUIZ DETAILS
  // ============================================================

  void _openQuizDetails(Map<String, dynamic> quiz) {
    final int quizId = _toInt(quiz['id']);

    final String title = quiz['title']?.toString() ?? 'Quiz';

    final String description = quiz['description']?.toString() ?? '';

    final int questions = _toInt(quiz['questions']);

    final int duration = _toInt(quiz['duration']);

    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';
    print('Opening quiz details for chapter ID: ${widget.chapterId}, quiz ID: $quizId');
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

// ============================================================
// QUIZ CARD
// ============================================================

class _QuizCard extends StatelessWidget {
  final Map<String, dynamic> quiz;
  final VoidCallback onTap;

  const _QuizCard({required this.quiz, required this.onTap});

  // ============================================================
  // DIFFICULTY COLOR
  // ============================================================

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return const Color(0xFF2E7D32);

      case 'Medium':
        return const Color(0xFFE65100);

      case 'Hard':
        return const Color(0xFFC62828);

      default:
        return const Color(0xFF5B4BDB);
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';

    final Color difficultyColor = _getDifficultyColor(difficulty);

    final String title = quiz['title']?.toString() ?? 'Quiz';

    final String description = quiz['description']?.toString() ?? '';

    final int questions = _toInt(quiz['questions']);

    final int duration = _toInt(quiz['duration']);

    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(20),

      child: Container(
        width: double.infinity,

        // No fixed height.
        // This prevents bottom overflow.
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.10),
            width: 1,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),

            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 3,
              spreadRadius: 0,
              offset: const Offset(0, 1),
            ),
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ==================================================
            // TOP ROW
            // ==================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E5FF),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: const Icon(
                    Icons.quiz_outlined,
                    color: Color(0xFF5B4BDB),
                    size: 27,
                  ),
                ),

                // Difficulty Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: difficultyColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    difficulty,
                    style: TextStyle(
                      color: difficultyColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // TITLE
            // ==================================================
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Color(0xFF222222),
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 3),

            // ==================================================
            // DESCRIPTION
            // ==================================================
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 10),

            // ==================================================
            // BOTTOM INFORMATION
            // ==================================================
            Row(
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  color: Colors.grey,
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                    '$questions Questions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const SizedBox(width: 12),

                const Icon(Icons.timer_outlined, color: Colors.grey, size: 16),

                const SizedBox(width: 5),

                Text(
                    '$duration Minutes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const Spacer(),

                // ==================================================
                // ARROW
                // ==================================================
                SizedBox(
                  width: 32,
                  height: 32,

                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF5B4BDB),
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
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
