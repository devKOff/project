import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';

class NoticeScreen extends StatefulWidget {
  const NoticeScreen({super.key});

  @override
  State<NoticeScreen> createState() =>
      _NoticeScreenState();
}

class _NoticeScreenState
    extends State<NoticeScreen> {
  Future<void> addNotice() async {
    final controller =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Add Notice",
          ),
          content: TextField(
            controller: controller,
            decoration:
                const InputDecoration(
              hintText:
                  "Enter notice",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (controller
                    .text.isNotEmpty) {
                  await FirebaseFirestore
                      .instance
                      .collection(
                          'notices')
                      .add({
                    'text':
                        controller.text,
                    'createdAt':
                        Timestamp.now(),
                  });
                }

                if (mounted) {
                  Navigator.pop(
                      context);
                }
              },
              child:
                  const Text("Post"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title:
              const Text("Notice Board"),
        ),
        body: Center(
          child: Padding(
            padding:
                const EdgeInsets.all(
                    20),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              children: [
                const Icon(
                  Icons.lock,
                  size: 100,
                ),
                const SizedBox(
                    height: 20),
                const Text(
                  "Notice Board Locked",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const SizedBox(
                    height: 10),
                const Text(
                  "Login or Register to view community notices.",
                  textAlign:
                      TextAlign.center,
                ),
                const SizedBox(
                    height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(),
                      ),
                    );
                  },
                  child:
                      const Text(
                    "Login",
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Notice Board"),
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: addNotice,
        child:
            const Icon(Icons.add),
      ),
      body:
          StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore
            .instance
            .collection('notices')
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),
        builder:
            (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No notices yet",
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder:
                (context, index) {
              final data =
                  docs[index].data()
                      as Map<String,
                          dynamic>;

              return Card(
                margin:
                    const EdgeInsets
                        .all(8),
                child: ListTile(
                  leading:
                      const Icon(
                    Icons.campaign,
                  ),
                  title: Text(
                    data['text'] ??
                        '',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}