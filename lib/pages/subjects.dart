import 'package:flutter/material.dart';
import 'chapters.dart';

class SubjectsPage extends StatelessWidget {
  final int standardId;
  final String standardName;

  const SubjectsPage({
    super.key,
    required this.standardId,
    required this.standardName,
  });

  // ============================================================
  // STATIC SUBJECT DATA
  // Later this will come from API/database using standardId.
  // ============================================================

  static const Map<int, List<Map<String, dynamic>>> subjectsByStandard = {
    // ----------------------------------------------------------
    // Standard 1
    // ----------------------------------------------------------
    1: [
      {
        'id': 101,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 102,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 103,
        'name': 'Environmental Studies',
        'icon': Icons.eco_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 104,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
    ],

    // ----------------------------------------------------------
    // Standard 2
    // ----------------------------------------------------------
    2: [
      {
        'id': 201,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 202,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 203,
        'name': 'Environmental Studies',
        'icon': Icons.eco_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 204,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
    ],

    // ----------------------------------------------------------
    // Standard 3
    // ----------------------------------------------------------
    3: [
      {
        'id': 301,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 302,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 303,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 304,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 305,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
    ],

    // ----------------------------------------------------------
    // Standard 4
    // ----------------------------------------------------------
    4: [
      {
        'id': 401,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 402,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 403,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 404,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 405,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
    ],

    // ----------------------------------------------------------
    // Standard 5
    // ----------------------------------------------------------
    5: [
      {
        'id': 501,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 502,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 503,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 504,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 505,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
    ],

    // ----------------------------------------------------------
    // Standard 6
    // ----------------------------------------------------------
    6: [
      {
        'id': 601,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 602,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 603,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 604,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 605,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 606,
        'name': 'Hindi',
        'icon': Icons.translate_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 7
    // ----------------------------------------------------------
    7: [
      {
        'id': 701,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 702,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 703,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 704,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 705,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 706,
        'name': 'Hindi',
        'icon': Icons.translate_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 8
    // ----------------------------------------------------------
    8: [
      {
        'id': 801,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 802,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 803,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 804,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 805,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 806,
        'name': 'Hindi',
        'icon': Icons.translate_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 9
    // ----------------------------------------------------------
    9: [
      {
        'id': 901,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 902,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 903,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 904,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 905,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 906,
        'name': 'Hindi',
        'icon': Icons.translate_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 10
    // ----------------------------------------------------------
    10: [
      {
        'id': 1001,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 1002,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 1003,
        'name': 'Science',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 1004,
        'name': 'Social Science',
        'icon': Icons.public_outlined,
        'color': Color(0xFFFFF8E1),
      },
      {
        'id': 1005,
        'name': 'Gujarati',
        'icon': Icons.language,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 1006,
        'name': 'Hindi',
        'icon': Icons.translate_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 11
    // ----------------------------------------------------------
    11: [
      {
        'id': 1101,
        'name': 'Physics',
        'icon': Icons.bolt_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 1102,
        'name': 'Chemistry',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 1103,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 1104,
        'name': 'Biology',
        'icon': Icons.biotech_outlined,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 1105,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],

    // ----------------------------------------------------------
    // Standard 12
    // ----------------------------------------------------------
    12: [
      {
        'id': 1201,
        'name': 'Physics',
        'icon': Icons.bolt_outlined,
        'color': Color(0xFFE3F2FD),
      },
      {
        'id': 1202,
        'name': 'Chemistry',
        'icon': Icons.science_outlined,
        'color': Color(0xFFE8F5E9),
      },
      {
        'id': 1203,
        'name': 'Mathematics',
        'icon': Icons.calculate_outlined,
        'color': Color(0xFFE8E5FF),
      },
      {
        'id': 1204,
        'name': 'Biology',
        'icon': Icons.biotech_outlined,
        'color': Color(0xFFFFF3E0),
      },
      {
        'id': 1205,
        'name': 'English',
        'icon': Icons.menu_book_outlined,
        'color': Color(0xFFFCE4EC),
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    // Get subjects according to selected standard.
    final subjects = subjectsByStandard[standardId] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Text(
          standardName,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: subjects.isEmpty
            ? const Center(
                child: Text(
                  'No subjects available.',
                  style: TextStyle(fontSize: 15, color: Colors.grey),
                ),
              )
            : GridView.builder(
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
                      final subjectId = subject['id'];
                      final subjectName = subject['name'];

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChaptersPage(
                            subjectId: subjectId,
                            subjectName: subjectName,
                            standardId: standardId,
                            standardName: standardName,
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

            // Give the subject name a fixed area.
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
