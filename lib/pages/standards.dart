import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'subjects.dart';
import '../utils/app_utils.dart';
import '../utils/api_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StandardsPage extends StatefulWidget {
  const StandardsPage({super.key});

  @override
  State<StandardsPage> createState() => _StandardsPageState();
}

class _StandardsPageState extends State<StandardsPage> {
  // ================================================================
  // API
  // ================================================================

  static const String baseUrl = ApiConstants.baseUrl;

  List<Map<String, dynamic>> standards = [];

  bool isLoading = true;
  String? errorMessage;

  // ================================================================
  // SEARCH
  // ================================================================

  final TextEditingController _searchController = TextEditingController();
  static const secureStorage = FlutterSecureStorage();

  String searchQuery = '';

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    fetchStandards();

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
  // FETCH STANDARDS
  // ================================================================

  Future<void> fetchStandards() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
          errorMessage = null;
        });
      }

      final url = Uri.parse('$baseUrl/standards.php');

      debugPrint('Standards API URL: $url');

      final token = await secureStorage.read(key: 'access_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please login to continue.');
      }

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Standards API Status: ${response.statusCode}');
      debugPrint('Standards API Response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status code ${response.statusCode}');
      }

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Unable to fetch standards.',
        );
      }

      final List<dynamic> data = responseData['data'] ?? [];

      final List<Map<String, dynamic>> loadedStandards = data
          .map<Map<String, dynamic>>((item) {
            return {
              'id': item['id'],
              'name': item['name'] ?? '',
              'code': item['code'] ?? '',
              'subtitle': item['subtitle'] ?? '',
              'icon': AppUtils.getIcon(item['icon']),
              'color': AppUtils.getColor(item['color']),
              'subject_count': int.tryParse(item['subject_count']?.toString() ?? '0') ?? 0,
            };
          })
          .toList();

      if (!mounted) return;

      setState(() {
        standards = loadedStandards;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Standards API Error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load standards.\nPlease try again.';
      });
    }
  }

  // ================================================================
  // FILTERED STANDARDS
  // ================================================================

  List<Map<String, dynamic>> get filteredStandards {
    if (searchQuery.isEmpty) {
      return standards;
    }

    return standards.where((standard) {
      final String name = standard['name']?.toString().toLowerCase() ?? '';

      final String code = standard['code']?.toString().toLowerCase() ?? '';

      final String subtitle =
          standard['subtitle']?.toString().toLowerCase() ?? '';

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
            // SEARCH
            // ========================================================
            _buildSearch(),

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
          // STANDARD ICON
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
              Icons.school_rounded,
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
                  'Standards',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF101A35),
                    height: 1.1,
                  ),
                ),

                SizedBox(height: 2),

                Text(
                  'Choose your standard to continue',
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
  // SEARCH
  // ================================================================

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Padding(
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
                    hintText: 'Search standards...',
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

    if (standards.isEmpty) {
      return _buildEmptyState(message: 'No standards available.');
    }

    // --------------------------------------------------------------
    // FILTERED DATA
    // --------------------------------------------------------------

    final List<Map<String, dynamic>> visibleStandards = filteredStandards;

    if (visibleStandards.isEmpty) {
      return _buildEmptyState(message: 'No standards found.');
    }

    // --------------------------------------------------------------
    // STANDARD GRID
    // --------------------------------------------------------------

    return RefreshIndicator(
      onRefresh: fetchStandards,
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

          // Same card height as SubjectsPage
          mainAxisExtent: 145,
        ),

        itemCount: visibleStandards.length,

        itemBuilder: (context, index) {
          final standard = visibleStandards[index];

          return _StandardCard(
            standard: standard,
            onTap: () {
              final int standardId = standard['id'] is int
                  ? standard['id']
                  : int.parse(standard['id'].toString());

              final String standardName = standard['name']?.toString() ?? '';

              debugPrint('Selected Standard: $standardId');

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
        },
      ),
    );
  }

  // ================================================================
  // ERROR STATE
  // ================================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      onRefresh: fetchStandards,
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
            errorMessage ?? 'Unable to load standards.',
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
                onPressed: fetchStandards,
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
      onRefresh: fetchStandards,
      color: const Color(0xFF2166E8),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.22),

          const Icon(Icons.school_outlined, size: 45, color: Color(0xFF8993A7)),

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
// STANDARD CARD
// ====================================================================

class _StandardCard extends StatelessWidget {
  final Map<String, dynamic> standard;
  final VoidCallback onTap;

  const _StandardCard({required this.standard, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // --------------------------------------------------------------
    // STANDARD COLOR
    // --------------------------------------------------------------

    final Color backgroundColor = standard['color'] is Color
        ? standard['color'] as Color
        : const Color(0xFFEAF3FF);

    // --------------------------------------------------------------
    // STANDARD ICON
    // --------------------------------------------------------------

    final IconData icon = standard['icon'] is IconData
        ? standard['icon'] as IconData
        : Icons.school_outlined;

    // --------------------------------------------------------------
    // STANDARD NAME
    // --------------------------------------------------------------

    final String standardName = standard['name']?.toString() ?? '';

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),

        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),

          decoration: BoxDecoration(
            // --------------------------------------------------------
            // IMPORTANT:
            // Keep the color coming from API
            // --------------------------------------------------------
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
              // ======================================================
              // MAIN VERTICAL CONTENT
              // ======================================================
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
                      // ------------------------------------------------
                      // ICON
                      // ------------------------------------------------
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

                          // Same blue icon style as Subjects
                          color: const Color(0xFF1767E8),
                        ),
                      ),

                      const SizedBox(height: 5),

                      // ------------------------------------------------
                      // STANDARD NAME
                      // ------------------------------------------------
                      SizedBox(
                        height: 40,
                        width: double.infinity,

                        child: Center(
                          child: Text(
                            standardName,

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

                      // ------------------------------------------------
                      // SUBJECT COUNT
                      // ------------------------------------------------
                      SizedBox(
                        height: 16,
                        width: double.infinity,

                        child: Text(
                          'Subjects: ${standard['subject_count'] ?? 0}',

                          maxLines: 1,

                          overflow: TextOverflow.ellipsis,

                          textAlign: TextAlign.center,

                          style: TextStyle(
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
