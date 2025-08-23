import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:couples_social_app/models/event.dart';
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:universal_io/io.dart';

class EventService {
  final SupabaseService _supabaseService = SupabaseService();

  // Create a new event
  Future<Event?> createEvent({
    required String title,
    required String description,
    required DateTime dateTime,
    int? maxGuests,
    required String eventType,
    String? theme,
    Map<String, dynamic>? location,
    String? privateAddress,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return null;

      final eventData = {
        'host_id': user.id,
        'title': title,
        'description': description,
        'date_time': dateTime.toIso8601String(),
        'max_guests': maxGuests,
        'event_type': eventType,
        'theme': theme,
        'location': location,
        'private_address': privateAddress,
        'status': 'active',
      };

      final response = await _supabaseService.supabase
          .from('events')
          .insert(eventData)
          .select()
          .single();

      return Event.fromJson(response);
    } catch (e) {
      print('Error creating event: $e');
      return null;
    }
  }

  // Update event details
  Future<bool> updateEvent({
    required String eventId,
    String? title,
    String? description,
    DateTime? dateTime,
    int? maxGuests,
    String? eventType,
    String? theme,
    Map<String, dynamic>? location,
    String? privateAddress,
    String? status,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (dateTime != null) updates['date_time'] = dateTime.toIso8601String();
      if (maxGuests != null) updates['max_guests'] = maxGuests;
      if (eventType != null) updates['event_type'] = eventType;
      if (theme != null) updates['theme'] = theme;
      if (location != null) updates['location'] = location;
      if (privateAddress != null) updates['private_address'] = privateAddress;
      if (status != null) updates['status'] = status;

      await _supabaseService.supabase
          .from('events')
          .update(updates)
          .eq('id', eventId);

      return true;
    } catch (e) {
      print('Error updating event: $e');
      return false;
    }
  }

  // Upload event photo
  Future<String?> uploadEventPhoto(dynamic file, String fileName) async {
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
      final filePath = '${user.id}/events/$fileName';
      print('Uploading event photo to path: $filePath');
      
      // Upload to Supabase storage
      await _supabaseService.supabase.storage
          .from('events')
          .uploadBinary(filePath, fileBytes);
      
      // Get the public URL
      final publicUrl = _supabaseService.supabase.storage
          .from('events')
          .getPublicUrl(filePath);
      
      // Add a timestamp to prevent caching issues
      final verifiedUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
      
      return verifiedUrl;
    } catch (e) {
      print('Error uploading event photo: $e');
      return null;
    }
  }

  // Update event photos
  Future<bool> updateEventPhotos(String eventId, List<String> photoUrls) async {
    try {
      // Clean up the URLs by removing any timestamp parameters
      final cleanedUrls = photoUrls.map((url) {
        if (url.contains('?t=')) {
          return url.split('?t=').first;
        }
        return url;
      }).toList();
      
      await _supabaseService.supabase
          .from('events')
          .update({'event_photos': cleanedUrls})
          .eq('id', eventId);
      
      return true;
    } catch (e) {
      print('Error updating event photos: $e');
      return false;
    }
  }

  // Get event by ID
  Future<Event?> getEventById(String eventId) async {
    try {
      final response = await _supabaseService.supabase
          .from('events')
          .select()
          .eq('id', eventId)
          .maybeSingle();
      
      if (response != null) {
        return Event.fromJson(response);
      }
      return null;
    } catch (e) {
      print('Error getting event by ID: $e');
      return null;
    }
  }

  // Get events hosted by current user
  Future<List<Event>> getHostedEvents() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return [];
      
      final response = await _supabaseService.supabase
          .from('events')
          .select()
          .eq('host_id', user.id)
          .order('date_time', ascending: true);
      
      final List<Event> events = [];
      for (var data in response) {
        events.add(Event.fromJson(data));
      }
      
      return events;
    } catch (e) {
      print('Error getting hosted events: $e');
      return [];
    }
  }

  // Get nearby events
  Future<List<Event>> getNearbyEvents({
    required double latitude,
    required double longitude,
    required double radiusInKm,
  }) async {
    try {
      // This is a simplified implementation
      // In a real app, you would use PostGIS for location-based queries
      
      final response = await _supabaseService.supabase
          .from('events')
          .select()
          .eq('status', 'active')
          .gte('date_time', DateTime.now().toIso8601String())
          .order('date_time', ascending: true)
          .limit(50);
      
      final List<Event> events = [];
      for (var data in response) {
        events.add(Event.fromJson(data));
      }
      
      // Filter by location (simplified)
      // In a real app, you would do this in the database using PostGIS
      events.retainWhere((event) {
        // For now, just return all events
        // In a real app, you would calculate distance here
        return true;
      });
      
      return events;
    } catch (e) {
      print('Error getting nearby events: $e');
      return [];
    }
  }

  // RSVP to an event
  Future<bool> rsvpToEvent({
    required String eventId,
    required String status,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return false;
      
      // Check if RSVP already exists
      final existingRsvp = await _supabaseService.supabase
          .from('event_rsvps')
          .select()
          .eq('event_id', eventId)
          .eq('guest_id', user.id)
          .maybeSingle();
      
      if (existingRsvp != null) {
        // Update existing RSVP
        await _supabaseService.supabase
            .from('event_rsvps')
            .update({'status': status})
            .eq('id', existingRsvp['id']);
      } else {
        // Create new RSVP
        await _supabaseService.supabase
            .from('event_rsvps')
            .insert({
              'event_id': eventId,
              'guest_id': user.id,
              'status': status,
            });
      }
      
      return true;
    } catch (e) {
      print('Error RSVPing to event: $e');
      return false;
    }
  }

  // Get RSVPs for an event
  Future<List<Map<String, dynamic>>> getEventRsvps(String eventId) async {
    try {
      final response = await _supabaseService.supabase
          .from('event_rsvps')
          .select('''
            id,
            status,
            guest_id,
            couples_profiles(id, names, display_name, profile_photos)
          ''')
          .eq('event_id', eventId);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting event RSVPs: $e');
      return [];
    }
  }

  // Update RSVP status (for hosts)
  Future<bool> updateRsvpStatus(String rsvpId, String status) async {
    try {
      await _supabaseService.supabase
          .from('event_rsvps')
          .update({'status': status})
          .eq('id', rsvpId);
      
      return true;
    } catch (e) {
      print('Error updating RSVP status: $e');
      return false;
    }
  }

  // Cancel an event
  Future<bool> cancelEvent(String eventId) async {
    try {
      await _supabaseService.supabase
          .from('events')
          .update({'status': 'cancelled'})
          .eq('id', eventId);
      
      return true;
    } catch (e) {
      print('Error cancelling event: $e');
      return false;
    }
  }
}