import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/api_constants.dart';

class ReviewTestPage extends StatefulWidget {
  final String attemptId;

  const ReviewTestPage({super.key, required this.attemptId});

  @override
  State<ReviewTestPage> createState() => _ReviewTestPageState();
}

class _ReviewTestPageState extends State<ReviewTestPage> {
  static const secureStorage = FlutterSecureStorage();
  // ================================================================
  // State
  // ================================================================

  bool _isLoading = true;
  bool _isRefreshing = false;

  String? _errorMessage;

  Map<String, dynamic>? _attempt;

  List<Map<String, dynamic>> _questions = [];

  int _currentQuestionIndex = 0;

  // ================================================================
  // Lifecycle
  // ================================================================

  @override
  void initState() {
    super.initState();
    _fetchReviewTest();
  }

  // ================================================================
  // API
  // ================================================================

  Future<void> _fetchReviewTest({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isRefreshing = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/review-test.php'
        '?attempt_id=${Uri.encodeComponent(widget.attemptId)}',
      );

      debugPrint('Review Test URL: $uri');

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http.get(
        uri,
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );

      debugPrint(
        'Review Test Response: '
        '${response.statusCode} ${response.body}',
      );

      if (response.body.trim().isEmpty) {
        throw Exception('Empty response received from server.');
      }

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Invalid JSON response received from server.');
      }

      if (response.statusCode != 200) {
        throw Exception(
          decoded is Map && decoded['message'] != null
              ? decoded['message'].toString()
              : 'Failed to load test review.',
        );
      }

