import 'package:flutter/material.dart';

class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  // ===========================================================================
  // DAILY CHALLENGE COLORS
  // Matches the Daily Challenge poster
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

  // ===========================================================================
  // Temporary challenge data
  //
  // Later these values will come from daily_challenges API.
  // ===========================================================================

  final String _title = 'Daily Challenge';

  final String _description =
      'Answer today\'s questions and keep your learning streak alive.';

  final int _totalQuestions = 10;

  final int _durationMinutes = 10;

  final bool _isAvailable = true;

  // Example:
  // false = user has not attempted today's challenge
  // true  = user already completed today's challenge
  final bool _alreadyCompleted = false;

  // ===========================================================================
  // Build
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        // centerTitle: true,
        title: const Text(
          'Daily Challenge',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeroSection(),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildChallengeInfo(),

                    const SizedBox(height: 16),

                    _buildStreakCard(),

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
          // -------------------------------------------------------------------
          // Background circles
          // -------------------------------------------------------------------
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

          // -------------------------------------------------------------------
          // Decorative stars
          // -------------------------------------------------------------------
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

          // -------------------------------------------------------------------
          // DAILY TAG
          // -------------------------------------------------------------------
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

          // -------------------------------------------------------------------
          // FIRE VISUAL
          // -------------------------------------------------------------------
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

          // -------------------------------------------------------------------
          // HERO TEXT
          // -------------------------------------------------------------------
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

                Text(
                  _description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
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

          Text(
            _description,
            style: TextStyle(
              color: Colors.grey.shade600,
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

  // Shadow color used by streak fire icon.
  static const Color orangeShadow = Color(0x40FF8F00);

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
  // START BUTTON
  // ===========================================================================

  Widget _buildStartButton() {
    final bool enabled = _isAvailable && !_alreadyCompleted;

    String buttonText;

    if (_alreadyCompleted) {
      buttonText = 'Challenge Completed';
    } else if (!_isAvailable) {
      buttonText = 'Challenge Not Available';
    } else {
      buttonText = 'Start Daily Challenge';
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
          backgroundColor: teal,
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
  // START CHALLENGE
  // ===========================================================================

  void _startChallenge() {
    /*
     * We will replace this section when we create
     * the Daily Challenge API.
     *
     * For now, it only shows a message.
     */

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Daily Challenge API will be connected here.'),
          backgroundColor: darkTeal,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
