import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GroupInfoScreen extends StatelessWidget {
  final String groupId;
  final String groupName;

  const GroupInfoScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  Future<void> leaveGroup(
    BuildContext context,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Leave Group"),
          content: const Text(
            "Are you sure you want to leave this group?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Leave"),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .collection('members')
        .doc(user.uid)
        .delete();

    if (context.mounted) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "You left the group",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(groupName),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                leaveGroup(context);
              },
              icon: const Icon(Icons.exit_to_app),
              label: const Text("Leave Group"),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('groups')
                  .doc(groupId)
                  .collection('members')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final members = snapshot.data!.docs;

                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "Members (${members.length})",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: members.length,
                        itemBuilder: (context, index) {
                          return FutureBuilder<
                              DocumentSnapshot>(
                            future: FirebaseFirestore
                                .instance
                                .collection(
                                    'chat_users')
                                .doc(
                                    members[index].id)
                                .get(),
                            builder:
                                (context, userSnapshot) {
                              if (!userSnapshot
                                  .hasData) {
                                return const SizedBox();
                              }

                              String username =
                                  "Unknown";

                              if (userSnapshot
                                  .data!.exists) {
                                final data =
                                    userSnapshot
                                            .data!
                                            .data()
                                        as Map<String,
                                            dynamic>;

                                username =
                                    data['username'] ??
                                        "Unknown";
                              }

                              final isMe =
                                  user != null &&
                                      user.uid ==
                                          members[index]
                                              .id;

                              return ListTile(
                                leading:
                                    CircleAvatar(
                                  child: Text(
                                    username
                                            .isNotEmpty
                                        ? username[0]
                                            .toUpperCase()
                                        : '?',
                                  ),
                                ),
                                title: Text(
                                  username,
                                ),
                                subtitle: isMe
                                    ? const Text(
                                        "You")
                                    : null,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}