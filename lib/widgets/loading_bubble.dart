// Import thư viện UI Flutter
import 'package:flutter/material.dart';

// Widget hiển thị khi đang chờ AI phản hồi (loading state)
class LoadingBubble extends StatelessWidget {
  const LoadingBubble({super.key});  // Constructor đơn giản

  // Hàm build - xây dựng giao diện loading
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),  // Khoảng cách dưới
      child: Row(                                   // Sắp xếp theo hàng ngang
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar của AI (giống như trong MessageBubble)
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              gradient: LinearGradient(               // Màu gradient Gemini
                colors: [Colors.blue, Colors.purple, Colors.pink],
              ),
              shape: BoxShape.circle,                 // Hình tròn
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),                // Khoảng cách
          Expanded(                                  // Chiếm hết không gian còn lại
            child: Container(
              padding: const EdgeInsets.all(16),       // Padding bên trong
              decoration: BoxDecoration(
                color: Colors.white,                 // Nền trắng
                borderRadius: BorderRadius.circular(16), // Góc bo tròn
                border: Border.all(color: Colors.grey[200]!), // Viền xám nhạt
              ),
              child: Row(                            // Nội dung loading
                mainAxisSize: MainAxisSize.min,      // Chỉ chiếm không gian cần thiết
                children: [
                  SizedBox(                          // Hộp chứa loading spinner
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator( // Vòng tròn quay
                      strokeWidth: 2,                // Độ dày của vòng tròn
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[700]!),
                    ),
                  ),
                  const SizedBox(width: 12),          // Khoảng cách giữa spinner và text
                  const Text(
                    'Đang xử lý...',              // Text thông báo
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}