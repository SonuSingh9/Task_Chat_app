import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/chat_detail_bloc.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatView extends StatefulWidget {
  final ChatModel chat;
  final String senderId;
  ChatView({required this.chat, required this.senderId});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ChatDetailBloc>(context).add(FetchMessages(widget.chat.id));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        iconTheme: IconThemeData(color: Colors.blueAccent),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.people, color: Colors.white),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.chat.participants
                    .map((p) {
                      if (p is Map && p['name'] != null) {
                        return p['name'];
                      } else if (p is String) {
                        return p;
                      } else {
                        return '';
                      }
                    })
                    .where((name) => name.isNotEmpty)
                    .join(', '),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.blueAccent,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatDetailBloc, ChatDetailState>(
                builder: (context, state) {
                  if (state is ChatDetailLoading) {
                    return Center(child: CircularProgressIndicator());
                  } else if (state is ChatDetailLoaded) {
                    if (state.messages.isEmpty) {
                      return Center(child: Text('No messages yet.'));
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final msg = state.messages[index];
                        return Align(
                          alignment: msg.senderId == widget.senderId
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            padding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                            decoration: BoxDecoration(
                              color: msg.senderId == widget.senderId
                                  ? Colors.blueAccent
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  msg.senderId == widget.senderId
                                      ? CrossAxisAlignment.end
                                      : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.content,
                                  style: TextStyle(
                                    color: msg.senderId == widget.senderId
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  msg.senderId,
                                  style: TextStyle(
                                    color: msg.senderId == widget.senderId
                                        ? Colors.white70
                                        : Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else if (state is ChatDetailError) {
                    final errorMsg = state.error;
                    if (errorMsg.contains('Failed to send message')) {
                      return Center(
                          child: Text(
                              'Failed to send message. Please try again.',
                              style: TextStyle(color: Colors.red)));
                    }
                    return Center(
                        child: Text('Something went wrong.',
                            style: TextStyle(color: Colors.red)));
                  }
                  return Container();
                },
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: isDark ? Colors.grey[850] : Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: messageController,
                        decoration: const InputDecoration(
                          hintText: 'Type a message',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {
                        if (messageController.text.trim().isEmpty) return;
                        final body = {
                          'chatId': widget.chat.id,
                          'senderId': widget.senderId,
                          'content': messageController.text,
                          'messageType': 'text',
                          'fileUrl': '',
                        };
                        BlocProvider.of<ChatDetailBloc>(context)
                            .add(SendMessageEvent(body));
                        messageController.clear();
                      },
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
