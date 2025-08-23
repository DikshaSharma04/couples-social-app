import 'package:flutter/material.dart';
import 'package:couples_social_app/services/notification_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:intl/intl.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final NotificationService _notificationService = NotificationService();
  
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // In a real app, this would fetch notifications from the database
      // For now, we'll use mock data
      setState(() {
        _notifications = [
          {
            'id': '1',
            'type': 'match',
            'title': 'New Match!',
            'message': 'You matched with Sarah & John',
            'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
            'read': false,
          },
          {
            'id': '2',
            'type': 'message',
            'title': 'New Message',
            'message': 'Sarah & John: Hi there! We\'d love to meet up.',
            'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
            'read': false,
          },
          {
            'id': '3',
            'type': 'event_rsvp',
            'title': 'RSVP Accepted',
            'message': 'Your RSVP to "Dinner Party" has been accepted',
            'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
            'read': true,
          },
          {
            'id': '4',
            'type': 'event_update',
            'title': 'Event Update',
            'message': 'The location for "Game Night" has changed',
            'timestamp': DateTime.now().subtract(const Duration(days: 1)),
            'read': true,
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading notifications: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    setState(() {
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['read'] = true;
      }
    });
    
    await _notificationService.markNotificationAsRead(notificationId);
  }

  Future<void> _markAllAsRead() async {
    setState(() {
      for (var notification in _notifications) {
        notification['read'] = true;
      }
    });
    
    // In a real app, this would mark all notifications as read in the database
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'match':
        return AppColors.datePalmGreen;
      case 'message':
        return AppColors.oasisBlue;
      case 'event_rsvp':
        return AppColors.primary;
      case 'event_update':
        return AppColors.sunsetOrange;
      default:
        return AppColors.deepSand;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'match':
        return Icons.favorite;
      case 'message':
        return Icons.chat;
      case 'event_rsvp':
        return Icons.event_available;
      case 'event_update':
        return Icons.event_note;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        elevation: 0,
        actions: [
          if (_notifications.any((n) => !n['read']))
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Mark all as read',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      return NotificationTile(
                        notification: notification,
                        onTap: () {
                          _markAsRead(notification['id']);
                        },
                        color: _getNotificationColor(notification['type']),
                        icon: _getNotificationIcon(notification['type']),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.notifications_none,
            size: 80,
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback onTap;
  final Color color;
  final IconData icon;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification['read'] ?? false;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead ? AppColors.surface : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: color,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification['title'],
                          style: TextStyle(
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification['message'],
                    style: TextStyle(
                      color: AppColors.onBackground.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd, hh:mm a').format(notification['timestamp']),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onBackground.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}