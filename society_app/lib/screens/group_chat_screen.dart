import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'create_username_screen.dart';
import 'group_info_screen.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupChatScreen> createState() =>
      _GroupChatScreenState();
}

class _GroupChatScreenState
    extends State<GroupChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  String? currentUsername;

  @override
  void initState() {
    super.initState();
    loadCurrentUsername();
  }

  Future<void> loadCurrentUsername() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('chat_users')
        .doc(user.uid)
        .get();

    if (doc.exists) {
      setState(() {
        currentUsername = doc['username'];
      });
    }
  }

  Future<void> sendMessage() async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please Login First"),
      ),
    );
    return;
  }

  if (messageController.text.trim().isEmpty) {
    return;
  }

  final userDoc = await FirebaseFirestore.instance
      .collection('chat_users')
      .doc(user.uid)
      .get();

  if (!userDoc.exists) {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateUsernameScreen(),
      ),
    );

    if (result == true) {
      await loadCurrentUsername();
      await sendMessage();
    }

    return;
  }

  final username = userDoc['username'] ?? 'Unknown';

  await FirebaseFirestore.instance
      .collection('groups')
      .doc(widget.groupId)
      .collection('messages')
      .add({
    'uid': user.uid,
    'username': username,
    'message': messageController.text.trim(),
    'timestamp': Timestamp.now(),
  });

  messageController.clear();
}

  String formatTime(Timestamp timestamp) {
    final date = timestamp.toDate();

    String hour =
        date.hour.toString().padLeft(2, '0');

    String minute =
        date.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  }

  Widget buildMessageBubble(
    Map<String, dynamic> data,
  ) {
    final username =
        data['username'] ?? 'Unknown';

    final message =
        data['message'] ?? '';

    final timestamp =
        data['timestamp'] as Timestamp?;

    final user =
    FirebaseAuth.instance.currentUser;

final isMe =
    user != null &&
    data['uid'] == user.uid;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            username,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            constraints:
                const BoxConstraints(
              maxWidth: 280,
            ),
            padding:
                const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMe
                  ? Colors.green.shade200
                  : Colors.grey.shade300,
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timestamp != null
                      ? formatTime(timestamp)
                      : '',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groupName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      GroupInfoScreen(
                    groupId: widget.groupId,
                    groupName:
                        widget.groupName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('groups')
                  .doc(widget.groupId)
                  .collection('messages')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                final messages =
                    snapshot.data!.docs;

                WidgetsBinding.instance
                    .addPostFrameCallback((_) {
                  if (scrollController
                      .hasClients) {
                    scrollController.animateTo(
                      scrollController
                          .position
                          .maxScrollExtent,
                      duration:
                          const Duration(
                        milliseconds: 300,
                      ),
                      curve:
                          Curves.easeOut,
                    );
                  }
                });

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      "No messages yet",
                    ),
                  );
                }

                return ListView.builder(
  controller: scrollController,
  itemCount: messages.length,
  itemBuilder: (context, index) {
    final doc = messages[index];

    final data =
        doc.data() as Map<String, dynamic>;

    return GestureDetector(
      onLongPress: () async {
        final currentUser =
            FirebaseAuth.instance.currentUser;

        if (currentUser == null) return;

        if (data['uid'] != currentUser.uid) {
          return;
        }

        final delete =
            await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text(
                "Delete Message",
              ),
              content: const Text(
                "Delete this message?",
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                        context, false);
                  },
                  child: const Text(
                    "Cancel",
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                        context, true);
                  },
                  child: const Text(
                    "Delete",
                  ),
                ),
              ],
            );
          },
        );

        if (delete == true) {
          await FirebaseFirestore.instance
              .collection('groups')
              .doc(widget.groupId)
              .collection('messages')
              .doc(doc.id)
              .delete();
        }
      },
      child: buildMessageBubble(data),
    );
  },
);
              },
            ),
          ),
          Container(
            padding:
                const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller:
                        messageController,
                    decoration:
                        const InputDecoration(
                      hintText:
                          "Type a message...",
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: sendMessage,
                  icon:
                      const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}