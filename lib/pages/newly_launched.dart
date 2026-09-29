import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/api_constants.dart';

import '../widgets/new_feature_card.dart';
import 'quiz_details.dart';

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

  static const String apiUrl =
      '$baseUrl/newly-launched.php';

  // ================================================================
  // VARIABLES
  // ================================================================

  List<Map<String, dynamic>> newContent = [];

  bool isLoading = true;
  String? errorMessage;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _fetchNewlyLaunchedQuizzes();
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
      backgroundColor: const Color(0xFFF7F7FB),

      // ================================================================
      // APP BAR
      // ================================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Text(
          'Newly Launched',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      // ================================================================
      // BODY
      // ================================================================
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
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5B4BDB)),
      );
    }

    // ---------------------------------------------------------------
    // ERROR
    // ---------------------------------------------------------------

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
                onPressed: _fetchNewlyLaunchedQuizzes,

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

    // ---------------------------------------------------------------
    // NO DATA
    // ---------------------------------------------------------------

    if (newContent.isEmpty) {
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
                'No newly launched quizzes',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'New quizzes will appear here when they are added.',
                textAlign: TextAlign.center,

                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // ---------------------------------------------------------------
    // QUIZ LIST
    // ---------------------------------------------------------------

    return RefreshIndicator(
      color: const Color(0xFF5B4BDB),

      onRefresh: _fetchNewlyLaunchedQuizzes,

      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

        itemCount: newContent.length,

        separatorBuilder: (context, index) {
          return const SizedBox(height: 14);
        },

        itemBuilder: (context, index) {
          final content = newContent[index];

          return SizedBox(
            height: 190,

            child: NewFeatureCard(
              content: content,

              onTap: () {
                _openQuizDetails(context, content);
              },
            ),
          );
        },
      ),
    );
  }
}
