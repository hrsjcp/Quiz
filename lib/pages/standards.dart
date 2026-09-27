import 'package:flutter/material.dart';
import '../widgets/standard_card.dart';
import 'subjects.dart';

class StandardsPage extends StatelessWidget {
  const StandardsPage({super.key});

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
    );
  }
}
