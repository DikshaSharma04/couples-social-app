import 'dart:io';
import 'dart:typed_data';
import 'package:universal_io/io.dart';
import 'package:image_picker/image_picker.dart';
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ProfileService {
  final SupabaseService _supabaseService = SupabaseService();

  // Get current user's profile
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

  // Alternative upload method for web
  Future<String?> uploadProfilePhotoWeb(XFile file, String fileName) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return null;
      
      // Read file as bytes
      final fileBytes = await file.readAsBytes();
      
      // Create a multipart request
      final url = Uri.parse('${dotenv.env['SUPABASE_URL']}/storage/v1/object/profiles/${user.id}/$fileName');
      final request = http.MultipartRequest('POST', url);
      
      // Add headers
      request.headers['Authorization'] = 'Bearer ${dotenv.env['SUPABASE_ANON_KEY']}';
      request.headers['Content-Type'] = 'multipart/form-data';
      
      // Add file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
        ),
      );
      
      // Send request
      final response = await request.send();
      
      if (response.statusCode == 200) {
        final publicUrl = _supabaseService.supabase.storage
            .from('profiles')
            .getPublicUrl('${user.id}/$fileName');
        
        return publicUrl;
      } else {
        throw Exception('Failed to upload file: ${response.statusCode}');
      }
    } catch (e) {
      print('Error uploading profile photo (web): $e');
      return null;
    }
  }

  // Upload profile photo - updated for web compatibility
  Future<String?> uploadProfilePhoto(dynamic file, String fileName) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return null;
      
      Uint8List fileBytes;
      
      if (kIsWeb) {
        // For web, read bytes directly
        if (file is XFile) {
          fileBytes = await file.readAsBytes();
        } else if (file is File) {
          fileBytes = await file.readAsBytes();
        } else {
          throw Exception('Invalid file type for web platform');
        }
      } else {
        // For mobile, handle as File
        if (file is File) {
          fileBytes = await file.readAsBytes();
        } else {
          throw Exception('Invalid file type for mobile platform');
        }
      }
      
      // Define the path for the file: {userId}/{fileName}
      // Note: We removed the 'public' prefix since it's not needed
      final filePath = '${user.id}/$fileName';
      print('Uploading to path: $filePath');
      
      // Upload to Supabase storage
      await _supabaseService.supabase.storage
          .from('profiles')
          .uploadBinary(filePath, fileBytes);
      
      // Get the public URL
      final publicUrl = _supabaseService.supabase.storage
          .from('profiles')
          .getPublicUrl(filePath);
      
      print('Public URL: $publicUrl');
      
      // Verify the URL is accessible
      // Add a timestamp to prevent caching issues
      final verifiedUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
      print('Verified URL: $verifiedUrl');
      
      return verifiedUrl;
    } catch (e) {
      print('Error uploading profile photo: $e');
      print('Error type: ${e.runtimeType}');
      if (e is StorageException) {
        print('Storage error details: ${e.message}');
        print('Status code: ${e.statusCode}');
      }
      return null;
    }
  }

  // Update profile photos
  Future<bool> updateProfilePhotos(String profileId, List<String> photoUrls) async {
    try {
      // Clean up the URLs by removing any timestamp parameters
      final cleanedUrls = photoUrls.map((url) {
        if (url.contains('?t=')) {
          return url.split('?t=').first;
        }
        return url;
      }).toList();
      
      await _supabaseService.supabase
          .from('couples_profiles')
          .update({'profile_photos': cleanedUrls})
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