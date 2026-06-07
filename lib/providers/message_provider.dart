import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/message_service.dart';
import '../models/message.dart';

final messageServiceProvider = Provider<MessageService>((ref) {
  return MessageService();
});

final conversationsProvider = FutureProvider<List<Conversation>>((ref) async {
  final service = ref.watch(messageServiceProvider);
  return await service.getConversations();
});

final conversationProvider = FutureProvider<Conversation>((ref) async {
  final service = ref.watch(messageServiceProvider);
  return await service.getOrCreateConversation();
});

final messagesProvider = FutureProvider.family<List<Message>, String>((ref, conversationId) async {
  final service = ref.watch(messageServiceProvider);
  return await service.getMessages(conversationId);
});


























