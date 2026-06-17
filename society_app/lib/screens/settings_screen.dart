import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'change_username_screen.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

import 'welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {
  bool darkMode = false;

  String username = "Loading...";
  int joinedGroups = 0;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        username = "Guest";
      });
      return;
    }

    final userDoc =
        await FirebaseFirestore.instance
            .collection('chat_users')
            .doc(user.uid)
            .get();

    if (userDoc.exists) {
      username =
          userDoc.data()?['username'] ??
          "Unknown";
    }

    final groups =
        await FirebaseFirestore.instance
            .collection('groups')
            .get();

    int count = 0;

    for (var group in groups.docs) {
      final member =
          await FirebaseFirestore.instance
              .collection('groups')
              .doc(group.id)
              .collection('members')
              .doc(user.uid)
              .get();

      if (member.exists) {
        count++;
      }
    }

    setState(() {
      joinedGroups = count;
    });
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const WelcomeScreen(),
      ),
      (route) => false,
    );
  }

  Future<void> resendVerificationEmail() async {
    try {
      final user =
          FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Verification email sent",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Future<void> deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title:
              const Text("Delete Account"),
          content: const Text(
            "This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                    context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                    context, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final user =
          FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('chat_users')
          .doc(user.uid)
          .delete();

      await user.delete();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const WelcomeScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text("Delete failed: $e"),
        ),
      );
    }
  }

  void changeUsername() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          const ChangeUsernameScreen(),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 3,
            child: Padding(
              padding:
                  const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Text(
                      username.isNotEmpty
                          ? username[0]
                              .toUpperCase()
                          : "?",
                      style:
                          const TextStyle(
                        fontSize: 30,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    username,
                    style:
                        const TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  Text(
                    user?.email ??
                        "Guest User",
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Chip(
                    label: Text(
                      "Groups Joined: $joinedGroups",
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SwitchListTile(
  title: const Text("Dark Mode"),
  value: context.watch<ThemeProvider>().isDark,
  onChanged: (value) {
    context
        .read<ThemeProvider>()
        .toggleTheme(value);
  },
),

          const Divider(),

          ListTile(
            leading:
                const Icon(Icons.person),
            title:
                const Text("Username"),
            subtitle: Text(username),
            onTap: changeUsername,
          ),

          ListTile(
            leading:
                const Icon(Icons.email),
            title: const Text(
              "Resend Verification Email",
            ),
            onTap:
                resendVerificationEmail,
          ),

          ListTile(
            leading:
                const Icon(Icons.logout),
            title:
                const Text("Logout"),
            onTap: logout,
          ),

          ListTile(
            leading: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
            title: const Text(
              "Delete Account",
              style: TextStyle(
                color: Colors.red,
              ),
            ),
            onTap: deleteAccount,
          ),
        ],
      ),
    );
  }
}