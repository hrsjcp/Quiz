import 'package:flutter/material.dart';
import '../widgets/new_feature_card.dart';

class NewlyLaunchedPage extends StatelessWidget {
  const NewlyLaunchedPage({super.key});

  // Dummy newly launched quizzes.
  // Later this data will come from your API/database.
  final List<Map<String, dynamic>> newContent = const [
    {
      'id': 1,
      'title': 'Science Mega Quiz',
      'subtitle': 'Test your Science knowledge',
      'questions': '30 Questions',
      'duration': '20 Minutes',
      'icon': Icons.science_outlined,
    },
    {
      'id': 2,
      'title': 'Mathematics Challenge',
      'subtitle': 'Challenge yourself with Mathematics',
      'questions': '25 Questions',
      'duration': '25 Minutes',
      'icon': Icons.calculate_outlined,
    },
    {
      'id': 3,
      'title': 'General Knowledge',
      'subtitle': 'How much do you know?',
      'questions': '40 Questions',
      'duration': '30 Minutes',
      'icon': Icons.public_outlined,
    },
    {
      'id': 4,
      'title': 'English Grammar Test',
      'subtitle': 'Improve your English grammar',
      'questions': '30 Questions',
      'duration': '20 Minutes',
      'icon': Icons.language_outlined,
    },
    {
      'id': 5,
      'title': 'Computer Science Quiz',
      'subtitle': 'Test your computer knowledge',
      'questions': '35 Questions',
      'duration': '25 Minutes',
      'icon': Icons.computer_outlined,
    },
    {
      'id': 6,
      'title': 'History Challenge',
      'subtitle': 'Explore historical knowledge',
      'questions': '30 Questions',
      'duration': '20 Minutes',
      'icon': Icons.history_outlined,
    },
    {
      'id': 7,
      'title': 'Geography Quiz',
      'subtitle': 'Test your geography knowledge',
      'questions': '25 Questions',
      'duration': '20 Minutes',
      'icon': Icons.public_outlined,
    },
    {
      'id': 8,
      'title': 'Physics Master Quiz',
      'subtitle': 'Challenge your Physics skills',
      'questions': '40 Questions',
      'duration': '30 Minutes',
      'icon': Icons.bolt_outlined,
    },
    {
      'id': 9,
      'title': 'Chemistry Challenge',
      'subtitle': 'Test your Chemistry knowledge',
      'questions': '35 Questions',
      'duration': '25 Minutes',
      'icon': Icons.science_outlined,
    },
    {
      'id': 10,
      'title': 'Logical Reasoning',
      'subtitle': 'Improve your reasoning skills',
      'questions': '30 Questions',
      'duration': '25 Minutes',
      'icon': Icons.psychology_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Text(
          'Newly Launched',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

          itemCount: newContent.length,

          separatorBuilder: (context, index) {
            return const SizedBox(height: 14);
          },

          itemBuilder: (context, index) {
            final content = newContent[index];

            return SizedBox(
              height: 190,

              child: NewFeatureCard(
                content: content,

                onTap: () {
                  final quizId = content['id'];

                  debugPrint('Selected Quiz: $quizId');

                  // Later:
                  // Navigate to Quiz Details Page.
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
