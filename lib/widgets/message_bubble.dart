// Import các thư viện cần thiết
import 'package:flutter/material.dart';   // Thư viện UI Flutter
import 'package:flutter/services.dart';   // Để copy text vào clipboard
import 'dart:io';                         // Để làm việc với file
import '../models/chat_message.dart';     // Import model ChatMessage

// Widget hiển thị một tin nhắn trong chat (bubble)
class MessageBubble extends StatelessWidget {
  final ChatMessage message;    // Dữ liệu tin nhắn cần hiển thị
  final VoidCallback onCopy;    // Hàm được gọi khi người dùng muốn copy

  // Constructor - hàm tạo widget
  const MessageBubble({
    super.key,                  // Key để Flutter quản lý widget
    required this.message,      // Bắt buộc phải truyền message
    required this.onCopy,       // Bắt buộc phải truyền hàm onCopy
  });

  // Hàm build - xây dựng giao diện của message bubble
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),  // Khoảng cách dưới mỗi tin nhắn
      child: Row(                                   // Sắp xếp theo hàng ngang
        crossAxisAlignment: CrossAxisAlignment.start,  // Căn chỉnh theo đầu hàng
        children: [
          // Nếu là tin nhắn của AI thì hiển thị avatar
          if (!message.isUser) ...[
            Container(                              // Hộp chứa avatar AI
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: LinearGradient(           // Màu gradient đặc trưng của Gemini
                  colors: [Colors.blue, Colors.purple, Colors.pink],
                ),
                shape: BoxShape.circle,             // Hình tròn
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 12),              // Khoảng cách giữa avatar và tin nhắn
          ],
          Expanded(
            child: GestureDetector(
              onLongPress: onCopy,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: message.isUser ? Colors.blue[100] : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: message.isUser ? null : Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (message.imagePath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(message.imagePath!),
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image, size: 50, color: Colors.grey),
                                  Text('Preview không khả dụng'),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    if (message.text.isNotEmpty)
                      SelectableText(
                        message.text,
                        style: const TextStyle(fontSize: 16),
                      ),
                    if (!message.isUser) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy, size: 16),
                            onPressed: onCopy,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue[700],
              child: const Icon(Icons.person, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}