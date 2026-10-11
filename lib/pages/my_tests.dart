import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/api_constants.dart';
import 'review_quiz.dart';
import 'test_result.dart';

class MyTestsPage extends StatefulWidget {
  const MyTestsPage({super.key});

  @override
  State<MyTestsPage> createState() => _MyTestsPageState();
}

class _MyTestsPageState extends State<MyTestsPage> {
  // ============================================================
  // FILTER
  // ============================================================

  String _selectedFilter = 'All';

  final TextEditingController _searchController = TextEditingController();
  static const secureStorage = FlutterSecureStorage();

  String _searchQuery = '';

  // ============================================================
  // API DATA
  // ============================================================

  List<Map<String, dynamic>> _tests = [];

  bool _isLoading = true;
  bool _isRefreshing = false;

  String? _errorMessage;

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    _loadTests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD TESTS
  // ============================================================

  Future<void> _loadTests() async {
    if (!_isRefreshing) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final String? userId = prefs.getString('user_code');

      if (userId == null || userId.trim().isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'User session not found. Please login again.';
        });

        return;
      }

      final Uri url = Uri.parse('${ApiConstants.baseUrl}/test-attempts-details.php');

      debugPrint('Get Test Attempts URL: $url');

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );

      debugPrint(
        'Get Test Attempts Response: '
        '${response.statusCode} ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      final bool success = decoded['success'] == true;

      if (!success) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to load test attempts.',
        );
      }

      final dynamic data = decoded['data'];

      if (data is! List) {
        throw Exception('Invalid test attempts data.');
      }

      final List<Map<String, dynamic>> loadedTests = [];

      for (final dynamic item in data) {
        if (item is Map) {
          loadedTests.add(Map<String, dynamic>.from(item));
        }
      }

      if (!mounted) return;

      setState(() {
        _tests = loadedTests;
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint('Error loading test attempts: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ============================================================
  // FILTERED TESTS
  // ============================================================

  List<Map<String, dynamic>> get _filteredTests {
    return _tests.where((test) {
      final String status = test['status']?.toString().toLowerCase() ?? '';

      bool matchesFilter = true;

      if (_selectedFilter == 'Completed') {
        matchesFilter = status == 'completed';
      } else if (_selectedFilter == 'Abandoned') {
        matchesFilter = status == 'abandoned';
      }

      final String title = test['quizTitle']?.toString().toLowerCase() ?? '';

      final String subject =
          test['subjectName']?.toString().toLowerCase() ?? '';

      final String chapter =
          test['chapterName']?.toString().toLowerCase() ?? '';

      final bool matchesSearch =
          _searchQuery.isEmpty ||
          title.contains(_searchQuery) ||
          subject.contains(_searchQuery) ||
          chapter.contains(_searchQuery);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  // ============================================================
  // STATISTICS
  // ============================================================

  int get _totalTests => _tests.length;

  int get _completedTests {
    return _tests
        .where(
          (test) => test['status']?.toString().toLowerCase() == 'completed',
        )
        .length;
  }

  int get _abandonedTests {
    return _tests
        .where(
          (test) => test['status']?.toString().toLowerCase() == 'abandoned',
        )
        .length;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),

      // ==========================================================
      // APP BAR
      // ==========================================================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF222222)),
        ),

        title: const Text(
          'My Tests',
          style: TextStyle(
            color: Color(0xFF222222),
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: _isLoading
                ? null
                : () async {
                    await _loadTests();
                  },
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF444444)),
          ),
        ],
      ),

      body: SafeArea(child: _buildBody()),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE91E63)),
      );
    }

    if (_errorMessage != null && _tests.isEmpty) {
      return _buildErrorState();
    }

    return RefreshIndicator(
      color: const Color(0xFFE91E63),
      onRefresh: _refreshTests,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ======================================================
          // TOP CONTENT
          // ======================================================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SUMMARY CARD
                  _buildSummaryCard(),

                  const SizedBox(height: 18),

                  // SEARCH
                  _buildSearchBox(),

                  const SizedBox(height: 16),

                  // FILTER TABS
                  _buildFilterTabs(),

                  const SizedBox(height: 18),

                  // RESULT TITLE
                  Row(
                    children: [
                      const Text(
                        'Test History',
                        style: TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        '${_filteredTests.length} Tests',
                        style: const TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // ======================================================
          // TEST LIST
          // ======================================================
          if (_filteredTests.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState())
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final Map<String, dynamic> test = _filteredTests[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildTestCard(test),
                  );
                }, childCount: _filteredTests.length),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE91E63), Color(0xFFF45B9A), Color(0xFFFF9BC1)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x30E91E63),
            blurRadius: 15,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assignment_rounded, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Text(
                'Your Test Activity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  value: _totalTests.toString(),
                  label: 'Total Tests',
                  icon: Icons.library_books_rounded,
                ),
              ),

              Expanded(
                child: _buildSummaryItem(
                  value: _completedTests.toString(),
                  label: 'Completed',
                  icon: Icons.check_circle_rounded,
                ),
              ),

              Expanded(
                child: _buildSummaryItem(
                  value: _abandonedTests.toString(),
                  label: 'Abandoned',
                  icon: Icons.cancel_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SUMMARY ITEM
  // ============================================================

  Widget _buildSummaryItem({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.90), size: 18),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SEARCH BOX
  // ============================================================

  Widget _buildSearchBox() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8EE)),
      ),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,

        decoration: InputDecoration(
          hintText: 'Search tests...',
          hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),

          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF999999),
            size: 21,
          ),

          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: Color(0xFF888888),
                  ),
                )
              : null,

          border: InputBorder.none,

          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // ============================================================
  // FILTER TABS
  // ============================================================

  Widget _buildFilterTabs() {
    return Container(
      height: 43,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDF3),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _buildFilterTab('All'),
          _buildFilterTab('Completed'),
          _buildFilterTab('Abandoned'),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String title) {
    final bool selected = _selectedFilter == title;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = title;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected
                  ? const Color(0xFFE91E63)
                  : const Color(0xFF777777),
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TEST CARD
  // ============================================================

  Widget _buildTestCard(Map<String, dynamic> test) {
    final bool completed =
        test['status']?.toString().toLowerCase() == 'completed';

    final int totalQuestions = _toInt(test['totalQuestions']);

    final int correct = _toInt(test['correct']);

    final int wrong = _toInt(test['wrong']);

    final int unanswered = _toInt(test['unanswered']);

    final int timeTakenSeconds = _toInt(test['timeTakenSeconds']);

    final int totalDurationMinutes = _toInt(test['totalDurationMinutes']);

    final double percentage = totalQuestions > 0
        ? (correct / totalQuestions) * 100
        : 0;

    final Color statusColor = completed
        ? const Color(0xFF16A36A)
        : const Color(0xFFE67E22);

    final IconData statusIcon = completed
        ? Icons.check_circle_rounded
        : Icons.pause_circle_filled_rounded;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAEAF0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======================================================
            // TITLE ROW
            // ======================================================
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subject Icon
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8F1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.assignment_rounded,
                    color: Color(0xFFE91E63),
                    size: 23,
                  ),
                ),

                const SizedBox(width: 12),

                // Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        test['quizTitle']?.toString() ?? 'Test',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        test['chapterName']?.toString() ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 12,
                            color: Color(0xFF999999),
                          ),

                          const SizedBox(width: 4),

                          Expanded(
                            child: Text(
                              test['subjectName']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF888888),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Status
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 13, color: statusColor),

                      const SizedBox(width: 4),

                      Text(
                        completed ? 'Completed' : 'Abandoned',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ======================================================
            // DIVIDER
            // ======================================================
            const Divider(height: 1, color: Color(0xFFEFEFF3)),

            const SizedBox(height: 14),

            // ======================================================
            // STATS
            // ======================================================
            Row(
              children: [
                Expanded(
                  child: _buildTestStat(
                    icon: Icons.help_outline_rounded,
                    value: '$totalQuestions',
                    label: 'Questions',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.check_circle_outline_rounded,
                    value: '$correct',
                    label: 'Correct',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.close_rounded,
                    value: '$wrong',
                    label: 'Wrong',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.remove_circle_outline_rounded,
                    value: '$unanswered',
                    label: 'Unanswered',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ======================================================
            // SECONDARY STATS
            // ======================================================
            Row(
              children: [
                Expanded(
                  child: _buildTestStat(
                    icon: Icons.star_outline_rounded,
                    value: '$correct / $totalQuestions',
                    label: 'Result',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.percent_rounded,
                    value: '${percentage.toStringAsFixed(0)}%',
                    label: 'Score',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.schedule_rounded,
                    value: '${totalDurationMinutes}m',
                    label: 'Duration',
                  ),
                ),

                Expanded(
                  child: _buildTestStat(
                    icon: Icons.timer_outlined,
                    value: _formatTime(timeTakenSeconds),
                    label: 'Time Taken',
                  ),
                ),
              ],
            ),

            // ======================================================
            // SCORE PROGRESS
            // ======================================================
            if (completed) ...[
              const SizedBox(height: 15),

              Row(
                children: [
                  const Text(
                    'Score',
                    style: TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    '$correct / $totalQuestions',
                    style: const TextStyle(
                      color: Color(0xFF333333),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (percentage / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: const Color(0xFFF1F1F4),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getScoreColor(percentage),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 15),

            // ======================================================
            // ACTION BUTTONS
            // ======================================================
            Row(
              children: [
                // View Result
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: completed
                        ? () {
                            _viewResult(test);
                          }
                        : null,
                    icon: const Icon(Icons.bar_chart_rounded, size: 17),
                    label: const Text('View Result'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE91E63),
                      disabledForegroundColor: const Color(0xFFBBBBBB),
                      side: BorderSide(
                        color: completed
                            ? const Color(0xFFF3A4C3)
                            : const Color(0xFFE5E5E5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 9),

                // Review Answers
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: completed
                        ? () {
                            _reviewTest(test);
                          }
                        : null,
                    icon: const Icon(Icons.rate_review_outlined, size: 16),
                    label: const Text('Review Answers'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE5E5E5),
                      disabledForegroundColor: const Color(0xFFAAAAAA),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TEST STAT
  // ============================================================

  Widget _buildTestStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        // Icon(icon, size: 17, color: const Color(0xFFE91E63)),
        // const SizedBox(height: 4),

        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF333333),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF999999),
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE8F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: Color(0xFFE91E63),
                size: 38,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'No Tests Found',
              style: TextStyle(
                color: Color(0xFF333333),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'You have not given any tests matching your search or filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE8E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFFE74C3C),
                size: 38,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Unable to Load Tests',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF333333),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 12,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: _loadTests,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SCORE COLOR
  // ============================================================

  Color _getScoreColor(double percentage) {
    if (percentage <= 33) {
      return const Color(0xFFE53935); // Red
    } else if (percentage <= 49) {
      return const Color(0xFFF9A825); // Yellow
    } else if (percentage <= 69) {
      return const Color(0xFF8BC34A); // Light green
    } else if (percentage <= 89) {
      return const Color(0xFF2EAD65); // Medium green
    } else {
      return const Color(0xFF087443); // Dark green
    }
  }

  // ============================================================
  // TIME FORMAT
  // ============================================================

  String _formatTime(int seconds) {
    if (seconds <= 0) {
      return '0s';
    }

    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;

    if (minutes == 0) {
      return '${remainingSeconds}s';
    }

    return '${minutes}m ${remainingSeconds}s';
  }

  // ============================================================
  // INTEGER PARSER
  // ============================================================

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }

  // ============================================================
  // VIEW RESULT
  // ============================================================

  void _viewResult(Map<String, dynamic> test) {
    final int totalQuestions = _toInt(test['totalQuestions']);

    final int correct = _toInt(test['correct']);

    final int wrong = _toInt(test['wrong']);

    final int unanswered = _toInt(test['unanswered']);

    final int timeTakenSeconds = _toInt(test['timeTakenSeconds']);

    final int totalDurationMinutes = _toInt(test['totalDurationMinutes']);

    final int totalDurationSeconds = totalDurationMinutes * 60;

    final String attemptId = test['attemptId']?.toString() ?? '';

    final int quizId = _toInt(test['quizId']);

    final String quizTitle = test['quizTitle']?.toString() ?? '';

    final int chapterId = _toInt(test['chapterId']);

    final String chapterName = test['chapterName']?.toString() ?? '';

    final String subjectName = test['subjectName']?.toString() ?? '';

    if (attemptId.isEmpty) {
      _showErrorSnackBar('Attempt ID is missing.');
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TestResultPage(
          attemptId: attemptId,

          quizId: quizId,

          quizTitle: quizTitle,

          chapterId: chapterId,

          chapterName: chapterName,

          subjectName: subjectName,

          totalQuestions: totalQuestions,

          correct: correct,

          wrong: wrong,

          unanswered: unanswered,

          timeTakenSeconds: timeTakenSeconds.clamp(0, totalDurationSeconds),

          totalDurationMinutes: totalDurationMinutes,
        ),
      ),
    );
  }

  // ============================================================
  // REVIEW TEST
  // ============================================================

  void _reviewTest(Map<String, dynamic> test) {
    final String attemptId = test['attemptId']?.toString() ?? '';

    if (attemptId.isEmpty) {
      _showErrorSnackBar('Attempt ID is missing.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewTestPage(attemptId: attemptId),
      ),
    );
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshTests() async {
    setState(() {
      _isRefreshing = true;
    });

    await _loadTests();
  }

  // ============================================================
  // ERROR SNACKBAR
  // ============================================================

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
