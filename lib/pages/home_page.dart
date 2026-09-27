import 'package:flutter/material.dart';
import '../widgets/standard_card.dart';
import '../widgets/new_feature_card.dart';
import 'standards.dart';
import 'newly_launched.dart';
import 'subjects.dart';
import 'quiz_details.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Dummy standard data.
  // Later this can come from your API/database.
  final List<Map<String, dynamic>> standards = const [
    {
      'id': 1,
      'name': 'Std 1',
      'subtitle': 'Standard',
      'icon': Icons.looks_one_outlined,
      'color': Color(0xFFE8E5FF),
    },
    {
      'id': 2,
      'name': 'Std 2',
      'subtitle': 'Standard',
      'icon': Icons.looks_two_outlined,
      'color': Color(0xFFE3F2FD),
    },
    {
      'id': 3,
      'name': 'Std 3',
      'subtitle': 'Standard',
      'icon': Icons.looks_3_outlined,
      'color': Color(0xFFE8F5E9),
    },
    {
      'id': 4,
      'name': 'Std 4',
      'subtitle': 'Standard',
      'icon': Icons.looks_4_outlined,
      'color': Color(0xFFFFF3E0),
    },
    {
      'id': 5,
      'name': 'Std 5',
      'subtitle': 'Standard',
      'icon': Icons.looks_5_outlined,
      'color': Color(0xFFFCE4EC),
    },
    {
      'id': 6,
      'name': 'Std 6',
      'subtitle': 'Standard',
      'icon': Icons.looks_6_outlined,
      'color': Color(0xFFE0F7FA),
    },
    {
      'id': 7,
      'name': 'Std 7',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFF3E5F5),
    },
    {
      'id': 8,
      'name': 'Std 8',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFFFF8E1),
    },
    {
      'id': 9,
      'name': 'Std 9',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFE8EAF6),
    },
    {
      'id': 10,
      'name': 'Std 10',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFE0F2F1),
    },
    {
      'id': 11,
      'name': 'Std 11',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFFFEBEE),
    },
    {
      'id': 12,
      'name': 'Std 12',
      'subtitle': 'Standard',
      'icon': Icons.school_outlined,
      'color': Color(0xFFEDE7F6),
    },
  ];

  // Dummy newly launched content.
  // Later this can come from your API.
  final List<Map<String, dynamic>> newContent = const [
    {
      'id': 1,
      'title': 'Science Mega Quiz',
      'subtitle': 'Test your Science knowledge',
      'description':
          'Test your knowledge of Science with this comprehensive quiz.',

      'questions': 30,
      'duration': 20,
      'difficulty': 'Hard',

      'chapterId': 5,
      'chapterName': 'Human Body',

      'subjectId': 2,
      'subjectName': 'Science',

      'standardId': 6,
      'standardName': 'Std 6',

      'icon': Icons.science_outlined,
    },

    {
      'id': 2,
      'title': 'Mathematics Challenge',
      'subtitle': 'Challenge yourself with Mathematics',
      'description':
          'Test your mathematical skills with this challenging quiz.',

      'questions': 25,
      'duration': 25,
      'difficulty': 'Medium',

      'chapterId': 8,
      'chapterName': 'Algebra',

      'subjectId': 3,
      'subjectName': 'Mathematics',

      'standardId': 7,
      'standardName': 'Std 7',

      'icon': Icons.calculate_outlined,
    },

    {
      'id': 3,
      'title': 'General Knowledge',
      'subtitle': 'How much do you know?',
      'description':
          'Test your general knowledge across various interesting topics.',

      'questions': 40,
      'duration': 30,
      'difficulty': 'Easy',

      'chapterId': 12,
      'chapterName': 'General Knowledge',

      'subjectId': 4,
      'subjectName': 'General Knowledge',

      'standardId': 8,
      'standardName': 'Std 8',

      'icon': Icons.public_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF7F7FB),
        titleSpacing: 20,

        title: const Text(
          'Quiz App',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            onPressed: () {
              // Notification functionality will be added later.
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================================================
              // STANDARD SECTION
              // =========================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Standard',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        // Navigate to all standards.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const StandardsPage(),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 125,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  scrollDirection: Axis.horizontal,

                  // 6 standards + 1 View All
                  itemCount: 7,

                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 12);
                  },

                  itemBuilder: (context, index) {
                    // -------------------------------------------------------
                    // VIEW ALL TILE
                    // -------------------------------------------------------

                    if (index == 6) {
                      return _ViewAllStandardCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const StandardsPage(),
                            ),
                          );
                        },
                      );
                    }

                    // -------------------------------------------------------
                    // FIRST 7 STANDARD TILES
                    // -------------------------------------------------------

                    final standard = standards[index];

                    return StandardCard(
                      standard: standard,

                      onTap: () {
                        final standardId = standard['id'];
                        final standardName = standard['name'];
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
              ),

              const SizedBox(height: 25),

              // =========================================================
              // NEWLY LAUNCHED SECTION
              // =========================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Newly Launched',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        // Navigate to all new quizzes.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NewlyLaunchedPage(),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 190,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  scrollDirection: Axis.horizontal,

                  // 3 quizzes + 1 View All
                  itemCount: 4,

                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 14);
                  },

                  itemBuilder: (context, index) {
                    // -------------------------------------------------------
                    // VIEW ALL TILE
                    // -------------------------------------------------------

                    if (index == 3) {
                      return _ViewAllNewFeatureCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NewlyLaunchedPage(),
                            ),
                          );
                        },
                      );
                    }

                    // -------------------------------------------------------
                    // FIRST 3 QUIZZES
                    // -------------------------------------------------------

                    final content = newContent[index];

                    return NewFeatureCard(
                      content: content,

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuizDetailsPage(
                              quizId: content['id'],
                              quizTitle: content['title'],
                              description: content['description'],
                              questions: content['questions'],
                              duration: content['duration'],
                              difficulty: content['difficulty'],
                              chapterId: content['chapterId'],
                              chapterName: content['chapterName'],
                              subjectId: content['subjectId'],
                              subjectName: content['subjectName'],
                              standardId: content['standardId'],
                              standardName: content['standardName'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewAllStandardCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewAllStandardCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),

      child: Container(
        width: 100,

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: const Color(0xFF5B4BDB), width: 1.5),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 52,
              height: 52,

              decoration: const BoxDecoration(
                color: Color(0xFFE8E5FF),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.grid_view_rounded,
                color: Color(0xFF4B3DB8),
                size: 26,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'View All',
              style: TextStyle(
                color: Color(0xFF4B3DB8),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewAllNewFeatureCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewAllNewFeatureCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),

      child: Container(
        width: 150,

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: const Color(0xFF5B4BDB), width: 1.5),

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
              width: 58,
              height: 58,

              decoration: const BoxDecoration(
                color: Color(0xFFE8E5FF),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.grid_view_rounded,
                color: Color(0xFF4B3DB8),
                size: 30,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'View All',

              style: TextStyle(
                color: Color(0xFF4B3DB8),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'All New Quizzes',

              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
