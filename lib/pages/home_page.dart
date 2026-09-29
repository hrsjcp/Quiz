import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/api_constants.dart';

import 'standards.dart';
import 'subjects.dart';
import 'newly_launched.dart';
import 'quiz_details.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String baseUrl = ApiConstants.baseUrl;
  // ================================================================
  // API
  // ================================================================

  static const String standardsApiUrl = '$baseUrl/standards.php';

  // ================================================================
  // STANDARD STATE
  // ================================================================

  List<Map<String, dynamic>> standards = [];

  bool isLoadingStandards = true;
  String? standardsError;

  // ================================================================
  // RECENT TEST DATA
  // ================================================================

  final List<Map<String, dynamic>> recentTests = const [
    {
      'id': 101,
      'title': 'Algebra Basics',
      'questions': 20,
      'duration': 30,
      'isNew': true,
      'description': 'Test your basic Algebra knowledge.',
      'difficulty': 'Easy',
      'chapterId': 10201,
      'chapterName': 'Algebra',
      'subjectId': 102,
      'subjectName': 'Mathematics',
      'standardId': 1,
      'standardName': 'Std 1',
    },
    {
      'id': 102,
      'title': 'Number System',
      'questions': 25,
      'duration': 30,
      'isNew': false,
      'description': 'Practice important concepts of Number System.',
      'difficulty': 'Medium',
      'chapterId': 10202,
      'chapterName': 'Number System',
      'subjectId': 102,
      'subjectName': 'Mathematics',
      'standardId': 1,
      'standardName': 'Std 1',
    },
    {
      'id': 103,
      'title': 'Geometry',
      'questions': 25,
      'duration': 30,
      'isNew': false,
      'description': 'Test your Geometry knowledge.',
      'difficulty': 'Medium',
      'chapterId': 10203,
      'chapterName': 'Geometry',
      'subjectId': 102,
      'subjectName': 'Mathematics',
      'standardId': 1,
      'standardName': 'Std 1',
    },
    {
      'id': 104,
      'title': 'Science Basics',
      'questions': 20,
      'duration': 25,
      'isNew': true,
      'description': 'Test your basic Science knowledge.',
      'difficulty': 'Easy',
      'chapterId': 10301,
      'chapterName': 'Living Things',
      'subjectId': 103,
      'subjectName': 'Science',
      'standardId': 1,
      'standardName': 'Std 1',
    },
  ];

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _loadStandards();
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
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStandards,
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
                _buildSearchBar(context),

                const SizedBox(height: 16),

                // ====================================================
                // NEWLY LAUNCHED
                // ====================================================
                _buildNewlyLaunchedBanner(context),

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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Hello, Student!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 3),
                Text(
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
          // ----------------------------------------------------------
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
                    // Notification functionality later.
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

          const SizedBox(width: 9),

          // ----------------------------------------------------------
          // PROFILE
          // ----------------------------------------------------------
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F0FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 32,
                color: Color(0xFF2775E8),
              ),
            ),
          ),
        ],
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
  // NEWLY LAUNCHED BANNER
  // ================================================================

  Widget _buildNewlyLaunchedBanner(BuildContext context) {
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
                top: 17,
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
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),

                    const SizedBox(height: 2),

                    const Text(
                      'Quizzes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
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
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _bannerDot(active: true),
                    _bannerDot(active: false),
                    _bannerDot(active: false),
                    _bannerDot(active: false),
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
  // BANNER DOT
  // ================================================================

  Widget _bannerDot({required bool active}) {
    return Container(
      width: active ? 15 : 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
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

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StandardsPage(),
                    ),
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

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SubjectsPage(standardId: standardId, standardName: standardName),
      ),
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

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NewlyLaunchedPage(),
                    ),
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

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 10);
            },
            itemBuilder: (context, index) {
              final test = recentTests[index];

              return _RecentTestCard(
                test: test,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizDetailsPage(
                        quizId: test['id'],
                        quizTitle: test['title'],
                        description: test['description'],
                        questions: test['questions'],
                        duration: test['duration'],
                        difficulty: test['difficulty'],
                        chapterId: test['chapterId'],
                        chapterName: test['chapterName'],
                        subjectId: test['subjectId'],
                        subjectName: test['subjectName'],
                        standardId: test['standardId'],
                        standardName: test['standardName'],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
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
                            test['title'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF10182E),
                            ),
                          ),
                        ),

                        if (test['isNew'] == true) ...[
                          const SizedBox(width: 6),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3042),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Text(
                              'New',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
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
