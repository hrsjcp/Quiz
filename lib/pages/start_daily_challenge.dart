import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/api_constants.dart';

class StartDailyChallengePage extends StatefulWidget {
  final int challengeId;
  final String title;
  final int totalQuestions;
  final int durationMinutes;
  final List<Map<String, dynamic>> questionsData;

  const StartDailyChallengePage({
    super.key,
    required this.challengeId,
    required this.title,
    required this.totalQuestions,
    required this.durationMinutes,
    required this.questionsData,
  });

  @override
  State<StartDailyChallengePage> createState() =>
      _StartDailyChallengePageState();
}

class _StartDailyChallengePageState extends State<StartDailyChallengePage> {
  static const secureStorage = FlutterSecureStorage();
  // ===========================================================================
  // COLORS
  // ===========================================================================

  static const Color darkTeal = Color(0xFF00695C);
  static const Color teal = Color(0xFF00897B);

  static const Color lightMint = Color(0xFFE8F5E9);
  static const Color mint = Color(0xFFB2DFDB);

  static const Color red = Color(0xFFE53935);

  // ===========================================================================
  // QUESTIONS
  // ===========================================================================

  late List<Map<String, dynamic>> _questions;

  // ===========================================================================
  // ANSWERS
  //
  // 0 = no answer
  // 1 = option 1
  // 2 = option 2
  // 3 = option 3
  // 4 = option 4
  // ===========================================================================

  late List<int?> _selectedAnswers;

  // ===========================================================================
  // QUESTION INDEX
  // ===========================================================================

  int _currentQuestionIndex = 0;

  // ===========================================================================
  // TIMER
  // ===========================================================================

  Timer? _timer;

  late Duration _remainingTime;

  // ===========================================================================
  // SUBMISSION
  // ===========================================================================

  static const String submitDailyChallengeApiUrl =
      '${ApiConstants.baseUrl}/submit-daily-challenge.php';

  bool _quizSubmitted = false;

  bool _isSubmitting = false;

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    _questions = List<Map<String, dynamic>>.from(widget.questionsData);

    _selectedAnswers = List<int?>.filled(_questions.length, null);

    _remainingTime = Duration(minutes: widget.durationMinutes);

