import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_services.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();

  void addMessage(String text, bool isUser) {
    setState(() {
      messages.add(ChatMessage(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  // --- NEW FUNCTION: CLEAR CHAT ---
  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white.withOpacity(0.9),
        title: Text("Clear Conversation?"),
        content: Text("This will delete all messages in this session."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() => messages.clear());
              Navigator.pop(context);
            },
            child: Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0.0,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOutQuad,
        );
      }
    });
  }

  Future<void> handleSend(String text) async {
    addMessage(text, true);

    setState(() {
      messages.add(ChatMessage(
        text: '...',
        isUserMessage: false,
        timestamp: DateTime.now(),
      ));
    });

    try {
      final aiResponse = await GeminiService.sendMessage(text);
      setState(() {
        messages.removeLast();
      });
      addMessage(aiResponse, false);
    } catch (e) {
      setState(() {
        messages.removeLast();
      });
      addMessage('Oops! Something went wrong. ☁️', false);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.4),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: Colors.transparent),
          ),
        ),
        // --- ADDED ACTIONS: CLEAR BUTTON ---
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep_rounded, color: Colors.indigo.shade300),
            onPressed: _clearChat,
            tooltip: "Clear Chat",
          ),
          SizedBox(width: 8),
        ],
        title: Column(
          children: [
            Text(
              'Aura AI', // Updated Unique Title
              style: TextStyle(
                color: Colors.indigo.shade900,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                fontSize: 22,
              ),
            ),
            Text(
              'Your AI Companion',
              style: TextStyle(color: Colors.indigo.withOpacity(0.5), fontSize: 10),
            )
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. UNIQUE LIGHT BACKGROUND
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F4FF),
                  Color(0xFFF9F0FF),
                  Colors.white,
                ],
              ),
            ),
          ),

          // --- ADDED BACKGROUND ICONS FOR UNIQUENESS ---
          Positioned(
            top: 150,
            left: -20,
            child: Icon(Icons.bubble_chart_rounded, size: 120, color: Colors.indigo.withOpacity(0.03)),
          ),
          Positioned(
            bottom: 200,
            right: -10,
            child: Icon(Icons.auto_awesome_mosaic_rounded, size: 100, color: Colors.purple.withOpacity(0.03)),
          ),

          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: Colors.blue.withOpacity(0.05),
            ),
          ),

          // 2. CHAT AREA
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    controller: scrollController,
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[messages.length - 1 - index];

                      // --- FORMAT TIMESTAMP ---
                      String timeString = "${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}";

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Column(
                          crossAxisAlignment: message.isUserMessage
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            MessageBubble(message: message),
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 8, right: 8),
                              child: Text(
                                timeString,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.indigo.withOpacity(0.4),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                // 3. LIGHT GLASS INPUT BAR
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white),
                          ),
                          child: InputBar(onSendMessage: handleSend),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // --- ADDED ANIMATED FEEL ICON ---
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.indigo.withOpacity(0.1), blurRadius: 40)
                ]
            ),
            child: Icon(Icons.auto_awesome, size: 50, color: Colors.indigo.shade200),
          ),
          SizedBox(height: 24),
          Text(
            "Hello! I am Aura.\nHow can I inspire you today?",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.indigo.shade400,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}