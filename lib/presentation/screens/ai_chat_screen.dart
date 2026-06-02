// ============================================================
//  ai_chat_screen.dart
//  A chat screen powered by Google Gemini API.
//  User can ask cricket questions and get AI answers.
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cricflow/core/app_colors.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {

  // Your Gemini API key
  static const String _apiKey =
      'AIzaSyDnD90WzwKsici9arIneB3RFUw__GYdgFE';

  // Gemini 1.5 Flash endpoint (free tier)
  static const String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/'
'gemini-2.0-flash:generateContent?key=$_apiKey';

  final TextEditingController _controller = TextEditingController();
  final ScrollController       _scrollCtrl = ScrollController();

  // Each message: { "role": "user"/"model",  "text": "..." }
  final List<Map<String, String>> _messages = [];

  bool _isLoading = false;

  Future<void> _sendMessage() async {
    final userText = _controller.text.trim();
    if (userText.isEmpty) return;

    _controller.clear();

    // Add user bubble immediately
    setState(() {
      _messages.add({'role': 'user', 'text': userText});
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      // Build the conversation history in Gemini format
      final contents = _messages.map((m) => {
        'role':  m['role'],
        'parts': [{'text': m['text']}],
      }).toList();

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'systemInstruction': {
            'parts': [{
              'text':
                  'You are CricBot, a helpful cricket assistant inside the '
                  'CricFlow app. Answer cricket questions clearly and concisely. '
                  'Keep answers focused on cricket: matches, players, rules, '
                  'statistics, and history.',
            }],
          },
          'generationConfig': {
            'temperature':     0.7,
            'maxOutputTokens': 500,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data     = jsonDecode(response.body);
        final aiText   = data['candidates']?[0]?['content']?['parts']?[0]?['text']
                         ?? 'Sorry, I could not generate a response.';

        setState(() {
          _messages.add({'role': 'model', 'text': aiText});
        });
      } else {
        setState(() {
          _messages.add({
            'role': 'model',
            'text': 'Error ${response.statusCode}: Could not reach Gemini.',
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({'role': 'model', 'text': 'Network error: $e'});
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve:    Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined, color: AppColors.accent, size: 24),
            SizedBox(width: 10),
            Text(
              'CricBot AI',
              style: TextStyle(
                color:      AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize:   20,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [

          // ── Chat messages ──────────────────────────────────
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcome()
                : ListView.builder(
                    controller:  _scrollCtrl,
                    padding:     const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount:   _messages.length,
                    itemBuilder: (context, index) {
                      final msg    = _messages[index];
                      final isUser = msg['role'] == 'user';
                      return _ChatBubble(
                        text:   msg['text'] ?? '',
                        isUser: isUser,
                      );
                    },
                  ),
          ),

          // ── Loading indicator ──────────────────────────────
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 16, height: 16,
                    child: CircularProgressIndicator(
                      color:       AppColors.accent,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('CricBot is thinking…',
                      style: TextStyle(color: AppColors.textHint, fontSize: 13)),
                ],
              ),
            ),

          // ── Input bar ──────────────────────────────────────
          Container(
            color: AppColors.cardBackground,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller:      _controller,
                    style:           const TextStyle(color: AppColors.textPrimary),
                    textInputAction: TextInputAction.send,
                    onSubmitted:     (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText:  'Ask anything about cricket…',
                      hintStyle: const TextStyle(color: AppColors.textHint),
                      filled:    true,
                      fillColor: AppColors.inputBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide:   BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _isLoading ? null : _sendMessage,
                  child: Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color:        AppColors.accent,
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.smart_toy_outlined, color: AppColors.accent, size: 64),
          const SizedBox(height: 16),
          const Text(
            'CricBot',
            style: TextStyle(
              color:      AppColors.textPrimary,
              fontSize:   24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ask me anything about cricket!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 28),
          // Suggestion chips
          ...[
            'Who is the best T20 batsman?',
            'Explain the DLS method',
            'Latest IPL news',
          ].map(
            (q) => GestureDetector(
              onTap: () {
                _controller.text = q;
                _sendMessage();
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color:        AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border:       Border.all(color: AppColors.border),
                ),
                child: Text(q,
                    style: const TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── One chat bubble ──────────────────────────────────────────────────────────

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool   isUser;
  const _ChatBubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? AppColors.accent.withOpacity(0.85)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(16),
            topRight:    const Radius.circular(16),
            bottomLeft:  Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4  : 16),
          ),
          border: isUser ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          text,
          style: TextStyle(
            color:    isUser ? Colors.black : AppColors.textPrimary,
            fontSize: 14,
            height:   1.4,
          ),
        ),
      ),
    );
  }
}