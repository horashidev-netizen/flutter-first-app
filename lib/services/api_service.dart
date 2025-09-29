// file: services/chat_service.dart

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatService {
  // --- Thuộc tính chung ---

  // Sử dụng biến private để đóng gói
  static const String _baseUrl = 'http://10.0.2.2:8000'; // Dùng 10.0.2.2 cho Android Emulator
  static const String _apiKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjY4ZGExNWEyY2FiZmJlOWY1NmNlYTAyYSIsImVtYWlsIjoiaG9yYXNoaWRldkBnbWFpbC5jb20iLCJyb2xlIjoiQURNSU4iLCJuYW1lIjoiVGFtIE5ndXllbiBEdWMiLCJpYXQiOjE3NTkxNTA3ODAsImV4cCI6MTc1OTE1NDM4MH0.-c5ZJTUZceg9l0IgjPAeoIL8CI9bLFFqGb8H9iR2CE4'; // <-- THAY THẾ BẰNG TOKEN HỢP LỆ CỦA BẠN

  late IO.Socket _socket;

  // StreamController để broadcast tin nhắn mới đến UI một cách hiệu quả
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onNewMessage => _messageController.stream;

  // --- Khởi tạo và Hủy ---

  // Constructor để tự động kết nối khi service được tạo
  ChatService() {
    _connectSocket();
  }

  // Hàm dispose để dọn dẹp, tránh rò rỉ bộ nhớ
  void dispose() {
    _messageController.close();
    _socket.dispose();
  }

  // ==========================================================
  // Phần WebSocket cho giao tiếp Real-time
  // ==========================================================

  void _connectSocket() {
    _socket = IO.io(_baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      // Có thể thêm xác thực cho socket ở đây nếu cần
      // 'auth': {'token': _apiKey} 
    });

    _socket.connect();

    _socket.onConnect((_) => print('SUCCESS: Connected to WebSocket Server'));
    _socket.onDisconnect((_) => print('INFO: Disconnected from WebSocket Server'));
    _socket.onConnectError((err) => print('ERROR: WebSocket Connection Error: $err'));
    
    // Lắng nghe sự kiện 'new_message' và đẩy dữ liệu vào stream
    _socket.on('new_message', (data) {
      print('WebSocket received new_message: $data');
      if (data is Map<String, dynamic>) {
        _messageController.add(data);
      }
    });
  }

  /// Tham gia vào một phòng chat cụ thể qua WebSocket.
  void joinChat(String chatbotId, String userId) {
    _socket.emit('join_chat', {
      'chatbotId': chatbotId,
      'userId': userId,
    });
  }

  /// Gửi một tin nhắn text qua kết nối WebSocket.
  void sendWebSocketMessage(String chatbotId, String userId, String message) {
    _socket.emit('send_message', {
      'chatbotId': chatbotId,
      'userId': userId,
      'message': message,
    });
  }

  // ==========================================================
  // Phần API (HTTP) cho các yêu cầu Request-Response
  // ==========================================================

  /// Gửi một tin nhắn text đến API endpoint và nhận phản hồi từ AI.
  Future<String> sendApiTextMessage({required String chatbotId, required String message}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chatbot/$chatbotId/chat'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "chatbotId": chatbotId,
          "message": message
        }),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['response'] ?? 'Không có phản hồi từ API.';
      } else {
        print('API Error Body: ${response.body}');
        return 'Lỗi API: ${response.statusCode}';
      }
    } catch (e) {
      return 'Lỗi kết nối: $e';
    }
  }

  /// Gửi ảnh và một câu lệnh (prompt) đến API và nhận phản hồi từ AI.
  Future<String> sendApiImageMessage({required XFile image, required String prompt}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/chat/image'), // <-- Cập nhật endpoint nếu cần
      );

      request.headers.addAll({'Authorization': 'Bearer $_apiKey'});
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
      request.fields['prompt'] = prompt;
      request.fields['model'] = 'gemini-pro-vision';

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['response'] ?? 'Không có phản hồi từ API.';
      } else {
        print('API Error Body: ${response.body}');
        return 'Lỗi API: ${response.statusCode}';
      }
    } catch (e) {
      return 'Lỗi kết nối: $e';
    }
  }
}