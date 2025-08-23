import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:couples_social_app/services/notification_service.dart';

class DiscoveryService {
  final SupabaseService _supabaseService = SupabaseService();
  final NotificationService _notificationService = NotificationService();

  // Fetch couples for discovery based on preferences
  Future<List<CoupleProfile>> fetchCouplesForDiscovery({
    required double userLatitude,
    required double userLongitude,
    required double radiusInKm,
    List<String>? preferredHobbies,
    List<String>? preferredLanguages,
  }) async {
    try {
      // This is a simplified implementation
      // In a real app, you would use PostGIS for location-based queries
      
      final response = await _supabaseService.supabase
          .from('couples_profiles')
          .select()
          .neq('id', _supabaseService.currentUser!.id)
          .order('created_at', ascending: false)
          .limit(20);
      
      final List<CoupleProfile> profiles = [];
      
      for (var data in response) {
        profiles.add(CoupleProfile.fromJson(data));
      }
      
      // Filter by preferences (simplified)
      if (preferredHobbies != null && preferredHobbies.isNotEmpty) {
        profiles.retainWhere((profile) => 
          profile.hobbies.any((hobby) => preferredHobbies!.contains(hobby))
        );
      }
      
      if (preferredLanguages != null && preferredLanguages.isNotEmpty) {
        profiles.retainWhere((profile) => 
          profile.languages.any((language) => preferredLanguages!.contains(language))
        );
      }
      
      return profiles;
    } catch (e) {
      print('Error fetching couples for discovery: $e');
      return [];
    }
  }

  // Record a swipe action
  Future<bool> recordSwipe({
    required String swipedProfileId,
    required bool isLike,
  }) async {
    try {
      await _supabaseService.supabase
          .from('swipes')
          .insert({
            'swiper_id': _supabaseService.currentUser!.id,
            'swiped_id': swipedProfileId,
            'is_like': isLike,
            'created_at': DateTime.now().toIso8601String(),
          });
      
      // If it's a like, check if it's a match
      if (isLike) {
        return await _checkForMatch(swipedProfileId);
      }
      
      return false;
    } catch (e) {
      print('Error recording swipe: $e');
      return false;
    }
  }

// Check if there's a mutual like (match)
Future<bool> _checkForMatch(String likedProfileId) async {
  try {
    final response = await _supabaseService.supabase
        .from('swipes')
        .select()
        .eq('swiper_id', likedProfileId)
        .eq('swiped_id', _supabaseService.currentUser!.id)
        .eq('is_like', true)
        .maybeSingle();
    
    if (response != null) {
      // It's a match! Create a match record
      await _supabaseService.supabase
          .from('matches')
          .insert({
            'couple_a_id': _supabaseService.currentUser!.id,
            'couple_b_id': likedProfileId,
            'match_status': 'accepted',
            'created_at': DateTime.now().toIso8601String(),
          });
      
      // Get both profiles
      final userProfile = await _supabaseService.getUserProfile(_supabaseService.currentUser!.id);
      final likedProfile = await _supabaseService.getUserProfile(likedProfileId);
      
      if (userProfile != null && likedProfile != null) {
        // Send notifications to both users
        await _notificationService.sendMatchNotification(
          userId: _supabaseService.currentUser!.id,
          matchedUserName: likedProfile.names,
        );
        
        await _notificationService.sendMatchNotification(
          userId: likedProfileId,
          matchedUserName: userProfile.names,
        );
      }
      
      return true;
    }
    
    return false;
  } catch (e) {
    print('Error checking for match: $e');
    return false;
  }
}

  // Get user's discovery preferences
  Future<Map<String, dynamic>> getDiscoveryPreferences() async {
    try {
      final response = await _supabaseService.supabase
          .from('user_settings')
          .select('discovery_preferences')
          .eq('user_id', _supabaseService.currentUser!.id)
          .maybeSingle();
      
      if (response != null) {
        return response['discovery_preferences'] ?? {};
      }
      
      return {};
    } catch (e) {
      print('Error getting discovery preferences: $e');
      return {};
    }
  }

  // Save user's discovery preferences
  Future<bool> saveDiscoveryPreferences(Map<String, dynamic> preferences) async {
    try {
      await _supabaseService.supabase
          .from('user_settings')
          .upsert({
            'user_id': _supabaseService.currentUser!.id,
            'discovery_preferences': preferences,
            'updated_at': DateTime.now().toIso8601String(),
          });
      
      return true;
    } catch (e) {
      print('Error saving discovery preferences: $e');
      return false;
    }
  }
}