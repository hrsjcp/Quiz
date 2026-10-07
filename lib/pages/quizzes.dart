import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'quiz_details.dart';
import 'premium_subscription.dart';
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
  // API
  // ============================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ============================================================
  // VARIABLES
  // ============================================================

  List<Map<String, dynamic>> quizzes = [];

  bool isLoading = true;
  String? errorMessage;

  // Premium status
  bool isPremium = false;

  final TextEditingController _searchController = TextEditingController();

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

    _loadPremiumStatus();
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
  // LOAD PREMIUM STATUS
  // ============================================================

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();

    bool premium = false;

    // Handle bool
    final boolValue = prefs.getBool('is_premium');

    if (boolValue != null) {
      premium = boolValue;
    } else {
      // Handle string values such as "1", "true", "yes"
      final stringValue = prefs.getString('is_premium');

      if (stringValue != null) {
        final value = stringValue.toLowerCase().trim();

        premium = value == '1' || value == 'true' || value == 'yes';
      } else {
        // Handle integer values if stored as int
        final intValue = prefs.getInt('is_premium');

        if (intValue != null) {
          premium = intValue == 1;
        }
      }
    }

    if (!mounted) return;

    setState(() {
      isPremium = premium;
    });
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
  // CHECK QUIZ LOCK STATUS
  // ============================================================

  bool _isQuizLocked(Map<String, dynamic> quiz) {
    if (isPremium) {
      return false;
    }

    final difficulty =
        quiz['difficulty']?.toString().toLowerCase().trim() ?? 'easy';

    return difficulty == 'medium' || difficulty == 'hard';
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

  // ============================================================
  // HEADER
  // ============================================================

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

  // ============================================================
  // SEARCH FIELD
  // ============================================================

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
      onRefresh: () async {
        await Future.wait([_fetchQuizzes(), _loadPremiumStatus()]);
      },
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

          final bool isLocked = _isQuizLocked(quiz);

          return _QuizCard(
            quiz: quiz,
            isLocked: isLocked,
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

  Future<void> _openQuizDetails(Map<String, dynamic> quiz) async {
    final bool isLocked = _isQuizLocked(quiz);

    // ------------------------------------------------------------
    // LOCKED QUIZ
    // ------------------------------------------------------------

    if (isLocked) {
      await _showPremiumDialog();
      return;
    }

    // ------------------------------------------------------------
    // OPEN QUIZ
    // ------------------------------------------------------------

    final int quizId = _toInt(quiz['id']);

    final String title = quiz['title']?.toString() ?? 'Quiz';

    final String description = quiz['description']?.toString() ?? '';

    final int questions = _toInt(quiz['questions']);

    final int duration = _toInt(quiz['duration']);

    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';

    await Navigator.push(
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

    // Refresh premium state when coming back.
    await _loadPremiumStatus();
  }

  // ============================================================
  // PREMIUM DIALOG
  // ============================================================

  Future<void> _showPremiumDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
          contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
          actionsPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),

          // ------------------------------------------------------
          // TITLE
          // ------------------------------------------------------
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4D8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Color(0xFFE58A00),
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Text(
                  'Premium Quiz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),
            ],
          ),

          // ------------------------------------------------------
          // CONTENT
          // ------------------------------------------------------
          content: const Text(
            'Medium and Hard quizzes are available '
            'for Premium users. Upgrade to Premium '
            'to unlock all quizzes.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF65728A),
            ),
          ),

          // ------------------------------------------------------
          // ACTIONS
          // ------------------------------------------------------
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF65728A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PremiumSubscriptionPage(),
                  ),
                );

                // ------------------------------------------------
                // IMPORTANT:
                // Check premium status again after returning
                // from Premium Subscription page.
                // ------------------------------------------------

                await _loadPremiumStatus();

                if (!mounted) return;

                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1769E0),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Go Premium',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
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
  final bool isLocked;

  const _QuizCard({
    required this.quiz,
    required this.onTap,
    required this.isLocked,
  });

  // ================================================================
  // DIFFICULTY COLOR
  // ================================================================

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF159A68);

      case 'medium':
        return const Color(0xFFE58A00);

      case 'hard':
        return const Color(0xFFE5394F);

      default:
        return const Color(0xFF1769E0);
    }
  }

  // ================================================================
  // DIFFICULTY BACKGROUND
  // ================================================================

  Color _getDifficultyBackground(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFFE8F9F1);

      case 'medium':
        return const Color(0xFFFFF4DF);

      case 'hard':
        return const Color(0xFFFFE9ED);

      default:
        return const Color(0xFFEAF2FF);
    }
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    final String difficulty = quiz['difficulty']?.toString() ?? 'Easy';

    final Color difficultyColor = _getDifficultyColor(difficulty);

    final Color difficultyBackground = _getDifficultyBackground(difficulty);

    final String title = quiz['title']?.toString() ?? 'Quiz';

    final int questions = _toInt(quiz['questions']);

    final int duration = _toInt(quiz['duration']);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6ECF4), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ======================================================
              // ORIGINAL QUIZ CONTENT
              // ======================================================

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --------------------------------------------------
                  // LEFT ICON
                  // --------------------------------------------------

                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF1769E0),
                      size: 33,
                    ),
                  ),

                  const SizedBox(width: 11),

                  // --------------------------------------------------
                  // TITLE + DETAILS
                  // --------------------------------------------------
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF101A35),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          '$questions Questions • $duration mins',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF65728A),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 6),

                  // --------------------------------------------------
                  // DIFFICULTY BADGE
                  // --------------------------------------------------
                  Container(
                    constraints: const BoxConstraints(minWidth: 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: difficultyBackground,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      difficulty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: difficultyColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              // ======================================================
              // LOCK OVERLAY
              // ======================================================
              if (isLocked)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // ------------------------------------------------
                        // BLUR / DIM BACKGROUND
                        // ------------------------------------------------

                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                          child: Container(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),

                        // ------------------------------------------------
                        // CENTER LOCK
                        // ------------------------------------------------
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            color: Color(0xFFE58A00),
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // INTEGER CONVERSION
  // ================================================================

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
