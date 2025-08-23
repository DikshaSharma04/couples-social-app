import 'package:couples_social_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ModerationService {
  final SupabaseService _supabaseService = SupabaseService();

  // Report a user
  Future<bool> reportUser({
    required String reportedUserId,
    required String reason,
    required String description,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      await _supabaseService.supabase
          .from('user_reports')
          .insert({
            'reporter_id': user.id,
            'reported_user_id': reportedUserId,
            'reason': reason,
            'description': description,
            'status': 'pending',
            'created_at': DateTime.now().toIso8601String(),
          });
      
      return true;
    } catch (e) {
      print('Error reporting user: $e');
      return false;
    }
  }

  // Report an event
  Future<bool> reportEvent({
    required String reportedEventId,
    required String reason,
    required String description,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      await _supabaseService.supabase
          .from('event_reports')
          .insert({
            'reporter_id': user.id,
            'reported_event_id': reportedEventId,
            'reason': reason,
            'description': description,
            'status': 'pending',
            'created_at': DateTime.now().toIso8601String(),
          });
      
      return true;
    } catch (e) {
      print('Error reporting event: $e');
      return false;
    }
  }

  // Block a user
  Future<bool> blockUser(String blockedUserId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      await _supabaseService.supabase
          .from('user_blocks')
          .insert({
            'blocker_id': user.id,
            'blocked_user_id': blockedUserId,
            'created_at': DateTime.now().toIso8601String(),
          });
      
      return true;
    } catch (e) {
      print('Error blocking user: $e');
      return false;
    }
  }

  // Unblock a user
  Future<bool> unblockUser(String blockedUserId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      await _supabaseService.supabase
          .from('user_blocks')
          .delete()
          .eq('blocker_id', user.id)
          .eq('blocked_user_id', blockedUserId);
      
      return true;
    } catch (e) {
      print('Error unblocking user: $e');
      return false;
    }
  }

  // Check if a user is blocked
  Future<bool> isUserBlocked(String userId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      final response = await _supabaseService.supabase
          .from('user_blocks')
          .select()
          .eq('blocker_id', user.id)
          .eq('blocked_user_id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking if user is blocked: $e');
      return false;
    }
  }

  // Get blocked users
  Future<List<Map<String, dynamic>>> getBlockedUsers() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return [];
      
      final response = await _supabaseService.supabase
          .from('user_blocks')
          .select('''
            blocked_user_id,
            couples_profiles(id, names, display_name, profile_photos)
          ''')
          .eq('blocker_id', user.id);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting blocked users: $e');
      return [];
    }
  }

  // Get user reports (for admin)
  Future<List<Map<String, dynamic>>> getUserReports() async {
    try {
      final response = await _supabaseService.supabase
          .from('user_reports')
          .select('''
            *,
            reporter:couples_profiles(id, names, display_name),
            reported_user:couples_profiles(id, names, display_name)
          ''')
          .order('created_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting user reports: $e');
      return [];
    }
  }

  // Get event reports (for admin)
  Future<List<Map<String, dynamic>>> getEventReports() async {
    try {
      final response = await _supabaseService.supabase
          .from('event_reports')
          .select('''
            *,
            reporter:couples_profiles(id, names, display_name),
            reported_event:events(id, title)
          ''')
          .order('created_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting event reports: $e');
      return [];
    }
  }

  // Update report status (for admin)
  Future<bool> updateReportStatus({
    required String reportType,
    required String reportId,
    required String status,
  }) async {
    try {
      final table = reportType == 'user' ? 'user_reports' : 'event_reports';
      
      await _supabaseService.supabase
          .from(table)
          .update({'status': status})
          .eq('id', reportId);
      
      return true;
    } catch (e) {
      print('Error updating report status: $e');
      return false;
    }
  }

  // Moderate content (for admin)
  Future<bool> moderateContent({
    required String contentType,
    required String contentId,
    required String action, // 'approve', 'reject', 'remove'
  }) async {
    try {
      // This would handle different types of content moderation
      // For now, we'll just log the action
      print('Moderating $contentType $contentId with action: $action');
      return true;
    } catch (e) {
      print('Error moderating content: $e');
      return false;
    }
  }
}