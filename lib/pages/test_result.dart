import 'package:flutter/material.dart';

class TestResultPage extends StatelessWidget {
  final int quizId;
  final String quizTitle;

  final int chapterId;
  final String chapterName;

  final String subjectName;

  final int totalQuestions;
  final int correct;
  final int wrong;
  final int unanswered;

  final int timeTakenSeconds;
  final int totalDurationMinutes;

  /// Change this value if your application's
  /// passing percentage is different.
  final int passingPercentage;

  const TestResultPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.chapterId,
    required this.chapterName,
    required this.subjectName,
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.timeTakenSeconds,
    required this.totalDurationMinutes,
    this.passingPercentage = 40,
  });

  // ================================================================
  // SCORE
  // ================================================================

  double get percentage {
    if (totalQuestions <= 0) {
      return 0;
    }

    return (correct / totalQuestions) * 100;
  }

  int get roundedPercentage {
    return percentage.round();
  }

  bool get passed {
    return roundedPercentage >= passingPercentage;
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
            // ========================================================
            // HEADER
            // ========================================================
            _buildHeader(context),

            // ========================================================
            // CONTENT
            // ========================================================
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 18),
                child: Column(
                  children: [
                    // ------------------------------------------------
                    // CONGRATULATIONS CARD
                    // ------------------------------------------------
                    _buildCongratulationsCard(),

                    const SizedBox(height: 10),

                    // ------------------------------------------------
                    // SCORE CARD
                    // ------------------------------------------------
                    _buildScoreCard(),

                    const SizedBox(height: 10),

                    // ------------------------------------------------
                    // PERFORMANCE BREAKDOWN
                    // ------------------------------------------------
                    _buildPerformanceBreakdown(),

                    const SizedBox(height: 14),

                    // ------------------------------------------------
                    // ACTION BUTTONS
                    // ------------------------------------------------
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            // --------------------------------------------------------
            // BACK
            // --------------------------------------------------------
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: Color(0xFF101A35),
                ),
              ),
            ),

            // --------------------------------------------------------
            // TITLE
            // --------------------------------------------------------
            const Expanded(
              child: Center(
                child: Text(
                  'Test Result',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),
            ),

            // --------------------------------------------------------
            // HOME
            // --------------------------------------------------------
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(
                  Icons.home_outlined,
                  size: 26,
                  color: Color(0xFF101A35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // CONGRATULATIONS CARD
  // ================================================================

  Widget _buildCongratulationsCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ==========================================================
          // TOP SUCCESS AREA
          // ==========================================================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: passed
                    ? const [Color(0xFFE5FAF0), Color(0xFFF0FFF7)]
                    : const [Color(0xFFFFF1F1), Color(0xFFFFF8F8)],
              ),
            ),
            child: Row(
              children: [
                // ----------------------------------------------------
                // TROPHY
                // ----------------------------------------------------
                SizedBox(
                  width: 88,
                  height: 70,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Trophy glow
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: passed
                              ? const Color(0xFFFFF4C7)
                              : const Color(0xFFFFE5E5),
                          shape: BoxShape.circle,
                        ),
                      ),

                      Icon(
                        passed
                            ? Icons.emoji_events_rounded
                            : Icons.emoji_events_outlined,
                        size: 53,
                        color: passed
                            ? const Color(0xFFF5B400)
                            : const Color(0xFFEA526F),
                      ),

                      // Star
                      Positioned(
                        top: 13,
                        child: Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 4),

                // ----------------------------------------------------
                // MESSAGE
                // ----------------------------------------------------
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        passed ? 'Congratulations!' : 'Test Completed!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: passed
                              ? const Color(0xFF006B38)
                              : const Color(0xFF9D2838),
                          height: 1.05,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'You have completed the test.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: passed
                              ? const Color(0xFF246247)
                              : const Color(0xFF77505A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ==========================================================
          // QUIZ INFORMATION
          // ==========================================================
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                // ----------------------------------------------------
                // QUIZ NAME
                // ----------------------------------------------------
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        quizTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF101A35),
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        '$chapterName • $subjectName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF5D6B87),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 7),

                // ----------------------------------------------------
                // PASSED / FAILED
                // ----------------------------------------------------
                _buildResultBadge(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // RESULT BADGE
  // ================================================================

  Widget _buildResultBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: passed ? const Color(0xFFE2F9EF) : const Color(0xFFFFE9ED),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: passed ? const Color(0xFF10B879) : const Color(0xFFF04462),
              shape: BoxShape.circle,
            ),
            child: Icon(
              passed ? Icons.check_rounded : Icons.close_rounded,
              size: 17,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 5),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                passed ? 'Passed' : 'Failed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: passed
                      ? const Color(0xFF078A5B)
                      : const Color(0xFFD73550),
                ),
              ),

              const SizedBox(height: 1),

              Text(
                passed ? 'Great Job!' : 'Keep Practicing!',
                style: TextStyle(
                  fontSize: 8,
                  color: passed
                      ? const Color(0xFF15986B)
                      : const Color(0xFFE05A6D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SCORE CARD
  // ================================================================

  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ==========================================================
          // SCORE AREA
          // ==========================================================
          Row(
            children: [
              // ------------------------------------------------------
              // SCORE CIRCLE
              // ------------------------------------------------------
              SizedBox(
                width: 125,
                height: 125,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background circle
                    SizedBox(
                      width: 115,
                      height: 115,
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 11,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFE1E7F0),
                        ),
                      ),
                    ),

                    // Progress circle
                    SizedBox(
                      width: 115,
                      height: 115,
                      child: CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: 11,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          passed
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF04462),
                        ),
                      ),
                    ),

                    // Score text
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$correct',
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF101A35),
                                ),
                              ),
                              TextSpan(
                                text: '/$totalQuestions',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF66728A),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 2),

                        const Text(
                          'Score',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF63718B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // ------------------------------------------------------
              // PERCENTAGE
              // ------------------------------------------------------
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$roundedPercentage%',
                      style: TextStyle(
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                        color: passed
                            ? const Color(0xFF07945F)
                            : const Color(0xFFE03D58),
                      ),
                    ),

                    const SizedBox(height: 0),

                    const Text(
                      'Your Score',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF65718C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: passed
                            ? const Color(0xFFEAFBF3)
                            : const Color(0xFFFFEEF1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            passed ? 'Nice Work!' : 'Keep Practicing!',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: passed
                                  ? const Color(0xFF087544)
                                  : const Color(0xFFD63D57),
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            'You scored $correct '
                            'out of $totalQuestions '
                            'marks.',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF63718B),
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ==========================================================
          // STATISTICS
          // ==========================================================
          Row(
            children: [
              Expanded(
                child: _ResultStatCard(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFF1769E0),
                  backgroundColor: const Color(0xFFEAF3FF),
                  value: '$totalQuestions',
                  label: 'Total Questions',
                ),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: _ResultStatCard(
                  icon: Icons.check_circle_rounded,
                  iconColor: const Color(0xFF0DAA70),
                  backgroundColor: const Color(0xFFE7FAF2),
                  value: '$correct',
                  label: 'Correct',
                ),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: _ResultStatCard(
                  icon: Icons.close_rounded,
                  iconColor: const Color(0xFFF04462),
                  backgroundColor: const Color(0xFFFFEAF0),
                  value: '$wrong',
                  label: 'Incorrect',
                ),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: _ResultStatCard(
                  icon: Icons.access_time_rounded,
                  iconColor: const Color(0xFFF2A800),
                  backgroundColor: const Color(0xFFFFF6E1),
                  value: _formatTimeTaken(),
                  label: 'Time Taken',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================================================================
  // PERFORMANCE BREAKDOWN
  // ================================================================

  Widget _buildPerformanceBreakdown() {
    final double correctPercentage = totalQuestions == 0
        ? 0
        : correct / totalQuestions;

    final double wrongPercentage = totalQuestions == 0
        ? 0
        : wrong / totalQuestions;

    final double unansweredPercentage = totalQuestions == 0
        ? 0
        : unanswered / totalQuestions;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ==========================================================
          // TITLE
          // ==========================================================
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  size: 18,
                  color: Color(0xFF1769E0),
                ),
              ),

              const SizedBox(width: 8),

              const Text(
                'Performance Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF101A35),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ==========================================================
          // CORRECT
          // ==========================================================
          _PerformanceRow(
            title: 'Correct Answers',
            percentage: correctPercentage,
            percentageText: '${(correctPercentage * 100).round()}%',
            color: const Color(0xFF32C48D),
          ),

          const SizedBox(height: 8),

          // ==========================================================
          // WRONG
          // ==========================================================
          _PerformanceRow(
            title: 'Incorrect Answers',
            percentage: wrongPercentage,
            percentageText: '${(wrongPercentage * 100).round()}%',
            color: const Color(0xFFFF4561),
          ),

          const SizedBox(height: 8),

          // ==========================================================
          // UNANSWERED
          // ==========================================================
          _PerformanceRow(
            title: 'Not Answered',
            percentage: unansweredPercentage,
            percentageText: '${(unansweredPercentage * 100).round()}%',
            color: const Color(0xFFCDD5E1),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ACTION BUTTONS
  // ================================================================

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // ==========================================================
        // REVIEW ANSWERS
        // ==========================================================
        Expanded(
          child: SizedBox(
            height: 47,
            child: OutlinedButton.icon(
              onPressed: () {
                _showReviewComingSoon(context);
              },
              icon: const Icon(Icons.description_outlined, size: 17),
              label: const Text(
                'Review Answers',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1769E0),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF1769E0), width: 1.3),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 8),

        // ==========================================================
        // TRY AGAIN
        // ==========================================================
        Expanded(
          child: SizedBox(
            height: 47,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text(
                'Try Again',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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
    );
  }

  // ================================================================
  // REVIEW COMING SOON
  // ================================================================

  void _showReviewComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Answer review will be added next.',
          style: TextStyle(fontSize: 12),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ================================================================
  // FORMAT TIME
  // ================================================================

  String _formatTimeTaken() {
    final int minutes = timeTakenSeconds ~/ 60;

    final int seconds = timeTakenSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

// ====================================================================
// RESULT STAT CARD
// ====================================================================

// ====================================================================
// RESULT STAT CARD
// ====================================================================

class _ResultStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String value;
  final String label;

  const _ResultStatCard({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // IMPORTANT:
      // Do not use a fixed height here.
      // The card will automatically size according to its content.
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ----------------------------------------------------------
          // ICON
          // ----------------------------------------------------------
          SizedBox(
            width: 28,
            height: 28,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: iconColor),
            ),
          ),

          const SizedBox(height: 3),

          // ----------------------------------------------------------
          // VALUE
          // ----------------------------------------------------------
          Text(
            value,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
              height: 1.0,
            ),
          ),

          const SizedBox(height: 2),

          // ----------------------------------------------------------
          // LABEL
          // ----------------------------------------------------------
          SizedBox(
            height: 12,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF63718B),
                  height: 1.0,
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
// PERFORMANCE ROW
// ====================================================================

class _PerformanceRow extends StatelessWidget {
  final String title;
  final double percentage;
  final String percentageText;
  final Color color;

  const _PerformanceRow({
    required this.title,
    required this.percentage,
    required this.percentageText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ------------------------------------------------------------
        // TITLE
        // ------------------------------------------------------------
        SizedBox(
          width: 105,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF65718C),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(width: 6),

        // ------------------------------------------------------------
        // PROGRESS
        // ------------------------------------------------------------
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E7EF),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),

        const SizedBox(width: 6),

        // ------------------------------------------------------------
        // PERCENTAGE
        // ------------------------------------------------------------
        SizedBox(
          width: 31,
          child: Text(
            percentageText,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
            ),
          ),
        ),
      ],
    );
  }
}
