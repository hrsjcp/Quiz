import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';
import 'started_quiz.dart';

class QuizDetailsPage extends StatefulWidget {
  final int quizId;
  final String quizTitle;
  final String description;
  final int questions;
  final int duration;
  final String difficulty;

  final int chapterId;
  final String chapterName;

  final int subjectId;
  final String subjectName;

  final int standardId;
  final String standardName;

  const QuizDetailsPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.description,
    required this.questions,
    required this.duration,
    required this.difficulty,
    required this.chapterId,
    required this.chapterName,
    required this.subjectId,
    required this.subjectName,
    required this.standardId,
    required this.standardName,
  });

  @override
  State<QuizDetailsPage> createState() => _QuizDetailsPageState();
}

class _QuizDetailsPageState extends State<QuizDetailsPage> {
  bool _instructionsRead = false;
  bool _isStartingQuiz = false;

  Color _getDifficultyColor() {
    switch (widget.difficulty) {
      case 'Easy':
        return const Color(0xFF2E7D32);

      case 'Medium':
        return const Color(0xFFE65100);

      case 'Hard':
        return const Color(0xFFC62828);

      default:
        return const Color(0xFF4B3DB8);
    }
  }

  Future<void> _startQuiz() async {
    // Make sure the user is logged in
    final prefs = await SharedPreferences.getInstance();

    final userId = prefs.getString('user_code');

    if (userId == null || userId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login before starting the quiz.')),
      );

      return;
    }

    setState(() {
      _isStartingQuiz = true;
    });

