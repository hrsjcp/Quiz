import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const String baseUrl = ApiConstants.baseUrl;

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _userId = '';
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = '';
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      _userId =
          prefs.getString('user_code') ?? prefs.getString('user_id') ?? '';

      if (_userId.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage =
              'Unable to identify your account. Please log in again.';
        });
        return;
      }

      final uri = Uri.parse(
        '$baseUrl/notifications.php',
      ).replace(queryParameters: {'user_id': _userId});

      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Server returned status ${response.statusCode}.');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid response format.');
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to fetch notifications.',
        );
      }

      final rawNotifications = decoded['notifications'];
      if (rawNotifications is! List) {
        throw const FormatException('Notifications list is missing.');
      }

      final parsed = rawNotifications
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;
      setState(() {
        _notifications = parsed;
        _isLoading = false;
        _hasError = false;
      });
    } on FormatException catch (e) {
      _setError('Invalid response received from the server.');
      debugPrint('Notifications JSON error: $e');
    } catch (e) {
      _setError('Unable to load notifications. Please try again.');
      debugPrint('Notifications API error: $e');
    }
  }

  void _setError(String message) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _hasError = true;
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Notifications',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh notifications',
            onPressed: _isLoading ? null : _loadNotifications,
            icon: const Icon(Icons.refresh_rounded, size: 21),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? _buildErrorState()
          : _notifications.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 25),
                children: [
                  const Text(
                    'Recent Notifications',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF202124),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._notifications.map(_buildNotificationCard),
                ],
              ),
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final type = notification['type']?.toString() ?? 'general';
    final title = notification['title']?.toString().isNotEmpty == true
      ? '${notification['title']?.toString()} ${_defaultEmoji(type)}'
      : '';
    final message = notification['message']?.toString() ?? '';
    final color =
        _parseColor(notification['color']?.toString()) ??
        _defaultColorForType(type);
    final icon = _iconFromName(notification['icon']?.toString(), type);
    final createdAt = notification['created_at']?.toString() ?? '';

    return GestureDetector(
      onTap: () => _showNotificationDialog(
        title: title,
        message: message,
        icon: icon,
        color: color,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: color.withValues(alpha: 0.20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF202124),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          _formatDateTime(createdAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationDialog({
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 38,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              "You're all caught up! New notifications will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Color(0xFFE0445A),
            ),
            const SizedBox(height: 12),
            const Text(
              'Could Not Load Notifications',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _loadNotifications,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Color? _parseColor(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    var hex = value.trim().replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return null;
    final parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(parsed);
  }

  Color _defaultColorForType(String type) {
    switch (type) {
      case 'daily_challenge':
        return const Color(0xFFFF9800);
      case 'result':
        return const Color(0xFF4CAF50);
      case 'quiz':
        return const Color(0xFF2196F3);
      case 'achievement':
        return const Color(0xFFFFB300);
      case 'streak':
        return const Color(0xFFFF5722);
      case 'premium':
        return const Color(0xFFE91E63);
      case 'event':
      case 'announcement':
        return const Color(0xFF1769E0);
      default:
        return Theme.of(context).primaryColor;
    }
  }

  String _defaultEmoji(String type) {
    switch (type) {
      case 'daily_challenge':
        return "⚡";
      case 'result':
        return "🎉";
      case 'quiz':
        return "📝";
      case 'achievement':
        return "🏆";
      case 'streak':
        return "🔥";
      case 'premium':
        return "💎";
      case 'event':
        return "📅";
      case 'announcement':
        return "📢";
      case 'congratulations':
        return "🎊";
      default:
        return "";
    }
  }

  IconData _iconFromName(String? name, String type) {
    const icons = <String, IconData>{
      'bolt_rounded': Icons.bolt_rounded,
      'emoji_events_outlined': Icons.emoji_events_outlined,
      'quiz_outlined': Icons.quiz_outlined,
      'workspace_premium_outlined': Icons.workspace_premium_outlined,
      'local_fire_department_outlined': Icons.local_fire_department_outlined,
      'star_outline_rounded': Icons.star_outline_rounded,
      'notifications_none_rounded': Icons.notifications_none_rounded,
      'notifications_active_outlined': Icons.notifications_active_outlined,
      'campaign_outlined': Icons.campaign_outlined,
      'event_outlined': Icons.event_outlined,
    };

    final normalized = name?.trim();
    if (normalized != null && icons.containsKey(normalized)) {
      return icons[normalized]!;
    }

    switch (type) {
      case 'daily_challenge':
        return Icons.bolt_rounded;
      case 'result':
        return Icons.emoji_events_outlined;
      case 'quiz':
        return Icons.quiz_outlined;
      case 'achievement':
        return Icons.workspace_premium_outlined;
      case 'streak':
        return Icons.local_fire_department_outlined;
      case 'premium':
        return Icons.star_outline_rounded;
      case 'event':
        return Icons.event_outlined;
      case 'announcement':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  String _formatDateTime(String value) {
    if (value.trim().isEmpty) return '';

    final parsed = DateTime.tryParse(value.replaceFirst(' ', 'T'));
    if (parsed == null) return value;

    final local = parsed.toLocal();
    final now = DateTime.now();
    final difference = now.difference(local);

    if (difference.inSeconds < 60 && !difference.isNegative) {
      return 'Just now';
    }
    if (difference.inMinutes < 60 && !difference.isNegative) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    }
    if (difference.inHours < 24 && !difference.isNegative) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    }
    if (difference.inDays == 1) return 'Yesterday';

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
