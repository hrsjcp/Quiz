import 'package:flutter/material.dart';

class AboutQuizzyPage extends StatelessWidget {
  const AboutQuizzyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      // ==========================================================
      // App Bar
      // ==========================================================

      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,

        title: const Text(
          'About Quizzy',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ==========================================================
      // Body
      // ==========================================================

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            20,
            16,
            30,
          ),
          child: Column(
            children: [
              // --------------------------------------------------
              // App Header
              // --------------------------------------------------

              _buildAppHeader(primaryColor),

              const SizedBox(height: 20),

              // --------------------------------------------------
              // About Quizzy
              // --------------------------------------------------

              _buildAboutSection(primaryColor),

              const SizedBox(height: 14),

              // --------------------------------------------------
              // Features
              // --------------------------------------------------

              _buildFeaturesSection(primaryColor),

              const SizedBox(height: 14),

              // --------------------------------------------------
              // Why Quizzy
              // --------------------------------------------------

              _buildWhyQuizzySection(primaryColor),

              const SizedBox(height: 14),

              // --------------------------------------------------
              // Version
              // --------------------------------------------------

              _buildVersionSection(),

              const SizedBox(height: 20),

              // --------------------------------------------------
              // Footer
              // --------------------------------------------------

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // App Header
  // ============================================================

  Widget _buildAppHeader(Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // ------------------------------------------------------
          // App Logo
          // ------------------------------------------------------

          Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(22),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/app_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Icon(
                    Icons.school_rounded,
                    size: 48,
                    color: primaryColor,
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------------
          // App Name
          // ------------------------------------------------------

          const Text(
            'Quizzy',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF202124),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'Learn • Practice • Challenge • Achieve',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // About Section
  // ============================================================

  Widget _buildAboutSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.info_outline_rounded,
            title: 'About Quizzy',
            color: primaryColor,
          ),

          const SizedBox(height: 12),

          Text(
            'Quizzy is a learning and quiz platform designed to help '
            'students learn, practice and test their knowledge in an '
            'interactive way.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.55,
              color: Colors.grey.shade700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'With quizzes, tests, daily challenges, performance '
            'tracking and achievements, Quizzy makes learning more '
            'engaging and helps students stay motivated throughout '
            'their learning journey.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.55,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Features Section
  // ============================================================

  Widget _buildFeaturesSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.auto_awesome_rounded,
            title: 'Quizzy Features',
            color: primaryColor,
          ),

          const SizedBox(height: 14),

          _buildFeatureItem(
            icon: Icons.school_outlined,
            title: 'Standards & Subjects',
            description:
                'Explore learning content based on standards, subjects and chapters.',
            color: const Color(0xFF2196F3),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.quiz_outlined,
            title: 'Interactive Quizzes',
            description:
                'Practice with multiple-choice quizzes and test your knowledge.',
            color: const Color(0xFF673AB7),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.assignment_outlined,
            title: 'Tests & Assessments',
            description:
                'Attempt tests, view results and review your performance.',
            color: const Color(0xFF009688),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.bolt_rounded,
            title: 'Daily Challenge',
            description:
                'Take a daily challenge and build a consistent learning habit.',
            color: const Color(0xFFFF9800),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.bar_chart_rounded,
            title: 'Performance Tracking',
            description:
                'Track your scores, completed tests and learning progress.',
            color: const Color(0xFF4CAF50),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.emoji_events_outlined,
            title: 'Achievements',
            description:
                'Unlock achievements as you complete quizzes and tests.',
            color: const Color(0xFFFFB300),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.local_fire_department_outlined,
            title: 'Learning Streaks',
            description:
                'Stay consistent and keep your learning streak alive.',
            color: const Color(0xFFFF5722),
          ),

          _buildDivider(),

          _buildFeatureItem(
            icon: Icons.workspace_premium_outlined,
            title: 'Premium Learning',
            description:
                'Access premium quizzes and exclusive learning content.',
            color: const Color(0xFFE91E63),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Why Quizzy
  // ============================================================

  Widget _buildWhyQuizzySection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.favorite_border_rounded,
            title: 'Why Quizzy?',
            color: primaryColor,
          ),

          const SizedBox(height: 12),

          _buildBullet(
            'Learn at your own pace.',
            primaryColor,
          ),

          _buildBullet(
            'Practice regularly with quizzes and tests.',
            primaryColor,
          ),

          _buildBullet(
            'Challenge yourself with daily challenges.',
            primaryColor,
          ),

          _buildBullet(
            'Understand your performance through results.',
            primaryColor,
          ),

          _buildBullet(
            'Stay motivated with achievements and streaks.',
            primaryColor,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Version Section
  // ============================================================

  Widget _buildVersionSection() {
    return _buildCard(
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.apps_rounded,
            title: 'App Name',
            value: 'Quizzy',
          ),

          _buildDivider(),

          _buildInfoRow(
            icon: Icons.info_outline_rounded,
            title: 'Version',
            value: '1.0.0',
          ),

          _buildDivider(),

          _buildInfoRow(
            icon: Icons.code_rounded,
            title: 'Build',
            value: '1',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Footer
  // ============================================================

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'Made with ❤️ for better learning',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '© ${DateTime.now().year} Quizzy. All rights reserved.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Common Card
  // ============================================================

  Widget _buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // ============================================================
  // Section Title
  // ============================================================

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: color,
        ),

        const SizedBox(width: 8),

        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202124),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Feature Item
  // ============================================================

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 19,
            color: color,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF202124),
                ),
              ),

              const SizedBox(height: 3),

              Text(
                description,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.35,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Bullet
  // ============================================================

  Widget _buildBullet(
    String text,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(
              top: 5,
              right: 9,
            ),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Info Row
  // ============================================================

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: Colors.grey.shade600,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202124),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Divider
  // ============================================================

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 11,
      ),
      child: Divider(
        height: 1,
        thickness: 0.6,
        color: Colors.grey.shade200,
      ),
    );
  }
}