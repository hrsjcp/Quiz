import 'package:flutter/material.dart';
import '../pages/my_tests.dart';
import '../pages/newly_launched.dart';

// ================================================================
// NEWLY LAUNCHED BANNER
// ================================================================

Widget buildNewlyLaunchedBanner(BuildContext context) {
  void openNewlyLaunched() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewlyLaunchedPage()),
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GestureDetector(
      onTap: openNewlyLaunched,
      child: Container(
        height: 180,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2227D8),
              Color(0xFF4E2BE9),
              Color(0xFFB54DEB),
              Color(0xFFF08AE5),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x385541D9),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // ======================================================
            // BACKGROUND CIRCLES
            // ======================================================
            Positioned(
              right: -35,
              bottom: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              right: 70,
              bottom: -45,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ======================================================
            // DECORATIVE STARS
            // ======================================================
            const Positioned(
              right: 150,
              top: 30,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFC96B),
                size: 20,
              ),
            ),

            const Positioned(
              right: 92,
              top: 70,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD978),
                size: 12,
              ),
            ),

            const Positioned(
              right: 35,
              top: 95,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD46A),
                size: 15,
              ),
            ),

            // ======================================================
            // NEW TAG - TOP RIGHT
            // ======================================================
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3B0),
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
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF4E2BE9),
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'NEW',
                      style: TextStyle(
                        color: Color(0xFF4E2BE9),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ======================================================
            // ROCKET
            // ======================================================
            Positioned(
              right: 8,
              bottom: 25,
              child: Transform.rotate(
                angle: -0.35,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // ======================================================
            // TEXT + BUTTON
            // ======================================================
            Positioned(
              left: 20,
              top: 24,
              right: 125,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --------------------------------------------------
                  // TITLE
                  // --------------------------------------------------
                  const Text(
                    'Newly Launched',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 3),

                  const Text(
                    'Keep Learning',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // --------------------------------------------------
                  // DESCRIPTION
                  // --------------------------------------------------
                  const Text(
                    'Explore latest quizzes and\n'
                    'improve your knowledge',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 9),

                  // --------------------------------------------------
                  // EXPLORE BUTTON
                  // --------------------------------------------------
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: openNewlyLaunched,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Explore Now',
                              style: TextStyle(
                                color: Color(0xFF1942CC),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF1942CC),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ======================================================
            // BOTTOM DOTS
            // ======================================================
            // Positioned(
            //   left: 0,
            //   right: 0,
            //   bottom: 8,
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       _bannerDot(active: true),
            //       _bannerDot(active: false),
            //       _bannerDot(active: false),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    ),
  );
}

// ================================================================
// PREMIUM SUBSCRIPTION BANNER
// ================================================================

Widget buildPremiumSubscriptionBanner(BuildContext context) {
  void openPremiumSubscription() {
    // Replace this with your Premium Subscription page
    //
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => const PremiumSubscriptionPage(),
    //   ),
    // );

    // Temporary action
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Premium Subscription')));
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GestureDetector(
      onTap: openPremiumSubscription,
      child: Container(
        height: 180,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFB300),
              Color(0xFFFF8F00),
              Color(0xFFFF5722),
              Color(0xFFE53935),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40FF6D00),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // ======================================================
            // BACKGROUND CIRCLES
            // ======================================================
            Positioned(
              right: -45,
              bottom: -75,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              right: 55,
              bottom: -55,
              child: Container(
                width: 125,
                height: 125,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.09),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              left: -55,
              top: -70,
              child: Container(
                width: 135,
                height: 135,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ======================================================
            // DECORATIVE STARS
            // ======================================================
            const Positioned(
              right: 145,
              top: 25,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFF3B0),
                size: 20,
              ),
            ),

            const Positioned(
              right: 95,
              top: 55,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFF8D6),
                size: 13,
              ),
            ),

            const Positioned(
              right: 28,
              top: 65,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFE082),
                size: 15,
              ),
            ),

            const Positioned(
              right: 115,
              bottom: 45,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFF3B0),
                size: 11,
              ),
            ),

            // ======================================================
            // PREMIUM TAG - TOP RIGHT
            // ======================================================
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3B0),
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
                    Icon(
                      Icons.workspace_premium_rounded,
                      color: Color(0xFFE53935),
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'PREMIUM',
                      style: TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ======================================================
            // PREMIUM CROWN
            // ======================================================
            Positioned(
              right: 13,
              bottom: 25,
              child: Transform.rotate(
                angle: -0.12,
                child: Container(
                  width: 98,
                  height: 98,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                      width: 1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: 62,
                      color: Color(0xFFFFF3B0),
                    ),
                  ),
                ),
              ),
            ),

            // ======================================================
            // TEXT + BUTTON
            // ======================================================
            Positioned(
              left: 20,
              top: 24,
              right: 125,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --------------------------------------------------
                  // TITLE
                  // --------------------------------------------------
                  const Text(
                    'Go Premium',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 3),

                  const Text(
                    'Unlock More',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // --------------------------------------------------
                  // DESCRIPTION
                  // --------------------------------------------------
                  const Text(
                    'Unlimited quizzes, premium tests\n'
                    'and an ad-free experience',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // --------------------------------------------------
                  // SUBSCRIBE BUTTON
                  // --------------------------------------------------
                  Material(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: openPremiumSubscription,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Subscribe Now',
                              style: TextStyle(
                                color: Color(0xFFE53935),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFFE53935),
                              size: 16,
                            ),
                          ],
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
    ),
  );
}

