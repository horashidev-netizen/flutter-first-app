// Model (mẫu dữ liệu) để lưu thông tin của một tin nhắn trong chat
class ChatMessage {
  // Nội dung tin nhắn (text)
  final String text;
  
  // Kiểm tra xem tin nhắn này có phải của người dùng không (true = user, false = AI)
  final bool isUser;
  
  // Đường dẫn đến ảnh (nếu có), dấu ? nghĩa là có thể null (không có ảnh)
  final String? imagePath;

  // Constructor - hàm tạo đối tượng ChatMessage
  ChatMessage({
    required this.text,      // Bắt buộc phải có text
    required this.isUser,    // Bắt buộc phải biết là user hay AI
    this.imagePath          // Không bắt buộc, có thể không truyền vào
  });
}