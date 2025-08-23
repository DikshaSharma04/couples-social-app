import 'package:flutter/material.dart';
import 'package:couples_social_app/services/notification_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final NotificationService _notificationService = NotificationService();
  
  bool _isLoading = true;
  bool _matchesEnabled = true;
  bool _messagesEnabled = true;
  bool _eventRsvpsEnabled = true;
  bool _eventUpdatesEnabled = true;
  bool _quietHoursEnabled = false;
  TimeOfDay _quietHoursStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietHoursEnd = const TimeOfDay(hour: 8, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preferences = await _notificationService.getNotificationPreferences();
      
      setState(() {
        _matchesEnabled = preferences['matches'] ?? true;
        _messagesEnabled = preferences['messages'] ?? true;
        _eventRsvpsEnabled = preferences['event_rsvps'] ?? true;
        _eventUpdatesEnabled = preferences['event_updates'] ?? true;
        _quietHoursEnabled = preferences['quiet_hours_enabled'] ?? false;
        
        if (preferences['quiet_hours_start'] != null) {
          final startParts = (preferences['quiet_hours_start'] as String).split(':');
          _quietHoursStart = TimeOfDay(
            hour: int.parse(startParts[0]),
            minute: int.parse(startParts[1]),
          );
        }
        
        if (preferences['quiet_hours_end'] != null) {
          final endParts = (preferences['quiet_hours_end'] as String).split(':');
          _quietHoursEnd = TimeOfDay(
            hour: int.parse(endParts[0]),
            minute: int.parse(endParts[1]),
          );
        }
        
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading preferences: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _savePreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preferences = {
        'matches': _matchesEnabled,
        'messages': _messagesEnabled,
        'event_rsvps': _eventRsvpsEnabled,
        'event_updates': _eventUpdatesEnabled,
        'quiet_hours_enabled': _quietHoursEnabled,
        'quiet_hours_start': '${_quietHoursStart.hour.toString().padLeft(2, '0')}:${_quietHoursStart.minute.toString().padLeft(2, '0')}',
        'quiet_hours_end': '${_quietHoursEnd.hour.toString().padLeft(2, '0')}:${_quietHoursEnd.minute.toString().padLeft(2, '0')}',
      };
      
      final success = await _notificationService.saveNotificationPreferences(preferences);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences saved successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );
        
        Navigator.pop(context);
      } else {
        throw Exception('Failed to save preferences');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving preferences: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectQuietHoursStart() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _quietHoursStart,
    );
    
    if (pickedTime != null && pickedTime != _quietHoursStart) {
      setState(() {
        _quietHoursStart = pickedTime;
      });
    }
  }

  Future<void> _selectQuietHoursEnd() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _quietHoursEnd,
    );
    
    if (pickedTime != null && pickedTime != _quietHoursEnd) {
      setState(() {
        _quietHoursEnd = pickedTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Notification types
                  Text(
                    'Notification Types',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  
                  // Matches toggle
                  _buildToggleTile(
                    title: 'New Matches',
                    subtitle: 'Notify me when I match with someone',
                    value: _matchesEnabled,
                    onChanged: (value) {
                      setState(() {
                        _matchesEnabled = value;
                      });
                    },
                  ),
                  
                  // Messages toggle
                  _buildToggleTile(
                    title: 'New Messages',
                    subtitle: 'Notify me when I receive a new message',
                    value: _messagesEnabled,
                    onChanged: (value) {
                      setState(() {
                        _messagesEnabled = value;
                      });
                    },
                  ),
                  
                  // Event RSVPs toggle
                  _buildToggleTile(
                    title: 'Event RSVPs',
                    subtitle: 'Notify me when someone responds to my event',
                    value: _eventRsvpsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _eventRsvpsEnabled = value;
                      });
                    },
                  ),
                  
                  // Event updates toggle
                  _buildToggleTile(
                    title: 'Event Updates',
                    subtitle: 'Notify me about changes to events I\'m attending',
                    value: _eventUpdatesEnabled,
                    onChanged: (value) {
                      setState(() {
                        _eventUpdatesEnabled = value;
                      });
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Quiet hours
                  Text(
                    'Quiet Hours',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  
                  // Quiet hours toggle
                  _buildToggleTile(
                    title: 'Enable Quiet Hours',
                    subtitle: 'Temporarily pause notifications during set times',
                    value: _quietHoursEnabled,
                    onChanged: (value) {
                      setState(() {
                        _quietHoursEnabled = value;
                      });
                    },
                  ),
                  
                  // Quiet hours time selection
                  if (_quietHoursEnabled) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _selectQuietHoursStart,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.deepSand,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'From',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.deepSand,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _quietHoursStart.format(context),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: _selectQuietHoursEnd,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.deepSand,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'To',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.deepSand,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _quietHoursEnd.format(context),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  const SizedBox(height: 32),
                  
                  // Save button
                  CustomButton(
                    text: 'Save Settings',
                    onPressed: _savePreferences,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onBackground.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}