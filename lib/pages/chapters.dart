import 'package:flutter/material.dart';
import 'quizzes.dart';

class ChaptersPage extends StatelessWidget {
  final int subjectId;
  final String subjectName;
  final int standardId;
  final String standardName;

  const ChaptersPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
    required this.standardId,
    required this.standardName,
  });

  // ============================================================
  // STATIC CHAPTER DATA
  //
  // Key = subjectId
  //
  // Later this will come from API/database using subjectId.
  // ============================================================

  static const Map<int, List<Map<String, dynamic>>> chaptersBySubject = {
    // ==========================================================
    // STD 1 - ENGLISH
    // ==========================================================
    101: [
      {'id': 10101, 'chapterNo': 1, 'name': 'A Happy Day'},
      {'id': 10102, 'chapterNo': 2, 'name': 'My Family'},
      {'id': 10103, 'chapterNo': 3, 'name': 'My School'},
      {'id': 10104, 'chapterNo': 4, 'name': 'Good Habits'},
      {'id': 10105, 'chapterNo': 5, 'name': 'Fun with Friends'},
    ],

    // ==========================================================
    // STD 1 - MATHEMATICS
    // ==========================================================
    102: [
      {'id': 10201, 'chapterNo': 1, 'name': 'Numbers'},
      {'id': 10202, 'chapterNo': 2, 'name': 'Addition'},
      {'id': 10203, 'chapterNo': 3, 'name': 'Subtraction'},
      {'id': 10204, 'chapterNo': 4, 'name': 'Shapes and Patterns'},
      {'id': 10205, 'chapterNo': 5, 'name': 'Measurement'},
    ],

    // ==========================================================
    // STD 1 - ENVIRONMENTAL STUDIES
    // ==========================================================
    103: [
      {'id': 10301, 'chapterNo': 1, 'name': 'My Family'},
      {'id': 10302, 'chapterNo': 2, 'name': 'My Body'},
      {'id': 10303, 'chapterNo': 3, 'name': 'Plants Around Us'},
      {'id': 10304, 'chapterNo': 4, 'name': 'Animals Around Us'},
      {'id': 10305, 'chapterNo': 5, 'name': 'Our Home'},
    ],

    // ==========================================================
    // STD 1 - GUJARATI
    // ==========================================================
    104: [
      {'id': 10401, 'chapterNo': 1, 'name': 'સ્વર અને વ્યંજન'},
      {'id': 10402, 'chapterNo': 2, 'name': 'મારા મિત્રો'},
      {'id': 10403, 'chapterNo': 3, 'name': 'મારી શાળા'},
      {'id': 10404, 'chapterNo': 4, 'name': 'સારો દિવસ'},
    ],

    // ==========================================================
    // STD 2 - ENGLISH
    // ==========================================================
    201: [
      {'id': 20101, 'chapterNo': 1, 'name': 'My Family'},
      {'id': 20102, 'chapterNo': 2, 'name': 'A Visit to the Park'},
      {'id': 20103, 'chapterNo': 3, 'name': 'The Little Bird'},
      {'id': 20104, 'chapterNo': 4, 'name': 'My Best Friend'},
    ],

    // ==========================================================
    // STD 2 - MATHEMATICS
    // ==========================================================
    202: [
      {'id': 20201, 'chapterNo': 1, 'name': 'Numbers up to 100'},
      {'id': 20202, 'chapterNo': 2, 'name': 'Addition and Subtraction'},
      {'id': 20203, 'chapterNo': 3, 'name': 'Multiplication'},
      {'id': 20204, 'chapterNo': 4, 'name': 'Division'},
      {'id': 20205, 'chapterNo': 5, 'name': 'Shapes'},
    ],

    // ==========================================================
    // STD 3 - ENGLISH
    // ==========================================================
    301: [
      {'id': 30101, 'chapterNo': 1, 'name': 'The Magic Garden'},
      {'id': 30102, 'chapterNo': 2, 'name': 'Birds and Animals'},
      {'id': 30103, 'chapterNo': 3, 'name': 'A Visit to the Zoo'},
      {'id': 30104, 'chapterNo': 4, 'name': 'The Clever Fox'},
    ],

    // ==========================================================
    // STD 3 - MATHEMATICS
    // ==========================================================
    302: [
      {'id': 30201, 'chapterNo': 1, 'name': 'Numbers'},
      {'id': 30202, 'chapterNo': 2, 'name': 'Addition and Subtraction'},
      {'id': 30203, 'chapterNo': 3, 'name': 'Multiplication'},
      {'id': 30204, 'chapterNo': 4, 'name': 'Division'},
      {'id': 30205, 'chapterNo': 5, 'name': 'Fractions'},
    ],

    // ==========================================================
    // STD 3 - SCIENCE
    // ==========================================================
    303: [
      {'id': 30301, 'chapterNo': 1, 'name': 'Living and Non-Living Things'},
      {'id': 30302, 'chapterNo': 2, 'name': 'Plants'},
      {'id': 30303, 'chapterNo': 3, 'name': 'Animals'},
      {'id': 30304, 'chapterNo': 4, 'name': 'Our Environment'},
    ],

    // ==========================================================
    // STD 3 - SOCIAL SCIENCE
    // ==========================================================
    304: [
      {'id': 30401, 'chapterNo': 1, 'name': 'Our Neighbourhood'},
      {'id': 30402, 'chapterNo': 2, 'name': 'Our Community'},
      {'id': 30403, 'chapterNo': 3, 'name': 'India'},
      {'id': 30404, 'chapterNo': 4, 'name': 'Our Festivals'},
    ],

    // ==========================================================
    // STD 3 - GUJARATI
    // ==========================================================
    305: [
      {'id': 30501, 'chapterNo': 1, 'name': 'મારો પરિવાર'},
      {'id': 30502, 'chapterNo': 2, 'name': 'મારી શાળા'},
      {'id': 30503, 'chapterNo': 3, 'name': 'પ્રકૃતિ'},
      {'id': 30504, 'chapterNo': 4, 'name': 'મારા મિત્રો'},
    ],

    // ==========================================================
    // STD 10 - ENGLISH
    // ==========================================================
    1001: [
      {'id': 100101, 'chapterNo': 1, 'name': 'Reading and Comprehension'},
      {'id': 100102, 'chapterNo': 2, 'name': 'Grammar'},
      {'id': 100103, 'chapterNo': 3, 'name': 'Writing Skills'},
      {'id': 100104, 'chapterNo': 4, 'name': 'Literature'},
    ],

    // ==========================================================
    // STD 10 - MATHEMATICS
    // ==========================================================
    1002: [
      {'id': 100201, 'chapterNo': 1, 'name': 'Real Numbers'},
      {'id': 100202, 'chapterNo': 2, 'name': 'Polynomials'},
      {'id': 100203, 'chapterNo': 3, 'name': 'Pair of Linear Equations'},
      {'id': 100204, 'chapterNo': 4, 'name': 'Quadratic Equations'},
      {'id': 100205, 'chapterNo': 5, 'name': 'Arithmetic Progressions'},
    ],

    // ==========================================================
    // STD 10 - SCIENCE
    // ==========================================================
    1003: [
      {
        'id': 100301,
        'chapterNo': 1,
        'name': 'Chemical Reactions and Equations',
      },
      {'id': 100302, 'chapterNo': 2, 'name': 'Acids, Bases and Salts'},
      {'id': 100303, 'chapterNo': 3, 'name': 'Metals and Non-Metals'},
      {'id': 100304, 'chapterNo': 4, 'name': 'Life Processes'},
      {'id': 100305, 'chapterNo': 5, 'name': 'Light'},
    ],

    // ==========================================================
    // STD 10 - SOCIAL SCIENCE
    // ==========================================================
    1004: [
      {'id': 100401, 'chapterNo': 1, 'name': 'Resources and Development'},
      {'id': 100402, 'chapterNo': 2, 'name': 'Forest and Wildlife'},
      {'id': 100403, 'chapterNo': 3, 'name': 'Power Sharing'},
      {'id': 100404, 'chapterNo': 4, 'name': 'Development'},
    ],

    // ==========================================================
    // STD 11 - PHYSICS
    // ==========================================================
    1101: [
      {'id': 110101, 'chapterNo': 1, 'name': 'Physical World'},
      {'id': 110102, 'chapterNo': 2, 'name': 'Units and Measurements'},
      {'id': 110103, 'chapterNo': 3, 'name': 'Motion in a Straight Line'},
      {'id': 110104, 'chapterNo': 4, 'name': 'Motion in a Plane'},
    ],

    // ==========================================================
    // STD 11 - CHEMISTRY
    // ==========================================================
    1102: [
      {'id': 110201, 'chapterNo': 1, 'name': 'Basic Concepts of Chemistry'},
      {'id': 110202, 'chapterNo': 2, 'name': 'Structure of Atom'},
      {'id': 110203, 'chapterNo': 3, 'name': 'Classification of Elements'},
      {'id': 110204, 'chapterNo': 4, 'name': 'Chemical Bonding'},
    ],

    // ==========================================================
    // STD 11 - MATHEMATICS
    // ==========================================================
    1103: [
      {'id': 110301, 'chapterNo': 1, 'name': 'Sets'},
      {'id': 110302, 'chapterNo': 2, 'name': 'Relations and Functions'},
      {'id': 110303, 'chapterNo': 3, 'name': 'Trigonometric Functions'},
      {'id': 110304, 'chapterNo': 4, 'name': 'Complex Numbers'},
    ],

    // ==========================================================
    // STD 11 - BIOLOGY
    // ==========================================================
    1104: [
      {'id': 110401, 'chapterNo': 1, 'name': 'The Living World'},
      {'id': 110402, 'chapterNo': 2, 'name': 'Biological Classification'},
      {'id': 110403, 'chapterNo': 3, 'name': 'Plant Kingdom'},
      {'id': 110404, 'chapterNo': 4, 'name': 'Animal Kingdom'},
    ],

    // ==========================================================
    // STD 12 - PHYSICS
    // ==========================================================
    1201: [
      {'id': 120101, 'chapterNo': 1, 'name': 'Electric Charges and Fields'},
      {'id': 120102, 'chapterNo': 2, 'name': 'Electrostatic Potential'},
      {'id': 120103, 'chapterNo': 3, 'name': 'Current Electricity'},
      {'id': 120104, 'chapterNo': 4, 'name': 'Moving Charges and Magnetism'},
    ],

    // ==========================================================
    // STD 12 - CHEMISTRY
    // ==========================================================
    1202: [
      {'id': 120201, 'chapterNo': 1, 'name': 'Solutions'},
      {'id': 120202, 'chapterNo': 2, 'name': 'Electrochemistry'},
      {'id': 120203, 'chapterNo': 3, 'name': 'Chemical Kinetics'},
      {'id': 120204, 'chapterNo': 4, 'name': 'Surface Chemistry'},
    ],

    // ==========================================================
    // STD 12 - MATHEMATICS
    // ==========================================================
    1203: [
      {'id': 120301, 'chapterNo': 1, 'name': 'Relations and Functions'},
      {'id': 120302, 'chapterNo': 2, 'name': 'Inverse Trigonometric Functions'},
      {'id': 120303, 'chapterNo': 3, 'name': 'Matrices'},
      {'id': 120304, 'chapterNo': 4, 'name': 'Determinants'},
    ],

    // ==========================================================
    // STD 12 - BIOLOGY
    // ==========================================================
    1204: [
      {'id': 120401, 'chapterNo': 1, 'name': 'Reproduction'},
      {'id': 120402, 'chapterNo': 2, 'name': 'Genetics and Evolution'},
      {'id': 120403, 'chapterNo': 3, 'name': 'Biology and Human Welfare'},
      {'id': 120404, 'chapterNo': 4, 'name': 'Biotechnology'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    // Get chapters according to selected subject.
    final chapters = chaptersBySubject[subjectId] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Text(
          subjectName,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: chapters.isEmpty
            ? const Center(
                child: Text(
                  'No chapters available.',
                  style: TextStyle(fontSize: 15, color: Colors.grey),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

                itemCount: chapters.length,

                separatorBuilder: (context, index) {
                  return const SizedBox(height: 12);
                },

                itemBuilder: (context, index) {
                  final chapter = chapters[index];

                  return _ChapterCard(
                    chapter: chapter,
                    onTap: () {
                      final chapterId = chapter['id'];
                      final chapterName = chapter['name'];

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizzesPage(
                            chapterId: chapterId,
                            chapterName: chapterName,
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
// CHAPTER CARD
// ============================================================

class _ChapterCard extends StatelessWidget {
  final Map<String, dynamic> chapter;
  final VoidCallback onTap;

  const _ChapterCard({required this.chapter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),

      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          children: [
            // --------------------------------------------------
            // CHAPTER NUMBER
            // --------------------------------------------------
            Container(
              width: 52,
              height: 52,

              decoration: const BoxDecoration(
                color: Color(0xFFE8E5FF),
                shape: BoxShape.circle,
              ),

              alignment: Alignment.center,

              child: Text(
                '${chapter['chapterNo']}',
                style: const TextStyle(
                  color: Color(0xFF4B3DB8),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 14),

            // --------------------------------------------------
            // CHAPTER NAME
            // --------------------------------------------------
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chapter ${chapter['chapterNo']}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    chapter['name'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // --------------------------------------------------
            // ARROW
            // --------------------------------------------------
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: Color(0xFF4B3DB8),
            ),
          ],
        ),
      ),
    );
  }
}
