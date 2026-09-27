import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'quizzes.dart';
import '/../utils/api_constants.dart';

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
  // ============================================================
  // API URL
  // ============================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ============================================================
  // STATE
  // ============================================================

  List<Map<String, dynamic>> chapters = [];

  bool isLoading = true;
  String? errorMessage;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    fetchChapters();
  }

  // ============================================================
  // FETCH CHAPTERS FROM API
  // ============================================================

  Future<void> fetchChapters() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final uri = Uri.parse(
        '$baseUrl/chapters.php?subject_id=${widget.subjectId}',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned status code ${response.statusCode}',
        );
      }

      final Map<String, dynamic> responseData =
          jsonDecode(response.body);

      // ========================================================
      // CHECK API SUCCESS
      // ========================================================

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Failed to load chapters.',
        );
      }

      // ========================================================
      // GET DATA
      // ========================================================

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

      // ========================================================
      // UPDATE UI
      // ========================================================

      if (!mounted) return;

      setState(() {
        chapters = loadedChapters;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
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

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Text(
          widget.subjectName,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    // ----------------------------------------------------------
    // LOADING
    // ----------------------------------------------------------

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF4B3DB8),
        ),
      );
    }

    // ----------------------------------------------------------
    // ERROR
    // ----------------------------------------------------------

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.redAccent,
              ),

              const SizedBox(height: 16),

              const Text(
                'Unable to load chapters',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: fetchChapters,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4B3DB8),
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

    // ----------------------------------------------------------
    // EMPTY
    // ----------------------------------------------------------

    if (chapters.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchChapters,
        color: const Color(0xFF4B3DB8),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 220),

            Center(
              child: Text(
                'No chapters available.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // CHAPTER LIST
    // ----------------------------------------------------------

    return RefreshIndicator(
      onRefresh: fetchChapters,
      color: const Color(0xFF4B3DB8),

      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          30,
        ),

        itemCount: chapters.length,

        separatorBuilder: (context, index) {
          return const SizedBox(height: 12);
        },

        itemBuilder: (context, index) {
          final chapter = chapters[index];

          return _ChapterCard(
            chapter: chapter,

            onTap: () {
              final int chapterId =
                  int.tryParse(
                        chapter['id'].toString(),
                      ) ??
                      0;

              final String chapterName =
                  chapter['name']?.toString() ?? '';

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
          );
        },
      ),
    );
  }
}

// ============================================================
// CHAPTER CARD
// ============================================================

class _ChapterCard extends StatelessWidget {
  final Map<String, dynamic> chapter;
  final VoidCallback onTap;

  const _ChapterCard({
    required this.chapter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final int chapterNo =
        int.tryParse(
              chapter['chapter_no']?.toString() ?? '',
            ) ??
            0;

    final String chapterName =
        chapter['name']?.toString() ?? '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),

      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: Colors.grey.withValues(
              alpha: 0.08,
            ),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.05,
              ),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          children: [
            // --------------------------------------------------
            // CHAPTER NUMBER
            // --------------------------------------------------

            Container(
              width: 52,
              height: 52,

              decoration: const BoxDecoration(
                color: Color(0xFFE8E5FF),
                shape: BoxShape.circle,
              ),

              alignment: Alignment.center,

              child: Text(
                '$chapterNo',

                style: const TextStyle(
                  color: Color(0xFF4B3DB8),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 14),

            // --------------------------------------------------
            // CHAPTER NAME
            // --------------------------------------------------

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    'Chapter $chapterNo',

                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    chapterName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // --------------------------------------------------
            // ARROW
            // --------------------------------------------------

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: Color(0xFF4B3DB8),
            ),
          ],
        ),
      ),
    );
  }
}