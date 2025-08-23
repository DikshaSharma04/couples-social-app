import 'package:couples_social_app/models/chat_room.dart';
import 'package:couples_social_app/models/message.dart';
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:couples_social_app/services/notification_service.dart';

class ChatService {
  final SupabaseService _supabaseService = SupabaseService();
  final NotificationService _notificationService = NotificationService();

  // Create a chat room for a match
  Future<ChatRoom?> createMatchChatRoom({
    required String coupleAId,
    required String coupleBId,
  }) async {
    try {
      // Check if chat room already exists
      final existingRoom = await _supabaseService.supabase
          .from('chat_rooms')
          .select()
          .eq('type', 'match')
          .contains('participants', [coupleAId, coupleBId])
          .maybeSingle();
      
      if (existingRoom != null) {
        return ChatRoom.fromJson(existingRoom);
      }
      
      // Create new chat room
      final response = await _supabaseService.supabase
          .from('chat_rooms')
          .insert({
            'name': 'Match Chat',
            'type': 'match',
            'participants': [coupleAId, coupleBId],
          })
          .select()
          .single();
      
      return ChatRoom.fromJson(response);
    } catch (e) {
      print('Error creating match chat room: $e');
      return null;
    }
  }

  // Create a chat room for an event
  Future<ChatRoom?> createEventChatRoom({
    required String eventId,
    required String eventName,
    required List<String> participantIds,
  }) async {
    try {
      // Check if chat room already exists
      final existingRoom = await _supabaseService.supabase
          .from('chat_rooms')
          .select()
          .eq('type', 'event')
          .contains('participants', participantIds)
          .maybeSingle();
      
      if (existingRoom != null) {
        return ChatRoom.fromJson(existingRoom);
      }
      
      // Create new chat room
      final response = await _supabaseService.supabase
          .from('chat_rooms')
          .insert({
            'name': '$eventName Chat',
            'type': 'event',
            'participants': participantIds,
          })
          .select()
          .single();
      
      return ChatRoom.fromJson(response);
    } catch (e) {
      print('Error creating event chat room: $e');
      return null;
    }
  }

  // Get chat rooms for current user
  Future<List<ChatRoom>> getUserChatRooms() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return [];
      
      final response = await _supabaseService.supabase
          .from('chat_rooms')
          .select()
          .contains('participants', [user.id])
          .order('created_at', ascending: false);
      
      final List<ChatRoom> chatRooms = [];
      for (var data in response) {
        chatRooms.add(ChatRoom.fromJson(data));
      }
      
      return chatRooms;
    } catch (e) {
      print('Error getting user chat rooms: $e');
      return [];
    }
  }

  // Get messages for a chat room
  Future<List<Message>> getChatMessages(String chatId) async {
    try {
      final response = await _supabaseService.supabase
          .from('messages')
          .select()
          .eq('chat_id', chatId)
          .order('created_at', ascending: true);
      
      final List<Message> messages = [];
      for (var data in response) {
        messages.add(Message.fromJson(data));
      }
      
      return messages;
    } catch (e) {
      print('Error getting chat messages: $e');
      return [];
    }
  }


// Update the sendMessage method
Future<Message?> sendMessage({
  required String chatId,
  required String content,
}) async {
  try {
    final user = _supabaseService.currentUser;
    if (user == null) return null;
    
    final response = await _supabaseService.supabase
        .from('messages')
        .insert({
          'chat_id': chatId,
          'sender_id': user.id,
          'content': content,
        })
        .select()
        .single();
    
    // Send notification to other participants
    final chatRoom = await getChatRoomById(chatId);
    if (chatRoom != null) {
      final otherParticipantIds = chatRoom.participants
          .where((id) => id != user.id)
          .toList();
      
      for (final participantId in otherParticipantIds) {
        // Get sender profile
        final senderProfile = await _supabaseService.getUserProfile(user.id);
        if (senderProfile != null) {
          await _notificationService.sendMessageNotification(
            userId: participantId,
            senderName: senderProfile.names,
            message: content,
          );
        }
      }
    }
    
    return Message.fromJson(response);
  } catch (e) {
    print('Error sending message: $e');
    return null;
  }
}

  // Get chat room by ID
  Future<ChatRoom?> getChatRoomById(String chatId) async {
    try {
      final response = await _supabaseService.supabase
          .from('chat_rooms')
          .select()
          .eq('id', chatId)
          .maybeSingle();
      
      if (response != null) {
        return ChatRoom.fromJson(response);
      }
      return null;
    } catch (e) {
      print('Error getting chat room by ID: $e');
      return null;
    }
  }

  // Get other participant in a match chat
  Future<CoupleProfile?> getOtherMatchParticipant(String chatId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return null;
      
      // Get chat room
      final chatRoom = await getChatRoomById(chatId);
      if (chatRoom == null || chatRoom.type != 'match') return null;
      
      // Get other participant ID
      final otherParticipantId = chatRoom.participants.firstWhere(
        (id) => id != user.id,
        orElse: () => '',
      );
      
      if (otherParticipantId.isEmpty) return null;
      
      // Get other participant profile
      return await _supabaseService.getUserProfile(otherParticipantId);
    } catch (e) {
      print('Error getting other match participant: $e');
      return null;
    }
  }

  // Real-time subscription to new messages
  Stream<List<Message>> subscribeToMessages(String chatId) {
    return _supabaseService.supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at')
        .map((data) => data.map((json) => Message.fromJson(json)).toList());
  }
}