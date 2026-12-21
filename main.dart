import 'package:flutter/material.dart';

void main() => runApp(const WhatsAppApp());

// ---------- Colors ----------
const Color kGreen = Color(0xFF168C4B);
const Color kBlack = Color(0xFF181818);
const Color kGray = Color(0xFF232D36);
const Color kWhite = Color(0xFFFFFFFF);

class WhatsAppApp extends StatelessWidget {
  const WhatsAppApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: kBlack),
      home: const ChatScreen(),
    );
  }
}

// ---------- Model ----------
class Message {
  final String? text;
  final String? imagePath;
  final bool isMe; // true = outgoing, false = incoming
  Message({this.text, this.imagePath, required this.isMe});
}

// ---------- Screen ----------
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Message> _messages = [
    Message(text: 'Hello !', isMe: false),
    Message(text: 'Hello !', isMe: true),
    Message(
      text: 'Hey! Have you ever thought about how random moments can '
          'sometimes turn into the best memories? It\'s like the universe '
          'loves to surprise us when we least expect it!',
      isMe: false,
    ),
    Message(imagePath: 'assets/images/logo.png', isMe: false),
  ];

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _messages.add(Message(text: text, isMe: true)));
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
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
      appBar: const ChatAppBar(),
      body: Stack(
        children: [
          // Chat background
          Positioned.fill(
            child: ClipRect(
              child: Transform.scale(
                scale: 1.2,
                child: Image.asset(
                  'assets/images/bg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            ),
          ),
          // Body + bottom bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 12),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => MessageBubble(message: _messages[i]),
                  ),
                ),
                InputBar(controller: _controller, onSend: _send),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- AppBar ----------
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: kBlack,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: kWhite, size: 20),
        onPressed: () {},
      ),
      title: Row(
        children: [
          ClipOval(
            child: Image.asset(
              'assets/images/avatar.png',
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 36,
                height: 36,
                color: Colors.grey,
                child: const Icon(Icons.person, color: kWhite),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Sara',
            style: TextStyle(
              color: kGreen,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.phone_outlined, color: kGreen),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam_outlined, color: kGreen),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: kGreen),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ---------- Message Bubble ----------
class MessageBubble extends StatelessWidget {
  final Message message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.isMe;

    // radius 16 except: top-right = 0 for sent, top-left = 0 for incoming
    final BorderRadius radius = BorderRadius.only(
      topLeft: Radius.circular(isMe ? 16 : 0),
      topRight: Radius.circular(isMe ? 0 : 16),
      bottomLeft: const Radius.circular(16),
      bottomRight: const Radius.circular(16),
    );

    final bool isImage = message.imagePath != null;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: isImage
            ? const EdgeInsets.all(4)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? kGray : kGreen,
          borderRadius: radius,
        ),
        child: isImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  message.imagePath!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 120,
                    child: Center(
                      child: Icon(Icons.image_not_supported, color: kWhite),
                    ),
                  ),
                ),
              )
            : Text(
                message.text ?? '',
                style: const TextStyle(color: kWhite, fontSize: 16),
              ),
      ),
    );
  }
}

// ---------- Input Bar ----------
class InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  const InputBar({super.key, required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: const BorderSide(color: kGreen, width: 1),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(color: kWhite),
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: const TextStyle(color: kWhite, fontSize: 12),
                  // Prefix: camera icon
                  prefixIcon:
                      const Icon(Icons.camera_alt_outlined, color: kWhite),
                  // Suffix: paper plane (send)
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send_outlined, color: kWhite),
                    onPressed: onSend,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  enabledBorder: border,
                  focusedBorder: border,
                  border: border,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Circular elevated mic button
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: kGreen,
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(14),
                elevation: 4,
              ),
              child: const Icon(Icons.mic, color: kWhite),
            ),
          ],
        ),
      ),
    );
  }
}