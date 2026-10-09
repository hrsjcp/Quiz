import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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
  // SEARCH
  // ================================================================

  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {
        searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    fetchChapters();
  }

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ================================================================
  // FILTERED CHAPTERS
  // ================================================================

  List<Map<String, dynamic>> get filteredChapters {
    if (searchQuery.isEmpty) {
      return chapters;
    }

    return chapters.where((chapter) {
      final String name = chapter['name']?.toString().toLowerCase() ?? '';
      final String chapterNo =
          chapter['chapter_no']?.toString().toLowerCase() ?? '';
      final String chapterId = chapter['id']?.toString().toLowerCase() ?? '';

      return name.contains(searchQuery) ||
          chapterNo.contains(searchQuery) ||
          chapterId.contains(searchQuery);
    }).toList();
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
      // Read the logged-in user's ID from SharedPreferences.
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? userId = prefs.getString('user_code');

      if (userId == null || userId.trim().isEmpty) {
        throw Exception('User not logged in. Please log in and try again.');
      }

      final uri = Uri.parse('$baseUrl/chapters.php').replace(
        queryParameters: {
          'subject_id': widget.subjectId.toString(),
          'user_id': userId.trim(),
        },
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

            _buildSearch(),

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
      final dynamic value = chapter['quiz_count'] ?? chapter['tests_count'];

      if (value != null) {
        total += int.tryParse(value.toString()) ?? 0;
      }
    }

    return total;
  }

  // ================================================================
  // SEARCH
  // ================================================================

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDE5F3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(
                Icons.search_rounded,
                size: 25,
                color: Color(0xFF5E6C86),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF18223B),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: 'Search chapters...',
                    hintStyle: TextStyle(
                      color: Color(0xFF66738C),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (searchQuery.isNotEmpty)
                IconButton(
                  onPressed: _searchController.clear,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: Color(0xFF7A859A),
                  ),
                ),
              const SizedBox(width: 3),
            ],
          ),
        ),
      ),
    );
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
    // FILTERED RESULTS
    // --------------------------------------------------------------

    final List<Map<String, dynamic>> visibleChapters = filteredChapters;

    if (visibleChapters.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchChapters,
        color: const Color(0xFF2166E8),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: const [
            SizedBox(height: 150),
            Icon(Icons.search_off_rounded, size: 42, color: Color(0xFF8993A7)),
            SizedBox(height: 10),
            Center(
              child: Text(
                'No chapters found.',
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
          const SizedBox(height: 5),
          // ==========================================================
          // CHAPTER HEADER
          // ==========================================================
          _buildChapterHeader(),

          const SizedBox(height: 9),

          // ==========================================================
          // CHAPTERS
          // ==========================================================
          ...List.generate(visibleChapters.length, (index) {
            final chapter = visibleChapters[index];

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
  // CHAPTER HEADER
  // ================================================================

  Widget _buildChapterHeader() {
    return Row(
      children: [
        const SizedBox(width: 5),
        const Expanded(
          child: Text(
            'Chapters',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
            ),
          ),
        ),

        // // ----------------------------------------------------------
        // // ALL CHAPTERS
        // // ----------------------------------------------------------
        // Container(
        //   height: 40,
        //   padding: const EdgeInsets.symmetric(horizontal: 10),
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(14),
        //     border: Border.all(color: const Color(0xFFE3E9F3)),
        //   ),

        //   child: Row(
        //     children: const [
        //       Icon(Icons.swap_vert_rounded, size: 20, color: Color(0xFF172A51)),

        //       SizedBox(width: 5),

        //       Text(
        //         'All Chapters',
        //         style: TextStyle(
        //           fontSize: 11,
        //           fontWeight: FontWeight.w700,
        //           color: Color(0xFF253657),
        //         ),
        //       ),

        //       SizedBox(width: 3),

        //       Icon(
        //         Icons.keyboard_arrow_down_rounded,
        //         size: 19,
        //         color: Color(0xFF145DE0),
        //       ),
        //     ],
        //   ),
        // ),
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

  int _readInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final int chapterNo = _readInt(chapter['chapter_no']);
    final String chapterName = chapter['name']?.toString() ?? '';

    // API fields:
    // quiz_count: total quizzes/tests available for this chapter.
    // completed_quiz_count: distinct quizzes completed by the current user.
    final int quizCount = _readInt(chapter['quiz_count']);
    final int completedQuizCount = _readInt(chapter['completed_quiz_count']);

    final int safeCompletedCount = completedQuizCount
        .clamp(0, quizCount > 0 ? quizCount : 0)
        .toInt();
    final double completionProgress = quizCount > 0
        ? safeCompletedCount / quizCount
        : 0.0;
    final int completionPercentage = (completionProgress * 100).round();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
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
              // Chapter number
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

              // Chapter name and quiz completion progress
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
                    const SizedBox(height: 7),
                    _buildChapterMeta(
                      quizCount: quizCount,
                      completedQuizCount: safeCompletedCount,
                      progress: completionProgress,
                      percentage: completionPercentage,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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

  Widget _buildChapterMeta({
    required int quizCount,
    required int completedQuizCount,
    required double progress,
    required int percentage,
  }) {
    if (quizCount <= 0) {
      return const Text(
        'No tests available',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          color: Color(0xFF63718B),
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$quizCount Tests • $completedQuizCount Completed',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF63718B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFE7EDF6),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF2877EF),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF155DDB),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
