import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quiz/pages/notification.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_constants.dart';
import '../widgets/home_banners.dart';
import 'standards.dart';
import 'subjects.dart';
import 'newly_launched.dart';
import 'quiz_details.dart';
import 'profile_page.dart';
import 'login_page.dart';
import 'premium_subscription.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  static const String baseUrl = ApiConstants.baseUrl;
  // ================================================================
  // LOGIN SESSION
  // ================================================================
  bool _isLoggedIn = false;
  bool _isPremium = false;
  String _userName = 'Student';
  // ================================================================
  // API
  // ================================================================
  static const String standardsApiUrl = '$baseUrl/standards.php';
  static const String recentQuizzesApiUrl = '$baseUrl/recent-quizzes.php';
  // ================================================================
  // BANNER CAROUSEL
  // ================================================================
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _currentBanner = 0;
  static const int _bannerCount = 4;
  // ================================================================
  // STANDARD STATE
  // ================================================================
  List<Map<String, dynamic>> standards = [];
  bool isLoadingStandards = true;
  String? standardsError;
  // ================================================================
  // RECENT TEST DATA
  // ================================================================
  List<Map<String, dynamic>> recentTests = [];
  bool isLoadingRecentTests = true;
  String? recentTestsError;
  // ================================================================
  // INIT
  // ================================================================
  @override
  void initState() {
    super.initState();
    _loadLoginSession();
    _loadStandards();
    _loadRecentQuizzes();
    _startBannerTimer();
  }
  // ================================================================
  // LOAD LOGIN SESSION
  // ================================================================
  Future<void> _loadLoginSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool loggedIn = prefs.getBool('is_logged_in') ?? false;
      final bool isPremium = prefs.getBool('is_premium') ?? false;
      final String userName = prefs.getString('user_name') ?? 'Student';
      if (!mounted) return;
      setState(() {
        _isLoggedIn = loggedIn;
        _isPremium = isPremium;
        _userName = userName.isNotEmpty ? userName : 'Student';
      });
    } catch (e) {
      debugPrint('Error loading login session: $e');
      if (!mounted) return;
      setState(() {
        _isLoggedIn = false;
        _isPremium = false;
        _userName = 'Student';
      });
    }
  }
  // ================================================================
  // LOGIN REQUIRED
  // ================================================================
  Future<void> _requireLogin(
    BuildContext context, {
    VoidCallback? onLoggedIn,
  }) async {
    // --------------------------------------------------------------
    // Already logged in
    // --------------------------------------------------------------
    if (_isLoggedIn) {
      onLoggedIn?.call();
      return;
    }
    // --------------------------------------------------------------
    // Show login required dialog
    // --------------------------------------------------------------
    final bool? shouldLogin = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
          contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
          actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          title: const Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                color: Color(0xFF2775E8),
                size: 24,
              ),
              SizedBox(width: 9),
              Text(
                'Login Required',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF101A35),
                ),
              ),
            ],
          ),
          content: const Text(
            'Please login first to use this functionality.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Color(0xFF59657D),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF65728C),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2775E8),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
    // User selected Cancel
    if (shouldLogin != true || !mounted) {
      return;
    }
    // --------------------------------------------------------------
    // Open Login Page
    // --------------------------------------------------------------
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
    // --------------------------------------------------------------
    // Refresh session after returning
    // --------------------------------------------------------------
    await _loadLoginSession();
    // --------------------------------------------------------------
    // Continue original action if login succeeded
    // --------------------------------------------------------------
    if (_isLoggedIn) {
      onLoggedIn?.call();
    }
  }
  // ================================================================
  // START BANNER TIMER
  // ================================================================
  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!_bannerController.hasClients) return;
      int nextPage = _currentBanner + 1;
      if (nextPage >= _bannerCount) {
        nextPage = 0;
      }
      _bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOut,
      );
    });
  }
  // ================================================================
  // GET STANDARDS API
  // ================================================================
  Future<void> _loadStandards() async {
    if (!mounted) return;
    setState(() {
      isLoadingStandards = true;
      standardsError = null;
    });
    try {
      final response = await http
          .get(Uri.parse(standardsApiUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (responseData['success'] != true) {
        throw Exception(
          responseData['message']?.toString() ?? 'Unable to load standards.',
        );
      }
      final List<dynamic> data = responseData['data'] ?? [];
      final List<Map<String, dynamic>> loadedStandards = data
          .map<Map<String, dynamic>>((item) {
            return {
              'id': item['id'],
              'name': item['name'] ?? '',
              'code': item['code'] ?? '',
              'subtitle': item['subtitle'] ?? 'Standard',
              'icon': item['icon'] ?? 'school',
              'color': item['color'] ?? '#E8E5FF',
            };
          })
          .toList();
      if (!mounted) return;
      setState(() {
        standards = loadedStandards;
        isLoadingStandards = false;
      });
    } catch (e) {
      debugPrint('Error loading standards: $e');
      if (!mounted) return;
      setState(() {
        standardsError = 'Unable to load standards. Please try again.';
        isLoadingStandards = false;
      });
    }
  }
  // ================================================================
  // GET RECENT QUIZZES API
  // ================================================================
  Future<void> _loadRecentQuizzes() async {
    if (!mounted) return;
    setState(() {
      isLoadingRecentTests = true;
      recentTestsError = null;
    });
    try {
      final response = await http
          .get(Uri.parse(recentQuizzesApiUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (responseData['success'] != true) {
        throw Exception(
          responseData['message']?.toString() ??
              'Unable to load recent quizzes.',
        );
      }
      final List<dynamic> data = responseData['data'] ?? [];
      final List<Map<String, dynamic>> loadedQuizzes = data
          .map<Map<String, dynamic>>((item) {
            return {
              'id': int.tryParse(item['id'].toString()) ?? 0,
              'title': item['title']?.toString() ?? '',
              'subtitle': item['subtitle']?.toString() ?? '',
              'description': item['description']?.toString() ?? '',
              'questions': int.tryParse(item['questions'].toString()) ?? 0,
              'duration': int.tryParse(item['duration'].toString()) ?? 0,
              'difficulty': item['difficulty']?.toString() ?? '',
              'chapterId': int.tryParse(item['chapterId'].toString()) ?? 0,
              'chapterName': item['chapterName']?.toString() ?? '',
              'subjectId': int.tryParse(item['subjectId'].toString()) ?? 0,
              'subjectName': item['subjectName']?.toString() ?? '',
              'standardId': int.tryParse(item['standardId'].toString()) ?? 0,
              'standardName': item['standardName']?.toString() ?? '',
              'icon': item['icon']?.toString() ?? 'quiz_outlined',
              'createdAt': item['createdAt']?.toString() ?? '',
            };
          })
          .take(3)
          .toList();
      if (!mounted) return;
      setState(() {
        recentTests = loadedQuizzes;
        isLoadingRecentTests = false;
      });
    } catch (e) {
      debugPrint('Error loading recent quizzes: $e');
      if (!mounted) return;
      setState(() {
        recentTestsError = 'Unable to load recent tests. Please try again.';
        isLoadingRecentTests = false;
      });
    }
  }
  // ================================================================
  // BUILD
  // ================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              _loadLoginSession(),
              _loadStandards(),
              _loadRecentQuizzes(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ====================================================
                // HEADER
                // ====================================================
                _buildHeader(context),
                const SizedBox(height: 12),
                // ====================================================
                // SEARCH
                // ====================================================
                // _buildSearchBar(context),
                const SizedBox(height: 16),
                // ====================================================
                // HOME BANNER CAROUSEL
                // ====================================================
                SizedBox(
                  height: 180,
                  child: PageView(
                    controller: _bannerController,
                    onPageChanged: (index) {
                      if (!mounted) return;
                      setState(() {
                        _currentBanner = index;
                      });
                    },
                    children: [
                      // ------------------------------------------------
                      // NEWLY LAUNCHED
                      // ------------------------------------------------
                      _buildProtectedBanner(
                        context,
                        buildNewlyLaunchedBanner(context),
                      ),
                      // ------------------------------------------------
                      // PREMIUM SUBSCRIPTION
                      // ------------------------------------------------
                      _buildProtectedBanner(
                        context,
                        buildPremiumSubscriptionBanner(context),
                      ),
                      // ------------------------------------------------
                      // DAILY CHALLENGE
                      // ------------------------------------------------
                      _buildPremiumLockedBanner(
                        context,
                        buildDailyChallengeBanner(context),
                      ),
                      // ------------------------------------------------
                      // MY TESTS
                      // ------------------------------------------------
                      _buildPremiumLockedBanner(
                        context,
                        buildMyTestsBanner(context),
                      ),
                    ],
                  ),
                ),
                // ====================================================
                // CAROUSEL DOTS
                // ====================================================
                const SizedBox(height: 8),
                _buildBannerIndicators(),
                const SizedBox(height: 20),
                // ====================================================
                // STANDARDS
                // ====================================================
                _buildStandardsSection(context),
                const SizedBox(height: 22),
                // ====================================================
                // RECENT TESTS
                // ====================================================
                _buildRecentTestsSection(context),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
  // ================================================================
  // HEADER
  // ================================================================
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ----------------------------------------------------------
          // GREETING
          // ----------------------------------------------------------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $_userName!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Keep learning, keep growing',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF506080),
                  ),
                ),
              ],
            ),
          ),
          // ----------------------------------------------------------
          // NOTIFICATION
          //
          // Only visible when user is logged in.
          // ----------------------------------------------------------
          if (_isLoggedIn)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsPage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      size: 25,
                      color: Color(0xFF17213C),
                    ),
                  ),
                ),
                Positioned(
                  right: 5,
                  top: 4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF3347),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          if (_isLoggedIn) const SizedBox(width: 9),
          // ----------------------------------------------------------
          // PROFILE / LOGIN
          // ----------------------------------------------------------
          if (_isLoggedIn)
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
                // Refresh login state after returning.
                await _loadLoginSession();
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F0FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 25,
                  color: Color(0xFF2775E8),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
                // Check if login was successful.
                await _loadLoginSession();
              },
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFF2775E8),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2775E8).withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.login_rounded, size: 19, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
  // PROTECTED BANNER
  // ================================================================
  Widget _buildProtectedBanner(BuildContext context, Widget banner) {
    // --------------------------------------------------------------
    // Logged in:
    // Return original banner with all its functionality.
    // --------------------------------------------------------------
    if (_isLoggedIn) {
      return banner;
    }
    // --------------------------------------------------------------
    // Logged out:
    // Transparent overlay catches the tap before the original
    // banner's tap action can execute.
    // --------------------------------------------------------------
    return Stack(
      children: [
        banner,
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _requireLogin(context);
              },
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
  // ================================================================
  // PREMIUM LOCKED BANNER
  // ================================================================
  Widget _buildPremiumLockedBanner(BuildContext context, Widget banner) {
    // Premium users see the original banner without any lock.
    if (_isLoggedIn && _isPremium) {
      return banner;
    }
    return Stack(
      children: [
        banner,
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 2.0,
                sigmaY: 2.0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Container(
                    width: 58,
                    height: 58,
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
                      size: 31,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                // Logged-out users must log in first.
                if (!_isLoggedIn) {
                  await _requireLogin(context);
                  return;
                }
                // Logged-in free users are sent to the premium page.
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PremiumSubscriptionPage(),
                  ),
                );
                // Refresh premium status when the user comes back.
                await _loadLoginSession();
              },
            ),
          ),
        ),
      ],
    );
  }
  // ================================================================
  // BANNER INDICATORS
  // ================================================================
  Widget _buildBannerIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBannerDot(0),
        _buildBannerDot(1),
        _buildBannerDot(2),
        _buildBannerDot(3),
      ],
    );
  }
  // ================================================================
  // SINGLE BANNER DOT
  // ================================================================
  Widget _buildBannerDot(int index) {
    final bool active = _currentBanner == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: active ? 18 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF5B4BDB) : const Color(0xFFD5D8E2),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
  // ================================================================
  // SEARCH BAR
  // ================================================================
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3E8F2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            const Icon(
              Icons.search_rounded,
              size: 25,
              color: Color(0xFF65728C),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: TextField(
                textInputAction: TextInputAction.search,
                style: TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: 'Search subjects, tests, topics...',
                  hintStyle: TextStyle(
                    color: Color(0xFF68758F),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 19,
                color: Color(0xFF6C7890),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ================================================================
  // STANDARDS SECTION
  // ================================================================
  Widget _buildStandardsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----------------------------------------------------------
          // HEADER
          // ----------------------------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Standards',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF101A35),
                ),
              ),
              // ------------------------------------------------------
              // VIEW ALL
              // ------------------------------------------------------
              TextButton(
                onPressed: () {
                  _requireLogin(
                    context,
                    onLoggedIn: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StandardsPage(),
                        ),
                      );
                    },
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFF1662E8),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF1662E8),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          // ----------------------------------------------------------
          // LOADING
          // ----------------------------------------------------------
          if (isLoadingStandards)
            _buildStandardsLoading()
          // ----------------------------------------------------------
          // ERROR
          // ----------------------------------------------------------
          else if (standardsError != null)
            _buildStandardsError()
          // ----------------------------------------------------------
          // EMPTY
          // ----------------------------------------------------------
          else if (standards.isEmpty)
            _buildStandardsEmpty()
          // ----------------------------------------------------------
          // DATA
          // ----------------------------------------------------------
          else
            _buildStandardsGrid(context),
        ],
      ),
    );
  }
  // ================================================================
  // STANDARDS GRID
  // ================================================================
  Widget _buildStandardsGrid(BuildContext context) {
    final int displayCount = standards.length > 6 ? 6 : standards.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool wideScreen = constraints.maxWidth >= 650;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wideScreen ? 3 : 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 80,
          ),
          itemBuilder: (context, index) {
            final standard = standards[index];
            return _StandardHomeCard(
              standard: standard,
              onTap: () {
                _onStandardTap(context, standard);
              },
            );
          },
        );
      },
    );
  }
  // ================================================================
  // STANDARD TAP
  // ================================================================
  void _onStandardTap(BuildContext context, Map<String, dynamic> standard) {
    final int standardId = int.tryParse(standard['id'].toString()) ?? 0;
    final String standardName = standard['name']?.toString() ?? '';
    _requireLogin(
      context,
      onLoggedIn: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SubjectsPage(
              standardId: standardId,
              standardName: standardName,
            ),
          ),
        );
      },
    );
  }
  // ================================================================
  // STANDARDS LOADING
  // ================================================================
  Widget _buildStandardsLoading() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 108,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF5B4BDB),
              ),
            ),
          ),
        );
      },
    );
  }
  // ================================================================
  // STANDARDS ERROR
  // ================================================================
  Widget _buildStandardsError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EBF2)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 30,
            color: Color(0xFF7B8498),
          ),
          const SizedBox(height: 8),
          Text(
            standardsError ?? 'Unable to load standards.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF5F6980)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: _loadStandards,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BDB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ================================================================
  // STANDARDS EMPTY
  // ================================================================
  Widget _buildStandardsEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Icon(Icons.school_outlined, size: 35, color: Color(0xFF7B8498)),
          SizedBox(height: 8),
          Text(
            'No standards available.',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6980)),
          ),
        ],
      ),
    );
  }
  // ================================================================
  // RECENT TESTS
  // ================================================================
  Widget _buildRecentTestsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Tests',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF101A35),
                ),
              ),
              // ------------------------------------------------------
              // VIEW ALL
              // ------------------------------------------------------
              TextButton(
                onPressed: () {
                  _requireLogin(
                    context,
                    onLoggedIn: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NewlyLaunchedPage(),
                        ),
                      );
                    },
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFF1662E8),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF1662E8),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (isLoadingRecentTests)
            _buildRecentTestsLoading()
          else if (recentTestsError != null)
            _buildRecentTestsError()
          else if (recentTests.isEmpty)
            _buildRecentTestsEmpty()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentTests.length > 3 ? 3 : recentTests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final test = recentTests[index];
                return _RecentTestCard(
                  test: test,
                  onTap: () {
                    _requireLogin(
                      context,
                      onLoggedIn: () {
                        _openRecentTest(context, test);
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
  // ================================================================
  // OPEN RECENT QUIZ
  // ================================================================
  void _openRecentTest(BuildContext context, Map<String, dynamic> test) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizDetailsPage(
          quizId: int.tryParse(test['id'].toString()) ?? 0,
          quizTitle: test['title']?.toString() ?? '',
          description: test['description']?.toString() ?? '',
          questions: int.tryParse(test['questions'].toString()) ?? 0,
          duration: int.tryParse(test['duration'].toString()) ?? 0,
          difficulty: test['difficulty']?.toString() ?? '',
          chapterId: int.tryParse(test['chapterId'].toString()) ?? 0,
          chapterName: test['chapterName']?.toString() ?? '',
          subjectId: int.tryParse(test['subjectId'].toString()) ?? 0,
          subjectName: test['subjectName']?.toString() ?? '',
          standardId: int.tryParse(test['standardId'].toString()) ?? 0,
          standardName: test['standardName']?.toString() ?? '',
        ),
      ),
    );
  }
  // ================================================================
  // RECENT TESTS LOADING
  // ================================================================
  Widget _buildRecentTestsLoading() {
    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 2 ? 0 : 10),
          child: Container(
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE9EDF4)),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF5B4BDB),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
  // ================================================================
  // RECENT TESTS ERROR
  // ================================================================
  Widget _buildRecentTestsError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EBF2)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 30,
            color: Color(0xFF7B8498),
          ),
          const SizedBox(height: 8),
          Text(
            recentTestsError ?? 'Unable to load recent tests.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF5F6980)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: _loadRecentQuizzes,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BDB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ================================================================
  // RECENT TESTS EMPTY
  // ================================================================
  Widget _buildRecentTestsEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EBF2)),
      ),
      child: const Column(
        children: [
          Icon(Icons.quiz_outlined, size: 35, color: Color(0xFF7B8498)),
          SizedBox(height: 8),
          Text(
            'No recent tests available.',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6980)),
          ),
        ],
      ),
    );
  }
  // ================================================================
  // DISPOSE
  // ================================================================
  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }
}
// ====================================================================
// STANDARD HOME CARD
// ====================================================================
class _StandardHomeCard extends StatelessWidget {
  final Map<String, dynamic> standard;
  final VoidCallback onTap;
  const _StandardHomeCard({required this.standard, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = _parseColor(
      standard['color']?.toString(),
      const Color(0xFFE8E5FF),
    );
    final IconData icon = _getStandardIcon(standard['icon']?.toString());
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // ------------------------------------------------------
              // STANDARD ICON
              // ------------------------------------------------------
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF4B3DB8), size: 29),
              ),
              const SizedBox(width: 9),
              // ------------------------------------------------------
              // STANDARD NAME
              // ------------------------------------------------------
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      standard['name']?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111A32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      standard['subtitle']?.toString().isNotEmpty == true
                          ? standard['subtitle'].toString()
                          : 'Standard',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF53617B),
                        fontWeight: FontWeight.w500,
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
}
// ====================================================================
// STANDARD ICON PARSER
// ====================================================================
IconData _getStandardIcon(String? iconName) {
  switch (iconName?.toLowerCase()) {
    case 'looks_one':
    case 'looks_one_outlined':
      return Icons.looks_one_outlined;
    case 'looks_two':
    case 'looks_two_outlined':
      return Icons.looks_two_outlined;
    case 'looks_3':
    case 'looks_3_outlined':
      return Icons.looks_3_outlined;
    case 'looks_4':
    case 'looks_4_outlined':
      return Icons.looks_4_outlined;
    case 'looks_5':
    case 'looks_5_outlined':
      return Icons.looks_5_outlined;
    case 'looks_6':
    case 'looks_6_outlined':
      return Icons.looks_6_outlined;
    case 'school':
    case 'school_outlined':
      return Icons.school_outlined;
    case 'book':
    case 'book_outlined':
      return Icons.book_outlined;
    case 'menu_book':
    case 'menu_book_outlined':
      return Icons.menu_book_outlined;
    case 'auto_stories':
    case 'auto_stories_outlined':
      return Icons.auto_stories_outlined;
    default:
      return Icons.school_outlined;
  }
}
// ====================================================================
// COLOR PARSER
// ====================================================================
Color _parseColor(String? color, Color fallback) {
  if (color == null || color.trim().isEmpty) {
    return fallback;
  }
  try {
    String hexColor = color.trim().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    if (hexColor.length != 8) {
      return fallback;
    }
    return Color(int.parse(hexColor, radix: 16));
  } catch (e) {
    return fallback;
  }
}
// ====================================================================
// RECENT TEST DIFFICULTY BADGE
// ====================================================================
Widget _buildDifficultyBadge(dynamic difficultyValue) {
  final String difficulty = difficultyValue?.toString().trim() ?? '';
  Color backgroundColor;
  Color textColor;
  switch (difficulty.toLowerCase()) {
    case 'easy':
      backgroundColor = const Color(0xFFE8F7EE);
      textColor = const Color(0xFF159447);
      break;
    case 'medium':
      backgroundColor = const Color(0xFFFFF3D9);
      textColor = const Color(0xFFC47A00);
      break;
    case 'hard':
      backgroundColor = const Color(0xFFFFE7E9);
      textColor = const Color(0xFFD9363E);
      break;
    default:
      backgroundColor = const Color(0xFFEAF2FF);
      textColor = const Color(0xFF1767E8);
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Text(
      difficulty.isEmpty ? 'N/A' : difficulty,
      style: TextStyle(
        color: textColor,
        fontSize: 9,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
// ====================================================================
// RECENT TEST CARD
// ====================================================================
class _RecentTestCard extends StatelessWidget {
  final Map<String, dynamic> test;
  final VoidCallback onTap;
  const _RecentTestCard({required this.test, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE9EDF4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // ------------------------------------------------------
              // ICON
              // ------------------------------------------------------
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF1767E8),
                  size: 28,
                ),
              ),
              const SizedBox(width: 11),
              // ------------------------------------------------------
              // DETAILS
              // ------------------------------------------------------
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            test['title']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF10182E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildDifficultyBadge(test['difficulty']),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${test['questions']} Questions • '
                      '${test['duration']} mins',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF56647D),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: Color(0xFF718098),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
