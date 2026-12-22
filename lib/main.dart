
import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

void main() {
  runApp(const MiniChatApp());
}

// Main application
class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const ChatScreen(),
    );
  }
}

// Message data model
class ChatMessage {
  final String sender;
  final String english;
  String telugu;
  final String time;

  bool showTelugu;
  bool isTranslating;
  String? translationError;

  ChatMessage({
    required this.sender,
    required this.english,
    required this.telugu,
    required this.time,
    this.showTelugu = false,
    this.isTranslating = false,
    this.translationError,
  });
}

// Main chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  final GoogleTranslator _translator = GoogleTranslator();

  // Initial sample messages
  final List<ChatMessage> messages = [
    ChatMessage(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
      time: '09:00 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
      time: '09:01 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      time: '09:02 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
      time: '09:03 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      time: '09:04 AM',
    ),
  ];

  // Send a new message and translate automatically
  Future<void> sendMessage() async {
    String text = _controller.text.trim();

    if (text.isEmpty) {
      return;
    }

    // Create a new message
    final newMessage = ChatMessage(
      sender: 'Me',
      english: text,
      telugu: '',
      time: TimeOfDay.now().format(context),
      isTranslating: true,
    );

    // Display message immediately
    setState(() {
      messages.add(newMessage);
      _controller.clear();
    });

    // Scroll to the latest message
    _scrollToBottom();

    // Automatically translate English into Telugu
    try {
      final translation = await _translator.translate(
        text,
        from: 'en',
        to: 'te',
      );

      if (!mounted) return;

      setState(() {
        newMessage.telugu = translation.text;
        newMessage.isTranslating = false;
        newMessage.translationError = null;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        newMessage.isTranslating = false;
        newMessage.translationError =
            'Translation failed. Please try again.';
      });
    }
  }

  // Scroll to bottom
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Switch between English and Telugu
  void toggleTranslation(ChatMessage message) {
    setState(() {
      message.showTelugu = !message.showTelugu;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.chat, color: Colors.teal),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mini Chat',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Ravi',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // Display all messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(
                  message: messages[index],
                  onTranslate: () =>
                      toggleTranslation(messages[index]),
                );
              },
            ),
          ),

          // Message input and send button
          MessageInput(
            controller: _controller,
            onSend: sendMessage,
          ),
        ],
      ),
    );
  }
}

// Individual chat message bubble
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTranslate;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.sender == 'Me';

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: isMe
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sender name
            Text(
              message.sender,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 6),

            // Display English or Telugu message
            Text(
              message.showTelugu && message.telugu.isNotEmpty
                  ? message.telugu
                  : message.english,
              style: const TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 6),

            // Translation error
            if (message.translationError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  message.translationError!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 11,
                  ),
                ),
              ),

            // Time and translation button
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),

                // Translation loading indicator
                if (message.isTranslating) ...[
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'Translating...',
                    style: TextStyle(fontSize: 11),
                  ),
                ]

                // Translate / English button
                else if (message.telugu.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: onTranslate,
                    child: Text(
                      message.showTelugu
                          ? 'English'
                          : 'Translate',
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Message input widget
class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 5,
          ),
        ],
      ),

      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 3,

              decoration: InputDecoration(
                hintText: 'Type a message...',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),

              onSubmitted: (_) => onSend(),
            ),
          ),

          const SizedBox(width: 8),

          IconButton.filled(
            onPressed: onSend,
            icon: const Icon(Icons.send),
            tooltip: 'Send message',
          ),
        ],
      ),
    );
  }
}
