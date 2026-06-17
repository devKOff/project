import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'group_chat_screen.dart';
import 'login_screen.dart';

class GroupListScreen extends StatelessWidget {
  const GroupListScreen({super.key});

  Future<void> createGroup(BuildContext context) async {
    final TextEditingController controller =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Create Group"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Enter Group Name",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) {
                  return;
                }

                final user =
                    FirebaseAuth.instance.currentUser;

                if (user == null) {
                  return;
                }

                final groupRef =
                    await FirebaseFirestore.instance
                        .collection('groups')
                        .add({
                  'name': controller.text.trim(),
                  'createdBy': user.uid,
                  'createdAt': Timestamp.now(),
                });

                await groupRef
                    .collection('members')
                    .doc(user.uid)
                    .set({
                  'joinedAt': Timestamp.now(),
                });

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  Future<void> joinGroup(
    String groupId,
    String userId,
  ) async {
    await FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .collection('members')
        .doc(userId)
        .set({
      'joinedAt': Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Groups"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (user == null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const LoginScreen(),
              ),
            );
            return;
          }

          createGroup(context);
        },
        child: const Icon(Icons.add),
      ),
      body: user == null
          ? Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const LoginScreen(),
                    ),
                  );
                },
                child: const Text(
                  "Login to View Groups",
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('groups')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                final groups =
                    snapshot.data!.docs;

                return FutureBuilder<
                    List<QueryDocumentSnapshot>>(
                  future: () async {
                    List<QueryDocumentSnapshot>
                        joinedGroups = [];

                    for (var group in groups) {
                      final memberDoc =
                          await FirebaseFirestore
                              .instance
                              .collection(
                                'groups',
                              )
                              .doc(group.id)
                              .collection(
                                'members',
                              )
                              .doc(user.uid)
                              .get();

                      if (memberDoc.exists) {
                        joinedGroups.add(group);
                      }
                    }

                    return joinedGroups;
                  }(),
                  builder:
                      (context, joinedSnap) {
                    if (!joinedSnap.hasData) {
                      return const Center(
                        child:
                            CircularProgressIndicator(),
                      );
                    }

                    final joinedGroups =
                        joinedSnap.data!;

                    if (joinedGroups
                        .isEmpty) {
                      return const Center(
                        child: Text(
                          "You have not joined any groups yet",
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount:
                          joinedGroups.length,
                      itemBuilder:
                          (context, index) {
                        final data =
                            joinedGroups[index]
                                    .data()
                                as Map<String,
                                    dynamic>;

                        return FutureBuilder<
                            QuerySnapshot>(
                          future:
                              FirebaseFirestore
                                  .instance
                                  .collection(
                                    'groups',
                                  )
                                  .doc(
                                    joinedGroups[
                                            index]
                                        .id,
                                  )
                                  .collection(
                                    'members',
                                  )
                                  .get(),
                          builder: (context,
                              memberSnap) {
                            int memberCount =
                                0;

                            if (memberSnap
                                .hasData) {
                              memberCount =
                                  memberSnap
                                      .data!
                                      .docs
                                      .length;
                            }

                            return Card(
                              margin:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child:
                                  ListTile(
                                leading:
                                    const CircleAvatar(
                                  child: Icon(
                                    Icons
                                        .group,
                                  ),
                                ),
                                title: Text(
                                  data['name'],
                                ),
                                subtitle:
                                    Text(
                                  "$memberCount members",
                                ),
                                trailing:
                                    const Icon(
                                  Icons
                                      .arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: () {
                                  Navigator
                                      .push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              GroupChatScreen(
                                        groupId:
                                            joinedGroups[index]
                                                .id,
                                        groupName:
                                            data['name'],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}