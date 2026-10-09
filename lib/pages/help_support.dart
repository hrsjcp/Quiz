import 'package:flutter/material.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  // ============================================================
  // Static FAQ Data
  // ============================================================

  final List<Map<String, dynamic>> _faqs = [
    {
      'question': 'How can I start a quiz?',
      'answer':
          'Go to the Home screen, select your preferred Standard, Subject '
          'and Chapter, then choose an available quiz to start practicing.',
    },
    {
      'question': 'How does the Daily Challenge work?',
      'answer':
          'A new Daily Challenge is available each day during the specified '
          'challenge time. You can attempt the challenge once per day.',
    },
    {
      'question': 'Can I attempt the same test multiple times?',
      'answer':
          'Yes, depending on the test configuration. Your completed attempts '
          'and results can be viewed from the Tests section.',
    },
    {
      'question': 'Where can I see my quiz results?',
      'answer':
          'After completing a quiz or test, your result will be displayed '
          'on the result screen. You can also review your previous attempts '
          'from the relevant test or quiz section.',
    },
    {
      'question': 'How do I change my password?',
      'answer':
          'Open your Profile, select Change Password and verify your User ID, '
          'Email and Mobile number. Once verified, you can create a new password.',
    },
    {
      'question': 'What are Achievements?',
      'answer':
          'Achievements reward you for reaching learning milestones such as '
          'completing quizzes and tests. Keep practicing to unlock more achievements.',
    },
    {
      'question': 'What is a learning streak?',
      'answer':
          'A learning streak represents consecutive days on which you actively '
          'use Quizzy for learning activities. Complete your daily activities '
          'regularly to maintain your streak.',
    },
    {
      'question': 'What is Quizzy Premium?',
      'answer':
          'Quizzy Premium provides access to premium learning content, quizzes '
          'and other exclusive features available to premium users.',
    },
  ];

  // ============================================================
  // Build
  // ============================================================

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
          'Help & Support',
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
            15,
            16,
            15,
            30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------
              // Header
              // --------------------------------------------------

              _buildHeader(primaryColor),

              const SizedBox(height: 16),

              // --------------------------------------------------
              // Quick Help
              // --------------------------------------------------

              _buildQuickHelpSection(primaryColor),

              const SizedBox(height: 16),

              // --------------------------------------------------
              // FAQ
              // --------------------------------------------------

              _buildFaqSection(primaryColor),

              const SizedBox(height: 16),

              // --------------------------------------------------
              // Contact Support
              // --------------------------------------------------

              _buildContactSupportSection(primaryColor),

              const SizedBox(height: 16),

              // --------------------------------------------------
              // Troubleshooting
              // --------------------------------------------------

              _buildTroubleshootingSection(primaryColor),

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
  // Header
  // ============================================================

  Widget _buildHeader(Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 20,
      ),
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
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.support_agent_rounded,
              size: 32,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'How can we help?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF202124),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Find answers to common questions or contact our support team.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Quick Help
  // ============================================================

  Widget _buildQuickHelpSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.help_outline_rounded,
            title: 'Quick Help',
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildQuickHelpItem(
                  icon: Icons.person_outline_rounded,
                  title: 'Account',
                  color: const Color(0xFF2196F3),
                  onTap: () {
                    _showInfoDialog(
                      'Account Help',
                      'For account-related issues, check your profile '
                          'information or use the Change Password option.',
                    );
                  },
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: _buildQuickHelpItem(
                  icon: Icons.quiz_outlined,
                  title: 'Quiz & Tests',
                  color: const Color(0xFF673AB7),
                  onTap: () {
                    _showInfoDialog(
                      'Quiz & Test Help',
                      'You can find quizzes and tests from the Home '
                          'screen and view your results after completing them.',
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Expanded(
                child: _buildQuickHelpItem(
                  icon: Icons.bolt_rounded,
                  title: 'Daily Challenge',
                  color: const Color(0xFFFF9800),
                  onTap: () {
                    _showInfoDialog(
                      'Daily Challenge Help',
                      'The Daily Challenge is available during its '
                          'scheduled time and can normally be attempted once per day.',
                    );
                  },
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: _buildQuickHelpItem(
                  icon: Icons.workspace_premium_outlined,
                  title: 'Premium',
                  color: const Color(0xFFE91E63),
                  onTap: () {
                    _showInfoDialog(
                      'Premium Help',
                      'Quizzy Premium provides access to premium learning '
                          'content and exclusive features.',
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Quick Help Item
  // ============================================================

  Widget _buildQuickHelpItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: color.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                size: 17,
                color: color,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF303030),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FAQ Section
  // ============================================================

  Widget _buildFaqSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.question_answer_outlined,
            title: 'Frequently Asked Questions',
          ),

          const SizedBox(height: 8),

          ..._faqs.map(
            (faq) => _buildFaqItem(
              question: faq['question'],
              answer: faq['answer'],
              primaryColor: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FAQ Item
  // ============================================================

  Widget _buildFaqItem({
    required String question,
    required String answer,
    required Color primaryColor,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        splashColor: primaryColor.withValues(alpha: 0.04),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 0,
        ),
        childrenPadding: const EdgeInsets.only(
          left: 4,
          right: 4,
          bottom: 10,
        ),

        iconColor: primaryColor,
        collapsedIconColor: Colors.grey.shade500,

        title: Text(
          question,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF303030),
          ),
        ),

        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Contact Support
  // ============================================================

  Widget _buildContactSupportSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.support_agent_rounded,
            title: 'Contact Support',
          ),

          const SizedBox(height: 10),

          Text(
            'Couldn\'t find what you were looking for? '
            'Our support team is here to help.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 13),

          _buildSupportOption(
            icon: Icons.email_outlined,
            title: 'Email Support',
            subtitle: 'Get help through email',
            color: const Color(0xFF2196F3),
            onTap: () {
              _showInfoDialog(
                'Email Support',
                'You can contact Quizzy support through our official '
                    'support email address.',
              );
            },
          ),

          const SizedBox(height: 9),

          _buildSupportOption(
            icon: Icons.bug_report_outlined,
            title: 'Report a Problem',
            subtitle: 'Tell us about an issue',
            color: const Color(0xFFE53935),
            onTap: () {
              _showInfoDialog(
                'Report a Problem',
                'Please provide details about the problem you are '
                    'experiencing so our team can investigate it.',
              );
            },
          ),

          const SizedBox(height: 9),

          _buildSupportOption(
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            subtitle: 'Share your suggestions with us',
            color: const Color(0xFF009688),
            onTap: () {
              _showInfoDialog(
                'Send Feedback',
                'We value your feedback. Let us know how we can '
                    'make Quizzy better for you.',
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Support Option
  // ============================================================

  Widget _buildSupportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Row(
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF303030),
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Troubleshooting
  // ============================================================

  Widget _buildTroubleshootingSection(Color primaryColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.build_outlined,
            title: 'Troubleshooting',
          ),

          const SizedBox(height: 12),

          _buildTroubleshootingItem(
            icon: Icons.wifi_off_rounded,
            title: 'Internet Connection',
            description:
                'Make sure your device has a stable internet connection.',
          ),

          _buildTroubleshootingItem(
            icon: Icons.refresh_rounded,
            title: 'Refresh the App',
            description:
                'Close and reopen Quizzy if content is not loading correctly.',
          ),

          _buildTroubleshootingItem(
            icon: Icons.system_update_outlined,
            title: 'Keep Quizzy Updated',
            description:
                'Use the latest version of Quizzy for the best experience.',
          ),

          _buildTroubleshootingItem(
            icon: Icons.support_agent_outlined,
            title: 'Still Having Problems?',
            description:
                'Contact our support team and provide details about the issue.',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Troubleshooting Item
  // ============================================================

  Widget _buildTroubleshootingItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: Theme.of(context).primaryColor,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  description,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.35,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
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
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: Theme.of(context).primaryColor,
        ),

        const SizedBox(width: 7),

        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202124),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Dialog
  // ============================================================

  void _showInfoDialog(
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          content: Text(
            message,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.grey.shade700,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Close',
                style: TextStyle(
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // Footer
  // ============================================================

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Text(
            'Quizzy Support',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            'We are here to make your learning experience better.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}