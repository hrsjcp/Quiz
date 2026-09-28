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
  // ============================================================
  // API URL
  // ============================================================

  static const String baseUrl = ApiConstants.baseUrl;

  List<Map<String, dynamic>> subjects = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchSubjects();
  }

  // ============================================================
  // FETCH SUBJECTS
  // ============================================================

  Future<void> fetchSubjects() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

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

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Text(
          widget.standardName,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: _buildBody(),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    // ----------------------------------------------------------
    // Loading
    // ----------------------------------------------------------

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5B4BDB)),
      );
    }

    // ----------------------------------------------------------
    // Error
    // ----------------------------------------------------------

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.redAccent,
              ),

              const SizedBox(height: 16),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: fetchSubjects,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // No subjects
    // ----------------------------------------------------------

    if (subjects.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchSubjects,
        color: const Color(0xFF5B4BDB),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Center(
              child: Text(
                'No subjects available.',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // Subjects
    // ----------------------------------------------------------

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: fetchSubjects,
        color: const Color(0xFF5B4BDB),

        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,

            // Fixed height for every subject card.
            mainAxisExtent: 180,
          ),

          itemCount: subjects.length,

          itemBuilder: (context, index) {
            final subject = subjects[index];

            return _SubjectCard(
              subject: subject,

              onTap: () {
                final int subjectId = subject['id'] as int;

                final String subjectName = subject['name'] as String;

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
      ),
    );
  }
}

// ============================================================
// SUBJECT CARD
// ============================================================

class _SubjectCard extends StatelessWidget {
  final Map<String, dynamic> subject;
  final VoidCallback onTap;

  const _SubjectCard({required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            // --------------------------------------------------
            // Icon
            // --------------------------------------------------
            Container(
              width: 56,
              height: 56,

              decoration: BoxDecoration(
                color: subject['color'],
                shape: BoxShape.circle,
              ),

              child: Icon(
                subject['icon'],
                size: 28,
                color: const Color(0xFF4B3DB8),
              ),
            ),

            const SizedBox(height: 9),

            // --------------------------------------------------
            // Subject Name
            // --------------------------------------------------
            SizedBox(
              height: 40,

              child: Center(
                child: Text(
                  subject['name'],

                  textAlign: TextAlign.center,

                  maxLines: 2,

                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
