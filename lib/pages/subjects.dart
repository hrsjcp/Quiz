import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'chapters.dart';
import '../utils/app_utils.dart';
import '../utils/api_constants.dart';

class SubjectsPage extends StatefulWidget {
  final int standardId;
  final String standardName;

  const SubjectsPage({
    super.key,
    required this.standardId,
    required this.standardName,
  });

  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  List<Map<String, dynamic>> subjects = [];

  bool isLoading = true;
  String? errorMessage;

  // ================================================================
  // SEARCH
  // ================================================================

  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';

  // ================================================================
  // CATEGORY
  // ================================================================

  int selectedCategory = 0;

  final List<String> categories = const [
    'All',
    'School',
    'Competitive',
    'Languages',
    'IT & Computer',
  ];

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    fetchSubjects();

    _searchController.addListener(() {
      setState(() {
        searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  // ================================================================
  // DISPOSE
  // ================================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ================================================================
  // FETCH SUBJECTS
  // ================================================================

  Future<void> fetchSubjects() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
          errorMessage = null;
        });
      }

      final url = Uri.parse(
        '$baseUrl/subjects.php?standard_id=${widget.standardId}',
      );

      debugPrint('Subjects API URL: $url');

      final response = await http.get(url);

      debugPrint('Subjects API Status: ${response.statusCode}');

      debugPrint('Subjects API Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Unable to fetch subjects.');
      }

      final List<dynamic> data = responseData['data'] ?? [];

      final List<Map<String, dynamic>> loadedSubjects = data
          .map<Map<String, dynamic>>((item) {
            return {
              'id': item['id'],
              'standard_id': item['standard_id'],
              'name': item['name'] ?? '',
              'code': item['code'] ?? '',
              'subtitle': item['subtitle'] ?? '',
              'icon': AppUtils.getIcon(item['icon']),
              'color': AppUtils.getColor(item['color']),
            };
          })
          .toList();

      if (!mounted) return;

