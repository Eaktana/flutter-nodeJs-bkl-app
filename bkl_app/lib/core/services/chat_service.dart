// lib/core/services/chat_service.dart
import 'api_client.dart';

class ChatService {
  final ApiClient _client = ApiClient();

  // ดึงข้อความแชท
  Future<List<Map<String, dynamic>>> getChatMessages() async {
    final response = await _client.getJson('/chat/messages');
    // แปลงผลลัพธ์เป็น List<Map>
    return List<Map<String, dynamic>>.from(response);
  }

  // ส่งข้อความ
  Future<void> sendChatMessage(String text) async {
    await _client.postJson('/chat/send', {'text': text});
  }
}