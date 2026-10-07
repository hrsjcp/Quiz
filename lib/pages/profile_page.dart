import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quiz/pages/about_app.dart';
import 'package:quiz/pages/change_password.dart';
import 'package:quiz/pages/edit_profile.dart';
import 'package:quiz/pages/help_support.dart';
import 'package:quiz/pages/notification.dart';
import 'package:quiz/pages/premium_subscription.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_constants.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const String baseUrl = ApiConstants.baseUrl;
  // ================================================================
  // USER DATA
  // ================================================================
  bool _isLoading = true;
  bool _isLoggingOut = false;
  String _userId = '';
  String _studentName = 'Student';
  String _studentEmail = '';
  String _standard = 'Standard';
  bool _isPremium = false;
  String _memberSince = '';
  String? _profileImage;
  // Statistics are kept at zero until test_attempts is implemented.
  int _testsAttempted = 0;
  int _testsCompleted = 0;
  int _testsAbandoned = 0;
  int _totalQuestions = 0;
  int _correctAnswers = 0;
  int _incorrectAnswers = 0;
  double _accuracy = 0.0;
  final int _studyStreak = 0;
  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userCode =
          prefs.getString('user_code') ?? prefs.getString('user_id') ?? '';
      if (userCode.isEmpty) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        return;
      }
      final url = Uri.parse(
        '$baseUrl/user-info.php?user_id=${Uri.encodeQueryComponent(userCode)}',
      );
      final response = await http.get(
        url,
        headers: const {'Accept': 'application/json'},
      );
      final Map<String, dynamic> responseData =
          jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && responseData['success'] == true) {
        final user = Map<String, dynamic>.from(responseData['user'] as Map);
        final createdAt = user['created_at']?.toString() ?? '';
        String memberSince = '';
        if (createdAt.isNotEmpty) {
          final parsedDate = DateTime.tryParse(
            createdAt.replaceFirst(' ', 'T'),
          );
          if (parsedDate != null) {
            memberSince = _formatMemberSince(parsedDate);
          } else {
            memberSince = createdAt.split(' ').first;
          }
        }
        if (!mounted) return;
        setState(() {
          _userId = user['user_id']?.toString() ?? userCode;
          _studentName = user['name']?.toString() ?? 'Student';
          _studentEmail = user['email']?.toString() ?? '';
          _standard =
              user['standard']?.toString() ??
              (user['standard_id'] != null
                  ? 'Std ${user['standard_id']}'
                  : 'Standard');
          _isPremium =
              user['is_premium'] == true ||
              user['is_premium'].toString() == '1';
          _memberSince = memberSince;
          _profileImage = user['profile_image']?.toString();
          _testsAttempted =
              int.tryParse(user['total_tests']?.toString() ?? '0') ?? 0;
          _testsCompleted =
              int.tryParse(user['total_completed']?.toString() ?? '0') ?? 0;
          _testsAbandoned =
              int.tryParse(user['total_abandoned']?.toString() ?? '0') ?? 0;
          _totalQuestions =
              int.tryParse(user['total_questions']?.toString() ?? '0') ?? 0;
          _correctAnswers =
              int.tryParse(user['total_correct']?.toString() ?? '0') ?? 0;
          _incorrectAnswers =
              int.tryParse(user['total_incorrect']?.toString() ?? '0') ?? 0;
          _accuracy =
              double.tryParse(user['percentage']?.toString() ?? '0') ?? 0.0;
          _isLoading = false;
        });
      } else {
        throw Exception(
          responseData['message'] ?? 'Unable to load user information.',
        );
      }
    } catch (e) {
      debugPrint('Error loading user information: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load profile information.')),
      );
    }
  }

  String _formatMemberSince(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Future<void> _showLogoutDialog() async {
    if (_isLoggingOut) return;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101A35),
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from your account?',
            style: TextStyle(fontSize: 13, color: Color(0xFF65728A)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Color(0xFFE0445A)),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
    if (shouldLogout == true) {
      await _logout();
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      // Remove every value stored during the login process.
      await prefs.remove('is_logged_in');
      await prefs.remove('logged_in_user');
      await prefs.remove('user_id');
      await prefs.remove('user_code');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_mobile');
      await prefs.remove('standard_id');
      await prefs.remove('is_premium');
      await prefs.remove('profile_image');
      await prefs.remove('login_response');
      if (!mounted) return;
      // Return to HomePage. HomePage will reload the session and
      // change the profile icon back to the Login button.
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Logout error: $e');
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to logout. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1769E0),
                      ),
                    )
                  : SingleChildScrollView(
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
                child: _profileImage != null && _profileImage!.trim().isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          _profileImage!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 40,
                            );
                          },
                        ),
                      )
                    : const Icon(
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
                      _studentName,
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
                      _studentEmail,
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
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _standard,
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
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _isPremium ? 'Premium' : 'Normal',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _isPremium
                                  ? const Color.fromARGB(255, 255, 18, 18)
                                  : const Color(0xFF1769E0),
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
                Text(
                  _memberSince,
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
  Widget _buildPremiumLockedContent({
    required BuildContext context,
    required Widget child,
  }) {
    if (_isPremium) {
      return child;
    }
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
              child: Container(color: Colors.white.withValues(alpha: 0.20)),
            ),
          ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                _showPremiumRequiredDialog(context);
              },
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Color(0xFFEF8C00),
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showPremiumRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Color(0xFFEF8C00),
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Premium Required',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'My Statistics, My Performance and Achievements are available only for Premium users.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF65728A),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF65728A)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PremiumSubscriptionPage(),
                  ),
                );
                if (mounted) {
                  await _loadUserInfo();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1769E0),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Go Premium',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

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
          _buildPremiumLockedContent(
            context: context,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.quiz_outlined,
                        value: '$_testsAttempted',
                        label: 'Tests',
                        iconColor: const Color(0xFF1769E0),
                        backgroundColor: const Color(0xFFEAF2FF),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.check_circle_outline_rounded,
                        value: '$_testsCompleted',
                        label: 'Completed',
                        iconColor: const Color(0xFF0DAA70),
                        backgroundColor: const Color(0xFFE7FAF2),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.cancel_outlined,
                        value: '$_testsAbandoned',
                        label: 'Abandoned',
                        iconColor: const Color.fromARGB(255, 254, 124, 84),
                        backgroundColor: const Color.fromARGB(
                          255,
                          255,
                          215,
                          203,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.quiz_outlined,
                        value: '$_totalQuestions',
                        label: 'Questions',
                        iconColor: const Color(0xFF1769E0),
                        backgroundColor: const Color(0xFFEAF2FF),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.check_circle_outline_rounded,
                        value: '$_correctAnswers',
                        label: 'Correct',
                        iconColor: const Color(0xFF0DAA70),
                        backgroundColor: const Color(0xFFE7FAF2),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.cancel_outlined,
                        value: '$_incorrectAnswers',
                        label: 'Incorrect',
                        iconColor: const Color.fromARGB(255, 254, 124, 84),
                        backgroundColor: const Color.fromARGB(
                          255,
                          255,
                          215,
                          203,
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
    );
  }

  // ================================================================
  // PERFORMANCE
  // ================================================================
  Widget _buildPerformanceCard() {
    final double accuracy = _totalQuestions == 0
        ? 0
        : _correctAnswers / _totalQuestions;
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
          _buildPremiumLockedContent(
            context: context,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE7FAF2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${_accuracy.round()}%',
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
                            '$_correctAnswers correct out of $_totalQuestions questions',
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFF5DF), Color(0xFFFFFAEF)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(12)),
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
                              style: TextStyle(
                                fontSize: 9,
                                color: Color(0xFF65728A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$_studyStreak Days',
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
          _buildPremiumLockedContent(
            context: context,
            child: SizedBox(
              height: 76,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  if (_isPremium)
                    _AchievementItem(
                      icon: Icons.workspace_premium_rounded,
                      title: 'Premium',
                      subtitle: 'Member',
                      color: const Color(0xFFE0445A),
                      background: const Color(0xFFFDE8ED),
                    ),
                  if (_studyStreak >= 7)
                    _AchievementItem(
                      icon: Icons.local_fire_department_rounded,
                      title: '7 Day',
                      subtitle: 'Streak',
                      color: const Color(0xFFF39A00),
                      background: const Color(0xFFFFF4DF),
                    ),
                  if (_testsCompleted >= 1000)
                    _AchievementItem(
                      icon: Icons.quiz_rounded,
                      title: '1000',
                      subtitle: 'Tests',
                      color: const Color(0xFF1769E0),
                      background: const Color(0xFFEAF2FF),
                    )
                  else if (_testsCompleted >= 500)
                    _AchievementItem(
                      icon: Icons.quiz_rounded,
                      title: '500',
                      subtitle: 'Tests',
                      color: const Color(0xFF1769E0),
                      background: const Color(0xFFEAF2FF),
                    )
                  else if (_testsCompleted >= 100)
                    _AchievementItem(
                      icon: Icons.quiz_rounded,
                      title: '100',
                      subtitle: 'Tests',
                      color: const Color(0xFF1769E0),
                      background: const Color(0xFFEAF2FF),
                    )
                  else if (_testsCompleted >= 10)
                    _AchievementItem(
                      icon: Icons.quiz_rounded,
                      title: '10',
                      subtitle: 'Tests',
                      color: const Color(0xFF1769E0),
                      background: const Color(0xFFEAF2FF),
                    ),
                  if (_accuracy == 100)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '100%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    )
                  else if (_accuracy >= 95)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '95%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    )
                  else if (_accuracy >= 90)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '90%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    )
                  else if (_accuracy >= 85)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '85%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    )
                  else if (_accuracy >= 80)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '80%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    )
                  else if (_accuracy >= 75)
                    _AchievementItem(
                      icon: Icons.star_rounded,
                      title: '75%',
                      subtitle: 'Accuracy',
                      color: const Color(0xFF7A4FE8),
                      background: const Color(0xFFF0EAFE),
                    ),
                  if (_correctAnswers > 300)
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfilePage(),
                ),
              );
            },
          ),
          _ProfileMenuItem(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Manage your notifications',
            iconColor: const Color(0xFF7A4FE8),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsPage(),
                ),
              );
            },
          ),
          _ProfileMenuItem(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your account password',
            iconColor: const Color(0xFFE28A00),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordPage(),
                ),
              );
            },
          ),
          _ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            subtitle: 'Get help with the application',
            iconColor: const Color(0xFF0DAA70),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpSupportPage(),
                ),
              );
            },
          ),
          _ProfileMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'About Quizzy App',
            subtitle: 'Version 1.0.0',
            iconColor: const Color(0xFF65728A),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutQuizzyPage(),
                ),
              );
            },
          ),
          _ProfileMenuItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle: 'Sign out from your account',
            iconColor: const Color(0xFFE0445A),
            showDivider: false,
            onTap: _showLogoutDialog,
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
      margin: const EdgeInsets.only(right: 7),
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
