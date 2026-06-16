import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateUsernameScreen extends StatefulWidget {
  const CreateUsernameScreen({super.key});

  @override
  State<CreateUsernameScreen> createState() =>
      _CreateUsernameScreenState();
}

class _CreateUsernameScreenState
    extends State<CreateUsernameScreen> {
  final TextEditingController usernameController =
      TextEditingController();

  bool loading = false;

  Future<void> createUsername() async {
    try {
      final username =
          usernameController.text.trim();

      if (username.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Enter a username"),
          ),
        );
        return;
      }

      setState(() {
        loading = true;
      });

      final uid =
          FirebaseAuth.instance.currentUser!.uid;

      final existing = await FirebaseFirestore
          .instance
          .collection('chat_users')
          .where(
            'username',
            isEqualTo: username,
          )
          .get();

      if (existing.docs.isNotEmpty) {
        setState(() {
          loading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Username already taken",
            ),
          ),
        );
        return;
      }

      await FirebaseFirestore.instance
          .collection('chat_users')
          .doc(uid)
          .set({
        'username': username,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Choose Username",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Create a unique username for chat",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Username",
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    loading ? null : createUsername,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Join Chat"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}