import 'dart:async';

import 'package:flutter/material.dart';

class StartedQuizPage extends StatefulWidget {
  final int quizId;
  final String quizTitle;
  final int questions;
  final int duration;

  const StartedQuizPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.questions,
    required this.duration,
  });

  @override
  State<StartedQuizPage> createState() => _StartedQuizPageState();
}

class _StartedQuizPageState extends State<StartedQuizPage> {
  // ================================================================
  // SAMPLE QUESTIONS
  // Replace this later with API/database questions.
  // ================================================================

  final List<Map<String, dynamic>> _quizQuestions = [
    {
      'question': 'Which language is primarily used to develop Flutter apps?',
      'options': ['Java', 'Dart', 'Kotlin', 'Swift'],
      'answer': 1,
    },
    {
      'question':
          'Which widget is commonly used for a scrollable list in Flutter?',
      'options': ['Column', 'Container', 'ListView', 'Stack'],
      'answer': 2,
    },
    {
      'question':
          'Which keyword is used to create an immutable variable in Dart?',
      'options': ['var', 'final', 'dynamic', 'static'],
      'answer': 1,
    },
    {
      'question':
          'Which method is called when a StatefulWidget is initialized?',
      'options': ['build()', 'dispose()', 'initState()', 'createState()'],
      'answer': 2,
    },
    {
      'question': 'Which widget provides Material Design functionality?',
      'options': ['MaterialApp', 'Scaffold', 'Container', 'SizedBox'],
      'answer': 0,
    },
  ];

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

    // Create answer list based on actual questions.
    _selectedAnswers = List<int?>.filled(_quizQuestions.length, null);

    // Convert minutes into seconds.
    _remainingSeconds = widget.duration * 60;

    _startTimer();
  }

  // ================================================================
  // TIMER
  // ================================================================

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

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
    if (index < 0 || index >= _quizQuestions.length) return;

    setState(() {
      _currentQuestion = index;
    });

    Navigator.pop(context);
  }

  // ================================================================
  // SUBMIT CONFIRMATION
  // ================================================================

  void _showSubmitConfirmation() {
    final answered = _selectedAnswers.where((answer) => answer != null).length;

    final unanswered = _quizQuestions.length - answered;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.assignment_turned_in_outlined,
                color: Color(0xFF5B4BDB),
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Submit Quiz?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            unanswered > 0
                ? 'You have $unanswered unanswered '
                      'question${unanswered == 1 ? '' : 's'}.\n\n'
                      'Are you sure you want to submit the quiz?'
                : 'You have answered all questions.\n\n'
                      'Are you sure you want to submit the quiz?',
            style: const TextStyle(fontSize: 14, height: 1.5),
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
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                _submitQuiz();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BDB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Submit Quiz',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================================================================
  // SUBMIT QUIZ
  // ================================================================

  void _submitQuiz({bool autoSubmit = false}) {
    if (_quizSubmitted) return;

    _timer?.cancel();

    setState(() {
      _quizSubmitted = true;
    });

    final int answered = _selectedAnswers
        .where((answer) => answer != null)
        .length;

    int correct = 0;

    for (int i = 0; i < _quizQuestions.length; i++) {
      final selectedAnswer = _selectedAnswers[i];

      if (selectedAnswer != null &&
          selectedAnswer == _quizQuestions[i]['answer']) {
        correct++;
      }
    }

    final int wrong = answered - correct;

    _showResultDialog(
      correct: correct,
      wrong: wrong,
      unanswered: _quizQuestions.length - answered,
      autoSubmitted: autoSubmit,
    );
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
                  _LegendItem(color: const Color(0xFF5B4BDB), text: 'Answered'),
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
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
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
                    '$answeredCount/${_quizQuestions.length} Answered',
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
                        'Question ${_currentQuestion + 1}',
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
                      question['question'],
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
                            text: options[index],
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
            'Your current answers may be lost if you leave the quiz.',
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
