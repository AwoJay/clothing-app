import '../models/message.dart';
import '../services/supabase_service.dart';

class MessageService {
  // Get all conversations for current user
  Future<List<Conversation>> getConversations() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return [];

      final response = await SupabaseService.client
          .from('conversations')
          .select()
          .eq('user_id', user.id)
          .order('updated_at', ascending: false);

      return (response as List)
          .map((json) => Conversation.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get or create conversation
  Future<Conversation> getOrCreateConversation() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Try to get existing conversation
      final existing = await SupabaseService.client
          .from('conversations')
          .select()
          .eq('user_id', user.id)
          .limit(1)
          .maybeSingle();

      if (existing != null) {
        return Conversation.fromJson(existing);
      }

      // Create new conversation
      final newConversation = {
        'user_id': user.id,
        'store_name': 'Mig Fashion Store',
        'unread_count': 0,
      };

      final response = await SupabaseService.client
          .from('conversations')
          .insert(newConversation)
          .select()
          .single();

      return Conversation.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Get messages for a conversation
  Future<List<Message>> getMessages(String conversationId) async {
    try {
      final response = await SupabaseService.client
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => Message.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Send a message
  Future<Message> sendMessage({
    required String conversationId,
    required String messageText,
    String? imageUrl,
  }) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final messageData = {
        'conversation_id': conversationId,
        'sender_id': user.id,
        'sender_type': 'user',
        'message_text': messageText,
        if (imageUrl != null) 'image_url': imageUrl,
      };

      final response = await SupabaseService.client
          .from('messages')
          .insert(messageData)
          .select()
          .single();

      return Message.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Mark conversation as read
  Future<void> markAsRead(String conversationId) async {
    try {
      await SupabaseService.client
          .from('conversations')
          .update({'unread_count': 0})
          .eq('id', conversationId);
    } catch (e) {
      // Ignore errors
    }
  }

  // Subscribe to new messages (for real-time updates)
  Stream<List<Message>> subscribeToMessages(String conversationId) {
    return SupabaseService.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((data) => data.map((json) => Message.fromJson(json)).toList());
  }
}


























