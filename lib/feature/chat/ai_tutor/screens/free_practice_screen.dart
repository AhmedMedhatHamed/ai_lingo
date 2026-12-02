import 'package:ai_lingo/core/utils/app_colors.dart';
import 'package:ai_lingo/feature/home/cubit/home_cubit.dart';
import 'package:ai_lingo/feature/scenarios/model/scenario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class FreePracticeScreen extends StatefulWidget {
  const FreePracticeScreen({
    super.key,
    this.scenario,
    this.isDailyChallenge = false,
  });
  final Scenario? scenario;
  final bool isDailyChallenge;

  @override
  State<FreePracticeScreen> createState() => _FreePracticeScreenState();
}

class _FreePracticeScreenState extends State<FreePracticeScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Android emulator: 10.0.2.2. Windows desktop: 127.0.0.1.
  // For a physical phone, use your computer's LAN IP and bind the backend
  // to 0.0.0.0 on a trusted local network.
  static const String _backendUrl =
      'https://ai-lingo-backend-hsor.onrender.com/chat';

  final List<Map<String, dynamic>> _messages = [
    {
      'text':
          'Hi! I am your AI English tutor. What would you like to practice today?',
      'isUser': false,
    },
  ];
  bool _isLoading = false;

  List<String> _suggestions = ['Tell me a fun fact', 'Teach me new idioms'];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? suggestion]) async {
    if (_isLoading) return;
    final text = (suggestion ?? _controller.text).trim();
    if (text.isEmpty) return;

    // Only send real user/model turns; the greeting above is UI-only.
    final history = _messages
        .skip(1)
        .map(
          (m) => {
            'role': (m['isUser'] as bool) ? 'user' : 'model',
            'text': m['text'] as String,
          },
        )
        .toList();
    // The backend accepts a maximum of 20 history items.
    final recentHistory = history.length > 20
        ? history.sublist(history.length - 20)
        : history;

    setState(() {
      _messages.add({'text': text, 'isUser': true});
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await http
          .post(
            Uri.parse(_backendUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text, 'history': recentHistory}),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode != 200) {
        throw Exception('Backend returned ${response.statusCode}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final reply = data['reply'];
      if (reply is! String || reply.trim().isEmpty) {
        throw const FormatException('Empty AI reply');
      }
      if (!mounted) return;
      setState(() {
        _messages.add({'text': reply.trim(), 'isUser': false});
      });
      sentMessages++;

      if (sentMessages == 5) {
        await context.read<HomeCubit>().completeConversation();
        // ignore: use_build_context_synchronously
        await context.read<HomeCubit>().updateCompletedConversations();
        // ignore: use_build_context_synchronously
        await context.read<HomeCubit>().updateCompletedScenarios();
        // ignore: use_build_context_synchronously
        await context.read<HomeCubit>().upgradeLevel();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not reach the AI tutor. Please try again in a moment.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  IconData? getScenarioIcon(String icon) {
    switch (icon) {
      case 'coffee':
        return Icons.coffee;
      case 'airplanemode_active':
        return Icons.airplanemode_active;
      case 'work_outline':
        return Icons.work_outline;
      case 'store_outlined':
        return Icons.store_outlined;
      case 'health_and_safety':
        return Icons.health_and_safety;
      default:
        return null;
    }
  }

  int sentMessages = 0;

  @override
  Widget build(BuildContext context) {
    final List<String> scenarioSuggetion = [
      'Let\'s talk about "${widget.scenario?.title}"',
    ];

    if (widget.scenario != null) {
      _suggestions = scenarioSuggetion;
    }

    return Scaffold(
      backgroundColor: AppColors.chatPageColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: AppColors.backgroundColor,
        elevation: 0,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Row(
            children: [
              if (widget.scenario != null || widget.isDailyChallenge)
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.arrow_back_ios),
                ),
              CircleAvatar(
                radius: 21,
                backgroundColor: const Color(0xFFE8EEFF),
                child: Icon(
                  Icons.smart_toy_outlined,
                  color: AppColors.primaryColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Tutor',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF172033),
                    ),
                  ),
                  SizedBox(height: 3),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: Color(0xFF22C55E),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Online',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Icon(
                    getScenarioIcon(widget.scenario?.icon ?? '') ??
                        Icons.forum_outlined,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.scenario?.title ?? 'Free Practice',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                  Icon(Icons.auto_awesome, color: Color(0xFFF59E0B), size: 19),
                  SizedBox(width: 5),
                  Text(
                    'Open topic',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                children: [
                  ..._messages.map(
                    (message) => _ChatBubble(
                      text: message['text'] as String,
                      isUser: message['isUser'] as bool,
                    ),
                  ),
                  if (_isLoading)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'AI Tutor is typing...',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'TRY ASKING',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestions.map((suggestion) {
                      return ActionChip(
                        onPressed: _isLoading
                            ? null
                            : () => _sendMessage(suggestion),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        avatar: const Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: AppColors.primaryColor,
                        ),
                        label: Text(
                          suggestion,
                          style: const TextStyle(
                            color: AppColors.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) {
                        _sendMessage();
                      },
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      onTap: _isLoading
                          ? null
                          : () {
                              _sendMessage();
                            },
                      borderRadius: BorderRadius.circular(24),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.text, required this.isUser});

  final String text;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFE8EEFF),
              child: Icon(
                Icons.smart_toy_outlined,
                color: Color(0xFF1D4ED8),
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.74,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF1D4ED8) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser
                    ? null
                    : Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF334155),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}
