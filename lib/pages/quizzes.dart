import 'package:flutter/material.dart';
import 'quiz_details.dart';

class QuizzesPage extends StatelessWidget {
  final int chapterId;
  final String chapterName;

  final int subjectId;
  final String subjectName;

  final int standardId;
  final String standardName;

  const QuizzesPage({
    super.key,
    required this.chapterId,
    required this.chapterName,
    required this.subjectId,
    required this.subjectName,
    required this.standardId,
    required this.standardName,
  });

  // ============================================================
  // STATIC QUIZ DATA
  //
  // Key = chapterId
  //
  // Later this will come from API/database using chapterId.
  // ============================================================

  static const Map<int, List<Map<String, dynamic>>> quizzesByChapter = {
    // ==========================================================
    // STD 1 - ENGLISH - CHAPTER 1
    // ==========================================================
    10101: [
      {
        'id': 1010101,
        'title': 'Chapter 1 Practice Quiz',
        'description': 'Practice questions from this chapter.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1010102,
        'title': 'Chapter 1 Quick Test',
        'description': 'Quick test to check your understanding.',
        'questions': 15,
        'duration': 15,
        'difficulty': 'Easy',
      },
      {
        'id': 1010103,
        'title': 'Chapter 1 Mega Quiz',
        'description': 'Complete quiz covering the chapter.',
        'questions': 25,
        'duration': 20,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 1 - ENGLISH - CHAPTER 2
    // ==========================================================
    10102: [
      {
        'id': 1010201,
        'title': 'My Family - Practice Quiz',
        'description': 'Test your knowledge of the chapter.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1010202,
        'title': 'My Family - Quick Test',
        'description': 'A short test for quick revision.',
        'questions': 20,
        'duration': 15,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 1 - MATHEMATICS - CHAPTER 1
    // ==========================================================
    10201: [
      {
        'id': 1020101,
        'title': 'Numbers - Practice Quiz',
        'description': 'Practice basic number concepts.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1020102,
        'title': 'Numbers - Challenge Quiz',
        'description': 'Challenge yourself with numbers.',
        'questions': 20,
        'duration': 15,
        'difficulty': 'Medium',
      },
      {
        'id': 1020103,
        'title': 'Numbers - Final Test',
        'description': 'Complete assessment of the chapter.',
        'questions': 30,
        'duration': 25,
        'difficulty': 'Hard',
      },
    ],

    // ==========================================================
    // STD 1 - MATHEMATICS - CHAPTER 2
    // ==========================================================
    10202: [
      {
        'id': 1020201,
        'title': 'Addition - Practice Quiz',
        'description': 'Practice addition questions.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1020202,
        'title': 'Addition - Quick Test',
        'description': 'Quick addition assessment.',
        'questions': 20,
        'duration': 15,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 1 - SCIENCE / EVS
    // ==========================================================
    10301: [
      {
        'id': 1030101,
        'title': 'My Family - Practice Quiz',
        'description': 'Practice questions from this chapter.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1030102,
        'title': 'My Family - Revision Test',
        'description': 'Revise the complete chapter.',
        'questions': 20,
        'duration': 15,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 1 - GUJARATI
    // ==========================================================
    10401: [
      {
        'id': 1040101,
        'title': 'સ્વર અને વ્યંજન - Quiz',
        'description': 'પ્રકરણ આધારિત પ્રશ્નોનો અભ્યાસ કરો.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 1040102,
        'title': 'સ્વર અને વ્યંજન - Test',
        'description': 'તમારી તૈયારી ચકાસો.',
        'questions': 20,
        'duration': 15,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 3 - ENGLISH - CHAPTER 1
    // ==========================================================
    30101: [
      {
        'id': 3010101,
        'title': 'The Magic Garden - Practice',
        'description': 'Practice questions from the chapter.',
        'questions': 10,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 3010102,
        'title': 'The Magic Garden - Test',
        'description': 'Test your chapter preparation.',
        'questions': 25,
        'duration': 20,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 3 - MATHEMATICS - CHAPTER 1
    // ==========================================================
    30201: [
      {
        'id': 3020101,
        'title': 'Numbers - Practice',
        'description': 'Practice questions about numbers.',
        'questions': 15,
        'duration': 10,
        'difficulty': 'Easy',
      },
      {
        'id': 3020102,
        'title': 'Numbers - Challenge',
        'description': 'Challenge yourself with numbers.',
        'questions': 25,
        'duration': 20,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 3 - SCIENCE - CHAPTER 1
    // ==========================================================
    30301: [
      {
        'id': 3030101,
        'title': 'Living and Non-Living Things - Quiz',
        'description': 'Test your understanding of living things.',
        'questions': 15,
        'duration': 15,
        'difficulty': 'Easy',
      },
      {
        'id': 3030102,
        'title': 'Living Things - Final Test',
        'description': 'Complete chapter assessment.',
        'questions': 30,
        'duration': 25,
        'difficulty': 'Medium',
      },
    ],

    // ==========================================================
    // STD 10 - MATHEMATICS - CHAPTER 1
    // ==========================================================
    100201: [
      {
        'id': 10020101,
        'title': 'Real Numbers - Practice Test',
        'description': 'Practice important concepts from the chapter.',
        'questions': 20,
        'duration': 20,
        'difficulty': 'Medium',
      },
      {
        'id': 10020102,
        'title': 'Real Numbers - Board Preparation',
        'description': 'Important questions for exam preparation.',
        'questions': 30,
        'duration': 30,
        'difficulty': 'Hard',
      },
      {
        'id': 10020103,
        'title': 'Real Numbers - Mega Test',
        'description': 'Complete chapter assessment.',
        'questions': 50,
        'duration': 45,
        'difficulty': 'Hard',
      },
    ],

    // ==========================================================
    // STD 10 - SCIENCE - CHAPTER 1
    // ==========================================================
    100301: [
      {
        'id': 10030101,
        'title': 'Chemical Reactions - Practice',
        'description': 'Practice questions from the chapter.',
        'questions': 20,
        'duration': 20,
        'difficulty': 'Medium',
      },
      {
        'id': 10030102,
        'title': 'Chemical Reactions - Test',
        'description': 'Test your complete preparation.',
        'questions': 30,
        'duration': 30,
        'difficulty': 'Hard',
      },
    ],

    // ==========================================================
    // STD 11 - PHYSICS - CHAPTER 1
    // ==========================================================
    110101: [
      {
        'id': 11010101,
        'title': 'Physical World - Practice',
        'description': 'Practice important concepts.',
        'questions': 20,
        'duration': 20,
        'difficulty': 'Medium',
      },
      {
        'id': 11010102,
        'title': 'Physical World - Test',
        'description': 'Test your understanding of the chapter.',
        'questions': 30,
        'duration': 30,
        'difficulty': 'Hard',
      },
    ],

    // ==========================================================
    // STD 12 - PHYSICS - CHAPTER 1
    // ==========================================================
    120101: [
      {
        'id': 12010101,
        'title': 'Electric Charges - Practice',
        'description': 'Practice important concepts and questions.',
        'questions': 20,
        'duration': 20,
        'difficulty': 'Medium',
      },
      {
        'id': 12010102,
        'title': 'Electric Charges - Final Test',
        'description': 'Complete chapter assessment.',
        'questions': 40,
        'duration': 40,
        'difficulty': 'Hard',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final quizzes = quizzesByChapter[chapterId] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          chapterName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: quizzes.isEmpty
            ? const Center(
                child: Text(
                  'No quizzes available.',
                  style: TextStyle(fontSize: 15, color: Colors.grey),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                itemCount: quizzes.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 14);
                },
                itemBuilder: (context, index) {
                  final quiz = quizzes[index];

                  return _QuizCard(
                    quiz: quiz,
                    onTap: () {
                      final quizId = quiz['id'];

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizDetailsPage(
                            quizId: quizId,
                            quizTitle: quiz['title'],
                            description: quiz['description'],
                            questions: quiz['questions'],
                            duration: quiz['duration'],
                            difficulty: quiz['difficulty'],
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
// QUIZ CARD
// ============================================================

class _QuizCard extends StatelessWidget {
  final Map<String, dynamic> quiz;
  final VoidCallback onTap;

  const _QuizCard({required this.quiz, required this.onTap});

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return const Color(0xFF2E7D32);

      case 'Medium':
        return const Color(0xFFE65100);

      case 'Hard':
        return const Color(0xFFC62828);

      default:
        return const Color(0xFF5B4BDB);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String difficulty = quiz['difficulty'] as String;
    final Color difficultyColor = _getDifficultyColor(difficulty);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),

      child: Container(
        width: double.infinity,

        // No fixed height.
        // This prevents bottom overflow.
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.10),
            width: 1,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 3,
              spreadRadius: 0,
              offset: const Offset(0, 1),
            ),
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ==================================================
            // TOP ROW
            // ==================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E5FF),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: const Icon(
                    Icons.quiz_outlined,
                    color: Color(0xFF5B4BDB),
                    size: 27,
                  ),
                ),

                // Difficulty Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: difficultyColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    difficulty,
                    style: TextStyle(
                      color: difficultyColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // TITLE
            // ==================================================
            Text(
              quiz['title'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Color(0xFF222222),
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 3),

            // ==================================================
            // DESCRIPTION
            // ==================================================
            Text(
              quiz['description'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 10),

            // ==================================================
            // BOTTOM INFORMATION
            // ==================================================
            Row(
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  color: Colors.grey,
                  size: 16,
                ),

                const SizedBox(width: 5),

                Text(
                  '${quiz['questions']} Questions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(width: 12),

                const Icon(Icons.timer_outlined, color: Colors.grey, size: 16),

                const SizedBox(width: 5),

                Text(
                  '${quiz['duration']} Minutes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const Spacer(),

                // Arrow Button
                SizedBox(
                  width: 32,
                  height: 32,

                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF5B4BDB),
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// QUIZ INFO
// ============================================================

class _QuizInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _QuizInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),

        const SizedBox(width: 5),

        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
