import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/standard_card.dart';
import 'subjects.dart';
import '../utils/app_utils.dart';
import '../utils/api_constants.dart';

class StandardsPage extends StatefulWidget {
  const StandardsPage({super.key});

  @override
  State<StandardsPage> createState() => _StandardsPageState();
}

class _StandardsPageState extends State<StandardsPage> {

  static const String baseUrl = ApiConstants.baseUrl;
  // API URL
  static const String apiUrl =
      '$baseUrl/standards.php';

  List<Map<String, dynamic>> standards = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchStandards();
  }

  Future<void> fetchStandards() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final List<dynamic> data = responseData['data'] ?? [];

          final List<Map<String, dynamic>> loadedStandards = data
              .map<Map<String, dynamic>>((item) {
                return {
                  'id': item['id'],
                  'name': item['name'],
                  'code': item['code'],
                  'subtitle': item['subtitle'],
                  'icon': AppUtils.getIcon(item['icon']),
                  'color': AppUtils.getColor(item['color']),
                };
              })
              .toList();

          if (!mounted) return;

          setState(() {
            standards = loadedStandards;
            isLoading = false;
          });
        } else {
          throw Exception(
            responseData['message'] ?? 'Unable to fetch standards.',
          );
        }
      } else {
        throw Exception('Server returned status code ${response.statusCode}.');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load standards.\nPlease try again.';
      });

      debugPrint('Standards API Error: $e');
    }
  }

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

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Loading
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5B4BDB)),
      );
    }

    // Error
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.redAccent,
              ),

              const SizedBox(height: 16),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: fetchStandards,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // No standards
    if (standards.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchStandards,
        color: const Color(0xFF5B4BDB),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),

            Center(
              child: Text(
                'No standards available.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),
          ],
        ),
      );
    }

    // Standards loaded successfully
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: fetchStandards,
        color: const Color(0xFF5B4BDB),

        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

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
                final int standardId = standard['id'] as int;

                final String standardName = standard['name'] as String;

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
