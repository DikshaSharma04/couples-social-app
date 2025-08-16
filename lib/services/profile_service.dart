import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io'; 

class ProfileService {
  final SupabaseService _supabaseService = SupabaseService();

 //Future Get current user's profile
  Future<CoupleProfile?> getCurrentUserProfile() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return null;
      
      return await _supabaseService.getUserProfile(user.id);
    } catch (e) {
      print('Error getting current user profile: $e');
      return null;
    }
  }

  // Update profile information
  Future<bool> updateProfile({
    required String profileId,
    String? names,
    String? displayName,
    String? bio,
    List<String>? hobbies,
    List<String>? languages,
    Map<String, dynamic>? privacySettings,
    Map<String, dynamic>? icebreakerAnswers,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (names != null) updates['names'] = names;
      if (displayName != null) updates['display_name'] = displayName;
      if (bio != null) updates['bio'] = bio;
      if (hobbies != null) updates['hobbies'] = hobbies;
      if (languages != null) updates['languages'] = languages;
      if (privacySettings != null) updates['privacy_settings'] = privacySettings;
      if (icebreakerAnswers != null) updates['icebreaker_answers'] = icebreakerAnswers;
      
      await _supabaseService.supabase
          .from('couples_profiles')
          .update(updates)
          .eq('id', profileId);
      
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }



// Update the uploadProfilePhoto method
Future<String?> uploadProfilePhoto(File file, String fileName) async {
  try {
    final user = _supabaseService.currentUser;
    if (user == null) return null;
    
    // Read file as bytes
    final fileBytes = await file.readAsBytes();
    
    // Upload to Supabase storage
    await _supabaseService.supabase.storage
        .from('profiles')
        .uploadBinary('public/${user.id}/$fileName', fileBytes);
    
    final publicUrl = _supabaseService.supabase.storage
        .from('profiles')
        .getPublicUrl('public/${user.id}/$fileName');
    
    return publicUrl;
  } catch (e) {
    print('Error uploading profile photo: $e');
    return null;
  }
}

  // Update profile photos
  Future<bool> updateProfilePhotos(String profileId, List<String> photoUrls) async {
    try {
      await _supabaseService.supabase
          .from('couples_profiles')
          .update({'profile_photos': photoUrls})
          .eq('id', profileId);
      
      return true;
    } catch (e) {
      print('Error updating profile photos: $e');
      return false;
    }
  }

  // Get profile completion percentage
  Future<int> getProfileCompletionPercentage(String profileId) async {
    try {
      final profile = await _supabaseService.getUserProfile(profileId);
      if (profile == null) return 0;
      
      int completion = 0;
      
      // Names (10%)
      if (profile.names.isNotEmpty) completion += 10;
      
      // Bio (20%)
      if (profile.bio.isNotEmpty) completion += 20;
      
      // Profile photos (30%)
      if (profile.profilePhotos.isNotEmpty) {
        completion += 30;
      }
      
      // Hobbies (20%)
      if (profile.hobbies.isNotEmpty) completion += 20;
      
      // Languages (10%)
      if (profile.languages.isNotEmpty) completion += 10;
      
      // Icebreaker answers (10%)
      if (profile.icebreakerAnswers.isNotEmpty) completion += 10;
      
      return completion;
    } catch (e) {
      print('Error calculating profile completion: $e');
      return 0;
    }
  }

  // Get profile by ID
  Future<CoupleProfile?> getProfileById(String profileId) async {
    try {
      return await _supabaseService.getUserProfile(profileId);
    } catch (e) {
      print('Error getting profile by ID: $e');
      return null;
    }
  }
}