// ================================================================
// DAILY CHALLENGE BANNER
// ================================================================

Widget buildDailyChallengeBanner(BuildContext context) {
  void openDailyChallenge() {
    // Replace this with your Daily Challenge page
    //
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => const DailyChallengePage(),
    //   ),
    // );

    // Temporary action
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Daily Challenge')));
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GestureDetector(
      onTap: openDailyChallenge,
      child: Container(
        height: 180,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF00695C),
              Color(0xFF00897B),
              Color(0xFF26A69A),
              Color(0xFF66BB6A),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40009688),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // ======================================================
            // BACKGROUND CIRCLES
            // ======================================================
            Positioned(
              right: -45,
              bottom: -70,
              child: Container(
                width: 185,
                height: 185,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              right: 60,
              bottom: -48,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              left: -60,
              top: -65,
              child: Container(
                width: 135,
                height: 135,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ======================================================
            // DECORATIVE ELEMENTS
            // ======================================================
            const Positioned(
              right: 150,
              top: 32,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFA7FFEB),
                size: 20,
              ),
            ),

            const Positioned(
              right: 95,
              top: 72,
              child: Icon(Icons.circle, color: Color(0xFFB9F6CA), size: 8),
            ),

            const Positioned(
              right: 36,
              top: 92,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFCCFF90),
                size: 15,
              ),
            ),

            const Positioned(
              right: 130,
              bottom: 42,
              child: Icon(Icons.circle, color: Color(0xFFB2DFDB), size: 7),
            ),

            // ======================================================
            // DAILY TAG - TOP RIGHT
            // ======================================================
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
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
                    Icon(
                      Icons.today_rounded,
                      color: Color(0xFF00796B),
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'DAILY',
                      style: TextStyle(
                        color: Color(0xFF00796B),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ======================================================
            // DAILY CHALLENGE VISUAL
            // ======================================================
            Positioned(
              right: 10,
              bottom: 24,
              child: Container(
                width: 98,
                height: 98,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.11),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    size: 62,
                    color: Color(0xFFFFF59D),
                  ),
                ),
              ),
            ),

            // ======================================================
            // TEXT + BUTTON
            // ======================================================
            Positioned(
              left: 20,
              top: 24,
              right: 125,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --------------------------------------------------
                  // TITLE
                  // --------------------------------------------------
                  const Text(
                    'Daily Challenge',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'Keep Your Streak',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // --------------------------------------------------
                  // DESCRIPTION
                  // --------------------------------------------------
                  const Text(
                    'Answer today\'s questions and\n'
                    'keep your learning streak alive',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 9),

                  // --------------------------------------------------
                  // START BUTTON
                  // --------------------------------------------------
                  Material(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: openDailyChallenge,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Start Challenge',
                              style: TextStyle(
                                color: Color(0xFF00796B),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF00796B),
                              size: 16,
                            ),
                          ],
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
    ),
  );
}

