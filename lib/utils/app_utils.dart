import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class AppUtils {
  // ============================================================
  // API ICON → FLUTTER ICON
  // ============================================================

  static IconData getIcon(String? iconName) {
    const Map<String, IconData> icons = {
      'menu_book_outlined': Icons.menu_book_outlined,
      'calculate_outlined': Icons.calculate_outlined,
      'eco_outlined': Icons.eco_outlined,
      'language_outlined': Icons.language_outlined,
      'language': Icons.language,
      'science_outlined': Icons.science_outlined,
      'public_outlined': Icons.public_outlined,
      'translate_outlined': Icons.translate_outlined,
      'computer_outlined': Icons.computer_outlined,
      'bolt_outlined': Icons.bolt_outlined,
      'biotech_outlined': Icons.biotech_outlined,
      'school_outlined': Icons.school_outlined,
      'auto_stories_outlined': Icons.auto_stories_outlined,
      'book_outlined': Icons.book_outlined,
      'psychology_outlined': Icons.psychology_outlined,

      // Add more icons here as your API needs them.
      'looks_one_outlined': Icons.looks_one_outlined,
      'looks_two_outlined': Icons.looks_two_outlined,
      'looks_3_outlined': Icons.looks_3_outlined,
      'looks_4_outlined': Icons.looks_4_outlined,
      'looks_5_outlined': Icons.looks_5_outlined,
      'looks_6_outlined': Icons.looks_6_outlined,

      'workspace_premium_outlined': Icons.workspace_premium_outlined,

      'emoji_events_outlined': Icons.emoji_events_outlined,

      'quiz_outlined': Icons.quiz_outlined,

      'history_edu_outlined': Icons.history_edu_outlined,

      'map_outlined': Icons.map_outlined,
    };

    return icons[iconName] ?? Icons.menu_book_outlined;
  }

  // ============================================================
  // API COLOR → FLUTTER COLOR
  // ============================================================

  static Color getColor(String? colorValue) {
    if (colorValue == null || colorValue.isEmpty) {
      return const Color(0xFFE8E5FF);
    }

    try {
      return Color(int.parse(colorValue));
    } catch (e) {
      debugPrint('Invalid color value: $colorValue');

      return const Color(0xFFE8E5FF);
    }
  }

  static Future<bool> updateTestAttemptStatus({
    required String attemptId,
    required String status,
  }) async {
    // Allowed statuses
    const allowedStatuses = ['cancelled', 'abandoned', 'completed'];

    // Validate status
    if (!allowedStatuses.contains(status)) {
      debugPrint('Invalid test attempt status: $status');
      return false;
    }

    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}/update-test-attempt-status.php',
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'attempt_id': attemptId, 'status': status}),
      );

      debugPrint(
        'Update Test Attempt Status Response: '
        '${response.statusCode} ${response.body}',
      );

      if (response.statusCode != 200) {
        return false;
      }

      final data = jsonDecode(response.body);

      return data['success'] == true;
    } catch (e) {
      debugPrint('Error updating test attempt status: $e');

      return false;
    }
  }
}
