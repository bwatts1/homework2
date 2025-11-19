import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final auth = AuthService();
  final db = FirebaseFirestore.instance;

  final nicknameController = TextEditingController();
  final contactController = TextEditingController();
  final roleController = TextEditingController();
  final bioController = TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final User? user = auth.currentUser;
    if (user == null) return;

    final snapshot = await db.collection('users').doc(user.uid).get();
    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>?;
      nicknameController.text = data?['nickname'] ?? '';
      contactController.text = data?['contact'] ?? '';
      roleController.text = data?['role'] ?? '';
      bioController.text = data?['bio'] ?? '';
    }

    setState(() => loading = false);
  }

  Future<void> _saveProfile() async {
    final User? user = auth.currentUser;
    if (user == null) return;

    try {
      await db.collection('users').doc(user.uid).set({
        'nickname': nicknameController.text.trim(),
        'contact': contactController.text.trim(),
        'role': roleController.text.trim(),
        'bio': bioController.text.trim(),
      }, SetOptions(merge: true)); // Merge so existing fields aren't overwritten

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Picture
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(
                  'https://via.placeholder.com/150',
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Nickname Field
            TextField(
              controller: nicknameController,
              decoration: const InputDecoration(labelText: "Nickname"),
            ),
            const SizedBox(height: 10),

            // Contact Field
            TextField(
              controller: contactController,
              decoration: const InputDecoration(labelText: "Contact Info"),
            ),
            const SizedBox(height: 10),

            // Role Field (user input)
            TextField(
              controller: roleController,
              decoration: const InputDecoration(labelText: "Role"),
            ),
            const SizedBox(height: 10),

            // Bio Field
            TextField(
              controller: bioController,
              decoration: const InputDecoration(labelText: "Bio"),
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text("Save Profile"),
            ),
          ],
        ),
      ),
    );
  }
}