    _startTimer();
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }

  // ===========================================================================
  // TIMER
  // ===========================================================================

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _quizSubmitted) {
        return;
      }

      if (_remainingTime.inSeconds <= 1) {
        _timer?.cancel();

        setState(() {
          _remainingTime = Duration.zero;
        });

        _submitQuiz(autoSubmit: true);

        return;
      }

      setState(() {
        _remainingTime -= const Duration(seconds: 1);
      });
    });
  }

  // ===========================================================================
  // CURRENT QUESTION
  // ===========================================================================

  Map<String, dynamic> get _currentQuestion {
    return _questions[_currentQuestionIndex];
  }

  // ===========================================================================
  // ANSWERED COUNT
  // ===========================================================================

  int get _answeredCount {
    return _selectedAnswers.where((answer) => answer != null).length;
  }

  // ===========================================================================
  // UNANSWERED COUNT
  // ===========================================================================

  int get _unansweredCount {
    return _questions.length - _answeredCount;
  }

  // ===========================================================================
  // SELECT ANSWER
  // ===========================================================================

  void _selectAnswer(int optionNumber) {
    if (_quizSubmitted || _isSubmitting) {
      return;
    }

    setState(() {
      _selectedAnswers[_currentQuestionIndex] = optionNumber;
    });
  }

  // ===========================================================================
  // NEXT QUESTION
  // ===========================================================================

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  // ===========================================================================
  // PREVIOUS QUESTION
  // ===========================================================================

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  // ===========================================================================
  // SUBMIT CONFIRMATION
  // ===========================================================================

  Future<void> _showSubmitConfirmation() async {
    if (_quizSubmitted || _isSubmitting) {
      return;
    }

    final bool? shouldSubmit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Submit Challenge?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Text(
            'You have answered $_answeredCount '
            'out of ${_questions.length} questions.\n\n'
            '$_unansweredCount question(s) are unanswered.',
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Continue',
                style: TextStyle(color: darkTeal, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Submit',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (shouldSubmit == true) {
      await _submitQuiz();
    }
  }

  // ===========================================================================
  // GET LOGGED-IN USER ID
  // ===========================================================================

  Future<String> _getLoggedInUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String userId =
        prefs.getString('user_code') ?? prefs.getString('user_id') ?? '';

    if (userId.trim().isEmpty) {
      throw Exception('User session not found. Please login again.');
    }

    return userId.trim();
  }

  // ===========================================================================
  // FORMAT CHALLENGE DATE
  // ===========================================================================

  String _formatChallengeDate(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // ===========================================================================
  // SAVE DAILY CHALLENGE ATTEMPT
  // ===========================================================================
  //
  // Sends the completed challenge to:
  //
  // submit-daily-challenge.php
  //
  // Fields:
  // user_id
  // challenge_id
  // challenge_date
  // total_questions
  // correct_answers
  // time_taken
  // submitted_at
  //
  // submitted_at is sent as ISO-8601 with milliseconds.
  // Example:
  // 2026-10-03T12:26:45.123+05:30
  // ===========================================================================

  Future<void> _saveDailyChallengeAttempt({
    required int correct,
    required int timeTaken,
  }) async {

    // Use the phone's local time for both the challenge date and
    // submitted_at. The API converts this ISO-8601 value to MySQL DATETIME.
    final DateTime submittedAt = DateTime.now().toLocal();

    final Map<String, dynamic> requestBody = {
      'challenge_id': widget.challengeId,
      'challenge_date': _formatChallengeDate(submittedAt),
      'total_questions': _questions.length,
      'correct_answers': correct,
      'time_taken': timeTaken,
      'submitted_at': submittedAt.toIso8601String(),
    };

    final Uri url = Uri.parse(submitDailyChallengeApiUrl);

    debugPrint('==================================================');
    debugPrint('Daily Challenge Submission API');
    debugPrint('URL: $url');
    debugPrint('Request: ${jsonEncode(requestBody)}');
    debugPrint('==================================================');

    late final http.Response response;

    final token = await secureStorage.read(key: 'access_token');
    if (token == null || token.isEmpty) {
      throw Exception('Please login to continue.');
    }

    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception(
        'Submission request timed out. Please check the API server and internet connection.',
      );
    } on http.ClientException catch (e) {
      throw Exception('Unable to connect to submission API: ${e.message}');
    } catch (e) {
      throw Exception('Unable to submit challenge: $e');
    }

    debugPrint('Daily Challenge Submission Status: ${response.statusCode}');
    debugPrint('Daily Challenge Submission Response: ${response.body}');

    Map<String, dynamic> responseData;

    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Response is not a JSON object.');
      }

      responseData = decoded;
    } catch (_) {
      throw Exception(
        'Server returned an invalid response (HTTP ${response.statusCode}). '
        'Response: ${response.body}',
      );
    }

    final String serverMessage =
        responseData['message']?.toString().trim().isNotEmpty == true
        ? responseData['message'].toString().trim()
        : 'Unable to save challenge result.';

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('$serverMessage (HTTP ${response.statusCode})');
    }

    if (responseData['success'] != true) {
      throw Exception(serverMessage);
    }
  }

  // ===========================================================================
  // SUBMIT QUIZ
  //
  // The result is calculated locally from the question data and then saved
  // to the database through submit-daily-challenge.php.
  // ===========================================================================

  Future<void> _submitQuiz({bool autoSubmit = false}) async {
    if (_quizSubmitted || _isSubmitting) {
      return;
    }

    _timer?.cancel();

    setState(() {
      _isSubmitting = true;
    });

    // -------------------------------------------------------------------------
    // Calculate result
    // -------------------------------------------------------------------------

    int correct = 0;
    int wrong = 0;
    int unanswered = 0;

    for (int i = 0; i < _questions.length; i++) {
      final int? selectedAnswer = _selectedAnswers[i];

      if (selectedAnswer == null) {
        unanswered++;
        continue;
      }

      final String correctAnswer =
          _questions[i]['answer']?.toString().trim().toLowerCase() ?? '';

      final String selectedAnswerText = _getOptionText(
        _questions[i],
        selectedAnswer,
      ).trim().toLowerCase();

      if (_isAnswerCorrect(correctAnswer, selectedAnswer, selectedAnswerText)) {
        correct++;
      } else {
        wrong++;
      }
    }

    final int total = _questions.length;

    final double percentage = total == 0 ? 0 : (correct / total) * 100;

    // -------------------------------------------------------------------------
    // Calculate time taken
    // -------------------------------------------------------------------------
    //
    // The challenge starts with the full duration. Whatever time remains
    // when the user submits is subtracted from that duration.
    //
    // Example:
    // Duration = 10 minutes
    // Remaining = 06:32
    // Time taken = 208 seconds
    // -------------------------------------------------------------------------

    final int totalAllowedSeconds = Duration(
      minutes: widget.durationMinutes,
    ).inSeconds;

    final int remainingSeconds = _remainingTime.inSeconds
        .clamp(0, totalAllowedSeconds)
        .toInt();

    final int timeTaken = totalAllowedSeconds - remainingSeconds;

    // -------------------------------------------------------------------------
    // Save result to database BEFORE showing the result page.
    // -------------------------------------------------------------------------

    try {
      await _saveDailyChallengeAttempt(correct: correct, timeTaken: timeTaken);
    } catch (e, stackTrace) {
      debugPrint('Daily Challenge Submission Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      await _showSubmissionError(
        e.toString().replaceFirst('Exception: ', '').trim(),
      );

      return;
    }

    if (!mounted) return;

    setState(() {
      _quizSubmitted = true;
      _isSubmitting = false;
    });

    // -------------------------------------------------------------------------
    // Show result AFTER successful database submission
    // -------------------------------------------------------------------------

    await _showResultPage(
      correct: correct,
      wrong: wrong,
      unanswered: unanswered,
      percentage: percentage,
      autoSubmit: autoSubmit,
      timeTaken: timeTaken,
    );
  }

  // ===========================================================================
  // CHECK ANSWER
  //
  // Supports:
  //
  // "1", "2", "3", "4"
  // "A", "B", "C", "D"
  // option text
  // ===========================================================================

  bool _isAnswerCorrect(
    String correctAnswer,
    int selectedOption,
    String selectedText,
  ) {
    if (correctAnswer.isEmpty) {
      return false;
    }

    // -------------------------------------------------------------------------
    // Numeric answer
    // -------------------------------------------------------------------------

    if (correctAnswer == selectedOption.toString()) {
      return true;
    }

    // -------------------------------------------------------------------------
    // A/B/C/D answer
    // -------------------------------------------------------------------------

    const List<String> optionLetters = ['a', 'b', 'c', 'd'];

    if (selectedOption >= 1 && selectedOption <= 4) {
      if (correctAnswer == optionLetters[selectedOption - 1]) {
        return true;
      }
    }

    // -------------------------------------------------------------------------
    // Option text
    // -------------------------------------------------------------------------

    if (correctAnswer == selectedText) {
      return true;
    }

    return false;
  }

  // ===========================================================================
  // GET OPTION TEXT
  // ===========================================================================

  String _getOptionText(Map<String, dynamic> question, int optionNumber) {
    switch (optionNumber) {
      case 1:
        return question['opt1']?.toString() ?? '';

      case 2:
        return question['opt2']?.toString() ?? '';

      case 3:
        return question['opt3']?.toString() ?? '';

      case 4:
        return question['opt4']?.toString() ?? '';

      default:
        return '';
    }
  }

  // ===========================================================================
  // SUBMISSION ERROR
  // ===========================================================================

  Future<void> _showSubmissionError(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.error_outline_rounded, color: red),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Submission Failed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          content: Text(
            'Your result could not be saved to the server. '
            'Please check your internet connection and try again.\n\n'
            '$message',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // RESULT PAGE
  // ===========================================================================

  Future<void> _showResultPage({
    required int correct,
    required int wrong,
    required int unanswered,
    required double percentage,
    required bool autoSubmit,
    required int timeTaken,
  }) async {
    if (!mounted) return;

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) {
          return DailyChallengeResultPage(
            title: widget.title,
            challengeId: widget.challengeId,
            totalQuestions: _questions.length,
            correct: correct,
            wrong: wrong,
            unanswered: unanswered,
            percentage: percentage,
            autoSubmitted: autoSubmit,
            timeTaken: timeTaken,
          );
        },
      ),
    );
  }

  // ===========================================================================
  // BACK BUTTON
  // ===========================================================================

  Future<bool> _handleBackPressed() async {
    if (_quizSubmitted) {
      return true;
    }

    if (_isSubmitting) {
      return false;
    }

    final bool? shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Exit Challenge?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: const Text(
            'If you leave now, your challenge attempt '
            'will be lost.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Stay',
                style: TextStyle(color: darkTeal, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Exit',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    return shouldExit == true;
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Challenge')),
        body: const Center(
          child: Text(
            'No questions available.',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }

        final navigator = Navigator.of(context);
        final bool shouldPop = await _handleBackPressed();

        if (shouldPop && mounted && navigator.mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5FBF8),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          automaticallyImplyLeading: false,
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _buildTimerBadge(),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildProgressSection(),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildQuestionCard(),

                      const SizedBox(height: 18),

                      _buildOptions(),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TIMER BADGE
  // ===========================================================================

  Widget _buildTimerBadge() {
    final bool isWarning = _remainingTime.inSeconds <= 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: isWarning ? Colors.red.shade50 : lightMint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isWarning ? Colors.red.shade200 : mint),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 17,
            color: isWarning ? red : darkTeal,
          ),
          const SizedBox(width: 5),
          Text(
            _formatDuration(_remainingTime),
            style: TextStyle(
              color: isWarning ? red : darkTeal,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // PROGRESS SECTION
  // ===========================================================================

  Widget _buildProgressSection() {
    final double progress = (_currentQuestionIndex + 1) / _questions.length;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1}'
                ' of ${_questions.length}',
                style: const TextStyle(
                  color: darkTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '$_answeredCount answered',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(teal),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // QUESTION CARD
  // ===========================================================================

  Widget _buildQuestionCard() {
    final dynamic questionId = _currentQuestion['qid'];

    final String question = _currentQuestion['question']?.toString() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: mint.withValues(alpha: 0.65)),
        boxShadow: [
          BoxShadow(
            color: darkTeal.withValues(alpha: 0.05),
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
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: lightMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Q${_currentQuestionIndex + 1}',
                  style: const TextStyle(
                    color: darkTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              if (questionId != null)
                Text(
                  'Question ID: $questionId',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            question,
            style: const TextStyle(
              color: Color(0xFF263238),
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // OPTIONS
  // ===========================================================================

  Widget _buildOptions() {
    return Column(
      children: [
        _buildOption(
          optionNumber: 1,
          optionLetter: 'A',
          text: _currentQuestion['opt1']?.toString() ?? '',
        ),
        const SizedBox(height: 10),
        _buildOption(
          optionNumber: 2,
          optionLetter: 'B',
          text: _currentQuestion['opt2']?.toString() ?? '',
        ),
        const SizedBox(height: 10),
        _buildOption(
          optionNumber: 3,
          optionLetter: 'C',
          text: _currentQuestion['opt3']?.toString() ?? '',
        ),
        const SizedBox(height: 10),
        _buildOption(
          optionNumber: 4,
          optionLetter: 'D',
          text: _currentQuestion['opt4']?.toString() ?? '',
        ),
      ],
    );
  }

  // ===========================================================================
  // SINGLE OPTION
  // ===========================================================================

  Widget _buildOption({
    required int optionNumber,
    required String optionLetter,
    required String text,
  }) {
    final bool selected =
        _selectedAnswers[_currentQuestionIndex] == optionNumber;

    return GestureDetector(
      onTap: () {
        _selectAnswer(optionNumber);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? lightMint : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? teal : Colors.grey.shade300,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: teal.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? teal : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                optionLetter,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.grey.shade700,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  text,
                  style: TextStyle(
                    color: selected ? darkTeal : Colors.grey.shade800,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? teal : Colors.grey.shade400,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // BOTTOM NAVIGATION
  // ===========================================================================

  Widget _buildBottomNavigation() {
    final bool isFirst = _currentQuestionIndex == 0;

    final bool isLast = _currentQuestionIndex == _questions.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          // ================================================================
          // PREVIOUS BUTTON
          // ================================================================
          SizedBox(
            width: 110,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: isFirst ? null : _previousQuestion,
              icon: const Icon(Icons.arrow_back_rounded, size: 19),
              label: const Text(
                'Previous',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: darkTeal,
                disabledForegroundColor: Colors.grey.shade400,
                side: BorderSide(color: isFirst ? Colors.grey.shade300 : mint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ================================================================
          // NEXT / SUBMIT BUTTON
          // ================================================================
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : isLast
                    ? _showSubmitConfirmation
                    : _nextQuestion,
                icon: Icon(
                  isLast
                      ? Icons.check_circle_outline
                      : Icons.arrow_forward_rounded,
                  size: 19,
                ),
                label: Text(
                  isLast ? 'Submit Challenge' : 'Next Question',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLast ? teal : darkTeal,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // FORMAT DURATION
  // ===========================================================================

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;

    final int seconds = duration.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

// =============================================================================
// DAILY CHALLENGE RESULT PAGE
// =============================================================================

class DailyChallengeResultPage extends StatelessWidget {
  final String title;

  final int challengeId;

  final int totalQuestions;

  final int correct;

  final int wrong;

  final int unanswered;

  final double percentage;

  final bool autoSubmitted;

  final int timeTaken;

  const DailyChallengeResultPage({
    super.key,
    required this.title,
    required this.challengeId,
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.percentage,
    required this.autoSubmitted,
    required this.timeTaken,
  });

  // ===========================================================================
  // COLORS
  // ===========================================================================

  static const Color darkTeal = Color(0xFF00695C);

  static const Color teal = Color(0xFF00897B);

  static const Color lightMint = Color(0xFFE8F5E9);

  static const Color green = Color(0xFF66BB6A);

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5FBF8),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          title: const Text(
            'Challenge Result',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 10),

                _buildResultHeader(),

                const SizedBox(height: 20),

                _buildScoreCard(),

                const SizedBox(height: 16),

                _buildStatistics(),

                const SizedBox(height: 16),

                _buildTimeTakenCard(),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // RESULT HEADER
  // ===========================================================================

  Widget _buildResultHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkTeal, teal, Color(0xFF26A69A)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Challenge Completed!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (autoSubmitted) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Automatically submitted when time ended',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // SCORE CARD
  // ===========================================================================

  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          const Text(
            'Your Score',
            style: TextStyle(
              color: darkTeal,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: const TextStyle(
              color: teal,
              fontSize: 42,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            '$correct / $totalQuestions correct',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TIME TAKEN
  // ===========================================================================

  Widget _buildTimeTakenCard() {
    final int minutes = timeTaken ~/ 60;
    final int seconds = timeTaken % 60;

    final String timeText =
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.timer_outlined, color: darkTeal, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time Taken',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  timeText,
                  style: const TextStyle(
                    color: darkTeal,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$timeTaken sec',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // STATISTICS
  // ===========================================================================

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.check_circle_rounded,
            label: 'Correct',
            value: correct.toString(),
            iconColor: green,
            background: const Color(0xFFE8F5E9),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            icon: Icons.cancel_rounded,
            label: 'Wrong',
            value: wrong.toString(),
            iconColor: Colors.red.shade400,
            background: Colors.red.shade50,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            icon: Icons.help_outline_rounded,
            label: 'Skipped',
            value: unanswered.toString(),
            iconColor: Colors.orange.shade600,
            background: Colors.orange.shade50,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STAT CARD
  // ===========================================================================

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),

          const SizedBox(height: 7),

          Text(
            value,
            style: TextStyle(
              color: iconColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
