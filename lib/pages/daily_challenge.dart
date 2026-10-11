import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/api_constants.dart';
import 'start_daily_challenge.dart';

class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  static const secureStorage = FlutterSecureStorage();
  // ===========================================================================
  // COLORS
  // ===========================================================================

  static const Color darkTeal = Color(0xFF00695C);
  static const Color teal = Color(0xFF00897B);
  static const Color lightTeal = Color(0xFF26A69A);
  static const Color green = Color(0xFF66BB6A);

  static const Color lightMint = Color(0xFFE8F5E9);
  static const Color mint = Color(0xFFB2DFDB);
  static const Color aqua = Color(0xFFA7FFEB);
  static const Color lightGreen = Color(0xFFB9F6CA);
  static const Color lime = Color(0xFFCCFF90);
  static const Color lightYellow = Color(0xFFFFF59D);

  static const Color orangeShadow = Color(0x40FF8F00);

  // ===========================================================================
  // API
  // ===========================================================================

  static const String dailyChallengeApiUrl =
      '${ApiConstants.baseUrl}/daily-challenge.php';

  // ===========================================================================
  // STATE
  // ===========================================================================

  bool _isLoading = true;

  bool _isAvailable = false;

  bool _alreadyCompleted = false;

  int? _attemptId;
  int? _attemptCorrectAnswers;
  int? _attemptTotalQuestions;
  int? _attemptTimeTaken;
  DateTime? _attemptSubmittedAt;

  String? _errorMessage;

  String _title = 'Daily Challenge';

  int _challengeId = 0;

  int _totalQuestions = 0;

  int _durationMinutes = 0;

  DateTime? _startAt;

  DateTime? _availableUntil;

  List<Map<String, dynamic>> _questions = [];

  // ===========================================================================
  // COUNTDOWN
  // ===========================================================================

  Timer? _countdownTimer;

  Duration _remainingTime = Duration.zero;

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    // API is called ONLY ONCE when page opens.
    _loadDailyChallenge();
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    _countdownTimer?.cancel();

    super.dispose();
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
  // LOAD DAILY CHALLENGE
  //
  // IMPORTANT:
  // This API is called when the page opens.
  //
  // The logged-in user ID is sent so the API can tell us whether the user
  // has already submitted today's challenge.
  // ===========================================================================

  Future<void> _loadDailyChallenge() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      debugPrint('==================================================');
      debugPrint('Daily Challenge - API Call');
      debugPrint('API: $dailyChallengeApiUrl');
      debugPrint('==================================================');

      final String userId = await _getLoggedInUserId();

      final Uri url = Uri.parse(
        dailyChallengeApiUrl
      );

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http
          .get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 15));

      debugPrint('Daily Challenge - Status: ${response.statusCode}');

      debugPrint('Daily Challenge - Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status ${response.statusCode}.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception('Invalid response format.');
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);

      // =======================================================================
      // BASIC DATA
      // =======================================================================

      final int challengeId = _toInt(data['challenge_id']);

      final String title = data['title']?.toString() ?? 'Daily Challenge';

      final int totalQuestions = _toInt(data['total_questions']);

      final int durationMinutes = _toInt(data['duration_minutes']);

      final DateTime? startAt = _parseServerDate(data['start_at']?.toString());

      final DateTime? availableUntil = _parseServerDate(
        data['available_until']?.toString(),
      );

      // =======================================================================
      // ATTEMPT / SUBMISSION DATA
      // =======================================================================

      bool alreadyCompleted = false;
      int? attemptId;
      int? attemptCorrectAnswers;
      int? attemptTotalQuestions;
      int? attemptTimeTaken;
      DateTime? attemptSubmittedAt;

      final dynamic rawAttempt = data['attempt'];

      if (rawAttempt is Map) {
        final Map<String, dynamic> attempt = Map<String, dynamic>.from(
          rawAttempt,
        );

        alreadyCompleted = attempt['submitted'] == true;

        if (alreadyCompleted) {
          attemptId = _toNullableInt(attempt['attempt_id']);
          attemptCorrectAnswers = _toNullableInt(attempt['correct_answers']);
          attemptTotalQuestions = _toNullableInt(attempt['total_questions']);
          attemptTimeTaken = _toNullableInt(attempt['time_taken']);

          attemptSubmittedAt = _parseServerDate(
            attempt['submitted_at']?.toString(),
          );
        }
      }

      // =======================================================================
      // VALIDATE DATES
      // =======================================================================

      if (startAt == null) {
        throw Exception('Invalid start_at received from server.');
      }

      if (availableUntil == null) {
        throw Exception('Invalid available_until received from server.');
      }

      // =======================================================================
      // QUESTIONS DATA
      // =======================================================================

      final List<Map<String, dynamic>> loadedQuestions = [];

      final dynamic rawQuestions = data['questions_data'];

      if (rawQuestions is List) {
        for (final item in rawQuestions) {
          if (item is Map) {
            loadedQuestions.add({
              'qid': _toInt(item['qid']),
              'question': item['question']?.toString() ?? '',
              'opt1': item['opt1']?.toString() ?? '',
              'opt2': item['opt2']?.toString() ?? '',
              'opt3': item['opt3']?.toString() ?? '',
              'opt4': item['opt4']?.toString() ?? '',
              'answer': item['answer']?.toString() ?? '',
            });
          }
        }
      }

      // =======================================================================
      // STORE API DATA
      // =======================================================================

      _challengeId = challengeId;

      _title = title;

      _totalQuestions = totalQuestions;

      _durationMinutes = durationMinutes;

      _startAt = startAt;

      _availableUntil = availableUntil;

      _questions = loadedQuestions;

      _alreadyCompleted = alreadyCompleted;
      _attemptId = attemptId;
      _attemptCorrectAnswers = attemptCorrectAnswers;
      _attemptTotalQuestions = attemptTotalQuestions ?? totalQuestions;
      _attemptTimeTaken = attemptTimeTaken;
      _attemptSubmittedAt = attemptSubmittedAt;

      // =======================================================================
      // DETERMINE CURRENT STATUS
      // =======================================================================

      _updateChallengeStatus();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      debugPrint('Daily Challenge - Challenge ID: $_challengeId');

      debugPrint('Daily Challenge - Start At: $_startAt');

      debugPrint('Daily Challenge - Available Until: $_availableUntil');

      debugPrint('Daily Challenge - Questions: ${_questions.length}');

      debugPrint('Daily Challenge - Already Completed: $_alreadyCompleted');
      debugPrint('Daily Challenge - Attempt ID: $_attemptId');
      debugPrint(
        'Daily Challenge - Attempt Score: '
        '$_attemptCorrectAnswers/$_attemptTotalQuestions',
      );
      debugPrint('Daily Challenge - Attempt Time: $_attemptTimeTaken sec');
      debugPrint('Daily Challenge - Submitted At: $_attemptSubmittedAt');

      debugPrint('Daily Challenge - Available: $_isAvailable');
    } catch (e) {
      debugPrint('Daily Challenge - Error: $e');

      _countdownTimer?.cancel();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isAvailable = false;
        _errorMessage =
            'Unable to load today\'s Daily Challenge. Please try again.';
      });
    }
  }

  // ===========================================================================
  // DETERMINE CURRENT CHALLENGE STATUS
  //
  // This method does NOT call the API.
  // ===========================================================================

  void _updateChallengeStatus() {
    if (_alreadyCompleted) {
      _countdownTimer?.cancel();
      _isAvailable = false;
      _remainingTime = Duration.zero;
      return;
    }

    if (_startAt == null || _availableUntil == null) {
      _isAvailable = false;
      return;
    }

    final DateTime now = DateTime.now();

    // ========================================================================
    // CASE 1:
    // NOW < START AT
    // ========================================================================

    if (now.isBefore(_startAt!)) {
      _isAvailable = false;

      _remainingTime = _startAt!.difference(now);

      _startCountdown();

      return;
    }

    // ========================================================================
    // CASE 2:
    // START AT <= NOW < AVAILABLE UNTIL
    // ========================================================================

    if ((now.isAtSameMomentAs(_startAt!) || now.isAfter(_startAt!)) &&
        now.isBefore(_availableUntil!)) {
      // IMPORTANT:
      // Start/continue the timer while challenge is live.
      //
      // We need the timer to keep running so that it can detect
      // availableUntil without requiring the user to leave and
      // re-enter this page.

      _isAvailable = true;

      _remainingTime = Duration.zero;

      _startLiveStatusTimer();

      return;
    }

    // ========================================================================
    // CASE 3:
    // NOW >= AVAILABLE UNTIL
    // ========================================================================

    _countdownTimer?.cancel();

    _isAvailable = false;

    _remainingTime = Duration.zero;
  }

  // ===========================================================================
  // START COUNTDOWN
  //
  // Used when challenge has not started yet.
  // ===========================================================================

  void _startCountdown() {
    _countdownTimer?.cancel();

    _updateCountdown();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  // ===========================================================================
  // START LIVE STATUS TIMER
  //
  // IMPORTANT:
  // This timer does NOT call the API.
  //
  // It only checks whether availableUntil has been reached.
  // ===========================================================================

  void _startLiveStatusTimer() {
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  // ===========================================================================
  // UPDATE COUNTDOWN / STATUS
  //
  // IMPORTANT:
  // No API call here.
  // ===========================================================================

  void _updateCountdown() {
    if (!mounted) return;

    if (_alreadyCompleted) {
      _countdownTimer?.cancel();

      if (_isAvailable || _remainingTime != Duration.zero) {
        setState(() {
          _isAvailable = false;
          _remainingTime = Duration.zero;
        });
      }

      return;
    }

    if (_startAt == null || _availableUntil == null) {
      _countdownTimer?.cancel();
      return;
    }

    final DateTime now = DateTime.now();

    // ========================================================================
    // CASE 1: START TIME NOT REACHED
    // ========================================================================

    if (now.isBefore(_startAt!)) {
      final Duration difference = _startAt!.difference(now);

      setState(() {
        _remainingTime = difference;
        _isAvailable = false;
      });

      return;
    }

    // ========================================================================
    // CASE 2: CHALLENGE IS LIVE
    // ========================================================================

    if (now.isBefore(_availableUntil!)) {
      setState(() {
        _remainingTime = Duration.zero;
        _isAvailable = true;
      });

      // IMPORTANT:
      // DO NOT cancel the timer here.
      //
      // The timer must continue running so that it can detect
      // when availableUntil has been reached.

      return;
    }

    // ========================================================================
    // CASE 3: CHALLENGE TIME HAS PASSED
    // ========================================================================

    _countdownTimer?.cancel();

    setState(() {
      _remainingTime = Duration.zero;
      _isAvailable = false;
    });
  }

  // ===========================================================================
  // START DAILY CHALLENGE
  //
  // No API call here.
  //
  // We already received all required data from daily-challenge.php.
  // ===========================================================================

  Future<void> _startChallenge() async {
    if (_alreadyCompleted) {
      _showMessage(
        'You have already submitted today\'s Daily Challenge.',
        isError: false,
      );
      return;
    }

    if (!_isAvailable) {
      _showMessage(
        'Daily Challenge is not currently available.',
        isError: true,
      );

      return;
    }

    if (_questions.isEmpty) {
      _showMessage(
        'No questions are available for today\'s challenge.',
        isError: true,
      );

      return;
    }

    if (_challengeId <= 0) {
      _showMessage('Invalid Daily Challenge.', isError: true);
      return;
    }

    // ========================================================================
    // Navigate to Start Daily Challenge page
    // ========================================================================

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StartDailyChallengePage(
          challengeId: _challengeId,
          title: _title,
          totalQuestions: _totalQuestions,
          durationMinutes: _durationMinutes,
          questionsData: _questions,
        ),
      ),
    );

    // If the user returns to this page, refresh the submission state.
    // This ensures that a successful submission is immediately reflected.
    if (!mounted) return;

    await _loadDailyChallenge();
  }

  // ===========================================================================
  // AVAILABILITY CARD
  // ===========================================================================

  Widget _buildAvailabilityCard() {
    // ========================================================================
    // CASE 1: NOT STARTED
    // ========================================================================

    if (_startAt != null && DateTime.now().isBefore(_startAt!)) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: lightMint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: mint),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule_rounded, color: darkTeal, size: 20),
                SizedBox(width: 7),
                Text(
                  'Challenge starts in',
                  style: TextStyle(
                    color: darkTeal,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _formatCountdown(_remainingTime),
              style: const TextStyle(
                color: darkTeal,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Starts at ${_formatTime(_startAt!)}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
            ),
          ],
        ),
      );
    }

    // ========================================================================
    // CASE 2: LIVE
    // ========================================================================

    if (_isAvailable) {
      final Duration timeLeft = _availableUntil!.difference(DateTime.now());

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: lightMint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: lightGreen),
        ),
        child: Column(
          children: [
            // ---------------------------------------------------------------
            // LIVE MESSAGE
            // ---------------------------------------------------------------
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_fill_rounded, color: darkTeal, size: 22),
                SizedBox(width: 8),
                Text(
                  'Challenge is started. It is live now!',
                  style: TextStyle(
                    color: darkTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---------------------------------------------------------------
            // TIME REMAINING
            // ---------------------------------------------------------------
            Text(
              _formatCountdown(timeLeft),
              style: const TextStyle(
                color: darkTeal,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 5),

            // ---------------------------------------------------------------
            // CLOSE TIME
            // ---------------------------------------------------------------
            Text(
              'Ends at ${_formatTime(_availableUntil!)}',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // ========================================================================
    // CASE 3: ALREADY SUBMITTED
    // ========================================================================

    if (_alreadyCompleted) {
      return _buildCompletedCard();
    }

    // ========================================================================
    // CASE 4: TIME PASSED
    // ========================================================================

    if (_availableUntil != null && !DateTime.now().isBefore(_availableUntil!)) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Row(
          children: [
            Icon(Icons.lock_clock_outlined, color: Colors.redAccent, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'You can\'t start the challenge. Time has passed.',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ========================================================================
    // ERROR
    // ========================================================================

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage ?? 'Daily Challenge is currently unavailable.',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // COMPLETED CARD
  // ===========================================================================

  Widget _buildCompletedCard() {
    final int correct = _attemptCorrectAnswers ?? 0;
    final int total = _attemptTotalQuestions ?? _totalQuestions;
    final int timeTaken = _attemptTimeTaken ?? 0;

    final double percentage = total > 0 ? (correct / total) * 100 : 0;

    final int minutes = timeTaken ~/ 60;
    final int seconds = timeTaken % 60;

    final String timeText =
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: lightMint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightGreen),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: green,
              size: 32,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Challenge Already Submitted',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkTeal,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'You have already completed today\'s challenge.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _buildCompletedStat(
                  icon: Icons.emoji_events_rounded,
                  label: 'Score',
                  value: '$correct / $total',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCompletedStat(
                  icon: Icons.percent_rounded,
                  label: 'Percentage',
                  value: '${percentage.toStringAsFixed(1)}%',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCompletedStat(
                  icon: Icons.timer_outlined,
                  label: 'Time',
                  value: timeText,
                ),
              ),
            ],
          ),

          if (_attemptSubmittedAt != null) ...[
            const SizedBox(height: 12),
            Text(
              'Submitted at ${_formatDateTime(_attemptSubmittedAt!)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletedStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: teal, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: darkTeal,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // START BUTTON
  // ===========================================================================

  Widget _buildStartButton() {
    final bool enabled =
        _isAvailable && !_alreadyCompleted && _questions.isNotEmpty;

    String buttonText;

    if (_alreadyCompleted) {
      buttonText = 'Challenge Completed';
    } else if (_startAt != null && DateTime.now().isBefore(_startAt!)) {
      buttonText = 'Challenge Not Started';
    } else if (_availableUntil != null &&
        !DateTime.now().isBefore(_availableUntil!)) {
      buttonText = 'Time Has Passed';
    } else if (_isAvailable) {
      buttonText = 'Start Daily Challenge';
    } else {
      buttonText = 'Challenge Not Available';
    }

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: enabled ? _startChallenge : null,
        icon: Icon(
          _alreadyCompleted
              ? Icons.check_circle_outline
              : Icons.play_arrow_rounded,
          size: 23,
        ),
        label: Text(
          buttonText,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _alreadyCompleted ? green : teal,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: Colors.grey.shade600,
          elevation: enabled ? 3 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          'Daily Challenge',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: teal))
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeroSection(),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _buildStreakCard(),
                          const SizedBox(height: 16),
                          _buildChallengeInfo(),
                          const SizedBox(height: 16),
                          _buildAvailabilityCard(),
                          const SizedBox(height: 16),
                          _buildRulesCard(),
                          const SizedBox(height: 24),
                          _buildStartButton(),
                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ===========================================================================
  // HERO SECTION
  // ===========================================================================

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: 270,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkTeal, teal, lightTeal, green],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -65,
            bottom: -65,
            child: _buildCircle(size: 190, opacity: 0.10),
          ),
          Positioned(
            right: 50,
            bottom: -45,
            child: _buildCircle(size: 125, opacity: 0.08),
          ),
          Positioned(
            left: -65,
            top: -65,
            child: _buildCircle(size: 145, opacity: 0.06),
          ),
          const Positioned(
            right: 155,
            top: 40,
            child: Icon(Icons.auto_awesome, color: aqua, size: 22),
          ),
          const Positioned(
            right: 95,
            top: 75,
            child: Icon(Icons.circle, color: lightGreen, size: 8),
          ),
          const Positioned(
            right: 42,
            top: 95,
            child: Icon(Icons.auto_awesome, color: lime, size: 17),
          ),
          const Positioned(
            right: 125,
            bottom: 45,
            child: Icon(Icons.circle, color: mint, size: 8),
          ),

          // DAILY TAG
          Positioned(
            top: 18,
            right: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: lightMint,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.today_rounded, color: darkTeal, size: 15),
                  SizedBox(width: 5),
                  Text(
                    'DAILY',
                    style: TextStyle(
                      color: darkTeal,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FIRE
          Positioned(
            right: 24,
            bottom: 35,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.11),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: const Center(
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: 72,
                  color: lightYellow,
                ),
              ),
            ),
          ),

          // TEXT
          Positioned(
            left: 22,
            top: 65,
            right: 145,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Keep Your Streak',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Complete today\'s challenge and keep your learning streak alive.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.4,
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

  // ===========================================================================
  // CIRCLE
  // ===========================================================================

  Widget _buildCircle({required double size, required double opacity}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }

  // ===========================================================================
  // CHALLENGE INFORMATION
  // ===========================================================================

  Widget _buildChallengeInfo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: mint.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: darkTeal.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s Challenge',
            style: TextStyle(
              color: darkTeal,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Complete the challenge during the available time to maintain your daily streak.',
            style: TextStyle(
              color: Color(0xFF757575),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.quiz_outlined,
                  title: 'Questions',
                  value: '$_totalQuestions',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.timer_outlined,
                  title: 'Duration',
                  value: '$_durationMinutes min',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // INFO ITEM
  // ===========================================================================

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: lightMint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: teal, size: 21),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: darkTeal,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // STREAK CARD
  // ===========================================================================

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFB9F6CA)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: lightYellow,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: orangeShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFFF8F00),
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep Your Streak Alive!',
                  style: TextStyle(
                    color: darkTeal,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Complete today\'s challenge to continue your learning streak.',
                  style: TextStyle(
                    color: Color(0xFF546E7A),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // RULES
  // ===========================================================================

  Widget _buildRulesCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Challenge Rules',
            style: TextStyle(
              color: darkTeal,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 15),
          _buildRule(
            icon: Icons.schedule_rounded,
            text: 'You can start the challenge only during the available time.',
          ),
          _buildRule(
            icon: Icons.timer_outlined,
            text: 'The challenge must be completed within the given duration.',
          ),
          _buildRule(
            icon: Icons.looks_one_outlined,
            text: 'You can attempt today\'s challenge only once.',
          ),
          _buildRule(
            icon: Icons.local_fire_department_outlined,
            text: 'Complete the challenge to maintain your daily streak.',
          ),
        ],
      ),
    );
  }

  Widget _buildRule({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: lightMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: teal, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // FORMAT COUNTDOWN
  // ===========================================================================

  String _formatCountdown(Duration duration) {
    final int hours = duration.inHours;

    final int minutes = duration.inMinutes % 60;

    final int seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  // ===========================================================================
  // FORMAT TIME
  // ===========================================================================

  String _formatTime(DateTime dateTime) {
    final int hour = dateTime.hour;

    final int minute = dateTime.minute;

    final String period = hour >= 12 ? 'PM' : 'AM';

    final int displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} '
        '$period';
  }

  // ===========================================================================
  // PARSE SERVER DATE
  // ===========================================================================

  DateTime? _parseServerDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(value.trim());
    } catch (e) {
      debugPrint('Daily Challenge - Date parse error: $value');

      return null;
    }
  }

  // ===========================================================================
  // FORMAT DATE + TIME
  // ===========================================================================

  String _formatDateTime(DateTime dateTime) {
    final String date =
        '${dateTime.day.toString().padLeft(2, '0')}/'
        '${dateTime.month.toString().padLeft(2, '0')}/'
        '${dateTime.year}';

    return '$date ${_formatTime(dateTime)}';
  }

  // ===========================================================================
  // INTEGER HELPERS
  // ===========================================================================

  int? _toNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    return int.tryParse(value.toString());
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  // ===========================================================================
  // MESSAGE
  // ===========================================================================

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : darkTeal,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }
}
