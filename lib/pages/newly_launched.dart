import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';
import 'quiz_details.dart';
import 'premium_subscription.dart';

class NewlyLaunchedPage extends StatefulWidget {
  const NewlyLaunchedPage({super.key});

  @override
  State<NewlyLaunchedPage> createState() => _NewlyLaunchedPageState();
}

class _NewlyLaunchedPageState extends State<NewlyLaunchedPage> {
  static const String baseUrl = ApiConstants.baseUrl;

  // ================================================================
  // API URL
  // ================================================================

  static const String apiUrl = '$baseUrl/newly-launched.php';

  // ================================================================
  // VARIABLES
  // ================================================================

  List<Map<String, dynamic>> newContent = [];

  bool isLoading = true;
  String? errorMessage;

  // Premium status
  bool isPremium = false;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _loadPremiumStatus();
    _fetchNewlyLaunchedQuizzes();
  }

  // ================================================================
  // LOAD PREMIUM STATUS
  // ================================================================

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final dynamic value = prefs.get('is_premium');

    final bool premium =
        value == true ||
        value == 1 ||
        value?.toString() == '1' ||
        value?.toString().toLowerCase() == 'true';

    if (!mounted) return;

    setState(() {
      isPremium = premium;
    });
  }

  // ================================================================
  // CHECK QUIZ LOCK
  // ================================================================

  bool _isQuizLocked(Map<String, dynamic> content) {
    // Premium users can access all quizzes.
    if (isPremium) {
      return false;
    }

    final String difficulty =
        content['difficulty']?.toString().trim().toLowerCase() ?? 'easy';

    // Easy is free.
    // Medium and Hard require Premium.
    return difficulty == 'medium' || difficulty == 'hard';
  }

  // ================================================================
  // HANDLE QUIZ TAP
  // ================================================================

  void _handleQuizTap(BuildContext context, Map<String, dynamic> content) {
    if (_isQuizLocked(content)) {
      _showPremiumDialog(context);
      return;
    }

    _openQuizDetails(context, content);
  }

  // ================================================================
  // PREMIUM DIALOG
  // ================================================================

  void _showPremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ------------------------------------------------------
              // LOCK ICON
              // ------------------------------------------------------

              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF4E5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Color(0xFFEF8C00),
                  size: 31,
                ),
              ),

              const SizedBox(height: 16),

              // ------------------------------------------------------
              // TITLE
              // ------------------------------------------------------
              const Text(
                'Premium Quiz',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF10182E),
                ),
              ),

              const SizedBox(height: 8),

              // ------------------------------------------------------
              // DESCRIPTION
              // ------------------------------------------------------
              const Text(
                'Medium and Hard quizzes are available only for Premium users.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF69758C),
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 20),

              // ------------------------------------------------------
              // GO PREMIUM BUTTON
              // ------------------------------------------------------
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PremiumSubscriptionPage(),
                      ),
                    );

                    // Refresh premium status after returning.
                    await _loadPremiumStatus();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5B4BDB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Go Premium',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ------------------------------------------------------
              // MAYBE LATER
              // ------------------------------------------------------
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text(
                  'Maybe Later',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF69758C),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================================================================
  // FETCH NEWLY LAUNCHED QUIZZES
  // ================================================================

  Future<void> _fetchNewlyLaunchedQuizzes() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final uri = Uri.parse(apiUrl);

      debugPrint('Fetching newly launched quizzes: $apiUrl');

      final response = await http.get(uri);

      debugPrint('API Status Code: ${response.statusCode}');

      debugPrint('API Response: ${response.body}');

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
          decoded['message']?.toString() ??
              'Unable to load newly launched quizzes.',
        );
      }

      final dynamic data = decoded['data'];

      if (data is! List) {
        throw Exception('Invalid quiz data received from API.');
      }

      final List<Map<String, dynamic>> fetchedQuizzes = [];

      // ============================================================
      // CONVERT API DATA
      // ============================================================

      for (final item in data) {
        if (item is Map) {
          final quiz = Map<String, dynamic>.from(item);

          // --------------------------------------------------------
          // Convert API icon string into Flutter IconData
          // --------------------------------------------------------

          quiz['icon'] = _getIcon(quiz['icon']?.toString());

          fetchedQuizzes.add(quiz);
        }
      }

      // ============================================================
      // SORT BY DIFFICULTY
      //
      // Easy → Medium → Hard
      //
      // API may return quizzes in any order.
      // We arrange them here after fetching.
      // ============================================================

      int difficultyOrder(String difficulty) {
        switch (difficulty.trim().toLowerCase()) {
          case 'easy':
            return 1;

          case 'medium':
            return 2;

          case 'hard':
            return 3;

          default:
            return 4;
        }
      }

      fetchedQuizzes.sort((a, b) {
        final String difficultyA = a['difficulty']?.toString() ?? 'Easy';

        final String difficultyB = b['difficulty']?.toString() ?? 'Easy';

        return difficultyOrder(
          difficultyA,
        ).compareTo(difficultyOrder(difficultyB));
      });

      // ============================================================
      // UPDATE UI
      // ============================================================

      if (!mounted) return;

      setState(() {
        newContent = fetchedQuizzes;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading newly launched quizzes: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        newContent = [];

        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ================================================================
  // CONVERT API ICON STRING TO FLUTTER ICONDATA
  // ================================================================

  IconData _getIcon(String? iconName) {
    const Map<String, IconData> icons = {
      // ------------------------------------------------------------
      // General
      // ------------------------------------------------------------

      'quiz_outlined': Icons.quiz_outlined,
      'school_outlined': Icons.school_outlined,
      'menu_book_outlined': Icons.menu_book_outlined,
      'book_outlined': Icons.book_outlined,
      'auto_stories_outlined': Icons.auto_stories_outlined,

      // ------------------------------------------------------------
      // Subjects
      // ------------------------------------------------------------
      'science_outlined': Icons.science_outlined,
      'calculate_outlined': Icons.calculate_outlined,
      'language_outlined': Icons.language_outlined,
      'language': Icons.language,
      'public_outlined': Icons.public_outlined,
      'computer_outlined': Icons.computer_outlined,
      'history_outlined': Icons.history_outlined,
      'bolt_outlined': Icons.bolt_outlined,
      'psychology_outlined': Icons.psychology_outlined,

      // ------------------------------------------------------------
      // Other common icons
      // ------------------------------------------------------------
      'eco_outlined': Icons.eco_outlined,
      'workspace_premium_outlined': Icons.workspace_premium_outlined,
      'emoji_events_outlined': Icons.emoji_events_outlined,
      'biotech_outlined': Icons.biotech_outlined,
      'engineering_outlined': Icons.engineering_outlined,
      'code_outlined': Icons.code_outlined,
      'functions_outlined': Icons.functions_outlined,
      'menu_book': Icons.menu_book,
      'book': Icons.book,
    };

    return icons[iconName] ?? Icons.quiz_outlined;
  }

  // ================================================================
  // OPEN QUIZ DETAILS
  // ================================================================

  void _openQuizDetails(BuildContext context, Map<String, dynamic> content) {
    final int quizId = _toInt(content['id']);

    debugPrint('Selected Quiz: $quizId');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizDetailsPage(
          quizId: quizId,
          quizTitle: content['title']?.toString() ?? 'Quiz',
          description: content['description']?.toString() ?? '',
          questions: _toInt(content['questions']),
          duration: _toInt(content['duration']),
          difficulty: content['difficulty']?.toString() ?? 'Easy',
          chapterId: _toInt(content['chapterId']),
          chapterName: content['chapterName']?.toString() ?? '',
          subjectId: _toInt(content['subjectId']),
          subjectName: content['subjectName']?.toString() ?? '',
          standardId: _toInt(content['standardId']),
          standardName: content['standardName']?.toString() ?? '',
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

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      // ============================================================
      // APP BAR
      // ============================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Newly Launched',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF101A35),
                height: 1.0,
              ),
            ),

            SizedBox(height: 4),

            Text(
              'Explore our latest quizzes',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF69758C),
                height: 1.0,
              ),
            ),
          ],
        ),
      ),

      // ============================================================
      // BODY
      // ============================================================
      body: SafeArea(child: _buildBody()),
    );
  }

  // ================================================================
  // BUILD BODY
  // ================================================================

  Widget _buildBody() {
    // ---------------------------------------------------------------
    // LOADING
    // ---------------------------------------------------------------

    if (isLoading) {
      return _buildLoading();
    }

    // ---------------------------------------------------------------
    // ERROR
    // ---------------------------------------------------------------

    if (errorMessage != null) {
      return _buildError();
    }

    // ---------------------------------------------------------------
    // NO DATA
    // ---------------------------------------------------------------

    if (newContent.isEmpty) {
      return _buildEmpty();
    }

    // ---------------------------------------------------------------
    // QUIZ LIST
    // ---------------------------------------------------------------

    return RefreshIndicator(
      color: const Color(0xFF5B4BDB),
      onRefresh: _fetchNewlyLaunchedQuizzes,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),

        children: [
          // ==========================================================
          // INTRO CARD
          // ==========================================================

          _buildIntroCard(),

          const SizedBox(height: 16),

          // ==========================================================
          // SECTION TITLE
          // ==========================================================
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Latest Quizzes',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEAFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${newContent.length} Quizzes',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5B4BDB),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ==========================================================
          // QUIZ CARDS
          // ==========================================================
          ...List.generate(newContent.length, (index) {
            final content = newContent[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildQuizCard(context, content),
            );
          }),
        ],
      ),
    );
  }

  // ================================================================
  // INTRO CARD
  // ================================================================

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),

        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2227D8), Color(0xFF5B3FE8), Color(0xFFB54DEB)],
        ),

        boxShadow: const [
          BoxShadow(
            color: Color(0x255B4BDB),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),

      child: Stack(
        children: [
          // ----------------------------------------------------------
          // DECORATIVE CIRCLE
          // ----------------------------------------------------------

          Positioned(
            right: -35,
            top: -45,
            child: Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            right: 25,
            bottom: -55,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // ----------------------------------------------------------
          // CONTENT
          // ----------------------------------------------------------
          Padding(
            padding: const EdgeInsets.only(right: 75),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),

                    const SizedBox(width: 7),

                    const Text(
                      'NEW ARRIVALS',
                      style: TextStyle(
                        color: Color(0xFFFFE9A8),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Text(
                  'Discover New Quizzes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Fresh questions are waiting for you.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFEDEBFF),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),

          // ----------------------------------------------------------
          // ICON
          // ----------------------------------------------------------
          Positioned(
            right: 5,
            top: 8,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.rocket_launch_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // QUIZ CARD
  // ================================================================

  Widget _buildQuizCard(BuildContext context, Map<String, dynamic> content) {
    final IconData icon = content['icon'] is IconData
        ? content['icon'] as IconData
        : Icons.quiz_outlined;

    final String title = content['title']?.toString() ?? 'Quiz';

    final String difficulty = content['difficulty']?.toString() ?? 'Easy';

    final int questions = _toInt(content['questions']);

    final int duration = _toInt(content['duration']);

    final String subjectName = content['subjectName']?.toString() ?? '';

    final String chapterName = content['chapterName']?.toString() ?? '';

    // --------------------------------------------------------------
    // CHECK LOCK
    // --------------------------------------------------------------

    final bool isLocked = _isQuizLocked(content);

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: () {
          _handleQuizTap(context, content);
        },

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

          child: Stack(
            children: [
              // ======================================================
              // ORIGINAL CARD CONTENT
              // ======================================================

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,

                children: [
                  // --------------------------------------------------
                  // ICON
                  // --------------------------------------------------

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

                  // --------------------------------------------------
                  // DETAILS
                  // --------------------------------------------------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // --------------------------------------------
                        // TITLE
                        // --------------------------------------------

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF10182E),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        // --------------------------------------------
                        // META
                        // --------------------------------------------
                        Row(
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              size: 14,
                              color: Color(0xFF758198),
                            ),

                            const SizedBox(width: 3),

                            Text(
                              '$questions Questions',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF5D6980),
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(width: 8),

                            const Icon(
                              Icons.schedule_outlined,
                              size: 14,
                              color: Color(0xFF758198),
                            ),

                            const SizedBox(width: 3),

                            Text(
                              '$duration mins',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF5D6980),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        // --------------------------------------------
                        // SUBJECT / CHAPTER
                        // --------------------------------------------
                        if (subjectName.isNotEmpty ||
                            chapterName.isNotEmpty) ...[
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

                  // --------------------------------------------------
                  // DIFFICULTY
                  // --------------------------------------------------
                  _buildDifficultyBadge(difficulty),
                ],
              ),

              // ======================================================
              // LOCK OVERLAY
              // ======================================================
              if (isLocked)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),

                    child: Stack(
                      children: [
                        // --------------------------------------------
                        // LIGHT BLUR
                        // --------------------------------------------

                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),

                          child: Container(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),

                        // --------------------------------------------
                        // CENTER LOCK
                        // --------------------------------------------
                        Center(
                          child: Container(
                            width: 52,
                            height: 52,

                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),

                            child: const Icon(
                              Icons.lock_rounded,
                              color: Color(0xFFEF8C00),
                              size: 28,
                            ),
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
  // BUILD SUBJECT / CHAPTER PATH
  // ================================================================

  String _buildPathText(String subject, String chapter) {
    if (subject.isNotEmpty && chapter.isNotEmpty) {
      return '$subject • $chapter';
    }

    if (subject.isNotEmpty) {
      return subject;
    }

    return chapter;
  }

  // ================================================================
  // DIFFICULTY BADGE
  // ================================================================

  Widget _buildDifficultyBadge(String difficulty) {
    final String value = difficulty.isEmpty ? 'Easy' : difficulty;

    Color backgroundColor;
    Color textColor;

    switch (value.toLowerCase()) {
      case 'hard':
        backgroundColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFD32F2F);
        break;

      case 'medium':
        backgroundColor = const Color(0xFFFFF4E5);
        textColor = const Color(0xFFEF8C00);
        break;

      case 'easy':
      default:
        backgroundColor = const Color(0xFFE8F7EF);
        textColor = const Color(0xFF1B8A4B);
        break;
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 50),

      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),

      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),

      child: Text(
        value,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // ================================================================
  // LOADING
  // ================================================================

  Widget _buildLoading() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),

      children: [
        // Intro skeleton

        Container(
          height: 108,
          decoration: BoxDecoration(
            color: const Color(0xFFEDEEF4),
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        const SizedBox(height: 18),

        Container(
          width: 140,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7ED),
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        const SizedBox(height: 12),

        ...List.generate(5, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildLoadingCard(),
          );
        }),
      ],
    );
  }

  // ================================================================
  // LOADING CARD
  // ================================================================

  Widget _buildLoadingCard() {
    return Container(
      height: 91,

      padding: const EdgeInsets.all(11),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),

      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFEDEEF4),
              borderRadius: BorderRadius.circular(15),
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Container(
                  width: 145,
                  height: 13,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7E8ED),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),

                const SizedBox(height: 9),

                Container(
                  width: 105,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEEF2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),

                const SizedBox(height: 7),

                Container(
                  width: 130,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F1F4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 50,
            height: 25,
            decoration: BoxDecoration(
              color: const Color(0xFFEDEEF3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ERROR
  // ================================================================

  Widget _buildError() {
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
                Icons.cloud_off_rounded,
                color: Color(0xFFC62828),
                size: 35,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Unable to load quizzes',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF20263A),
              ),
            ),

            const SizedBox(height: 7),

            Text(
              errorMessage ?? 'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF69758C),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              height: 40,

              child: ElevatedButton.icon(
                onPressed: _fetchNewlyLaunchedQuizzes,

                icon: const Icon(Icons.refresh_rounded, size: 17),

                label: const Text(
                  'Retry',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // EMPTY
  // ================================================================

  Widget _buildEmpty() {
    return RefreshIndicator(
      color: const Color(0xFF5B4BDB),

      onRefresh: _fetchNewlyLaunchedQuizzes,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),

              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDEAFF),
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.rocket_launch_outlined,
                      color: Color(0xFF5B4BDB),
                      size: 36,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'No newly launched quizzes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF252B3D),
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'New quizzes will appear here when they are added.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF737E92),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
