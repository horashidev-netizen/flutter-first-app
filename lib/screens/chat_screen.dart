// Import các thư viện cần thiết
import 'package:flutter/material.dart';      // Thư viện UI Flutter
import 'package:flutter/services.dart';      // Để copy text, làm việc với clipboard
import 'package:image_picker/image_picker.dart'; // Để chọn/chụp ảnh
import 'dart:io';                            // Để làm việc với file

// Import các file tự tạo
import '../models/chat_message.dart';        // Model dữ liệu tin nhắn
import '../services/api_service.dart';       // Service gửi API
import '../widgets/message_bubble.dart';     // Widget hiển thị tin nhắn
import '../widgets/loading_bubble.dart';     // Widget hiển thị loading

// Màn hình chat chính - kế thừa StatefulWidget (có thể thay đổi trạng thái)
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  // Tạo State cho widget này
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

// Class chứa trạng thái và logic của ChatScreen
class _ChatScreenState extends State<ChatScreen> {
  // Controller để quản lý nội dung của TextField (hộp nhập tin nhắn)
  final TextEditingController _controller = TextEditingController();
  
  // Danh sách các tin nhắn trong cuộc trò chuyện
  final List<ChatMessage> _messages = [];
  
  // Đối tượng để chọn/chụp ảnh
  final ImagePicker _picker = ImagePicker();
  
  // Ảnh được chọn (có thể null nếu chưa chọn)
  XFile? _selectedImage;
  
  // Trạng thái đang loading (chờ AI phản hồi)
  bool _isLoading = false;
  
  // ChatService instance
  final ChatService _chatService = ChatService();

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty && _selectedImage == null) return;
    
    final userMessage = _controller.text.trim();
    final selectedImage = _selectedImage;
    
    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        imagePath: selectedImage?.path,
      ));
      _isLoading = true;
      _selectedImage = null;
    });
    
    _controller.clear();
    
    try {
      String response;
      if (selectedImage != null) {
        response = await _chatService.sendApiImageMessage(image: selectedImage, prompt: userMessage);
      } else {
        response = await _chatService.sendApiTextMessage(chatbotId: '68da3a17b2f45acc8ab15ecc', message: userMessage);
      }
      
      setState(() {
        _messages.add(ChatMessage(
          text: response,
          isUser: false,
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'Lỗi kết nối API: $e',
          isUser: false,
        ));
        _isLoading = false;
      });
    }
  }

  void _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      _showMessage('Lỗi khi chọn ảnh: $e');
    }
  }

  void _openCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      _showMessage('Lỗi khi chụp ảnh: $e');
    }
  }

  void _showMessage(String message) {
    setState(() {
      _messages.add(ChatMessage(text: message, isUser: true));
      _messages.add(ChatMessage(
        text: 'Tôi đã nhận được thông báo: $message',
        isUser: false,
      ));
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép vào clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.purple, Colors.pink],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Gemini'),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcomeScreen()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isLoading) {
                        return const LoadingBubble();
                      }
                      return MessageBubble(
                        message: _messages[index],
                        onCopy: () => _copyToClipboard(_messages[index].text),
                      );
                    },
                  ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue, Colors.purple, Colors.pink],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 24),
          const Text(
            'Xin chào! Tôi là Gemini',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy hỏi tôi bất cứ điều gì',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildSuggestionChip('Giải thích về AI'),
              _buildSuggestionChip('Viết một bài thơ'),
              _buildSuggestionChip('Lập kế hoạch du lịch'),
              _buildSuggestionChip('Học lập trình'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return GestureDetector(
      onTap: () {
        _controller.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          if (_selectedImage != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_selectedImage!.path),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Ảnh đã chọn - Nhập prompt để gửi cùng',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      setState(() {
                        _selectedImage = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.camera_alt),
                onPressed: _openCamera,
              ),
              IconButton(
                icon: const Icon(Icons.photo_library),
                onPressed: _pickImageFromGallery,
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: _selectedImage != null 
                      ? 'Nhập prompt cho ảnh...' 
                      : 'Nhập tin nhắn của bạn...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue, Colors.purple],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}