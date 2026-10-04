import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // ============================================================
  // Static Notification Data
  // ============================================================

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 1,
      'title': 'New Daily Challenge Available',
      'message':
          'Today\'s Daily Challenge is now available. Test your knowledge and earn points!',
      'type': 'daily_challenge',
      'time': '10 minutes ago',
      'isRead': false,
    },
    {
      'id': 2,
      'title': 'Quiz Completed Successfully',
      'message':
          'Great job! You completed the Mathematics Quiz with a score of 80%.',
      'type': 'result',
      'time': '1 hour ago',
      'isRead': false,
    },
    {
      'id': 3,
      'title': 'New Quiz Available',
      'message':
          'A new Science quiz has been added. Start your quiz and challenge yourself!',
      'type': 'quiz',
      'time': '3 hours ago',
      'isRead': true,
    },
    {
      'id': 4,
      'title': 'Achievement Unlocked 🎉',
      'message':
          'Congratulations! You have completed 10 tests and unlocked a new achievement.',
      'type': 'achievement',
      'time': 'Yesterday',
      'isRead': true,
    },
    {
      'id': 5,
      'title': 'Keep Your Streak Alive 🔥',
      'message':
          'You are on a 5-day learning streak. Complete today\'s quiz to continue your streak!',
      'type': 'streak',
      'time': 'Yesterday',
      'isRead': true,
    },
    {
      'id': 6,
      'title': 'Premium Subscription',
      'message':
          'Unlock premium quizzes, tests and exclusive learning content with Quizzy Premium.',
      'type': 'premium',
      'time': '2 days ago',
      'isRead': true,
    },
    {
      'id': 7,
      'title': 'Daily Challenge Result',
      'message':
          'Your Daily Challenge result is ready. You scored 7 out of 10 questions.',
      'type': 'result',
      'time': '3 days ago',
      'isRead': true,
    },
  ];

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final int unreadCount = _notifications
        .where((item) => item['isRead'] == false)
        .length;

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
          if (unreadCount > 0)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 21),
              onSelected: (value) {
                if (value == 'read_all') {
                  _markAllAsRead();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'read_all',
                  child: Row(
                    children: [
                      Icon(Icons.done_all_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Mark all as read', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),

      body: _notifications.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _refreshNotifications,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 25),
                children: [
                  _buildNotificationHeader(unreadCount),

                  const SizedBox(height: 12),

                  ..._notifications.map(
                    (notification) => _buildNotificationCard(notification),
                  ),
                ],
              ),
            ),
    );
  }

  // ============================================================
  // Header
  // ============================================================

  Widget _buildNotificationHeader(int unreadCount) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Recent Notifications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF202124),
            ),
          ),
        ),

        if (unreadCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '$unreadCount Unread',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // Notification Card
  // ============================================================

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final bool isRead = notification['isRead'] == true;

    final String type = notification['type']?.toString() ?? 'general';

    final NotificationStyle style = _getNotificationStyle(type);

    return GestureDetector(
      onTap: () {
        _openNotification(notification);
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(11),

        decoration: BoxDecoration(
          color: isRead ? Colors.white : style.backgroundColor,

          borderRadius: BorderRadius.circular(13),

          border: Border.all(
            color: isRead
                ? Colors.grey.shade200
                : style.iconColor.withOpacity(0.18),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------------------------------------------------
            // Icon
            // ----------------------------------------------------

            Container(
              width: 42,
              height: 42,

              decoration: BoxDecoration(
                color: style.iconColor.withOpacity(0.11),
                borderRadius: BorderRadius.circular(11),
              ),

              child: Icon(style.icon, color: style.iconColor, size: 20),
            ),

            const SizedBox(width: 10),

            // ----------------------------------------------------
            // Content
            // ----------------------------------------------------
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: const Color(0xFF202124),
                          ),
                        ),
                      ),

                      if (!isRead)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 6, top: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    notification['message']?.toString() ?? '',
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

                      Text(
                        notification['time']?.toString() ?? '',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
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

  // ============================================================
  // Notification Style
  // ============================================================

  NotificationStyle _getNotificationStyle(String type) {
    switch (type) {
      case 'daily_challenge':
        return NotificationStyle(
          icon: Icons.bolt_rounded,
          iconColor: const Color(0xFFFF9800),
          backgroundColor: const Color(0xFFFFF8EE),
        );

      case 'result':
        return NotificationStyle(
          icon: Icons.emoji_events_outlined,
          iconColor: const Color(0xFF4CAF50),
          backgroundColor: const Color(0xFFF1FAF2),
        );

      case 'quiz':
        return NotificationStyle(
          icon: Icons.quiz_outlined,
          iconColor: const Color(0xFF2196F3),
          backgroundColor: const Color(0xFFF0F7FF),
        );

      case 'achievement':
        return NotificationStyle(
          icon: Icons.workspace_premium_outlined,
          iconColor: const Color(0xFFFFB300),
          backgroundColor: const Color(0xFFFFFBEE),
        );

      case 'streak':
        return NotificationStyle(
          icon: Icons.local_fire_department_outlined,
          iconColor: const Color(0xFFFF5722),
          backgroundColor: const Color(0xFFFFF4F0),
        );

      case 'premium':
        return NotificationStyle(
          icon: Icons.star_outline_rounded,
          iconColor: const Color(0xFFE91E63),
          backgroundColor: const Color(0xFFFFF1F7),
        );

      default:
        return NotificationStyle(
          icon: Icons.notifications_none_rounded,
          iconColor: Theme.of(context).primaryColor,
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.05),
        );
    }
  }

  // ============================================================
  // Open Notification
  // ============================================================

  void _openNotification(Map<String, dynamic> notification) {
    final int index = _notifications.indexWhere(
      (item) => item['id'] == notification['id'],
    );

    if (index != -1 && !_notifications[index]['isRead']) {
      setState(() {
        _notifications[index]['isRead'] = true;
      });
    }

    _showNotificationDialog(
      title: notification['title']?.toString() ?? '',
      message: notification['message']?.toString() ?? '',
    );
  }

  // ============================================================
  // Notification Dialog
  // ============================================================

  void _showNotificationDialog({
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          title: Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                color: Theme.of(context).primaryColor,
                size: 21,
              ),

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
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close', style: TextStyle(fontSize: 13)),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // Mark All As Read
  // ============================================================

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification['isRead'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'All notifications marked as read.',
          style: TextStyle(fontSize: 12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // Refresh
  // ============================================================

  Future<void> _refreshNotifications() async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() {});
  }

  // ============================================================
  // Empty State
  // ============================================================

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
                color: Theme.of(context).primaryColor.withOpacity(0.08),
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
              'You\'re all caught up! New notifications will appear here.',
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
}

// ================================================================
// Notification Style Model
// ================================================================

class NotificationStyle {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  NotificationStyle({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });
}
