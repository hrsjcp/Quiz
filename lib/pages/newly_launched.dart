import 'package:flutter/material.dart';
import '../widgets/new_feature_card.dart';
import 'quiz_details.dart';

class NewlyLaunchedPage extends StatelessWidget {
  const NewlyLaunchedPage({super.key});

  // ================================================================
  // DUMMY NEWLY LAUNCHED QUIZZES
  // Later this data will come from your API/database.
  // ================================================================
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

    {
      'id': 4,
      'title': 'English Grammar Test',
      'subtitle': 'Improve your English grammar',
      'description':
          'Improve your English grammar skills with this comprehensive test.',
      'questions': 30,
      'duration': 20,
      'difficulty': 'Medium',
      'chapterId': 15,
      'chapterName': 'Grammar',
      'subjectId': 5,
      'subjectName': 'English',
      'standardId': 8,
      'standardName': 'Std 8',
      'icon': Icons.language_outlined,
    },

    {
      'id': 5,
      'title': 'Computer Science Quiz',
      'subtitle': 'Test your computer knowledge',
      'description':
          'Test your understanding of fundamental computer science concepts.',
      'questions': 35,
      'duration': 25,
      'difficulty': 'Hard',
      'chapterId': 18,
      'chapterName': 'Computer Fundamentals',
      'subjectId': 6,
      'subjectName': 'Computer Science',
      'standardId': 9,
      'standardName': 'Std 9',
      'icon': Icons.computer_outlined,
    },

    {
      'id': 6,
      'title': 'History Challenge',
      'subtitle': 'Explore historical knowledge',
      'description':
          'Explore important historical events and test your knowledge.',
      'questions': 30,
      'duration': 20,
      'difficulty': 'Easy',
      'chapterId': 21,
      'chapterName': 'Ancient History',
      'subjectId': 7,
      'subjectName': 'History',
      'standardId': 8,
      'standardName': 'Std 8',
      'icon': Icons.history_outlined,
    },

    {
      'id': 7,
      'title': 'Geography Quiz',
      'subtitle': 'Test your geography knowledge',
      'description':
          'Test your knowledge of countries, geography and the world.',
      'questions': 25,
      'duration': 20,
      'difficulty': 'Medium',
      'chapterId': 24,
      'chapterName': 'World Geography',
      'subjectId': 8,
      'subjectName': 'Geography',
      'standardId': 7,
      'standardName': 'Std 7',
      'icon': Icons.public_outlined,
    },

    {
      'id': 8,
      'title': 'Physics Master Quiz',
      'subtitle': 'Challenge your Physics skills',
      'description':
          'Challenge yourself with important Physics concepts and problems.',
      'questions': 40,
      'duration': 30,
      'difficulty': 'Hard',
      'chapterId': 27,
      'chapterName': 'Motion and Force',
      'subjectId': 9,
      'subjectName': 'Physics',
      'standardId': 10,
      'standardName': 'Std 10',
      'icon': Icons.bolt_outlined,
    },

    {
      'id': 9,
      'title': 'Chemistry Challenge',
      'subtitle': 'Test your Chemistry knowledge',
      'description':
          'Test your understanding of Chemistry concepts and reactions.',
      'questions': 35,
      'duration': 25,
      'difficulty': 'Medium',
      'chapterId': 30,
      'chapterName': 'Chemical Reactions',
      'subjectId': 10,
      'subjectName': 'Chemistry',
      'standardId': 10,
      'standardName': 'Std 10',
      'icon': Icons.science_outlined,
    },

    {
      'id': 10,
      'title': 'Logical Reasoning',
      'subtitle': 'Improve your reasoning skills',
      'description':
          'Improve your logical thinking and problem-solving abilities.',
      'questions': 30,
      'duration': 25,
      'difficulty': 'Hard',
      'chapterId': 33,
      'chapterName': 'Logical Reasoning',
      'subjectId': 11,
      'subjectName': 'Reasoning',
      'standardId': 9,
      'standardName': 'Std 9',
      'icon': Icons.psychology_outlined,
    },
  ];

  // ================================================================
  // OPEN QUIZ DETAILS
  // ================================================================
  void _openQuizDetails(BuildContext context, Map<String, dynamic> content) {
    final quizId = content['id'];

    debugPrint('Selected Quiz: $quizId');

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      // ================================================================
      // APP BAR
      // ================================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Newly Launched',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      // ================================================================
      // QUIZ LIST
      // ================================================================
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
                  _openQuizDetails(context, content);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
