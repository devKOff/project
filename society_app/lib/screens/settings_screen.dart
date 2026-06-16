import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
      ),
      (route) => false,
    );
  }

  Future<void> resendVerificationEmail() async {
    try {
      final user =
          FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please login first",
            ),
          ),
        );
        return;
      }

      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Verification email sent",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> deleteAccount() async {
    try {
      final user =
          FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await user.delete();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Delete failed: $e",
          ),
        ),
      );
    }
  }

  void changeUsername() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Username change coming soon",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),

          const Icon(
            Icons.account_circle,
            size: 100,
          ),

          const SizedBox(height: 10),

          Center(
            child: Text(
              user?.email ?? "Guest User",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 20),

          SwitchListTile(
            title: const Text("Dark Mode"),
            subtitle: const Text(
              "Coming in next update",
            ),
            value: darkMode,
            onChanged: (value) {
              setState(() {
                darkMode = value;
              });
            },
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Change Username"),
            onTap: changeUsername,
          ),

          ListTile(
            leading: const Icon(Icons.email),
            title:
                const Text("Resend Verification Email"),
            onTap: resendVerificationEmail,
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: logout,
          ),

          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text("Delete Account"),
            onTap: deleteAccount,
          ),
        ],
      ),
    );
  }
}