      if (decoded is! Map) {
        throw Exception('Invalid API response format.');
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to load test review.',
        );
      }

      final data = decoded['data'];

      if (data is! Map) {
        throw Exception('Invalid review data received.');
      }

      final attemptData = data['attempt'];

      if (attemptData is! Map) {
        throw Exception('Attempt information is missing.');
      }

      final questionsData = data['questions'];

      if (questionsData is! List) {
        throw Exception('Question review data is missing.');
      }

      final List<Map<String, dynamic>> parsedQuestions = [];

      for (final item in questionsData) {
        if (item is Map) {
          parsedQuestions.add(Map<String, dynamic>.from(item));
        }
      }

      if (parsedQuestions.isEmpty) {
        throw Exception('No questions are available for review.');
      }

      if (!mounted) return;

      setState(() {
        _attempt = Map<String, dynamic>.from(attemptData);

        _questions = parsedQuestions;

        // Keep current question valid after refresh.
        if (_currentQuestionIndex >= _questions.length) {
          _currentQuestionIndex = _questions.length - 1;
        }

        if (_currentQuestionIndex < 0) {
          _currentQuestionIndex = 0;
        }

        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint('Review Test Error: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ================================================================
  // Current question
  // ================================================================

  Map<String, dynamic>? get _currentQuestion {
    if (_questions.isEmpty) {
      return null;
    }

    if (_currentQuestionIndex < 0 ||
        _currentQuestionIndex >= _questions.length) {
      return null;
    }

    return _questions[_currentQuestionIndex];
  }

  // ================================================================
  // Navigation
  // ================================================================

  void _goToQuestion(int index) {
    if (index < 0 || index >= _questions.length) {
      return;
    }

    setState(() {
      _currentQuestionIndex = index;
    });
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  // ================================================================
  // Helpers
  // ================================================================

  String _getString(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value == null) {
      return '';
    }

    return value.toString();
  }

  bool _getBool(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }

    return false;
  }

  int _getInt(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _getDouble(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  // ================================================================
  // Time formatting
  // ================================================================

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainingSeconds = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${remainingSeconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // ================================================================
  // Answer status
  // ================================================================

  String _getAnswerStatus(Map<String, dynamic> question) {
    return _getString(question, 'answer_status').toLowerCase();
  }

  Color _getStatusColor(Map<String, dynamic> question) {
    final status = _getAnswerStatus(question);

    switch (status) {
      case 'correct':
        return Colors.green;

      case 'incorrect':
        return Colors.red;

      case 'unanswered':
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(Map<String, dynamic> question) {
    final status = _getAnswerStatus(question);

    switch (status) {
      case 'correct':
        return Icons.check_circle;

      case 'incorrect':
        return Icons.cancel;

      case 'unanswered':
        return Icons.help_outline;

      default:
        return Icons.circle_outlined;
    }
  }

  String _getStatusText(Map<String, dynamic> question) {
    final status = _getAnswerStatus(question);

    switch (status) {
      case 'correct':
        return 'Correct';

      case 'incorrect':
        return 'Incorrect';

      case 'unanswered':
        return 'Not Answered';

      default:
        return 'Unknown';
    }
  }

  // ================================================================
  // Option helpers
  // ================================================================

  String _getOptionText(Map<String, dynamic> question, String option) {
    return _getString(question, option);
  }

  bool _isSelected(Map<String, dynamic> question, String option) {
    return _getString(question, 'selected_answer') == option;
  }

  bool _isCorrectAnswer(Map<String, dynamic> question, String option) {
    return _getString(question, 'correct_answer') == option;
  }

  // ================================================================
  // UI
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2937),
        title: const Text(
          'Review Answers',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _isRefreshing
                ? null
                : () {
                    // _fetchReviewTest(isRefresh: true);
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.home_outlined, size: 22),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_questions.isEmpty || _attempt == null) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () {
        return _fetchReviewTest(isRefresh: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildResultSummary(),

          const SizedBox(height: 16),

          _buildQuestionNavigator(),

          const SizedBox(height: 16),

          _buildQuestionCard(),

          const SizedBox(height: 16),

          _buildNavigationButtons(),
        ],
      ),
    );
  }

  // ================================================================
  // Result summary
  // ================================================================

  Widget _buildResultSummary() {
    final totalQuestions = _getInt(_attempt!, 'total_questions');

    final answeredQuestions = _getInt(_attempt!, 'answered_questions');

    final correctAnswers = _getInt(_attempt!, 'correct_answers');

    final totalMarks = _getInt(_attempt!, 'total_marks');

    final obtainedMarks = _getInt(_attempt!, 'obtained_marks');

    final percentage = _getDouble(_attempt!, 'percentage');

    final timeTaken = _getInt(_attempt!, 'time_taken_seconds');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color: Colors.green,
                  size: 25,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Completed',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Attempt ID: ${widget.attemptId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  label: 'Score',
                  value: '$obtainedMarks/$totalMarks',
                  icon: Icons.star_outline,
                  iconColor: Colors.orange,
                ),
              ),

              Expanded(
                child: _buildSummaryItem(
                  label: 'Percentage',
                  value: '${percentage.toStringAsFixed(2)}%',
                  icon: Icons.percent,
                  iconColor: Colors.blue,
                ),
              ),

              Expanded(
                child: _buildSummaryItem(
                  label: 'Correct',
                  value: '$correctAnswers/$totalQuestions',
                  icon: Icons.check_circle_outline,
                  iconColor: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Icon(Icons.timer_outlined, size: 16, color: Colors.grey.shade600),

              const SizedBox(width: 6),

              Text(
                'Time Taken: ${_formatTime(timeTaken)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const Spacer(),

              Text(
                'Answered: $answeredQuestions',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 21),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),

        const SizedBox(height: 2),

        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // ================================================================
  // Question navigator
  // ================================================================

  Widget _buildQuestionNavigator() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Questions',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),

              const Spacer(),

              Text(
                '${_currentQuestionIndex + 1}'
                ' / '
                '${_questions.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_questions.length, (index) {
              final question = _questions[index];

              final isCurrent = index == _currentQuestionIndex;

              final statusColor = _getStatusColor(question);

              return InkWell(
                onTap: () {
                  _goToQuestion(index);
                },
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? statusColor
                        : statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: statusColor,
                      width: isCurrent ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isCurrent ? Colors.white : statusColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _buildLegendItem(color: Colors.green, label: 'Correct'),
              _buildLegendItem(color: Colors.red, label: 'Incorrect'),
              _buildLegendItem(color: Colors.orange, label: 'Not Answered'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 5),

        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // ================================================================
  // Question card
  // ================================================================

  Widget _buildQuestionCard() {
    final question = _currentQuestion!;

    final questionOrder = _getInt(question, 'question_order');

    final title = _getString(question, 'title');

    final statusColor = _getStatusColor(question);

    final statusIcon = _getStatusIcon(question);

    final statusText = _getStatusText(question);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------------------------------------
            // Question header
            // ------------------------------------------------------
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Question $questionOrder',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                ),

                const Spacer(),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),

                      const SizedBox(width: 4),

                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ------------------------------------------------------
            // Question title
            // ------------------------------------------------------
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),

            const SizedBox(height: 20),

            // ------------------------------------------------------
            // Options
            // ------------------------------------------------------
            _buildOption(
              question: question,
              optionKey: 'option1',
              optionLabel: 'A',
            ),

            const SizedBox(height: 10),

            _buildOption(
              question: question,
              optionKey: 'option2',
              optionLabel: 'B',
            ),

            const SizedBox(height: 10),

            _buildOption(
              question: question,
              optionKey: 'option3',
              optionLabel: 'C',
            ),

            const SizedBox(height: 10),

            _buildOption(
              question: question,
              optionKey: 'option4',
              optionLabel: 'D',
            ),

            const SizedBox(height: 18),

            // ------------------------------------------------------
            // Answer information
            // ------------------------------------------------------
            _buildAnswerInformation(question),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // Option
  // ================================================================

  Widget _buildOption({
    required Map<String, dynamic> question,
    required String optionKey,
    required String optionLabel,
  }) {
    final optionText = _getOptionText(question, optionKey);

    final selected = _isSelected(question, optionKey);

    final correct = _isCorrectAnswer(question, optionKey);

    final isIncorrectSelected = selected && !correct;

    Color backgroundColor = Colors.white;

    Color borderColor = const Color(0xFFE5E7EB);

    Color labelBackground = const Color(0xFFF3F4F6);

    Color labelColor = const Color(0xFF4B5563);

    Color textColor = const Color(0xFF374151);

    IconData? trailingIcon;

    Color? trailingColor;

    // --------------------------------------------------------------
    // Correct answer
    // --------------------------------------------------------------

    if (correct) {
      backgroundColor = Colors.green.withValues(alpha: 0.08);

      borderColor = Colors.green;

      labelBackground = Colors.green.withValues(alpha: 0.15);

      labelColor = Colors.green.shade700;

      trailingIcon = Icons.check_circle;

      trailingColor = Colors.green;
    }

    // --------------------------------------------------------------
    // Selected but incorrect
    // --------------------------------------------------------------

    if (isIncorrectSelected) {
      backgroundColor = Colors.red.withValues(alpha: 0.08);

      borderColor = Colors.red;

      labelBackground = Colors.red.withValues(alpha: 0.15);

      labelColor = Colors.red.shade700;

      trailingIcon = Icons.cancel;

      trailingColor = Colors.red;
    }

    // --------------------------------------------------------------
    // Selected correct
    // --------------------------------------------------------------

    if (selected && correct) {
      textColor = Colors.green.shade900;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: selected || correct ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // --------------------------------------------------------
          // Option label
          // --------------------------------------------------------
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: labelBackground,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                optionLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
            ),
          ),

          const SizedBox(width: 11),

          // --------------------------------------------------------
          // Option text
          // --------------------------------------------------------
          Expanded(
            child: Text(
              optionText,
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                fontWeight: selected || correct
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: textColor,
              ),
            ),
          ),

          // --------------------------------------------------------
          // Status icon
          // --------------------------------------------------------
          if (trailingIcon != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(trailingIcon, size: 20, color: trailingColor),
            ),
        ],
      ),
    );
  }

  // ================================================================
  // Answer information
  // ================================================================

  Widget _buildAnswerInformation(Map<String, dynamic> question) {
    final isAnswered = _getBool(question, 'is_answered');

    final isCorrect = _getBool(question, 'is_correct');

    final selectedAnswer = _getString(question, 'selected_answer');

    final correctAnswer = _getString(question, 'correct_answer');

    if (!isAnswered) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.30)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: Colors.orange, size: 20),

            const SizedBox(width: 9),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Not Answered',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.orange,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    'You did not answer this question.',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    'Correct Answer: '
                    '${_getOptionLabel(correctAnswer)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isCorrect) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withValues(alpha: 0.30)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 20,
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Correct Answer',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    'Your answer is correct.',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cancel_outlined, color: Colors.red, size: 20),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Incorrect Answer',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Your Answer: '
                  '${_getOptionLabel(selectedAnswer)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Correct Answer: '
                  '${_getOptionLabel(correctAnswer)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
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
  // Option label
  // ================================================================

  String _getOptionLabel(String option) {
    switch (option) {
      case 'option1':
        return 'A';

      case 'option2':
        return 'B';

      case 'option3':
        return 'C';

      case 'option4':
        return 'D';

      default:
        return '-';
    }
  }

  // ================================================================
  // Navigation buttons
  // ================================================================

  Widget _buildNavigationButtons() {
    final isFirst = _currentQuestionIndex == 0;

    final isLast = _currentQuestionIndex == _questions.length - 1;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isFirst ? null : _previousQuestion,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Previous'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: ElevatedButton.icon(
            onPressed: isLast ? null : _nextQuestion,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Next'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================================================================
  // Error state
  // ================================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 36,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Unable to Load Review',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 8),

            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                _fetchReviewTest();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // Empty state
  // ================================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 16),

            const Text(
              'No Review Available',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 8),

            Text(
              'There are no answers available '
              'for this test.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