      setState(() {
        subjects = loadedSubjects;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Subjects API Error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load subjects.\nPlease try again.';
      });
    }
  }

  // ================================================================
  // FILTERED SUBJECTS
  // ================================================================

  List<Map<String, dynamic>> get filteredSubjects {
    if (searchQuery.isEmpty) {
      return subjects;
    }

    return subjects.where((subject) {
      final String name = subject['name']?.toString().toLowerCase() ?? '';

      final String code = subject['code']?.toString().toLowerCase() ?? '';

      final String subtitle =
          subject['subtitle']?.toString().toLowerCase() ?? '';

      return name.contains(searchQuery) ||
          code.contains(searchQuery) ||
          subtitle.contains(searchQuery);
    }).toList();
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),

      body: SafeArea(
        child: Column(
          children: [
            // ========================================================
            // HEADER
            // ========================================================
            _buildHeader(),

            // ========================================================
            // SEARCH + CATEGORIES
            // ========================================================
            _buildSearchAndCategories(),

            // ========================================================
            // CONTENT
            // ========================================================
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ----------------------------------------------------------
          // BACK BUTTON
          // ----------------------------------------------------------
          SizedBox(
            width: 30,
            height: 30,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: Color(0xFF17213C),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ----------------------------------------------------------
          // SUBJECT ICON
          // ----------------------------------------------------------
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF2166E8),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2166E8).withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 31,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 10),

          // ----------------------------------------------------------
          // TITLE
          // ----------------------------------------------------------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Subjects',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                    height: 1.1,
                  ),
                ),

                SizedBox(height: 2),

                Text(
                  'Choose a subject to start learning',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF596985),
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
  // SEARCH + CATEGORIES
  // ================================================================

  Widget _buildSearchAndCategories() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        children: [
          // ----------------------------------------------------------
          // SEARCH
          // ----------------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDDE5F3)),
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
                    color: Color(0xFF5E6C86),
                  ),

                  const SizedBox(width: 11),

                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF18223B),
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'Search subjects...',
                        hintStyle: TextStyle(
                          color: Color(0xFF66738C),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  if (searchQuery.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        _searchController.clear();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: Color(0xFF7A859A),
                      ),
                    ),

                  const SizedBox(width: 3),
                ],
              ),
            ),
          ),

          const SizedBox(height: 13),

          // ----------------------------------------------------------
          // CATEGORY CHIPS
          // ----------------------------------------------------------
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: categories.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 9);
              },
              itemBuilder: (context, index) {
                return _CategoryChip(
                  title: categories[index],
                  selected: selectedCategory == index,
                  onTap: () {
                    setState(() {
                      selectedCategory = index;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // BODY
  // ================================================================

  Widget _buildBody() {
    // --------------------------------------------------------------
    // LOADING
    // --------------------------------------------------------------

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2166E8),
          strokeWidth: 2.5,
        ),
      );
    }

    // --------------------------------------------------------------
    // ERROR
    // --------------------------------------------------------------

    if (errorMessage != null) {
      return _buildErrorState();
    }

    // --------------------------------------------------------------
    // NO DATA
    // --------------------------------------------------------------

    if (subjects.isEmpty) {
      return _buildEmptyState(message: 'No subjects available.');
    }

    // --------------------------------------------------------------
    // FILTERED DATA
    // --------------------------------------------------------------

    final List<Map<String, dynamic>> visibleSubjects = filteredSubjects;

    if (visibleSubjects.isEmpty) {
      return _buildEmptyState(message: 'No subjects found.');
    }

    // --------------------------------------------------------------
    // SUBJECT GRID
    // --------------------------------------------------------------

    return RefreshIndicator(
      onRefresh: fetchSubjects,
      color: const Color(0xFF2166E8),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),

        padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),

        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,

          // Increased slightly because the
          // content is vertically aligned.
          mainAxisExtent: 145,
        ),

        itemCount: visibleSubjects.length,

        itemBuilder: (context, index) {
          final subject = visibleSubjects[index];

          return _SubjectCard(
            subject: subject,
            onTap: () {
              final int subjectId = subject['id'] is int
                  ? subject['id']
                  : int.parse(subject['id'].toString());

              final String subjectName = subject['name']?.toString() ?? '';

              debugPrint('Selected Subject: $subjectId');

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChaptersPage(
                    subjectId: subjectId,
                    subjectName: subjectName,
                    standardId: widget.standardId,
                    standardName: widget.standardName,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ================================================================
  // ERROR STATE
  // ================================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      onRefresh: fetchSubjects,
      color: const Color(0xFF2166E8),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.22),

          const Icon(
            Icons.cloud_off_rounded,
            size: 45,
            color: Color(0xFF8A94A8),
          ),

          const SizedBox(height: 12),

          Text(
            errorMessage ?? 'Unable to load subjects.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF626E84),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                onPressed: fetchSubjects,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Retry',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2166E8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // EMPTY STATE
  // ================================================================

  Widget _buildEmptyState({required String message}) {
    return RefreshIndicator(
      onRefresh: fetchSubjects,
      color: const Color(0xFF2166E8),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.22),

          const Icon(
            Icons.menu_book_outlined,
            size: 45,
            color: Color(0xFF8993A7),
          ),

          const SizedBox(height: 12),

          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF626E84)),
          ),
        ],
      ),
    );
  }
}

// ====================================================================
// CATEGORY CHIP
// ====================================================================

class _CategoryChip extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 19),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2166E8) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected
                  ? const Color(0xFF2166E8)
                  : const Color(0xFFDCE5F4),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF2166E8).withValues(alpha: 0.15),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF586783),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

// ====================================================================
// SUBJECT CARD
// ====================================================================

class _SubjectCard extends StatelessWidget {
  final Map<String, dynamic> subject;
  final VoidCallback onTap;

  const _SubjectCard({required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = subject['color'] is Color
        ? subject['color']
        : const Color(0xFFEAF3FF);

    final IconData icon = subject['icon'] is IconData
        ? subject['icon']
        : Icons.menu_book_outlined;

    final String subjectName = subject['name']?.toString() ?? '';

    final String subtitle = subject['subtitle']?.toString() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              // ==========================================================
              // MAIN VERTICAL CONTENT
              // ==========================================================
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 8,
                    right: 8,
                    top: 2,
                    bottom: 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // --------------------------------------------------
                      // ICON
                      // --------------------------------------------------
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 28,
                          color: const Color(0xFF1767E8),
                        ),
                      ),

                      const SizedBox(height: 5),

                      // --------------------------------------------------
                      // SUBJECT NAME
                      // --------------------------------------------------
                      SizedBox(
                        height: 40,
                        width: double.infinity,
                        child: Center(
                          child: Text(
                            subjectName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF101A35),
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 1),

                      // --------------------------------------------------
                      // SUBTITLE
                      // --------------------------------------------------
                      SizedBox(
                        height: 16,
                        width: double.infinity,
                        child: Text(
                          subtitle.isNotEmpty ? "Tests: 10" : 'View Subject',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF5D6A82),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
