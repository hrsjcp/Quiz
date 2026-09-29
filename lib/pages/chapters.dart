import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'quizzes.dart';
import '../utils/api_constants.dart';

class ChaptersPage extends StatefulWidget {
  final int subjectId;
  final String subjectName;
  final int standardId;
  final String standardName;

  const ChaptersPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
    required this.standardId,
    required this.standardName,
  });

  @override
  State<ChaptersPage> createState() => _ChaptersPageState();
}

class _ChaptersPageState extends State<ChaptersPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ================================================================
  // STATE
  // ================================================================

  List<Map<String, dynamic>> chapters = [];

  bool isLoading = true;
  String? errorMessage;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();
    fetchChapters();
  }

  // ================================================================
  // FETCH CHAPTERS
  // ================================================================

  Future<void> fetchChapters() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final uri = Uri.parse(
        '$baseUrl/chapters.php?subject_id=${widget.subjectId}',
      );

      debugPrint('Chapters API URL: $uri');

      final response = await http.get(uri);

      debugPrint('Chapters API Status: ${response.statusCode}');

      debugPrint('Chapters API Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      // ============================================================
      // CHECK API SUCCESS
      // ============================================================

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Failed to load chapters.');
      }

      // ============================================================
      // GET DATA
      // ============================================================

      final dynamic data = responseData['data'];

      if (data is! List) {
        throw Exception('Invalid chapter data received from API.');
      }

      final List<Map<String, dynamic>> loadedChapters = [];

      for (final item in data) {
        if (item is Map<String, dynamic>) {
          loadedChapters.add(item);
        }
      }

      // ============================================================
      // UPDATE UI
      // ============================================================

      if (!mounted) return;

      setState(() {
        chapters = loadedChapters;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Chapters API Error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ================================================================
  // TOTAL CHAPTERS
  // ================================================================

  int get totalChapters {
    return chapters.length;
  }

  // ================================================================
  // COMPLETED CHAPTERS
  // ================================================================

  int get completedChapters {
    int completed = 0;

    for (final chapter in chapters) {
      final dynamic completedValue = chapter['completed'];

      final String status = chapter['status']?.toString().toLowerCase() ?? '';

      if (completedValue == true ||
          completedValue == 1 ||
          completedValue?.toString() == '1' ||
          status == 'completed') {
        completed++;
      }
    }

    return completed;
  }

  // ================================================================
  // PROGRESS
  // ================================================================

  double get progress {
    if (totalChapters == 0) {
      return 0;
    }

    return completedChapters / totalChapters;
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ----------------------------------------------------------
          // BACK BUTTON
          // ----------------------------------------------------------
          SizedBox(
            width: 30,
            height: 30,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: Color(0xFF17213C),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // ----------------------------------------------------------
          // SUBJECT ICON
          // ----------------------------------------------------------
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF2166E8),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2166E8).withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 31,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 10),

          // ----------------------------------------------------------
          // SUBJECT DETAILS
          // ----------------------------------------------------------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                    height: 1.1,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  _buildSubjectSummary(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5A6986),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SUBJECT SUMMARY
  // ================================================================

  String _buildSubjectSummary() {
    final int testsCount = _getTotalTests();

    if (testsCount > 0) {
      return '$testsCount Tests • '
          '$totalChapters Chapters';
    }

    return '$totalChapters Chapters';
  }

  // ================================================================
  // TOTAL TESTS
  // ================================================================

  int _getTotalTests() {
    int total = 0;

    for (final chapter in chapters) {
      final dynamic value = chapter['tests_count'];

      if (value != null) {
        total += int.tryParse(value.toString()) ?? 0;
      }
    }

    return total;
  }

  // ================================================================
  // BODY
  // ================================================================

  Widget _buildBody() {
    // --------------------------------------------------------------
    // LOADING
    // --------------------------------------------------------------

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2166E8),
          strokeWidth: 2.2,
        ),
      );
    }

    // --------------------------------------------------------------
    // ERROR
    // --------------------------------------------------------------

    if (errorMessage != null) {
      return _buildErrorState();
    }

    // --------------------------------------------------------------
    // EMPTY
    // --------------------------------------------------------------

    if (chapters.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchChapters,
        color: const Color(0xFF2166E8),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: const [
            SizedBox(height: 200),

            Icon(Icons.menu_book_outlined, size: 42, color: Color(0xFF8993A7)),

            SizedBox(height: 10),

            Center(
              child: Text(
                'No chapters available.',
                style: TextStyle(fontSize: 13, color: Color(0xFF626E84)),
              ),
            ),
          ],
        ),
      );
    }

    // --------------------------------------------------------------
    // MAIN CONTENT
    // --------------------------------------------------------------

    return RefreshIndicator(
      onRefresh: fetchChapters,
      color: const Color(0xFF2166E8),

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),

        padding: const EdgeInsets.fromLTRB(15, 3, 15, 20),

        children: [
          // ==========================================================
          // PROGRESS CARD
          // ==========================================================
          _buildProgressCard(),

          const SizedBox(height: 20),

          // ==========================================================
          // CHAPTER HEADER
          // ==========================================================
          _buildChapterHeader(),

          const SizedBox(height: 9),

          // ==========================================================
          // CHAPTERS
          // ==========================================================
          ...List.generate(chapters.length, (index) {
            final chapter = chapters[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ChapterCard(
                chapter: chapter,
                onTap: () {
                  final int chapterId =
                      int.tryParse(chapter['id'].toString()) ?? 0;

                  final String chapterName = chapter['name']?.toString() ?? '';

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizzesPage(
                        chapterId: chapterId,
                        chapterName: chapterName,
                        subjectId: widget.subjectId,
                        subjectName: widget.subjectName,
                        standardId: widget.standardId,
                        standardName: widget.standardName,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // ================================================================
  // PROGRESS CARD
  // ================================================================

  Widget _buildProgressCard() {
    final int completed = completedChapters;

    final int total = totalChapters;

    final int percentage = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF5FF), Color(0xFFF3F8FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCEBFC)),
      ),

      child: Row(
        children: [
          // ==========================================================
          // PROGRESS
          // ==========================================================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),

                const SizedBox(height: 9),

                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 9,
                          backgroundColor: const Color(0xFFDDE4EF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF2877EF),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 9),

                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF155DDB),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 7),

                Text(
                  '$completed of $total '
                  'chapters completed',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5B6B88),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // ==========================================================
          // DIVIDER
          // ==========================================================
          Container(width: 1, height: 65, color: const Color(0xFFD1DFF0)),

          const SizedBox(width: 10),

          // ==========================================================
          // TROPHY
          // ==========================================================
          SizedBox(
            width: 78,
            child: Column(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF7E4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 24,
                    color: Color(0xFFF4A900),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  completed > 0 ? 'Keep going!' : 'Start learning!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // CHAPTER HEADER
  // ================================================================

  Widget _buildChapterHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Chapters',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
            ),
          ),
        ),

        // ----------------------------------------------------------
        // ALL CHAPTERS
        // ----------------------------------------------------------
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E9F3)),
          ),

          child: Row(
            children: const [
              Icon(Icons.swap_vert_rounded, size: 20, color: Color(0xFF172A51)),

              SizedBox(width: 5),

              Text(
                'All Chapters',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF253657),
                ),
              ),

              SizedBox(width: 3),

              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 19,
                color: Color(0xFF145DE0),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================================================================
  // ERROR STATE
  // ================================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      onRefresh: fetchChapters,
      color: const Color(0xFF2166E8),

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),

        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.20),

          const Icon(
            Icons.cloud_off_rounded,
            size: 42,
            color: Color(0xFF8A94A8),
          ),

          const SizedBox(height: 10),

          const Text(
            'Unable to load chapters',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
            ),
          ),

          const SizedBox(height: 6),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF66728A),
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Center(
            child: SizedBox(
              height: 36,
              child: ElevatedButton.icon(
                onPressed: fetchChapters,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text(
                  'Retry',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2166E8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ====================================================================
// CHAPTER CARD
// ====================================================================

class _ChapterCard extends StatelessWidget {
  final Map<String, dynamic> chapter;
  final VoidCallback onTap;

  const _ChapterCard({required this.chapter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final int chapterNo =
        int.tryParse(chapter['chapter_no']?.toString() ?? '') ?? 0;

    final String chapterName = chapter['name']?.toString() ?? '';

    // --------------------------------------------------------------
    // OPTIONAL API VALUES
    // --------------------------------------------------------------

    final int testsCount =
        int.tryParse(chapter['tests_count']?.toString() ?? '') ?? 0;

    final int questionsCount =
        int.tryParse(chapter['questions_count']?.toString() ?? '') ?? 0;

    final String status =
        chapter['status']?.toString().toLowerCase() ?? 'not_started';

    final bool isCompleted =
        status == 'completed' ||
        chapter['completed'] == true ||
        chapter['completed'] == 1 ||
        chapter['completed']?.toString() == '1';

    final bool isInProgress =
        status == 'in_progress' ||
        status == 'in-progress' ||
        status == 'progress';

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),

        child: Container(
          constraints: const BoxConstraints(minHeight: 88),

          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(16),

            border: Border.all(color: const Color(0xFFE7ECF4)),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Row(
            children: [
              // ======================================================
              // CHAPTER NUMBER
              // ======================================================
              Container(
                width: 50,
                height: 50,

                decoration: const BoxDecoration(
                  color: Color(0xFFEAF4FF),
                  shape: BoxShape.circle,
                ),

                alignment: Alignment.center,

                child: Text(
                  '$chapterNo',
                  style: const TextStyle(
                    color: Color(0xFF145CD5),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // ======================================================
              // CHAPTER DETAILS
              // ======================================================
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapterName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF101A35),
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 4),

                    _buildChapterMeta(
                      testsCount: testsCount,
                      questionsCount: questionsCount,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              // ======================================================
              // STATUS
              // ======================================================
              _ChapterStatusBadge(
                status: isCompleted
                    ? 'completed'
                    : isInProgress
                    ? 'in_progress'
                    : 'not_started',
              ),

              const SizedBox(width: 5),

              // ======================================================
              // ARROW
              // ======================================================
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Color(0xFF53617B),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // CHAPTER META
  // ================================================================

  Widget _buildChapterMeta({
    required int testsCount,
    required int questionsCount,
  }) {
    if (testsCount > 0 && questionsCount > 0) {
      return Text(
        '$testsCount Tests • '
        '$questionsCount Questions',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF63718B),
          fontWeight: FontWeight.w500,
        ),
      );
    }

    if (testsCount > 0) {
      return Text(
        '$testsCount Tests',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF63718B),
          fontWeight: FontWeight.w500,
        ),
      );
    }

    if (questionsCount > 0) {
      return Text(
        '$questionsCount Questions',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF63718B),
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return const Text(
      'Explore chapter',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 11,
        color: Color(0xFF63718B),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

// ====================================================================
// CHAPTER STATUS BADGE
// ====================================================================

class _ChapterStatusBadge extends StatelessWidget {
  final String status;

  const _ChapterStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    // --------------------------------------------------------------
    // COMPLETED
    // --------------------------------------------------------------

    if (status == 'completed') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),

        decoration: BoxDecoration(
          color: const Color(0xFFE3F9EF),
          borderRadius: BorderRadius.circular(10),
        ),

        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: Color(0xFF0EAC73),
            ),

            SizedBox(width: 4),

            Text(
              'Completed',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0E9C69),
              ),
            ),
          ],
        ),
      );
    }

    // --------------------------------------------------------------
    // IN PROGRESS
    // --------------------------------------------------------------

    if (status == 'in_progress') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),

        decoration: BoxDecoration(
          color: const Color(0xFFE7F0FF),
          borderRadius: BorderRadius.circular(10),
        ),

        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.play_circle_fill_rounded,
              size: 16,
              color: Color(0xFF2166E8),
            ),

            SizedBox(width: 4),

            Text(
              'In Progress',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1763DF),
              ),
            ),
          ],
        ),
      );
    }

    // --------------------------------------------------------------
    // NOT STARTED
    // --------------------------------------------------------------

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),

      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F7),
        borderRadius: BorderRadius.circular(10),
      ),

      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 15, color: Color(0xFF5E6B82)),

          SizedBox(width: 4),

          Text(
            'Not Started',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: Color(0xFF526079),
            ),
          ),
        ],
      ),
    );
  }
}