Widget buildMyTestsBanner(BuildContext context) {
  void openMyTests() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MyTestsPage()),
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GestureDetector(
      onTap: openMyTests,
      child: Container(
        height: 180,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),

          // ============================================================
          // PINK GRADIENT
          // ============================================================
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE91E63),
              Color(0xFFF2388B),
              Color(0xFFF86BAF),
              Color(0xFFFFA1C8),
            ],
          ),

          boxShadow: const [
            BoxShadow(
              color: Color(0x40E91E63),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),

        child: Stack(
          children: [
            // ==========================================================
            // BACKGROUND CIRCLES
            // ==========================================================
            Positioned(
              right: -35,
              bottom: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              right: 70,
              bottom: -45,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              left: -55,
              top: -65,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ==========================================================
            // DECORATIVE STARS
            // ==========================================================
            const Positioned(
              right: 145,
              top: 28,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFE082),
                size: 20,
              ),
            ),

            const Positioned(
              right: 90,
              top: 72,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFF0A8),
                size: 12,
              ),
            ),

            const Positioned(
              right: 32,
              top: 95,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD86B),
                size: 15,
              ),
            ),

            const Positioned(
              left: 155,
              top: 18,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFE28A),
                size: 12,
              ),
            ),

            // ==========================================================
            // TEST TAG - TOP RIGHT
            // ==========================================================
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F7),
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
                    Icon(
                      Icons.assignment_rounded,
                      color: Color(0xFFE91E63),
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'TRACK',
                      style: TextStyle(
                        color: Color(0xFFE91E63),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==========================================================
            // TEST / CHECKLIST ILLUSTRATION
            // ==========================================================
            Positioned(
              right: 8,
              bottom: 17,
              child: Transform.rotate(
                angle: -0.08,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_rounded,
                    size: 62,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // ==========================================================
            // SMALL PROGRESS ICON
            // ==========================================================
            const Positioned(
              right: 108,
              bottom: 42,
              child: Icon(
                Icons.bar_chart_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),

            // ==========================================================
            // TEXT + BUTTON
            // ==========================================================
            Positioned(
              left: 20,
              top: 24,
              right: 125,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ----------------------------------------------------
                  // TITLE
                  // ----------------------------------------------------
                  const Text(
                    'My Tests',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'Track progress',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // ----------------------------------------------------
                  // DESCRIPTION
                  // ----------------------------------------------------
                  const Text(
                    'View your attempted tests,\n'
                    'scores and progress',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ----------------------------------------------------
                  // VIEW ALL BUTTON
                  // ----------------------------------------------------
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: openMyTests,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'View All',
                              style: TextStyle(
                                color: Color(0xFFE91E63),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFFE91E63),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==========================================================
            // SMALL CHECKMARKS
            // ==========================================================
            const Positioned(
              right: 70,
              bottom: 28,
              child: Icon(
                Icons.check_circle_rounded,
                color: Color(0xFFFFE4EF),
                size: 18,
              ),
            ),

            const Positioned(
              right: 45,
              bottom: 55,
              child: Icon(
                Icons.check_circle_rounded,
                color: Color(0xFFFFD3E5),
                size: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  // ================================================================
  // BANNER DOT
  // ================================================================

  // Widget _bannerDot({required bool active}) {
  //   return Container(
  //     width: active ? 15 : 8,
  //     height: 8,
  //     margin: const EdgeInsets.symmetric(horizontal: 4),
  //     decoration: BoxDecoration(
  //       color: active ? Colors.white : Colors.white.withValues(alpha: 0.35),
  //       borderRadius: BorderRadius.circular(10),
  //     ),
  //   );
  // }