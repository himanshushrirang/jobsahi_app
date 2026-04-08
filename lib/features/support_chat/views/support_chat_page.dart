import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/utils/app_constants.dart';
import '../bloc/support_chat_bloc.dart';

class SupportChatPage extends StatefulWidget {
  const SupportChatPage({super.key});

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _pollTimer;
  int _lastMessageCount = 0;
  bool _didInitialAutoScroll = false;
  static const List<String> _quickActions = [
    'Campus drive me apply kaise kare?',
    'Application status kaise track kare?',
    'Profile complete kaise kare?',
    'Resume Builder kaise use kare?',
    'Forgot password help',
    'Admin se baat',
  ];

  @override
  void initState() {
    super.initState();
    final bloc = sl<SupportChatBloc>();
    bloc.add(const LoadSupportChatEvent());
    _pollTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => bloc.add(const LoadSupportChatEvent()),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatMessageForDisplay(String message, {required bool isBot}) {
    if (!isBot) return message;

    var formatted = message.trim();
    if (formatted.isEmpty) return formatted;

    // Improve readability for bot replies saved as comma-separated numbered steps.
    formatted = formatted.replaceAllMapped(
      RegExp(r',\s*(\d+\))'),
      (match) => '\n\n${match.group(1)}',
    );
    formatted = formatted.replaceAllMapped(
      RegExp(r'(:)\s*(\d+\))'),
      (match) => '${match.group(1)}\n\n${match.group(2)}',
    );
    return formatted;
  }

  ({String? heading, String body}) _splitBotHeading(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return (heading: null, body: trimmed);
    }
    final firstColon = trimmed.indexOf(':');
    if (firstColon <= 0) {
      return (heading: null, body: trimmed);
    }
    final heading = trimmed.substring(0, firstColon + 1).trim();
    final body = trimmed.substring(firstColon + 1).trimLeft();
    if (heading.length < 4 || body.isEmpty) {
      return (heading: null, body: trimmed);
    }
    return (heading: heading, body: body);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<SupportChatBloc>(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppConstants.backgroundColor,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'Support Chat',
            style: TextStyle(
              color: AppConstants.textPrimaryColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppConstants.textPrimaryColor,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(0.5),
            child: Divider(height: 0.5, thickness: 0.5),
          ),
        ),
        body: BlocBuilder<SupportChatBloc, SupportChatState>(
          builder: (context, state) {
            if (state is SupportChatLoading || state is SupportChatInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SupportChatError) {
              return Center(child: Text(state.message));
            }

            if (state is! SupportChatLoaded) {
              return const SizedBox.shrink();
            }

            if (!_didInitialAutoScroll && state.messages.isNotEmpty) {
              _scrollToBottom();
              _didInitialAutoScroll = true;
            }

            if (state.messages.length > _lastMessageCount) {
              _scrollToBottom();
            }
            _lastMessageCount = state.messages.length;

            final isBotPhase = state.thread.phase == 'bot';
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isBotPhase
                              ? const Color(0xFFFFE9D6)
                              : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isBotPhase ? 'Chatbot mode' : 'Support team handling',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isBotPhase
                                ? const Color(0xFFB45309)
                                : Colors.green.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isBotPhase)
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (_, index) {
                        final label = _quickActions[index];
                        return ActionChip(
                          label: Text(label, style: const TextStyle(fontSize: 12)),
                          onPressed: state.isSending
                              ? null
                              : () {
                                  _controller.text = label;
                                  context.read<SupportChatBloc>().add(
                                        SendSupportMessageEvent(label),
                                      );
                                  _controller.clear();
                                },
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemCount: _quickActions.length,
                    ),
                  ),
                Expanded(
                  child: state.messages.isEmpty
                      ? const Center(
                          child: Text('No messages yet. Ask your query.'),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(12),
                          itemCount: state.messages.length,
                          itemBuilder: (context, index) {
                            final m = state.messages[index];
                            final isMe = m.senderRole == 'student';
                            final isBot = m.messageType == 'bot';
                            final isSupportTeam = !isMe && !isBot;
                            return Align(
                              alignment:
                                  isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                constraints: const BoxConstraints(maxWidth: 280),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? AppConstants.primaryColor.withValues(alpha: 0.15)
                                      : isBot
                                          ? const Color(0xFFFFE9D6)
                                          : const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isBot)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 4),
                                        child: Text(
                                          'Support Bot',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFB45309),
                                          ),
                                        ),
                                      ),
                                    if (isSupportTeam)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 4),
                                        child: Text(
                                          'Support Team',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.green.shade900,
                                          ),
                                        ),
                                      ),
                                    if (isBot) ...[
                                      Builder(
                                        builder: (_) {
                                          final parts = _splitBotHeading(
                                            _formatMessageForDisplay(
                                              m.message,
                                              isBot: true,
                                            ),
                                          );
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (parts.heading != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(bottom: 4),
                                                  child: Text(
                                                    parts.heading!,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      height: 1.3,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              Text(
                                                parts.body,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  height: 1.3,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ] else
                                      Text(
                                        m.message,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.25,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    const SizedBox(height: 4),
                                    Text(
                                      m.createdAt,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppConstants.borderColor),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _controller,
                              minLines: 1,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: 'Type your query...',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: ElevatedButton(
                          onPressed: state.isSending
                              ? null
                              : () {
                                  context.read<SupportChatBloc>().add(
                                        SendSupportMessageEvent(_controller.text),
                                      );
                                  _controller.clear();
                                },
                          child: state.isSending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 20),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                          ),
                        ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
