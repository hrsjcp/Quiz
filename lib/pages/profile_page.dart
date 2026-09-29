import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // ================================================================
  // STATIC PROFILE DATA
  // ================================================================

  static const String studentName = 'Rahul Sharma';
  static const String studentEmail = 'rahul.sharma@gmail.com';
  static const String standard = 'Standard 10';
  static const String memberSince = 'January 2026';

  static const int testsCompleted = 24;
  static const int totalQuestions = 480;
  static const int correctAnswers = 372;
  static const int studyStreak = 7;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                child: Column(
                  children: [
                    _buildProfileCard(),

                    const SizedBox(height: 12),

                    _buildStatisticsCard(),

                    const SizedBox(height: 12),

                    _buildPerformanceCard(),

                    const SizedBox(height: 12),

                    _buildAchievementsCard(),

                    const SizedBox(height: 12),

                    _buildSettingsCard(),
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

  Widget _buildHeader() {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Row(
          children: [
            const SizedBox(width: 40),

            const Expanded(
              child: Center(
                child: Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),
            ),

            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {},
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 21,
                  color: Color(0xFF1769E0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // PROFILE CARD
  // ================================================================

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // ==========================================================
          // PROFILE TOP
          // ==========================================================
          Row(
            children: [
              // ------------------------------------------------------
              // AVATAR
              // ------------------------------------------------------
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1769E0), Color(0xFF5B4BDB)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1769E0).withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),

              const SizedBox(width: 12),

              // ------------------------------------------------------
              // NAME
              // ------------------------------------------------------
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF101A35),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      studentEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF65728A),
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Standard badge
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            standard,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1769E0),
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "Normal",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1769E0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          // ==========================================================
          // MEMBER INFO
          // ==========================================================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FC),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 17,
                  color: Color(0xFF65728A),
                ),

                const SizedBox(width: 7),

                const Text(
                  'Member since',
                  style: TextStyle(fontSize: 10, color: Color(0xFF65728A)),
                ),

                const Spacer(),

                const Text(
                  memberSince,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101A35),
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
  // STATISTICS
  // ================================================================

  Widget _buildStatisticsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.bar_chart_rounded,
            title: 'My Statistics',
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.quiz_outlined,
                  value: '$testsCompleted',
                  label: 'Tests',
                  iconColor: const Color(0xFF1769E0),
                  backgroundColor: const Color(0xFFEAF2FF),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.help_outline_rounded,
                  value: '$totalQuestions',
                  label: 'Questions',
                  iconColor: const Color(0xFF7A4FE8),
                  backgroundColor: const Color(0xFFF0EAFE),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.check_circle_outline_rounded,
                  value: '$correctAnswers',
                  label: 'Correct',
                  iconColor: const Color(0xFF0DAA70),
                  backgroundColor: const Color(0xFFE7FAF2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================================================================
  // PERFORMANCE
  // ================================================================

  Widget _buildPerformanceCard() {
    final double accuracy = totalQuestions == 0
        ? 0
        : correctAnswers / totalQuestions;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionTitle(
            icon: Icons.insights_outlined,
            title: 'My Performance',
          ),

          const SizedBox(height: 13),

          // ========================================================
          // ACCURACY
          // ========================================================
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7FAF2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${(accuracy * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A9662),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Overall Accuracy',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101A35),
                      ),
                    ),

                    const SizedBox(height: 6),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: accuracy,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE3E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF19B77D),
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$correctAnswers correct out of '
                      '$totalQuestions questions',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF65728A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ========================================================
          // STREAK
          // ========================================================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF5DF), Color(0xFFFFFAEF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE8B0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 19,
                    color: Color(0xFFF39A00),
                  ),
                ),

                const SizedBox(width: 9),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Study Streak',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF101A35),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Keep learning every day!',
                        style: TextStyle(fontSize: 9, color: Color(0xFF65728A)),
                      ),
                    ],
                  ),
                ),

                Text(
                  '$studyStreak Days',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE28A00),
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
  // ACHIEVEMENTS
  // ================================================================

  Widget _buildAchievementsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.emoji_events_outlined,
            title: 'Achievements',
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 76,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _AchievementItem(
                  icon: Icons.local_fire_department_rounded,
                  title: '7 Day',
                  subtitle: 'Streak',
                  color: const Color(0xFFF39A00),
                  background: const Color(0xFFFFF4DF),
                ),

                const SizedBox(width: 8),

                _AchievementItem(
                  icon: Icons.quiz_rounded,
                  title: '10+',
                  subtitle: 'Tests',
                  color: const Color(0xFF1769E0),
                  background: const Color(0xFFEAF2FF),
                ),

                const SizedBox(width: 8),

                _AchievementItem(
                  icon: Icons.star_rounded,
                  title: '75%',
                  subtitle: 'Accuracy',
                  color: const Color(0xFF7A4FE8),
                  background: const Color(0xFFF0EAFE),
                ),

                const SizedBox(width: 8),

                _AchievementItem(
                  icon: Icons.check_circle_rounded,
                  title: '300+',
                  subtitle: 'Correct',
                  color: const Color(0xFF0DAA70),
                  background: const Color(0xFFE7FAF2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SETTINGS
  // ================================================================

  Widget _buildSettingsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _ProfileMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profile',
            subtitle: 'Update your personal information',
            iconColor: const Color(0xFF1769E0),
            onTap: () {},
          ),

          _ProfileMenuItem(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Manage your notifications',
            iconColor: const Color(0xFF7A4FE8),
            onTap: () {},
          ),

          _ProfileMenuItem(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your account password',
            iconColor: const Color(0xFFE28A00),
            onTap: () {},
          ),

          _ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            subtitle: 'Get help with the application',
            iconColor: const Color(0xFF0DAA70),
            onTap: () {},
          ),

          _ProfileMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'About Quiz App',
            subtitle: 'Version 1.0.0',
            iconColor: const Color(0xFF65728A),
            onTap: () {},
          ),

          _ProfileMenuItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle: 'Sign out from your account',
            iconColor: const Color(0xFFE0445A),
            showDivider: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SECTION TITLE
  // ================================================================

  Widget _buildSectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF1769E0)),
        ),

        const SizedBox(width: 8),

        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFF101A35),
          ),
        ),
      ],
    );
  }
}

// ====================================================================
// PROFILE STAT CARD
// ====================================================================

class _ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;
  final Color backgroundColor;

  const _ProfileStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Do not use a fixed height.
      // This prevents RenderFlex bottom overflow.
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ----------------------------------------------------------
          // ICON
          // ----------------------------------------------------------
          Container(
            width: 27,
            height: 27,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: iconColor),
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
              fontSize: 13,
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
            height: 11,
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 8,
                  color: Color(0xFF65728A),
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
// ACHIEVEMENT ITEM
// ====================================================================

class _AchievementItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color background;

  const _AchievementItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),

          const SizedBox(height: 3),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),

          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8, color: Color(0xFF65728A)),
          ),
        ],
      ),
    );
  }
}

// ====================================================================
// PROFILE MENU ITEM
// ====================================================================

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final bool showDivider;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: iconColor),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF101A35),
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Color(0xFF65728A),
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFF8993A6),
                ),
              ],
            ),
          ),
        ),

        if (showDivider)
          const Padding(
            padding: EdgeInsets.only(left: 58),
            child: Divider(height: 1, thickness: 0.5, color: Color(0xFFE9EDF3)),
          ),
      ],
    );
  }
}
