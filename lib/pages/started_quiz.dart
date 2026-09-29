import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/api_constants.dart';
import 'test_result.dart';

class StartedQuizPage extends StatefulWidget {
  final int quizId;
  final String quizTitle;
  final int chapterId;
  final String chapterName;
  final String subjectName;
  final String difficulty;
  final int questions;
  final int duration;

  const StartedQuizPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.chapterId,
    required this.chapterName,
    required this.subjectName,
    required this.difficulty,
    required this.questions,
    required this.duration,
  });

  @override
  State<StartedQuizPage> createState() => _StartedQuizPageState();
}

class _StartedQuizPageState extends State<StartedQuizPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  // ================================================================
  // QUESTIONS
  // ================================================================

  List<Map<String, dynamic>> _quizQuestions = [];

  bool _isLoadingQuestions = true;
  String? _questionError;

  // ================================================================
  // STATE
  // ================================================================

  int _currentQuestion = 0;

  late List<int?> _selectedAnswers;

  late int _remainingSeconds;

  Timer? _timer;

  bool _quizSubmitted = false;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    // Convert minutes into seconds.
    _remainingSeconds = widget.duration * 60;

    // Load questions from API.
    _loadQuestions();
  }

  // ================================================================
  // LOAD QUESTIONS FROM API
  // ================================================================

  Future<void> _loadQuestions() async {
    if (!mounted) return;

    setState(() {
      _isLoadingQuestions = true;
      _questionError = null;
    });

    try {
      final uri = Uri.parse(
        '$baseUrl/questions.php'
        '?chapter_id=${widget.chapterId}'
        '&difficulty=${Uri.encodeQueryComponent(widget.difficulty.toLowerCase())}'
        '&limit=${widget.questions}',
      );

      debugPrint('==============================================');
      debugPrint('Questions API Request');
      debugPrint('==============================================');
      debugPrint('URL: $uri');
      debugPrint('Quiz ID: ${widget.quizId}');
      debugPrint('Chapter ID: ${widget.chapterId}');
      debugPrint('Difficulty: ${widget.difficulty}');
      debugPrint('Requested Questions: ${widget.questions}');
      debugPrint('Duration: ${widget.duration} minutes');
      debugPrint('==============================================');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      debugPrint('Questions API Status: ${response.statusCode}');
      debugPrint('Questions API Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}.');
      }

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid response received from questions API.');
      }

      final bool success = decodedResponse['success'] == true;

      if (!success) {
        throw Exception(
          decodedResponse['message']?.toString() ?? 'Unable to load questions.',
        );
      }

      final dynamic data = decodedResponse['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid data received from questions API.');
      }

      final dynamic apiQuestions = data['questions'];

      if (apiQuestions is! List) {
        throw Exception('Questions data is missing or invalid.');
      }

      if (apiQuestions.isEmpty) {
        throw Exception(
          'No questions available for the selected chapter and difficulty.',
        );
      }

      // ============================================================
      // Convert API response into the format used by this page.
      // ============================================================

      final List<Map<String, dynamic>> loadedQuestions = [];

      for (final item in apiQuestions) {
        if (item is! Map) {
          continue;
        }

        final String questionTitle = item['question_title']?.toString() ?? '';

        final String option1 = item['option1']?.toString() ?? '';

        final String option2 = item['option2']?.toString() ?? '';

        final String option3 = item['option3']?.toString() ?? '';

        final String option4 = item['option4']?.toString() ?? '';

        if (questionTitle.isEmpty) {
          continue;
        }

        loadedQuestions.add({
          'id': item['id'],
          'chapter_id': item['chapter_id'],
          'difficulty': item['difficulty'],

          // Used by existing UI.
          'question': questionTitle,

          // Used by existing UI.
          'options': [option1, option2, option3, option4],
        });
      }

      if (loadedQuestions.isEmpty) {
        throw Exception('No valid questions were received from the server.');
      }

      if (!mounted) return;

      setState(() {
        _quizQuestions = loadedQuestions;

        _selectedAnswers = List<int?>.filled(_quizQuestions.length, null);

        _currentQuestion = 0;

        _isLoadingQuestions = false;
        _questionError = null;
      });

      // Start timer only after questions are loaded.
      _startTimer();
    } on TimeoutException {
      debugPrint('Questions API request timed out.');

      if (!mounted) return;

      setState(() {
        _isLoadingQuestions = false;

        _questionError =
            'Request timed out. Please check your internet connection '
            'and try again.';
      });
    } on FormatException {
      debugPrint('Invalid JSON response from questions API.');

      if (!mounted) return;

      setState(() {
        _isLoadingQuestions = false;

        _questionError = 'Invalid response received from the server.';
      });
    } catch (e) {
      debugPrint('Questions API Error: $e');

      if (!mounted) return;

      setState(() {
        _isLoadingQuestions = false;

        _questionError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ================================================================
  // TIMER
  // ================================================================

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();

        _submitQuiz(autoSubmit: true);
      }
    });
  }

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }

  // ================================================================
  // FORMAT TIMER
  // ================================================================

  String _formatTime(int seconds) {
    final int minutes = seconds ~/ 60;

    final int remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // ================================================================
  // TIMER COLOR
  // ================================================================

  Color _getTimerColor() {
    if (_remainingSeconds <= 60) {
      return const Color(0xFFC62828);
    }

    if (_remainingSeconds <= 300) {
      return const Color(0xFFE65100);
    }

    return const Color(0xFF5B4BDB);
  }

  // ================================================================
  // SELECT ANSWER
  // ================================================================

  void _selectAnswer(int optionIndex) {
    if (_quizSubmitted) return;

    if (_quizQuestions.isEmpty) return;

    setState(() {
      _selectedAnswers[_currentQuestion] = optionIndex;
    });
  }

  // ================================================================
  // NEXT QUESTION
  // ================================================================

  void _nextQuestion() {
    if (_currentQuestion < _quizQuestions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    }
  }

  // ================================================================
  // PREVIOUS QUESTION
  // ================================================================

  void _previousQuestion() {
    if (_currentQuestion > 0) {
      setState(() {
        _currentQuestion--;
      });
    }
  }

  // ================================================================
  // GO TO QUESTION
  // ================================================================

  void _goToQuestion(int index) {
    if (index < 0 || index >= _quizQuestions.length) {
      return;
    }

    setState(() {
      _currentQuestion = index;
    });

    Navigator.pop(context);
  }

  // ================================================================
  // SUBMIT CONFIRMATION
  // ================================================================
  // ================================================================
  // SUBMIT CONFIRMATION ICON
  // ================================================================

  Widget _buildSubmitConfirmationIcon() {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ----------------------------------------------------------
          // PINK CIRCLE
          // ----------------------------------------------------------
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE8EE),
              shape: BoxShape.circle,
            ),
          ),

          // ----------------------------------------------------------
          // DOCUMENT ICON
          // ----------------------------------------------------------
          Center(
            child: Icon(
              Icons.description_outlined,
              size: 58,
              color: const Color(0xFFF04462),
            ),
          ),

          // ----------------------------------------------------------
          // WARNING BADGE
          // ----------------------------------------------------------
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0xFFFFA500),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SUBMIT CONFIRMATION
  // ================================================================

  void _showSubmitConfirmation() {
    final int answered = _selectedAnswers
        .where((answer) => answer != null)
        .length;

    final int unanswered = _quizQuestions.length - answered;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ==================================================
                  // ICON
                  // ==================================================
                  _buildSubmitConfirmationIcon(),

                  const SizedBox(height: 14),

                  // ==================================================
                  // TITLE
                  // ==================================================
                  const Text(
                    'Submit Test?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF101A35),
                      height: 1.1,
                    ),
                  ),

                  const SizedBox(height: 9),

                  // ==================================================
                  // DESCRIPTION
                  // ==================================================
                  const Text(
                    'Are you sure you want to submit this test?\n'
                    'You will not be able to change your\n'
                    'answers after submission.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF65718C),
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 17),

                  // ==================================================
                  // STATISTICS
                  // ==================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F8FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        // QUESTIONS
                        Expanded(
                          child: _SubmitStatItem(
                            icon: Icons.description_outlined,
                            iconBackground: const Color(0xFFE5F0FF),
                            iconColor: const Color(0xFF1769E0),
                            value: '${_quizQuestions.length}',
                            label: 'Questions',
                          ),
                        ),

                        Container(
                          width: 1,
                          height: 50,
                          color: const Color(0xFFD7E2F5),
                        ),

                        // ANSWERED
                        Expanded(
                          child: _SubmitStatItem(
                            icon: Icons.check_circle_outline_rounded,
                            iconBackground: const Color(0xFFE0FAF0),
                            iconColor: const Color(0xFF0DA56B),
                            value: '$answered',
                            label: 'Answered',
                          ),
                        ),

                        Container(
                          width: 1,
                          height: 50,
                          color: const Color(0xFFD7E2F5),
                        ),

                        // NOT ANSWERED
                        Expanded(
                          child: _SubmitStatItem(
                            icon: Icons.description_outlined,
                            iconBackground: const Color(0xFFFFE9EE),
                            iconColor: const Color(0xFFF04462),
                            value: '$unanswered',
                            label: 'Not Answered',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // ==================================================
                  // BUTTONS
                  // ==================================================
                  Row(
                    children: [
                      // CANCEL
                      Expanded(
                        child: SizedBox(
                          height: 47,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1769E0),
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                color: Color(0xFF1769E0),
                                width: 1.3,
                              ),
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // YES SUBMIT
                      Expanded(
                        child: SizedBox(
                          height: 47,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              _submitQuiz();
                            },
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text(
                              'Yes, Submit',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1769E0),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ================================================================
  // SUBMIT QUIZ
  // ================================================================
  //
  // NOTE:
  // The questions API intentionally does NOT return the correct answer.
  //
  // Therefore, score calculation should NOT happen locally.
  //
  // Later, this method should call submit-quiz.php and send:
  // quiz_id
  // chapter_id
  // question_id
  // selected_answer
  //
  // The server will calculate the correct/wrong answers.
  // ================================================================

  void _submitQuiz({bool autoSubmit = false}) async {
    if (_quizSubmitted) return;

    _timer?.cancel();

    // ---------------------------------------------------------------
    // Prevent multiple submissions immediately
    // ---------------------------------------------------------------
    setState(() {
      _quizSubmitted = true;
    });

    // ---------------------------------------------------------------
    // Calculate unanswered locally
    // ---------------------------------------------------------------
    final int answered = _selectedAnswers
        .where((answer) => answer != null)
        .length;

    final int unanswered = _quizQuestions.length - answered;

    // ---------------------------------------------------------------
    // Build answers payload
    //
    // _quizQuestions[i]['id']    -> Question ID from API
    // _selectedAnswers[i]        -> Selected option index
    //
    // Your API expects:
    // "option1", "option2", "option3", "option4"
    // ---------------------------------------------------------------
    final List<Map<String, dynamic>> answers = [];

    for (int i = 0; i < _quizQuestions.length; i++) {
      final question = _quizQuestions[i];

      final int questionId = int.parse(question['id'].toString());

      final int? selectedIndex = _selectedAnswers[i];

      String? selectedAnswer;

      if (selectedIndex != null) {
        selectedAnswer = 'option${selectedIndex + 1}';
      }

      answers.add({'question_id': questionId, 'answer': selectedAnswer});
    }

    // ---------------------------------------------------------------
    // Request body
    // ---------------------------------------------------------------
    final Map<String, dynamic> requestBody = {
      'quiz_id': widget.quizId,
      'chapter_id': widget.chapterId,
      'difficulty': widget.difficulty.toLowerCase(),
      'answers': answers,
    };

    try {
      // -------------------------------------------------------------
      // Submit quiz to server
      // -------------------------------------------------------------
      final response = await http
          .post(
            Uri.parse('$baseUrl/submit-quiz.php'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      // -------------------------------------------------------------
      // Debug logs
      // -------------------------------------------------------------
      debugPrint('========================================');
      debugPrint('SUBMIT QUIZ API');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response: ${response.body}');
      debugPrint('========================================');

      // -------------------------------------------------------------
      // Parse JSON
      // -------------------------------------------------------------
      Map<String, dynamic> responseData;

      try {
        responseData = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        // Server returned something other than JSON
        setState(() {
          _quizSubmitted = false;
        });

        if (mounted) {
          _showSubmitErrorDialog(
            'Invalid response received from server.',
            autoSubmit,
          );
        }

        return;
      }

      // -------------------------------------------------------------
      // Check HTTP status
      // -------------------------------------------------------------
      if (response.statusCode != 200) {
        setState(() {
          _quizSubmitted = false;
        });

        if (mounted) {
          _showSubmitErrorDialog(
            responseData['message']?.toString() ?? 'Unable to submit quiz.',
            autoSubmit,
          );
        }

        return;
      }

      // -------------------------------------------------------------
      // Check API success
      // -------------------------------------------------------------
      if (responseData['success'] != true) {
        setState(() {
          _quizSubmitted = false;
        });

        if (mounted) {
          _showSubmitErrorDialog(
            responseData['message']?.toString() ?? 'Quiz submission failed.',
            autoSubmit,
          );
        }

        return;
      }

      // -------------------------------------------------------------
      // Get result data
      // -------------------------------------------------------------
      final Map<String, dynamic> result = Map<String, dynamic>.from(
        responseData['data'] ?? {},
      );

      final int correct =
          int.tryParse(result['correct']?.toString() ?? '0') ?? 0;

      final int wrong = int.tryParse(result['wrong']?.toString() ?? '0') ?? 0;

      final int serverUnanswered =
          int.tryParse(result['unanswered']?.toString() ?? '0') ?? unanswered;

      // -------------------------------------------------------------
      // Show result
      // -------------------------------------------------------------
      if (!mounted) return;

      // =============================================================
      // CALCULATE TIME TAKEN
      // =============================================================

      final int totalDurationSeconds = widget.duration * 60;

      final int timeTakenSeconds = totalDurationSeconds - _remainingSeconds;

      // =============================================================
      // OPEN RESULT PAGE
      // =============================================================

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TestResultPage(
            quizId: widget.quizId,
            quizTitle: widget.quizTitle,

            chapterId: widget.chapterId,
            chapterName: widget.chapterName,

            subjectName: widget.subjectName,

            totalQuestions: _quizQuestions.length,

            correct: correct,
            wrong: wrong,
            unanswered: serverUnanswered,

            timeTakenSeconds: timeTakenSeconds.clamp(0, totalDurationSeconds),

            totalDurationMinutes: widget.duration,
          ),
        ),
      );
    } on TimeoutException {
      // -------------------------------------------------------------
      // API timeout
      // -------------------------------------------------------------
      setState(() {
        _quizSubmitted = false;
      });

      if (mounted) {
        _showSubmitErrorDialog(
          'The server took too long to respond. '
          'Please check your internet connection and try again.',
          autoSubmit,
        );
      }
    } on http.ClientException catch (e) {
      // -------------------------------------------------------------
      // Network error
      // -------------------------------------------------------------
      debugPrint('Quiz submission network error: $e');

      setState(() {
        _quizSubmitted = false;
      });

      if (mounted) {
        _showSubmitErrorDialog(
          'Unable to connect to the server. '
          'Please check your network connection.',
          autoSubmit,
        );
      }
    } catch (e) {
      // -------------------------------------------------------------
      // Unexpected error
      // -------------------------------------------------------------
      debugPrint('Quiz submission error: $e');

      setState(() {
        _quizSubmitted = false;
      });

      if (mounted) {
        _showSubmitErrorDialog(
          'Something went wrong while submitting the quiz.',
          autoSubmit,
        );
      }
    }
  }

  // ================================================================
  // RESULT DIALOG
  // ================================================================

  void _showResultDialog({
    required int correct,
    required int wrong,
    required int unanswered,
    required bool autoSubmitted,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Column(
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8E5FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  color: Color(0xFF5B4BDB),
                  size: 34,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                autoSubmitted ? 'Time is Over!' : 'Quiz Submitted!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),

              _ResultRow(
                icon: Icons.check_circle_outline,
                title: 'Correct',
                value: '$correct',
              ),

              const SizedBox(height: 8),

              _ResultRow(
                icon: Icons.cancel_outlined,
                title: 'Wrong',
                value: '$wrong',
              ),

              const SizedBox(height: 8),

              _ResultRow(
                icon: Icons.help_outline,
                title: 'Unanswered',
                value: '$unanswered',
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSubmitErrorDialog(String message, bool autoSubmitted) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Submission Failed',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // ================================================================
  // QUESTION PALETTE
  // ================================================================

  void _showQuestionPalette() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Questions',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              Row(
                children: [
                  const _LegendItem(color: Color(0xFF5B4BDB), text: 'Answered'),
                  const SizedBox(width: 18),
                  _LegendItem(color: Colors.grey.shade200, text: 'Unanswered'),
                ],
              ),

              const SizedBox(height: 20),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: _quizQuestions.length,
                itemBuilder: (context, index) {
                  final bool answered = _selectedAnswers[index] != null;

                  final bool current = index == _currentQuestion;

                  return GestureDetector(
                    onTap: () {
                      _goToQuestion(index);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: answered
                            ? const Color(0xFF5B4BDB)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: current
                              ? const Color(0xFF5B4BDB)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: answered ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ================================================================
  // LOADING SCREEN
  // ================================================================

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          widget.quizTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF5B4BDB)),
            SizedBox(height: 18),
            Text(
              'Loading questions...',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // ERROR SCREEN
  // ================================================================

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          widget.quizTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 75,
                height: 75,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFC62828),
                  size: 42,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Unable to Load Questions',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text(
                _questionError ?? 'No questions available.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: _loadQuestions,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    // ---------------------------------------------------------------
    // LOADING
    // ---------------------------------------------------------------

    if (_isLoadingQuestions) {
      return _buildLoadingScreen();
    }

    // ---------------------------------------------------------------
    // ERROR
    // ---------------------------------------------------------------

    if (_questionError != null || _quizQuestions.isEmpty) {
      return _buildErrorScreen();
    }

    // ---------------------------------------------------------------
    // CURRENT QUESTION
    // ---------------------------------------------------------------

    final question = _quizQuestions[_currentQuestion];

    final List<dynamic> options = question['options'];

    final int? selectedAnswer = _selectedAnswers[_currentQuestion];

    final int answeredCount = _selectedAnswers
        .where((answer) => answer != null)
        .length;

    final bool isLastQuestion = _currentQuestion == _quizQuestions.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      // ============================================================
      // APP BAR
      // ============================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            _showExitConfirmation();
          },
        ),

        title: Text(
          widget.quizTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            tooltip: 'Questions',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: _showQuestionPalette,
          ),
        ],
      ),

      // ============================================================
      // BODY
      // ============================================================
      body: SafeArea(
        child: Column(
          children: [
            // --------------------------------------------------------
            // TIMER + PROGRESS
            // --------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(
                children: [
                  // TIMER
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getTimerColor().withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 19,
                          color: _getTimerColor(),
                        ),

                        const SizedBox(width: 6),

                        Text(
                          _formatTime(_remainingSeconds),
                          style: TextStyle(
                            color: _getTimerColor(),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // ANSWER COUNT
                  Text(
                    '$answeredCount/'
                    '${_quizQuestions.length}'
                    ' Answered',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // --------------------------------------------------------
            // PROGRESS BAR
            // --------------------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  minHeight: 7,
                  value: (_currentQuestion + 1) / _quizQuestions.length,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF5B4BDB),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------------
            // QUESTION CONTENT
            // --------------------------------------------------------
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // QUESTION NUMBER
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E5FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Question '
                        '${_currentQuestion + 1}',
                        style: const TextStyle(
                          color: Color(0xFF4B3DB8),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // QUESTION
                    Text(
                      question['question'].toString(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // OPTIONS
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final bool isSelected = selectedAnswer == index;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _OptionCard(
                            optionIndex: index,
                            text: options[index].toString(),
                            isSelected: isSelected,
                            onTap: () {
                              _selectAnswer(index);
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // --------------------------------------------------------
            // BOTTOM NAVIGATION
            // --------------------------------------------------------
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
              child: Row(
                children: [
                  // PREVIOUS
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentQuestion > 0
                          ? _previousQuestion
                          : null,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                      ),
                      label: const Text('Previous'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5B4BDB),
                        disabledForegroundColor: Colors.grey.shade400,
                        side: const BorderSide(color: Color(0xFF5B4BDB)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // NEXT / SUBMIT
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isLastQuestion
                          ? _showSubmitConfirmation
                          : _nextQuestion,
                      icon: Icon(
                        isLastQuestion
                            ? Icons.check_circle_outline
                            : Icons.arrow_forward_ios_rounded,
                        size: 18,
                      ),
                      label: Text(isLastQuestion ? 'Submit Quiz' : 'Next'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B4BDB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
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

  // ================================================================
  // EXIT CONFIRMATION
  // ================================================================

  void _showExitConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Exit Quiz?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Your current answers may be lost '
            'if you leave the quiz.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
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
              ),
              child: const Text('Continue Quiz'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Exit Quiz',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ====================================================================
// SUBMIT STAT ITEM
// ====================================================================

class _SubmitStatItem extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String value;
  final String label;

  const _SubmitStatItem({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ------------------------------------------------------------
        // ICON
        // ------------------------------------------------------------
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: iconColor),
        ),

        const SizedBox(height: 7),

        // ------------------------------------------------------------
        // VALUE
        // ------------------------------------------------------------
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF101A35),
          ),
        ),

        const SizedBox(height: 2),

        // ------------------------------------------------------------
        // LABEL
        // ------------------------------------------------------------
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF65718C),
          ),
        ),
      ],
    );
  }
}

// ====================================================================
// OPTION CARD
// ====================================================================

class _OptionCard extends StatelessWidget {
  final int optionIndex;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.optionIndex,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  String get _optionLetter {
    switch (optionIndex) {
      case 0:
        return 'A';

      case 1:
        return 'B';

      case 2:
        return 'C';

      case 3:
        return 'D';

      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8E5FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF5B4BDB)
                : Colors.grey.withValues(alpha: 0.12),
            width: isSelected ? 1.8 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // OPTION LETTER
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF5B4BDB)
                    : const Color(0xFFF0EFF8),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _optionLetter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF4B3DB8),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 14),

            // OPTION TEXT
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // CHECK ICON
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF5B4BDB),
                size: 23,
              ),
          ],
        ),
      ),
    );
  }
}

// ====================================================================
// RESULT ROW
// ====================================================================

class _ResultRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ResultRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF5B4BDB), size: 21),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),

          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ====================================================================
// LEGEND ITEM
// ====================================================================

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 6),

        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