    try {
      final url = '${ApiConstants.baseUrl}/start-quiz.php';

      final requestBody = {'user_id': userId, 'quiz_id': widget.quizId};

      debugPrint('----------------------------------------');
      debugPrint('START QUIZ API');
      debugPrint('URL: $url');
      debugPrint('Request Body: ${jsonEncode(requestBody)}');
      debugPrint('----------------------------------------');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('START QUIZ RESPONSE');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('----------------------------------------');

      Map<String, dynamic> data;

      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        debugPrint('JSON Decode Error: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invalid response from server.\n'
              'HTTP ${response.statusCode}',
            ),
          ),
        );

        return;
      }

      if (response.statusCode == 201 && data['success'] == true) {
        final attempt = data['attempt'];

        if (attempt == null || attempt['attempt_id'] == null) {
          debugPrint('ERROR: attempt_id missing from API response.');

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Quiz started, but attempt ID was not returned by server.',
              ),
            ),
          );

          return;
        }

        final String attemptId = attempt['attempt_id'].toString();

        debugPrint('Quiz started successfully.');
        debugPrint('Attempt ID: $attemptId');

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StartedQuizPage(
              quizId: widget.quizId,
              quizTitle: widget.quizTitle,
              chapterId: widget.chapterId,
              chapterName: widget.chapterName,
              subjectName: widget.subjectName,
              difficulty: widget.difficulty,
              questions: widget.questions,
              duration: widget.duration,
              attemptId: attemptId,
            ),
          ),
        );
      } else {
        final String message =
            data['message']?.toString() ?? 'Unable to start quiz.';

        debugPrint('Start quiz failed: $message');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$message\nHTTP ${response.statusCode}'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('START QUIZ EXCEPTION: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to start quiz.\n$e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isStartingQuiz = false;
        });
      }
    }
  }

  void _showStartQuizConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.quiz_outlined, color: Color(0xFF5B4BDB), size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Start Quiz?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you ready to start "${widget.quizTitle}"?',
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            // CANCEL
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5B4BDB),
                side: const BorderSide(color: Color(0xFF5B4BDB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),

            // YES, START
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                if (!_isStartingQuiz) {
                  _startQuiz();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BDB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Yes, Start',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final difficultyColor = _getDifficultyColor();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Quiz Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==================================================
                    // QUIZ HEADER
                    // ==================================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF5B4BDB), Color(0xFF7B6CE0)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF5B4BDB,
                            ).withValues(alpha: 0.20),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Quiz icon
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.quiz_outlined,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),

                          const SizedBox(height: 18),

                          Text(
                            widget.quizTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            widget.description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ==================================================
                    // QUIZ INFORMATION
                    // ==================================================
                    const Text(
                      'Quiz Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.help_outline_rounded,
                            title: 'Questions',
                            value: '${widget.questions}',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _InfoCard(
                            icon: Icons.timer_outlined,
                            title: 'Duration',
                            value: '${widget.duration} Min',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.bar_chart_rounded,
                            title: 'Difficulty',
                            value: widget.difficulty,
                            valueColor: difficultyColor,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _InfoCard(
                            icon: Icons.quiz_outlined,
                            title: 'Quiz Type',
                            value: 'MCQ',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ==================================================
                    // QUIZ PATH
                    // ==================================================
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _PathRow(
                            icon: Icons.school_outlined,
                            title: 'Standard',
                            value: widget.standardName,
                          ),

                          const Divider(height: 24),

                          _PathRow(
                            icon: Icons.menu_book_outlined,
                            title: 'Subject',
                            value: widget.subjectName,
                          ),

                          const Divider(height: 24),

                          _PathRow(
                            icon: Icons.book_outlined,
                            title: 'Chapter',
                            value: widget.chapterName,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    // ==================================================
                    // INSTRUCTIONS
                    // ==================================================
                    const Text(
                      'Instructions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.08),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InstructionItem(
                            text:
                                'Read each question carefully before answering.',
                          ),

                          _InstructionItem(
                            text: 'Select one option for each question.',
                          ),

                          _InstructionItem(
                            text:
                                'You can review your answers before submitting.',
                          ),

                          _InstructionItem(
                            text:
                                'The quiz will automatically end when the timer reaches zero.',
                          ),

                          _InstructionItem(
                            text:
                                'Make sure you have a stable connection before starting.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ========================================================
            // INSTRUCTION CHECKBOX + START QUIZ BUTTON
            // ========================================================
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7FB),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // ==================================================
                  // READ INSTRUCTIONS CHECKBOX
                  // ==================================================
                  InkWell(
                    onTap: () {
                      setState(() {
                        _instructionsRead = !_instructionsRead;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _instructionsRead,
                            activeColor: const Color(0xFF5B4BDB),
                            checkColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _instructionsRead = value ?? false;
                              });
                            },
                          ),

                          const SizedBox(width: 4),

                          const Expanded(
                            child: Text(
                              'I have read all the instructions',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF333333),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ==================================================
                  // START QUIZ BUTTON
                  // ==================================================
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _instructionsRead
                          ? () {
                              debugPrint('Starting Quiz: ${widget.quizId}');
                              debugPrint('Standard: ${widget.standardId}');
                              debugPrint('Subject: ${widget.subjectId}');
                              debugPrint('Chapter: ${widget.chapterId}');

                              _showStartQuizConfirmation(context);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B4BDB),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFD5D5DC),
                        disabledForegroundColor: const Color(0xFF8A8A92),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded, size: 24),

                          SizedBox(width: 8),

                          Text(
                            'Start Quiz',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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

// ================================================================
// INFORMATION CARD
// ================================================================

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // --------------------------------------------------
          // ICON
          // --------------------------------------------------
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFFE8E5FF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 21, color: const Color(0xFF4B3DB8)),
          ),

          const SizedBox(width: 10),

          // --------------------------------------------------
          // TITLE + VALUE
          // --------------------------------------------------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? const Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// PATH ROW
// ================================================================

class _PathRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _PathRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: Color(0xFFE8E5FF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 21, color: const Color(0xFF4B3DB8)),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ================================================================
// INSTRUCTION ITEM
// ================================================================

class _InstructionItem extends StatelessWidget {
  final String text;

  const _InstructionItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: Color(0xFF5B4BDB),
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
