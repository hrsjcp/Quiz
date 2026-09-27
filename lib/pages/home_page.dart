import 'package:flutter/material.dart';
import '../widgets/standard_card.dart';
import '../widgets/new_feature.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Dummy standard data.
  // Later this can come from your API/database.
  final List<Map<String, dynamic>> standards = const [
    {
      'id': 1,
      'name': 'Maths',
      'subtitle': 'Std',
      'icon': Icons.calculate_outlined,
      'color': Color(0xFFE8E5FF),
    },
    {
      'id': 2,
      'name': 'English',
      'subtitle': 'Std',
      'icon': Icons.language,
      'color': Color(0xFFE3F2FD),
    },
    {
      'id': 3,
      'name': 'Science',
      'subtitle': 'Std',
      'icon': Icons.science_outlined,
      'color': Color(0xFFE8F5E9),
    },
    {
      'id': 4,
      'name': 'Gujarati',
      'subtitle': 'Std',
      'icon': Icons.language,
      'color': Color(0xFFFFF3E0),
    },
    {
      'id': 5,
      'name': 'Hindi',
      'subtitle': 'Std',
      'icon': Icons.language,
      'color': Color(0xFFFCE4EC),
    },
    {
      'id': 6,
      'name': 'Sanskrit',
      'subtitle': 'Std',
      'icon': Icons.language,
      'color': Color(0xFFE0F7FA),
    },
    {
      'id': 7,
      'name': 'Computer Science',
      'subtitle': 'Std',
      'icon': Icons.computer,
      'color': Color(0xFFF3E5F5),
    },
    {
      'id': 8,
      'name': 'Social Studies',
      'subtitle': 'Std',
      'icon': Icons.group,
      'color': Color(0xFFFFF8E1),
    },
    {
      'id': 9,
      'name': 'History',
      'subtitle': 'Std',
      'icon': Icons.history,
      'color': Color(0xFFE8EAF6),
    },
  ];

  // Dummy newly launched content.
  // Later this can come from your API.
  final List<Map<String, dynamic>> newContent = const [
    {
      'title': 'Science Mega Quiz',
      'subtitle': 'Test your Science knowledge',
      'questions': '30 Questions',
      'duration': '20 Minutes',
      'icon': Icons.science_outlined,
    },
    {
      'title': 'Mathematics Challenge',
      'subtitle': 'Challenge yourself with Mathematics',
      'questions': '25 Questions',
      'duration': '25 Minutes',
      'icon': Icons.calculate_outlined,
    },
    {
      'title': 'General Knowledge',
      'subtitle': 'How much do you know?',
      'questions': '40 Questions',
      'duration': '30 Minutes',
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
                        // Later: Navigate to all standards.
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
                  itemCount: standards.length,

                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 12);
                  },

                  itemBuilder: (context, index) {
                    final standard = standards[index];

                    return StandardCard(
                      standard: standard,

                      onTap: () {
                        final standardId = standard['id'];

                        debugPrint('Selected Standard: $standardId');

                        // Later:
                        // Navigate to CategoryPage
                        //
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (_) => CategoryPage(
                        //       standardId: standardId,
                        //     ),
                        //   ),
                        // );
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
                        // Later: Navigate to all new quizzes.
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
                  itemCount: newContent.length,

                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 14);
                  },

                  itemBuilder: (context, index) {
                    final content = newContent[index];

                    return NewFeature(
                      content: content,

                      onTap: () {
                        debugPrint('Selected: ${content['title']}');

                        // Later:
                        // Navigate to Quiz Details Page.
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
