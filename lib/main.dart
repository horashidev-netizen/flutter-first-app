// Import các thư viện cần thiết
import 'package:flutter/material.dart';  // Thư viện UI chính của Flutter
import 'screens/chat_screen.dart';        // Import màn hình chat từ file khác

// Hàm main - điểm bắt đầu của ứng dụng
void main() {
  runApp(const GeminiApp());  // Chạy ứng dụng với widget GeminiApp
}

// Class chính của ứng dụng - kế thừa StatelessWidget (không thay đổi trạng thái)
class GeminiApp extends StatelessWidget {
  const GeminiApp({super.key});  // Constructor với key để Flutter quản lý widget

  // Hàm build - xây dựng giao diện của ứng dụng
  @override
  Widget build(BuildContext context) {
    return MaterialApp(  // Widget gốc của ứng dụng Material Design
      title: 'Gemini Clone',                    // Tên ứng dụng
      theme: ThemeData(                         // Cấu hình theme (màu sắc, font...)
        primarySwatch: Colors.blue,             // Màu chủ đạo là xanh dương
        scaffoldBackgroundColor: Colors.grey[50], // Màu nền của các màn hình
      ),
      debugShowCheckedModeBanner: false,       // Ẩn banner "Debug" ở góc phải
      home: const ChatScreen(),                 // Màn hình đầu tiên khi mở app
    );
  }
}