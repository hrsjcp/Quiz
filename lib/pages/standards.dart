import 'package:flutter/material.dart';
import '../widgets/standard_card.dart';

class StandardsPage extends StatelessWidget {
  const StandardsPage({super.key});

  // Dummy standard data.
  // Later this will come from your API/database.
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
    {
      'id': 10,
      'name': 'Geography',
      'subtitle': 'Std',
      'icon': Icons.public_outlined,
      'color': Color(0xFFE0F2F1),
    },
    {
      'id': 11,
      'name': 'Physics',
      'subtitle': 'Std',
      'icon': Icons.bolt_outlined,
      'color': Color(0xFFFFEBEE),
    },
    {
      'id': 12,
      'name': 'Chemistry',
      'subtitle': 'Std',
      'icon': Icons.science_outlined,
      'color': Color(0xFFEDE7F6),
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
          'All Standards',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

          // Exactly 3 tiles per row.
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,

            crossAxisSpacing: 12,
            mainAxisSpacing: 12,

            childAspectRatio: 0.85,
          ),

          itemCount: standards.length,

          itemBuilder: (context, index) {
            final standard = standards[index];

            return StandardCard(
              standard: standard,

              onTap: () {
                final standardId = standard['id'];

                debugPrint('Selected Standard: $standardId');

                // Later:
                // Navigate to CategoryPage.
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
    );
  }
}
